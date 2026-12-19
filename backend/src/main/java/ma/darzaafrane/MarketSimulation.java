package ma.darzaafrane;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.node.*;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import java.time.Instant;
import static ma.darzaafrane.MarketStore.*;

/** Une seule horloge pour tous les clients connectés. Les durées sont en
 * secondes réelles, sauf la durée de préparation annoncée (minutes x15). */
@Component
class MarketSimulation {
    private static final double STEP=0.5;
    private final MarketStore store;

    MarketSimulation(MarketStore store) {
        this.store=store;
    }

    @Scheduled(fixedDelay=500, initialDelay=1000)
    public void tick() {
        store.update(m -> {
            boolean changed=false;
            for (JsonNode item : m.path("orders")) {
                ObjectNode o=(ObjectNode)item;
                if (is(o,"status","livree")) continue;
                ObjectNode r=get(m,"restaurants","id",str(o,"restaurantId"));
                boolean auto=r.path("autoPilot").asBoolean();
                if (is(o,"status","recue") && auto) {
                    double waited=o.path("waited").asDouble()+STEP;
                    o.put("waited",waited);
                    if (waited>=4) accept(m,o);
                    changed=true;
                } else if (is(o,"status","enPreparation")) {
                    if (!o.path("ready").asBoolean() && (auto || o.path("prepRemaining").asDouble()>0)) {
                        double time=Math.max(0,o.path("prepRemaining").asDouble()-STEP);
                        o.put("prepRemaining",time);
                        if (auto && time==0) ready(o);
                        changed=true;
                    }
                    if (!o.hasNonNull("courierId")) changed|=dispatch(m,o);
                }
            }
            for (JsonNode row:m.path("couriers")) {
                ObjectNode c=(ObjectNode)row;
                if (!c.hasNonNull("orderId")) continue;
                ObjectNode o=get(m,"orders","id",str(c,"orderId"));
                changed|=move(m,c,o);
            }
            return changed ? ok() : null;
        });
    }

    private static void stage(ObjectNode o,String label) {
        o.put("status",label);
        ((ObjectNode)o.get("history")).put(label,Instant.now().toString());
    }

    static void accept(ObjectNode m,ObjectNode o) {
        ObjectNode r=get(m,"restaurants","id",str(o,"restaurantId"));
        stage(o,"enPreparation");
        o.put("prepRemaining",r.path("prepMinutes").asDouble()*60/15);
        dispatch(m,o);
    }

    static void ready(ObjectNode o) {
        o.put("ready",true).put("readyAt",Instant.now().toString()).put("prepRemaining",0);
    }

    private static int metres(ObjectNode m,ObjectNode o,int area) {
        int distance=m.path("distances").path(str(o,"restaurantId")+">"+area).asInt();
        if (distance<=0) throw new IllegalStateException("Trajet manquant pour la commande "+o.path("id"));
        return distance;
    }

    private static void reject(ObjectNode o,String id) {
        o.withArray("declinedBy").add(id);
        o.putNull("offeredTo").put("offerRemaining",0);
    }

    private static boolean dispatch(ObjectNode m,ObjectNode o) {
        boolean changed=false;
        if (o.hasNonNull("offeredTo")) {
            double seconds=o.path("offerRemaining").asDouble()-STEP;
            if (seconds>0) {
                o.put("offerRemaining",seconds);
                return true;
            }
            reject(o,str(o,"offeredTo"));
            changed=true;
        }
        ObjectNode nearest=null;
        int best=Integer.MAX_VALUE;
        for (JsonNode item:m.path("couriers")) {
            ObjectNode c=(ObjectNode)item;
            if (!is(c,"phase","disponible") || c.hasNonNull("orderId")) continue;
            String id=str(c,"id");
            if (c.hasNonNull("userId")) {
                boolean excluded=false;
                for (JsonNode refused:o.path("declinedBy")) if (refused.asText().equals(id)) excluded=true;
                if (!excluded && find(m,"orders","offeredTo",id)==null) {
                    o.put("offeredTo",id).put("offerRemaining",20);
                    return true;
                }
            } else {
                int distance=metres(m,o,c.path("area").asInt());
                if (distance<best) { nearest=c; best=distance; }
            }
        }
        if (nearest==null) return changed;
        assign(o,nearest);
        return true;
    }

    private static void assign(ObjectNode o,ObjectNode c) {
        String[] name=str(c,"name").split("\\s+");
        String label=name[0]+(name.length>1?" "+name[name.length-1].charAt(0)+".":"");
        o.put("courierId",str(c,"id")).put("courierName",label)
            .putNull("offeredTo").put("offerRemaining",0);
        c.put("orderId",o.path("id").asInt()).put("phase","versRestaurant").put("progress",0).put("dwell",0);
    }

    private static boolean move(ObjectNode m,ObjectNode c,ObjectNode o) {
        boolean approach=is(c,"phase","versRestaurant");
        if (approach || is(c,"phase","versClient")) {
            int area=(approach?c:o).path("area").asInt();
            int speed=switch(str(c,"vehicle")) { case "velo" -> 48; case "moto" -> 84; default -> 72; };
            double progress=Math.min(1,c.path("progress").asDouble()+speed*STEP/metres(m,o,area));
            c.put("progress",progress);
            if (progress>=1) c.put("phase",approach?"auRestaurant":"chezClient").put("dwell",0);
            return true;
        }
        // La remise et le retrait sont confirmés par le livreur connecté.
        if (c.hasNonNull("userId")) return false;
        boolean atKitchen=is(c,"phase","auRestaurant");
        if (atKitchen && !o.path("ready").asBoolean()) return false;
        if (!atKitchen && !is(c,"phase","chezClient")) return false;
        double elapsed=c.path("dwell").asDouble()+STEP;
        c.put("dwell",elapsed);
        if (atKitchen && elapsed>=1.5) pickup(o,c);
        if (!atKitchen && elapsed>=2) deliver(m,o,c);
        return true;
    }

    private static void pickup(ObjectNode o,ObjectNode c) {
        stage(o,"enLivraison");
        c.put("phase","versClient").put("progress",0).put("dwell",0);
    }

    private static void deliver(ObjectNode m,ObjectNode o,ObjectNode c) {
        stage(o,"livree");
        int area=o.path("area").asInt();
        long cents=100L*Math.round(11+metres(m,o,area)*2.5/1000);
        c.put("area",area).putNull("orderId").put("phase","disponible").put("progress",0).put("dwell",0)
            .put("deliveries",c.path("deliveries").asInt()+1)
            .put("earningsCents",c.path("earningsCents").asLong()+cents);
    }

    static void action(ObjectNode m,ObjectNode o,ObjectNode c,String action) {
        String id=str(c,"id");
        switch(action) {
            case "claim","decline" -> {
                allow(is(o,"offeredTo",id));
                check(is(c,"phase","disponible") && !c.hasNonNull("orderId") && is(o,"status","enPreparation")
                      && !o.hasNonNull("courierId") && o.path("offerRemaining").asDouble()>0);
                if (action.equals("claim")) assign(o,c);
                else { reject(o,id); dispatch(m,o); }
            }
            case "pickup","deliver" -> {
                allow(is(o,"courierId",id));
                check(is(c,"orderId",str(o,"id")));
                if (action.equals("pickup")) {
                    check(is(c,"phase","auRestaurant") && is(o,"status","enPreparation") && o.path("ready").asBoolean());
                    pickup(o,c);
                } else {
                    check(is(c,"phase","chezClient") && is(o,"status","enLivraison"));
                    deliver(m,o,c);
                }
            }
            default -> require(false,"Action inconnue");
        }
    }
}
