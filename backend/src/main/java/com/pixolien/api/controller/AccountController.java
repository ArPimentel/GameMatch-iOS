package com.pixolien.api.controller;

import com.pixolien.api.config.BearerTokenFilter;
import com.pixolien.api.dto.Requests;
import com.pixolien.api.dto.Views;
import com.pixolien.api.repository.GamerRepository;
import com.pixolien.api.service.AccountService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class AccountController {

    private final AccountService accounts;
    private final GamerRepository gamers;

    public AccountController(AccountService accounts, GamerRepository gamers) {
        this.accounts = accounts;
        this.gamers = gamers;
    }

    @GetMapping("/health")
    public Map<String, Object> health() {
        return Map.of("ok", true, "service", "pixolien-api");
    }

    @PostMapping("/auth/register")
    @ResponseStatus(HttpStatus.CREATED)
    public Views.Session register(@Valid @RequestBody Requests.Register form) {
        Views.Session session = accounts.register(form);
        accounts.sendVerification(session.me().id());
        return session;
    }

    @PostMapping("/auth/login")
    public Views.Session login(@Valid @RequestBody Requests.Login form) {
        return accounts.login(form);
    }

    @PostMapping("/auth/verify")
    public Views.Me verify(@AuthenticationPrincipal UUID me, @Valid @RequestBody Requests.Code form) {
        return accounts.verify(me, form.code());
    }

    @PostMapping("/auth/verify/resend")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void resend(@AuthenticationPrincipal UUID me) {
        accounts.sendVerification(me);
    }

    @PostMapping("/auth/forgot")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void forgot(@Valid @RequestBody Requests.Forgot form) {
        accounts.forgot(form.email());
    }

    @PostMapping("/auth/reset")
    public Views.Session reset(@Valid @RequestBody Requests.Reset form) {
        return accounts.reset(form);
    }

    @PostMapping("/auth/logout")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void logout(HttpServletRequest request) {
        accounts.logout(BearerTokenFilter.token(request));
    }

    @GetMapping("/me")
    public Views.Me me(@AuthenticationPrincipal UUID me) {
        return accounts.me(me);
    }

    @PutMapping("/me")
    public Views.Me update(@AuthenticationPrincipal UUID me, @Valid @RequestBody Requests.Profile form) {
        gamers.update(me, form);
        return accounts.me(me);
    }

    // Exigé par l'App Store : le compte se supprime depuis l'app.
    @PostMapping("/me/delete")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@AuthenticationPrincipal UUID me, @Valid @RequestBody Requests.DeleteAccount form) {
        accounts.delete(me, form.password());
    }
}
