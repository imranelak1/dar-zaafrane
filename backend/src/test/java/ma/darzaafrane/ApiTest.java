package ma.darzaafrane;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import io.micrometer.core.instrument.MeterRegistry;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/** Passe par la chaîne Spring Security et le JDBC réel sur une base H2 isolée. */
@SpringBootTest(properties = {
    "spring.datasource.url=jdbc:h2:mem:dz_api;MODE=PostgreSQL;DATABASE_TO_LOWER=TRUE",
    "spring.datasource.username=sa", "spring.datasource.password=",
    "dar.demo=true", "dar.jwt.secret=", "dar.cors.origins=http://localhost:[*]"
})
@AutoConfigureMockMvc
class ApiTest {
    @Autowired MockMvc mvc;
    @Autowired ObjectMapper mapper;
    @Autowired MeterRegistry meters;

    private JsonNode json(ResultActions result) throws Exception {
        byte[] bytes = result.andExpect(status().isOk()).andReturn().getResponse().getContentAsByteArray();
        return mapper.readTree(bytes);
    }

    private String login(String account) throws Exception {
        JsonNode session = json(mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {"email":"%s@demo.fr","password":"demo1234"}
                    """.formatted(account))));
        assertFalse(session.path("user").has("passwordHash"));
        assertFalse(session.path("token").asText().isBlank());
        return "Bearer " + session.path("token").asText();
    }

    @Test
    void healthAndBrowserPreflight() throws Exception {
        mvc.perform(get("/api/health")).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("UP"));
        mvc.perform(options("/api/me").header("Origin", "http://localhost:5173")
                .header("Access-Control-Request-Method", "PATCH")
                .header("Access-Control-Request-Headers", "authorization,content-type"))
                .andExpect(status().isOk())
                .andExpect(header().string("Access-Control-Allow-Origin", "http://localhost:5173"));
    }

    @Test
    void authenticationIsRequired() throws Exception {
        mvc.perform(get("/api/me")).andExpect(status().isUnauthorized()).andExpect(jsonPath("$.message").isString());
        mvc.perform(get("/api/state").header("Authorization", "Bearer invalide"))
                .andExpect(status().isUnauthorized()).andExpect(jsonPath("$.message").isString());
        mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {"email":"client@demo.fr","password":"erreur"}
                    """)).andExpect(status().isUnauthorized()).andExpect(jsonPath("$.message").isString());
    }

    @Test
    void registrationProfileAndPasswordRenewal() throws Exception {
        String request = """
            {"email":"Lina@Exemple.ma","name":"Lina Amrani","password":"motdepasse","role":"operations"}
            """;
        JsonNode session = json(mvc.perform(post("/api/auth/register")
                .contentType(MediaType.APPLICATION_JSON).content(request)));
        assertEquals("client", session.at("/user/role").asText());
        assertEquals("lina@exemple.ma", session.at("/user/email").asText());
        String token = "Bearer " + session.path("token").asText();
        mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON).content(request))
                .andExpect(status().isConflict()).andExpect(jsonPath("$.message").isString());
        mvc.perform(patch("/api/me").header("Authorization", token).contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {"name":"Lina A.","phone":"0600000000","address":"Majorelle","role":"operations"}
                    """))
                .andExpect(status().isOk()).andExpect(jsonPath("$.name").value("Lina A."))
                .andExpect(jsonPath("$.role").value("client")).andExpect(jsonPath("$.passwordHash").doesNotExist());
        JsonNode changed = json(mvc.perform(post("/api/me/password").header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON).content("""
                    {"current":"motdepasse","next":"nouveauCode"}
                    """)));
        mvc.perform(get("/api/me").header("Authorization", token)).andExpect(status().isUnauthorized());
        mvc.perform(get("/api/me").header("Authorization", "Bearer " + changed.path("token").asText()))
                .andExpect(status().isOk()).andExpect(jsonPath("$.address").value("Majorelle"));
    }

    @Test
    void fourDemoAccountsHaveSeparatePermissions() throws Exception {
        for (var account : new String[]{"client", "resto", "livreur", "ops"}) {
            String token = login(account);
            JsonNode state = json(mvc.perform(get("/api/state").header("Authorization", token)));
            assertEquals("u-" + account, state.at("/user/id").asText());
            assertFalse(state.has("users"));
            for (JsonNode order : state.path("orders")) {
                if (account.equals("client")) assertEquals("u-client", order.path("userId").asText());
                if (account.equals("resto")) assertEquals("riad", order.path("restaurantId").asText());
                if (!account.equals("client")) assertFalse(order.has("cardLast4"));
            }
            if (!account.equals("ops")) {
                mvc.perform(post("/api/rush").header("Authorization", token))
                    .andExpect(status().isForbidden()).andExpect(jsonPath("$.message").isString());
            }
        }
    }

    @Test
    void serverCalculatesOrderPrices() throws Exception {
        String token = login("client");
        mvc.perform(post("/api/orders").header("Authorization", token).contentType(MediaType.APPLICATION_JSON)
                .content("""
                    {"address":"18 avenue Yacoub El Mansour, Majorelle","area":0,"payment":"especes",
                     "promoCode":"MEZZE15","subtotalCents":1,
                     "lines":[{"dishId":"beyrouth-houmous","quantity":1},
                              {"dishId":"beyrouth-falafel","quantity":1}]}
                    """))
                .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("recue"))
                .andExpect(jsonPath("$.subtotalCents").value(7500))
                .andExpect(jsonPath("$.deliveryFeeCents").value(900))
                .andExpect(jsonPath("$.discountCents").value(1125));
    }

    @Test
    void countersDistinguishCommittedOrdersFromRejectedAndSimulatedOnes() throws Exception {
        var client = meters.get("dar.orders").tag("source", "client").counter();
        var simulation = meters.get("dar.orders").tag("source", "simulation").counter();
        double before = client.count();
        double generated = simulation.count();
        String token = login("client");
        mvc.perform(post("/api/orders").header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON).content("{}"))
                .andExpect(status().isBadRequest());
        assertEquals(before, client.count());
        mvc.perform(post("/api/orders").header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON).content("""
                    {"address":"Majorelle Marrakech","area":0,"payment":"especes",
                     "lines":[{"dishId":"tajine-agneau","quantity":2}]}
                    """)).andExpect(status().isOk());
        assertEquals(before + 1, client.count());
        assertEquals(generated, simulation.count());
        int count = json(mvc.perform(post("/api/rush").header("Authorization", login("ops"))))
                .get("count").asInt();
        assertEquals(4, count);
        assertEquals(generated + count, simulation.count());
        assertEquals(before + 1, client.count());
    }

    @Test
    void cartCannotCombineRestaurants() throws Exception {
        mvc.perform(post("/api/orders").header("Authorization", login("client"))
                .contentType(MediaType.APPLICATION_JSON).content("""
                    {"address":"18 avenue Yacoub El Mansour, Majorelle","area":0,"payment":"especes",
                     "lines":[{"dishId":"beyrouth-houmous","quantity":1},
                              {"dishId":"harira","quantity":1}]}
                    """))
                .andExpect(status().isBadRequest()).andExpect(jsonPath("$.message").isString());
    }
}
