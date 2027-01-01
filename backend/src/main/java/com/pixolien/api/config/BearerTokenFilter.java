package com.pixolien.api.config;

import com.pixolien.api.service.AccountService;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;

// « Authorization: Bearer <jeton> » vers l'identifiant du gamer connecté.
// Créé à la main dans SecurityConfiguration : ce n'est pas un @Component,
// sinon Spring l'ajouterait aussi en dehors de la sécurité.
public class BearerTokenFilter extends OncePerRequestFilter {

    /** Droit des comptes dont l'e-mail est confirmé. */
    public static final String VERIFIED = "VERIFIED";
    private static final String PREFIX = "Bearer ";
    private final AccountService accounts;

    public BearerTokenFilter(AccountService accounts) {
        this.accounts = accounts;
    }

    public static String token(HttpServletRequest request) {
        String header = request.getHeader("Authorization");
        return header != null && header.startsWith(PREFIX) ? header.substring(PREFIX.length()) : null;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        String token = token(request);
        if (token != null) {
            accounts.gamerFor(token).ifPresent(gamer -> {
                SecurityContext context = SecurityContextHolder.createEmptyContext();
                context.setAuthentication(UsernamePasswordAuthenticationToken.authenticated(gamer.id(), null,
                        gamer.verified() ? List.of(new SimpleGrantedAuthority(VERIFIED)) : List.of()));
                SecurityContextHolder.setContext(context);
            });
        }
        chain.doFilter(request, response);
    }
}
