package ma.darzaafrane;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.node.*;
import org.springframework.core.io.ClassPathResource;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.web.server.ResponseStatusException;
import java.io.IOException;
import java.util.function.Function;

/** La ligne verrouillée regroupe les commandes et leur flotte pour que
 * l'affectation et le crédit d'une course soient indivisibles. */
@Component
class MarketStore {
    private final JdbcTemplate db;
    private final ObjectMapper mapper;
    private final TransactionTemplate transactions;
    private final Events events;

    MarketStore(JdbcTemplate db, ObjectMapper mapper, PlatformTransactionManager manager, Events events)
            throws IOException {
        this.db = db;
        this.mapper = mapper;
        this.transactions = new TransactionTemplate(manager);
        this.events = events;
        db.execute("CREATE TABLE IF NOT EXISTS market_state (id INTEGER PRIMARY KEY, payload TEXT NOT NULL)");
        if (db.queryForObject("SELECT COUNT(*) FROM market_state WHERE id=1", Integer.class) == 0) {
            try (var input = new ClassPathResource("market.json").getInputStream()) {
                ObjectNode seed = (ObjectNode) mapper.readTree(input);
                seed.remove("users");
                db.update("INSERT INTO market_state(id,payload) VALUES(1,?)",seed.toString());
            }
        }
    }

    ObjectNode read(boolean lock) {
        String raw = db.queryForObject("SELECT payload FROM market_state WHERE id=1"
                + (lock ? " FOR UPDATE" : ""), String.class);
        try {
            return (ObjectNode) mapper.readTree(raw);
        } catch (IOException ex) {
            throw new IllegalStateException("État de la place de marché illisible", ex);
        }
    }

    // Un résultat null indique un cycle de simulation sans évolution.
    ObjectNode update(Function<ObjectNode, ObjectNode> operation) {
        ObjectNode result = transactions.execute(status -> {
            ObjectNode market = read(true);
            ObjectNode reply = operation.apply(market);
            if (reply != null) db.update("UPDATE market_state SET payload=? WHERE id=1", market.toString());
            return reply;
        });
        if (result != null) events.changed();
        return result;
    }

    static ObjectNode obj() { return JsonNodeFactory.instance.objectNode(); }
    static ObjectNode ok() { return obj().put("ok",true); }
    static ArrayNode list(ObjectNode root, String key) { return (ArrayNode) root.get(key); }
    static String str(JsonNode node, String field) { return node.path(field).asText(""); }
    static boolean is(JsonNode node, String field, String value) { return str(node,field).equals(value); }
    static ObjectNode find(ObjectNode root,String collection,String key,String value) {
        for (JsonNode row : root.path(collection)) if (is(row,key,value)) return (ObjectNode) row;
        return null;
    }
    static ObjectNode get(ObjectNode root,String collection,String key,String value) {
        ObjectNode row = find(root,collection,key,value);
        if (row == null) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Élément introuvable");
        return row;
    }
    static void require(boolean good,String message) {
        if (!good) throw new ResponseStatusException(HttpStatus.BAD_REQUEST,message);
    }
    static void allow(boolean rule) {
        if (!rule) throw new ResponseStatusException(HttpStatus.FORBIDDEN,"Action non autorisée");
    }
    static void check(boolean rule) {
        if (!rule) throw new ResponseStatusException(HttpStatus.CONFLICT,"Cette action n’est plus disponible");
    }
    static String text(JsonNode body,String key,int min,int max) {
        JsonNode value=body.path(key);
        require(value.isTextual() || (min==0 && (value.isMissingNode() || value.isNull())), "Champ invalide : "+key);
        String val=value.asText("").strip();
        require(val.length()>=min && val.length()<=max,"Longueur invalide : "+key);
        return val;
    }
    static int number(JsonNode body,String key,int min,int max) {
        JsonNode n=body.path(key);
        require(n.isIntegralNumber() && n.canConvertToInt() && n.intValue()>=min && n.intValue()<=max,
                "Nombre invalide : "+key);
        return n.intValue();
    }
    static boolean flag(JsonNode body,String key) {
        require(body.path(key).isBoolean(),"Booléen attendu : "+key);
        return body.get(key).booleanValue();
    }
}
