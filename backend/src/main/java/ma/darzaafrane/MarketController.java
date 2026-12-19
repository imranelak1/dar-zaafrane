package ma.darzaafrane;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.node.*;
import io.micrometer.core.instrument.Counter;
import io.micrometer.core.instrument.MeterRegistry;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.*;
import java.security.Principal;
import java.time.Instant;
import java.util.*;
import static ma.darzaafrane.MarketStore.*;

@RestController
@RequestMapping("/api")
public class MarketController {
    private static final Logger log = LoggerFactory.getLogger(MarketController.class);
    private final Counter clientOrders;
    private final Counter simulatedOrders;
    private final MarketStore store;
    private final Accounts accounts;

    MarketController(MarketStore store, Accounts accounts, MeterRegistry metrics) {
        this.clientOrders = metrics.counter("dar.orders", "source", "client");
        this.simulatedOrders = metrics.counter("dar.orders", "source", "simulation");
        this.store=store;
        this.accounts=accounts;
    }

    private ObjectNode user(Principal p,String role) {
        ObjectNode u=accounts.get(p.getName());
        allow(is(u,"role",role));
        return u;
    }

    @GetMapping("/state")
    public ObjectNode state(Principal principal) {
        ObjectNode u=accounts.get(principal.getName());
        String uid=str(u,"id"), role=str(u,"role"), rid=str(u,"restaurantId");
        ObjectNode m=store.read(false);
        m.retain("restaurants","dishes","orders","promos","reviews","couriers","nextOrderId");
        m.set("user",u);
        m.put("currentUserId",uid);
        ObjectNode self=find(m,"couriers","userId",uid);
        String cid=self==null ? "-" : str(self,"id");
        Set<String> visible=new HashSet<>();
        Iterator<JsonNode> it=m.path("orders").elements();
        while (it.hasNext()) {
            ObjectNode o=(ObjectNode) it.next();
            boolean keep=switch(role) {
                case "client" -> is(o,"userId",uid);
                case "restaurateur" -> !rid.isEmpty() && is(o,"restaurantId",rid);
                case "livreur" -> is(o,"offeredTo",cid) || is(o,"courierId",cid);
                case "operations" -> true;
                default -> false;
            };
            if (!keep) { it.remove(); continue; }
            if (!role.equals("client")) o.remove("cardLast4");
            if (!role.equals("operations")) {
                o.remove("declinedBy");
                if (!role.equals("livreur") && o.hasNonNull("offeredTo")) o.put("offeredTo","pending");
            }
            visible.add(str(o,"courierId"));
        }
        if (!role.equals("operations")) {
            Iterator<JsonNode> fleet=m.path("couriers").elements();
            while (fleet.hasNext()) {
                ObjectNode c=(ObjectNode) fleet.next();
                if (is(c,"id",cid)) continue;
                if (!visible.contains(str(c,"id"))) { fleet.remove(); continue; }
                c.remove(List.of("earningsCents","deliveries","userId"));
                if (!c.hasNonNull("orderId") || find(m,"orders","id",str(c,"orderId"))==null) {
                    c.putNull("orderId").put("phase","disponible").put("progress",0);
                }
            }
        }
        for (JsonNode review:m.path("reviews")) {
            if (!is(review,"userId",uid)) {
                ObjectNode publicReview=(ObjectNode)review;
                publicReview.remove("orderId");
                publicReview.put("userId","public-"+str(review,"id"));
            }
        }
        return m;
    }

    @PostMapping("/orders")
    public ObjectNode order(Principal principal,@RequestBody ObjectNode request) {
        ObjectNode u=user(principal,"client");
        ObjectNode order = store.update(m -> create(m,u,request,false));
        // Le compteur ne change qu’après validation de la transaction SQL.
        clientOrders.increment();
        log.info("event=orders_created source=client count=1");
        return order;
    }

