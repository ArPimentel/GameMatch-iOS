package com.pixolien.api.config;

import com.pixolien.api.service.AccountService;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.Clock;
import java.util.List;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

/** Public : santé, formulaire bêta, inscription, connexion, mot de passe oublié, photos d'annonces. Le reste veut un e-mail confirmé. */
@Configuration
@EnableWebSecurity
public class SecurityConfiguration {

    @Bean
    public Clock clock() {
        return Clock.systemUTC();
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    // Seul le formulaire bêta du site appelle l'API depuis un navigateur.
    @Bean
    public CorsConfigurationSource corsConfigurationSource(@Value("${beta.site}") String site) {
        CorsConfiguration form = new CorsConfiguration();
        form.setAllowedOrigins(List.of(site));
        form.setAllowedMethods(List.of("POST"));
        form.setAllowedHeaders(List.of("Content-Type"));
        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/beta", form);
        return source;
    }

    // Pas de cookie, donc pas de CSRF : l'app envoie son jeton à chaque requête.
    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http, AccountService accounts) throws Exception {
        return http
                .cors(Customizer.withDefaults())
                .csrf(AbstractHttpConfigurer::disable)
                .logout(AbstractHttpConfigurer::disable)
                .authorizeHttpRequests(auth -> {
                    auth.requestMatchers(HttpMethod.GET, "/health", "/beta", "/listings/*/photo").permitAll();
                    auth.requestMatchers(HttpMethod.POST, "/beta", "/auth/register", "/auth/login", "/auth/forgot",
                                    "/auth/reset")
                            .permitAll();
                    auth.requestMatchers("/error").permitAll();
                    auth.requestMatchers("/me", "/me/delete", "/auth/**").authenticated();
                    auth.anyRequest().hasAuthority(BearerTokenFilter.VERIFIED);
                })
                .exceptionHandling(errors -> errors
                        .authenticationEntryPoint((request, response, e) ->
                                refuse(response, 401, "unauthenticated", "Connecte-toi pour continuer."))
                        .accessDeniedHandler((request, response, e) ->
                                refuse(response, 403, "email-not-verified", "Confirme ton e-mail pour continuer.")))
                .addFilterBefore(new BearerTokenFilter(accounts), UsernamePasswordAuthenticationFilter.class)
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .build();
    }

    private static void refuse(HttpServletResponse response, int status, String code, String message)
            throws IOException {
        response.setStatus(status);
        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write("{\"error\":\"%s\",\"message\":\"%s\"}".formatted(code, message));
    }
}
