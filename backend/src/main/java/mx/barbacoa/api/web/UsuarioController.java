package mx.barbacoa.api.web;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import mx.barbacoa.api.model.Usuario;
import mx.barbacoa.api.repo.UsuarioRepository;
import mx.barbacoa.api.web.Dtos.*;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

/** Perfil del usuario autenticado y cambio de su propia contraseña. */
@RestController
@RequestMapping("/api/usuarios")
@RequiredArgsConstructor
public class UsuarioController {
    private final UsuarioRepository usuarios;
    private final PasswordEncoder encoder;

    private Usuario actual(Authentication auth) {
        return usuarios.findByUsername(auth.getName())
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "Sesión no válida"));
    }

    @GetMapping("/me")
    public PerfilDto me(Authentication auth) {
        Usuario u = actual(auth);
        return new PerfilDto(u.getUsername(), u.getNombre(), u.getRol().name());
    }

    @PutMapping("/password")
    public void cambiarPassword(@Valid @RequestBody CambiarPasswordRequest req, Authentication auth) {
        Usuario u = actual(auth);
        // 400 (no 401) para que las apps no cierren la sesión por una contraseña actual mal escrita.
        if (!encoder.matches(req.passwordActual(), u.getPassword())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "La contraseña actual es incorrecta");
        }
        if (encoder.matches(req.passwordNueva(), u.getPassword())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "La nueva contraseña debe ser distinta a la actual");
        }
        u.setPassword(encoder.encode(req.passwordNueva()));
        usuarios.save(u);
    }
}