    private static ObjectNode create(ObjectNode m,ObjectNode u,ObjectNode request,boolean background) {
        JsonNode lines=request.path("lines");
        require(lines.isArray() && !lines.isEmpty() && lines.size()<=100,"Panier vide ou trop volumineux");
        String payment=text(request,"payment",1,16);
        require(Set.of("especes","carteTest").contains(payment),"Paiement inconnu");
        int area=number(request,"area",0,5);
        String address=text(request,"address",8,300);
        ObjectNode o=obj();
        ArrayNode items=o.putArray("items");
        Set<String> seen=new HashSet<>();
        long total=0;
        String rid=null;
        for (JsonNode line:lines) {
            String id=text(line,"dishId",1,100);
            require(seen.add(id),"Ligne en double");
            int qty=number(line,"quantity",1,20);
            ObjectNode d=get(m,"dishes","id",id);
            require(d.path("available").asBoolean(),"Plat indisponible");
            if (rid==null) rid=str(d,"restaurantId");
            require(is(d,"restaurantId",rid),"Une seule enseigne par commande");
            int price=d.path("priceCents").asInt();
            total+=(long)price*qty;
            items.addObject().put("dishId",id).put("quantity",qty)
                .put("unitPriceCents",price).put("name",str(d,"name"));
        }
        ObjectNode r=get(m,"restaurants","id",rid);
        require(r.path("open").asBoolean(),"Restaurant fermé");
        require(total>=r.path("minOrderCents").asInt() && total<=1_000_000_000L,"Montant du panier invalide");
        int discount=0;
        String promo=text(request,"promoCode",0,50).toUpperCase(Locale.ROOT);
        if (!promo.isEmpty()) {
            ObjectNode code=find(m,"promos","code",promo);
            require(code!=null && code.path("active").asBoolean()
                    && (!code.hasNonNull("restaurantId") || is(code,"restaurantId",rid))
                    && total>=code.path("minSubtotalCents").asInt(),"Code promotionnel non applicable");
            int pct=code.path("percent").asInt();
            discount=(int)Math.min(total,pct>0 ? Math.round(total*pct/100.0) : code.path("amountCents").asInt());
            o.put("promoCode",promo);
        }
        if (payment.equals("carteTest")) {
            String last=text(request,"cardLast4",4,4);
            require(last.matches("[0-9]{4}") && !last.equals("0002"),"Carte de démonstration refusée");
            o.put("cardLast4",last);
        }
        int next=m.path("nextOrderId").asInt();
        m.put("nextOrderId",next+1);
        String now=Instant.now().toString();
        o.put("id",next).put("userId",str(u,"id")).put("customerName",str(u,"name"))
            .put("restaurantId",rid).put("restaurantName",str(r,"name")).put("subtotalCents",total)
            .put("deliveryFeeCents",r.path("deliveryFeeCents").asInt()).put("discountCents",discount)
            .put("address",address).put("area",area).put("payment",payment).put("note",text(request,"note",0,1000))
            .put("createdAt",now).put("status","recue").put("ready",false).put("waited",0)
            .put("prepRemaining",0).put("offerRemaining",0).put("background",background);
        o.putObject("history").put("recue",now);
        o.putArray("declinedBy");
        list(m,"orders").add(o);
        return o;
    }

    @PostMapping("/orders/{id}/{action}")
    public ObjectNode change(Principal principal,@PathVariable("id") int id,@PathVariable("action") String action) {
        boolean kitchen=Set.of("accept","ready").contains(action);
        ObjectNode u=user(principal,kitchen?"restaurateur":"livreur");
        return store.update(m -> {
            ObjectNode o=get(m,"orders","id",Integer.toString(id));
            if (kitchen) {
                allow(is(o,"restaurantId",str(u,"restaurantId")));
                if (action.equals("accept")) {
                    check(is(o,"status","recue"));
                    MarketSimulation.accept(m,o);
                } else {
                    check(is(o,"status","enPreparation") && !o.path("ready").asBoolean());
                    MarketSimulation.ready(o);
                }
            } else {
                ObjectNode c=get(m,"couriers","userId",principal.getName());
                MarketSimulation.action(m,o,c,action);
            }
            ObjectNode result=o.deepCopy();
            result.remove("cardLast4");
            return result;
        });
    }

