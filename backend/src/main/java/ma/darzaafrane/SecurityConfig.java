package ma.darzaafrane;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.util.List;
import java.util.Map;
import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.nimbusds.jose.jwk.source.ImmutableSecret;
import jakarta.servlet.DispatcherType;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.env.Environment;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.security.authorization.AuthorizationDecision;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtValidators;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;
import org.springframework.security.oauth2.server.resource.InvalidBearerTokenException;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;
import org.springframework.security.web.AuthenticationEntryPoint;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

@Configuration
@EnableMethodSecurity
class SecurityConfig {
    static final String ISSUER = "dar-zaafrane";

    @Bean
    PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder(12);
    }

    @Bean
    SecretKey jwtKey(@Value("${dar.jwt.secret}") String secret) {
        // Sans configuration, une nouvelle clé est tirée à chaque démarrage.
        byte[] bytes = secret.isBlank() ? new SecureRandom().generateSeed(32)
                : secret.getBytes(StandardCharsets.UTF_8);
        if (bytes.length < 32) {
            throw new IllegalStateException("JWT_SECRET doit contenir au moins 32 octets.");
        }
        return new SecretKeySpec(bytes, "HmacSHA256");
    }

    @Bean
    JwtEncoder jwtEncoder(SecretKey key) {
        return new NimbusJwtEncoder(new ImmutableSecret<>(key));
    }

    @Bean
    JwtDecoder jwtDecoder(SecretKey key) {
        NimbusJwtDecoder decoder = NimbusJwtDecoder.withSecretKey(key).build();
        decoder.setJwtValidator(JwtValidators.createDefaultWithIssuer(ISSUER));
        return decoder;
    }

    @Bean
    SecurityFilterChain filterChain(HttpSecurity http, ObjectMapper mapper, Accounts accounts,
                                    Environment environment, @Value("${dar.cors.origins}") String[] origins) throws Exception {
        var cors = new CorsConfiguration();
        cors.setAllowedOriginPatterns(List.of(origins));
        cors.setAllowedMethods(List.of("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"));
        cors.setAllowedHeaders(List.of("Authorization", "Content-Type", "Accept", "Cache-Control"));
        var source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", cors);
        AuthenticationEntryPoint unauthorized = (request, response, ex) -> {
            response.setHeader("WWW-Authenticate", "Bearer");
            error(response, mapper, 401, "Connectez-vous pour accéder à cette ressource.");
        };

        // Jetons uniquement dans Authorization, aucun cookie de session.
        http.csrf(csrf -> csrf.disable())
            .cors(c -> c.configurationSource(source))
            .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(auth -> auth
                .dispatcherTypeMatchers(DispatcherType.ERROR).permitAll()
                .requestMatchers(HttpMethod.POST, "/api/auth/login", "/api/auth/register").permitAll()
                .requestMatchers(HttpMethod.GET, "/api/health", "/ws").permitAll()
                .requestMatchers("/api/**").authenticated()
                // Le port de gestion doit rester distinct, même en cas de configuration erronée.
                .requestMatchers(HttpMethod.GET, "/actuator/prometheus", "/actuator/health")
                .access((subject, context) -> {
                    int localPort = context.getRequest().getLocalPort();
                    int management = environment.getProperty("local.management.port", Integer.class, -1);
                    int application = environment.getProperty("local.server.port", Integer.class, -1);
                    return new AuthorizationDecision(localPort == management && localPort != application);
                })
                .requestMatchers("/actuator", "/actuator/**").denyAll()
                .requestMatchers(HttpMethod.GET, "/**").permitAll()
                .requestMatchers(HttpMethod.HEAD, "/**").permitAll()
                .anyRequest().denyAll())
            .exceptionHandling(errors -> errors
                .authenticationEntryPoint(unauthorized)
                .accessDeniedHandler((req, res, ex) -> error(res, mapper, 403, "Accès refusé.")))
            .oauth2ResourceServer(oauth -> oauth.authenticationEntryPoint(unauthorized)
                .jwt(jwt -> jwt.jwtAuthenticationConverter(token -> {
                    String role = token.getClaimAsString("role");
                    if (!accounts.validSession(token.getSubject(), role, token.getClaim("version"))) {
                        throw new InvalidBearerTokenException("Session expirée.");
                    }
                    var authority = new SimpleGrantedAuthority("ROLE_" + role);
                    return new JwtAuthenticationToken(token, List.of(authority), token.getSubject());
                })));
        return http.build();
    }

    private static void error(HttpServletResponse response, ObjectMapper mapper, int status,
                              String message) throws IOException {
        response.setStatus(status);
        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        mapper.writeValue(response.getOutputStream(), Map.of("message", message));
    }
}
