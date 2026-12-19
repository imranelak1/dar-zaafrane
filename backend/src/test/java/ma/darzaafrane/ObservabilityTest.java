package ma.darzaafrane;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.autoconfigure.actuate.observability.AutoConfigureObservability;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalManagementPort;
import org.springframework.boot.test.web.server.LocalServerPort;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT, properties = {
    "management.server.port=0", "management.server.address=127.0.0.1", "server.address=127.0.0.1",
    "spring.datasource.url=jdbc:h2:mem:dz_monitor;MODE=PostgreSQL;DATABASE_TO_LOWER=TRUE",
    "spring.datasource.username=sa", "spring.datasource.password=", "dar.demo=false", "dar.jwt.secret="
})
@AutoConfigureObservability
class ObservabilityTest {
    @LocalServerPort int web;
    @LocalManagementPort int management;

    private final HttpClient http = HttpClient.newHttpClient();

    private HttpResponse<String> get(int port, String path) throws Exception {
        var uri = URI.create("http://127.0.0.1:" + port + path);
        var request = HttpRequest.newBuilder(uri).timeout(Duration.ofSeconds(8)).GET().build();
        return http.send(request, HttpResponse.BodyHandlers.ofString());
    }

    @Test
    void onlyTheDedicatedPortExposesPrometheus() throws Exception {
        assertThat(management).isNotEqualTo(web);
        assertThat(get(web, "/api/health").statusCode()).isEqualTo(200);
        assertThat(get(web, "/actuator/prometheus").statusCode()).isIn(401, 403, 404);
        assertThat(get(management, "/actuator/health").statusCode()).isEqualTo(200);
        assertThat(get(management, "/actuator/env").statusCode()).isIn(401, 403, 404);
        var response = get(management, "/actuator/prometheus");
        assertThat(response.statusCode()).isEqualTo(200);
        assertThat(response.body()).contains("dar_orders_total", "dar_websocket_sessions",
                "http_server_requests_seconds_bucket", "jvm_memory_used_bytes");
    }
}
