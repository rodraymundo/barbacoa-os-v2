package mx.barbacoa.api.web;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import mx.barbacoa.api.model.Usuario;
import mx.barbacoa.api.repo.UsuarioRepository;
import mx.barbacoa.api.security.JwtService;
import mx.barbacoa.api.security.LoginIntentos;
import mx.barbacoa.api.web.Dtos.*;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {
    private final UsuarioRepository usuarios;
    private final PasswordEncoder encoder;
    private final JwtService jwt;
    private final LoginIntentos intentos;

    @PostMapping("/login")
    public LoginResponse login(@Valid @RequestBody LoginRequest req) {
        String usuario = req.username().trim();
        if (intentos.bloqueado(usuario)) {
            throw new ApiException(HttpStatus.TOO_MANY_REQUESTS,
                    "Demasiados intentos fallidos. Intenta de nuevo en 5 minutos");
        }
        // Mensaje generico a proposito: no revelamos si fallo el usuario o la contraseña.
        Usuario u = usuarios.findByUsername(usuario)
                .filter(x -> encoder.matches(req.password(), x.getPassword()))
                .orElse(null);
        if (u == null) {
            intentos.fallo(usuario);
            throw new ApiException(HttpStatus.UNAUTHORIZED, "Usuario o contraseña incorrectos");
        }
        intentos.exito(usuario);
        return new LoginResponse(jwt.generar(u), u.getUsername(), u.getNombre(), u.getRol().name());
    }
}