    @PostMapping("/courier/online")
    public ObjectNode online(Principal p,@RequestBody ObjectNode input) {
        user(p,"livreur");
        boolean online=flag(input,"online");
        return store.update(m -> {
            ObjectNode c=get(m,"couriers","userId",p.getName());
            check(!c.hasNonNull("orderId"));
            c.put("phase",online?"disponible":"horsLigne");
            if (!online) for (JsonNode row:m.path("orders")) {
                if (is(row,"offeredTo",str(c,"id"))) ((ObjectNode)row).putNull("offeredTo").put("offerRemaining",0);
            }
            return ok();
        });
    }

    @PostMapping("/restaurant")
    public ObjectNode restaurant(Principal p,@RequestBody ObjectNode body) {
        String rid=str(user(p,"restaurateur"),"restaurantId");
        return store.update(m -> {
            ObjectNode r=get(m,"restaurants","id",rid);
            require(body.has("open") || body.has("autoPilot"),"Paramètre manquant");
            for (String name:List.of("autoPilot","open")) if (body.has(name)) r.put(name,flag(body,name));
            return ok();
        });
    }

    @PostMapping("/reviews")
    public ObjectNode review(Principal p,@RequestBody ObjectNode body) {
        ObjectNode u=user(p,"client");
        String uid=p.getName(), dish=text(body,"dishId",1,100);
        int rating=number(body,"rating",1,5);
        return store.update(m -> {
            get(m,"dishes","id",dish);
            ObjectNode delivered=null;
            for (JsonNode o:m.path("orders")) {
                if (!is(o,"userId",uid) || !is(o,"status","livree")) continue;
                if (body.hasNonNull("orderId") && !is(o,"id",str(body,"orderId"))) continue;
                for (JsonNode line:o.path("items")) if (is(line,"dishId",dish)) delivered=(ObjectNode)o;
            }
            allow(delivered!=null);
            ArrayNode reviews=list(m,"reviews");
            for (int i=reviews.size()-1;i>=0;i--) {
                JsonNode old=reviews.get(i);
                if (is(old,"userId",uid) && is(old,"dishId",dish)) reviews.remove(i);
            }
            reviews.addObject().put("id","r-"+UUID.randomUUID()).put("dishId",dish)
                .put("userId",uid).put("userName",str(u,"name").split(" ")[0]).put("rating",rating)
                .put("orderId",delivered.path("id").intValue()).put("comment",text(body,"comment",0,2000))
                .put("date",Instant.now().toString());
            return ok();
        });
    }

