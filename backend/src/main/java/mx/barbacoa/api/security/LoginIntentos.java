package mx.barbacoa.api.security;

import org.springframework.stereotype.Component;

import java.time.Duration;
import java.time.Instant;
import java.util.concurrent.ConcurrentHashMap;

/** Limita los intentos fallidos de login por usuario (protección contra fuerza bruta). */
@Component
public class LoginIntentos {
    static final int MAX_FALLOS = 5;
    static final Duration BLOQUEO = Duration.ofMinutes(5);

    private record Estado(int fallos, Instant hasta) {}

    private final ConcurrentHashMap<String, Estado> estados = new ConcurrentHashMap<>();

    private static String clave(String usuario) {
        return usuario == null ? "" : usuario.trim().toLowerCase();
    }

    public boolean bloqueado(String usuario) {
        Estado e = estados.get(clave(usuario));
        return e != null && e.hasta() != null && Instant.now().isBefore(e.hasta());
    }

    public void fallo(String usuario) {
        if (estados.size() > 10_000) estados.clear(); // evita crecer sin límite
        estados.merge(clave(usuario), new Estado(1, null), (viejo, nuevo) -> {
            boolean vencido = viejo.hasta() != null && !Instant.now().isBefore(viejo.hasta());
            int fallos = vencido ? 1 : viejo.fallos() + 1;
            return new Estado(fallos, fallos >= MAX_FALLOS ? Instant.now().plus(BLOQUEO) : null);
        });
    }

    public void exito(String usuario) {
        estados.remove(clave(usuario));
    }
}
