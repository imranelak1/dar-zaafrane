package ma.darzaafrane;

import java.io.IOException;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import io.micrometer.core.instrument.MeterRegistry;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;
import org.springframework.web.socket.CloseStatus;
import org.springframework.web.socket.TextMessage;
import org.springframework.web.socket.WebSocketSession;
import org.springframework.web.socket.handler.ConcurrentWebSocketSessionDecorator;
import org.springframework.web.socket.handler.TextWebSocketHandler;

/** Seul un signal public de rafraîchissement est envoyé. Les données passent par l’API protégée. */
@Component
public class Events extends TextWebSocketHandler {
    private record Changed() {}

    private final ApplicationEventPublisher publisher;
    private final Map<String, WebSocketSession> sessions = new ConcurrentHashMap<>();

    public Events(ApplicationEventPublisher publisher, MeterRegistry metrics) {
        metrics.gauge("dar.websocket.sessions", sessions, Map::size);
        this.publisher = publisher;
    }

    public void changed() {
        publisher.publishEvent(new Changed());
    }

    @Override
    public void afterConnectionEstablished(WebSocketSession session) {
        sessions.put(session.getId(), new ConcurrentWebSocketSessionDecorator(session, 5000, 8192));
    }

    @Override
    public void afterConnectionClosed(WebSocketSession session, CloseStatus status) {
        sessions.remove(session.getId());
    }

    // Par défaut, le signal ne part qu'après validation de la transaction.
    // Les appels hors transaction sont publiés immédiatement.
    @TransactionalEventListener(fallbackExecution = true)
    public void refresh(Changed event) {
        var message = new TextMessage("refresh");
        sessions.forEach((id, session) -> {
            try {
                if (session.isOpen()) session.sendMessage(message);
                else sessions.remove(id, session);
            } catch (IOException | IllegalStateException ex) {
                sessions.remove(id, session);
                try {
                    session.close(CloseStatus.SERVER_ERROR);
                } catch (IOException ignored) {
                    // La connexion est déjà coupée.
                }
            }
        });
    }
}
