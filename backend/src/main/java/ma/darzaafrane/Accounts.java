package ma.darzaafrane;

import java.nio.charset.StandardCharsets;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Locale;
import java.util.UUID;
import java.util.regex.Pattern;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;
import jakarta.annotation.PostConstruct;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class Accounts {
    public record Session(String token, ObjectNode user) {}
    private record Account(ObjectNode user, String hash, long version) {}

    private static final Pattern EMAIL = Pattern.compile("^[^@\\s]+@[^@\\s]+\\.[^@\\s]{2,}$");
    private static final String SELECT = """
        SELECT id, display_name, email, phone, address, account_role,
               restaurant_id, password_hash, auth_version FROM dz_accounts
        """;
    private final JdbcTemplate db;
    private final ObjectMapper mapper;
    private final PasswordEncoder passwords;
    private final JwtEncoder encoder;
    private final boolean demo;
    private final String dummyHash;

    public Accounts(JdbcTemplate db, ObjectMapper mapper, PasswordEncoder passwords,
                    JwtEncoder encoder, @Value("${dar.demo}") boolean demo) {
        this.db = db;
        this.mapper = mapper;
        this.passwords = passwords;
        this.encoder = encoder;
        this.demo = demo;
        this.dummyHash = passwords.encode(UUID.randomUUID().toString());
    }

    @PostConstruct
    void init() {
        db.execute("""
            CREATE TABLE IF NOT EXISTS dz_accounts (
                id VARCHAR(64) PRIMARY KEY,
                display_name VARCHAR(120) NOT NULL,
                email VARCHAR(254) NOT NULL UNIQUE,
                phone VARCHAR(40) NOT NULL,
                address VARCHAR(400) NOT NULL,
                account_role VARCHAR(25) NOT NULL,
                restaurant_id VARCHAR(64),
                password_hash VARCHAR(100) NOT NULL,
                auth_version BIGINT NOT NULL DEFAULT 0
            )
            """);
        if (!demo || db.queryForObject("SELECT COUNT(*) FROM dz_accounts", Long.class) != 0) return;
        insert("u-client", "Inès Bennani", "client@demo.fr", "06 61 23 45 78",
                "18 avenue Yacoub El Mansour, Majorelle", "client", null, "demo1234");
        insert("u-resto", "Karim Alaoui", "resto@demo.fr", "05 24 38 12 40",
                "Riad Zaafrane, 14 rue Dar El Bacha, Mouassine, Médina", "restaurateur", "riad", "demo1234");
        insert("u-livreur", "Youssef Haddad", "livreur@demo.fr", "07 70 12 34 56",
                "", "livreur", null, "demo1234");
        insert("u-ops", "Kenza Berrada", "ops@demo.fr", "05 24 30 00 00",
                "", "operations", null, "demo1234");
    }

    private void insert(String id, String name, String email, String phone, String address,
                        String role, String restaurant, String password) {
        db.update("""
            INSERT INTO dz_accounts
            (id, display_name, email, phone, address, account_role, restaurant_id, password_hash)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            """, id, name, email, phone, address, role, restaurant, passwords.encode(password));
    }

    private Account read(ResultSet rs, int row) throws SQLException {
        ObjectNode user = mapper.createObjectNode()
                .put("id", rs.getString("id"))
                .put("name", rs.getString("display_name"))
                .put("email", rs.getString("email"))
                .put("phone", rs.getString("phone"))
                .put("address", rs.getString("address"))
                .put("role", rs.getString("account_role"))
                .put("restaurantId", rs.getString("restaurant_id"));
        return new Account(user, rs.getString("password_hash"), rs.getLong("auth_version"));
    }

    private Account byId(String id) {
        return db.query(SELECT + " WHERE id = ?", this::read, id).stream().findFirst()
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Compte introuvable."));
    }

    public ObjectNode get(String id) {
        return byId(id).user();
    }

    public boolean validSession(String id, String role, Number version) {
        return version != null && db.queryForObject("""
            SELECT COUNT(*) FROM dz_accounts WHERE id = ? AND account_role = ? AND auth_version = ?
            """, Long.class, id, role, version.longValue()) == 1;
    }

    private Session session(Account account) {
        var user = account.user();
        var now = Instant.now();
        var claims = JwtClaimsSet.builder()
                .issuer(SecurityConfig.ISSUER)
                .subject(user.path("id").asText())
                .issuedAt(now)
                .expiresAt(now.plus(12, ChronoUnit.HOURS))
                .claim("role", user.path("role").asText())
                .claim("version", account.version())
                .build();
        var header = JwsHeader.with(MacAlgorithm.HS256).build();
        var token = encoder.encode(JwtEncoderParameters.from(header, claims)).getTokenValue();
        return new Session(token, user);
    }

    public Session login(String email, String password) {
        Account account = db.query(SELECT + " WHERE email = ?", this::read, email(email))
                .stream().findFirst().orElse(null);
        boolean matches = password != null && password.getBytes(StandardCharsets.UTF_8).length <= 72
                && passwords.matches(password, account == null ? dummyHash : account.hash());
        if (account == null || !matches) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "E-mail ou mot de passe incorrect.");
        }
        return session(account);
    }

    @Transactional
    public Session register(String name, String email, String password) {
        requirePassword(password);
        String id = "u-" + UUID.randomUUID();
        insert(id, name(name), email(email), "", "", "client", null, password);
        return session(byId(id));
    }

    @Transactional
    public ObjectNode update(String id, ObjectNode changes) {
        var user = get(id);
        String name = name(field(changes, user, "name", 120));
        String email = email(field(changes, user, "email", 254));
        String phone = field(changes, user, "phone", 40);
        String address = field(changes, user, "address", 400);
        db.update("""
            UPDATE dz_accounts SET display_name = ?, email = ?, phone = ?, address = ?
            WHERE id = ?
            """, name, email, phone, address, id);
        return get(id);
    }

    @Transactional
    public Session password(String id, String current, String next) {
        Account account = byId(id);
        if (current == null || current.getBytes(StandardCharsets.UTF_8).length > 72
                || !passwords.matches(current, account.hash())) {
            throw invalid("Mot de passe actuel incorrect.");
        }
        requirePassword(next);
        int updated = db.update("""
            UPDATE dz_accounts SET password_hash = ?, auth_version = auth_version + 1
            WHERE id = ? AND auth_version = ?
            """, passwords.encode(next), id, account.version());
        if (updated != 1) throw invalid("Session expirée. Reconnectez-vous.");
        return session(byId(id));
    }

    private static String field(ObjectNode patch, ObjectNode original, String key, int limit) {
        var value = patch.has(key) ? patch.get(key) : original.get(key);
        if (!value.isTextual() || value.asText().strip().length() > limit) {
            throw invalid("Champ de profil invalide (" + key + ").");
        }
        return value.asText().strip();
    }

    private static String name(String value) {
        if (value == null || value.strip().length() < 2 || value.strip().length() > 120) {
            throw invalid("Le nom doit contenir entre 2 et 120 caractères.");
        }
        return value.strip();
    }

    private static String email(String value) {
        String normalized = value == null ? "" : value.strip().toLowerCase(Locale.ROOT);
        if (normalized.length() > 254 || !EMAIL.matcher(normalized).matches()) {
            throw invalid("Adresse e-mail invalide.");
        }
        return normalized;
    }

    private static void requirePassword(String password) {
        if (password == null || password.length() < 8 || password.getBytes(StandardCharsets.UTF_8).length > 72) {
            throw invalid("Choisissez un mot de passe de 8 caractères minimum et 72 octets maximum.");
        }
    }

    private static ResponseStatusException invalid(String message) {
        return new ResponseStatusException(HttpStatus.BAD_REQUEST, message);
    }
}
