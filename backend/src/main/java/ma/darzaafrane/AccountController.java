package ma.darzaafrane;

import java.security.Principal;
import java.util.Map;

import com.fasterxml.jackson.databind.node.ObjectNode;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api")
public class AccountController {
    record Login(String email, String password) {}
    record Registration(String name, String email, String password) {}
    record PasswordChange(String current, String next) {}

    private final Accounts accounts;

    public AccountController(Accounts accounts) {
        this.accounts = accounts;
    }

    @GetMapping("/health")
    public Map<String, String> health() {
        return Map.of("status", "UP");
    }

    @PostMapping("/auth/login")
    public Accounts.Session login(@RequestBody Login body) {
        return accounts.login(body.email(), body.password());
    }

    @PostMapping("/auth/register")
    public Accounts.Session register(@RequestBody Registration body) {
        return accounts.register(body.name(), body.email(), body.password());
    }

    @GetMapping("/me")
    public ObjectNode me(Principal principal) {
        return accounts.get(principal.getName());
    }

    @PatchMapping("/me")
    public ObjectNode edit(Principal principal, @RequestBody ObjectNode body) {
        return accounts.update(principal.getName(), body);
    }

    @PostMapping("/me/password")
    public Accounts.Session password(Principal principal, @RequestBody PasswordChange body) {
        return accounts.password(principal.getName(), body.current(), body.next());
    }
}