    @PutMapping("/{group:dishes|promos}")
    public ObjectNode save(Principal principal,@RequestBody ObjectNode input,@PathVariable("group") String group) {
        String rid=str(user(principal,"restaurateur"),"restaurantId");
        boolean dish=group.equals("dishes");
        String key=dish?"id":"code";
        String id=dish?text(input,key,1,100):text(input,key,4,50).toUpperCase(Locale.ROOT);
        require(id.matches(dish?"[a-zA-Z0-9_-]+":"[A-Z0-9]+"),"Identifiant invalide");
        allow(!rid.isEmpty() && (!input.hasNonNull("restaurantId") || is(input,"restaurantId",rid)));
        return store.update(m -> {
            ObjectNode old=find(m,group,key,id);
            allow(old==null || is(old,"restaurantId",rid));
            ObjectNode row=obj().put(key,id).put("restaurantId",rid);
            if (dish) {
                String cat=text(input,"category",1,20);
                require(Set.of("entree","plat","dessert","boisson").contains(cat),"Catégorie invalide");
                String image=text(input,"image",1,2048);
                require(image.matches("assets/dishes/[A-Za-z0-9_.-]+") || image.startsWith("https://"),
                        "Image locale ou HTTPS attendue");
                row.put("name",text(input,"name",2,150)).put("description",text(input,"description",1,2000))
                    .put("category",cat).put("priceCents",number(input,"priceCents",1,10_000_000)).put("image",image);
                for (String f:List.of("available","vegetarian","spicy"))
                    row.put(f,input.has(f)?flag(input,f):f.equals("available"));
                JsonNode ings=input.path("ingredients");
                require(ings.isArray() && !ings.isEmpty() && ings.size()<=100,"Ingrédients invalides");
                ArrayNode names=row.putArray("ingredients");
                for (JsonNode ing:ings) {
                    require(ing.isTextual() && !ing.asText().isBlank() && ing.asText().length()<=150,"Ingrédient invalide");
                    names.add(ing.asText().strip());
                }
            } else {
                int pct=input.has("percent") ? number(input,"percent",0,90) : 0;
                int fixed=input.has("amountCents") ? number(input,"amountCents",0,10_000_000) : 0;
                require((pct>0)!=(fixed>0),"Une seule remise est requise");
                row.put("description",text(input,"description",0,300)).put("percent",pct).put("amountCents",fixed)
                   .put("minSubtotalCents",input.has("minSubtotalCents")?number(input,"minSubtotalCents",0,10_000_000):0)
                   .put("active",!input.has("active") || flag(input,"active"));
            }
            ArrayNode items=list(m,group);
            if (old==null) items.add(row);
            else for (int i=0;i<items.size();i++) {
                if (items.get(i)==old) { items.set(i,row); break; }
            }
            return ok();
        });
    }

    @DeleteMapping("/{group:dishes|promos}/{id}")
    public ObjectNode delete(Principal principal,@PathVariable("id") String id,@PathVariable("group") String group) {
        String rid=str(user(principal,"restaurateur"),"restaurantId");
        String key=group.equals("dishes")?"id":"code";
        return store.update(m -> {
            ObjectNode old=get(m,group,key,id);
            allow(!rid.isEmpty() && is(old,"restaurantId",rid));
            ArrayNode rows=list(m,group);
            for (int i=0;i<rows.size();i++) if (rows.get(i)==old) { rows.remove(i); break; }
            return ok();
        });
    }

    @PostMapping("/rush")
    public ObjectNode rush(Principal p) {
        user(p,"operations");
        ObjectNode result = store.update(m -> {
            int n=0;
            for (JsonNode r:m.path("restaurants")) {
                if (n==4) break;
                if (!r.path("autoPilot").asBoolean() || !r.path("open").asBoolean()) continue;
                for (JsonNode d:m.path("dishes")) {
                    if (!is(d,"restaurantId",str(r,"id")) || !d.path("available").asBoolean()) continue;
                    int price=d.path("priceCents").asInt();
                    int qty=Math.max(1,(int)Math.ceil(r.path("minOrderCents").asDouble()/price));
                    if (qty>20) continue;
                    int area=(m.path("nextOrderId").asInt()+1)%6;
                    String[] zones={"Majorelle","Médina","Guéliz","Hivernage","Daoudiate","Kasbah"};
                    ObjectNode request=obj().put("address","Quartier "+zones[area]+", Marrakech")
                            .put("payment","especes").put("area",area);
                    request.putArray("lines").addObject().put("dishId",str(d,"id")).put("quantity",qty);
                    create(m,obj().put("id","bg-"+m.path("nextOrderId").asInt()).put("name","Client démo"),request,true);
                    n++;
                    break;
                }
            }
            return obj().put("count",n);
        });
        int count = result.path("count").asInt();
        simulatedOrders.increment(count);
        log.info("event=orders_created source=simulation count={}", count);
        return result;
    }
}
