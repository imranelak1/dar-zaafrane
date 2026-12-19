package ma.darzaafrane;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.socket.config.annotation.EnableWebSocket;
import org.springframework.web.socket.config.annotation.WebSocketConfigurer;
import org.springframework.web.socket.config.annotation.WebSocketHandlerRegistry;

@Configuration
@EnableWebSocket
class WebSockets implements WebSocketConfigurer {
    private final Events events;
    private final String[] origins;

    WebSockets(Events events, @Value("${dar.cors.origins}") String[] origins) {
        this.events = events;
        this.origins = origins;
    }

    @Override
    public void registerWebSocketHandlers(WebSocketHandlerRegistry registry) {
        registry.addHandler(events, "/ws").setAllowedOriginPatterns(origins);
    }
}
