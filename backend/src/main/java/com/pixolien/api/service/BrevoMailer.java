package com.pixolien.api.service;

import jakarta.annotation.PreDestroy;
import java.net.http.HttpClient;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.RejectedExecutionException;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestClientResponseException;

/**
 * Envoie les e-mails par l'API web de Brevo : l'offre gratuite de Render bloque
 * les ports SMTP. L'envoi se fait à part, pour ne pas faire attendre l'app.
 */
@Component
public class BrevoMailer implements Mailer {

    private static final Logger LOG = LoggerFactory.getLogger(BrevoMailer.class);

    private final String key;
    private final String from;
    private final RestClient http;
    private final ThreadPoolExecutor outbox =
            new ThreadPoolExecutor(1, 1, 0, TimeUnit.SECONDS, new ArrayBlockingQueue<>(100));

    public BrevoMailer(@Value("${mail.brevo-key}") String key, @Value("${mail.from}") String from,
                       @Value("${mail.url}") String url) {
        this.key = key.trim();
        this.from = from.trim();
        JdkClientHttpRequestFactory requests = new JdkClientHttpRequestFactory(
                HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build());
        requests.setReadTimeout(Duration.ofSeconds(10));
        this.http = RestClient.builder().baseUrl(url).requestFactory(requests).build();
    }

    @Override
    public boolean enabled() {
        return !key.isEmpty() && !from.isEmpty();
    }

    @Override
    public void send(String to, String subject, String text) {
        try {
            outbox.execute(() -> post(to, subject, text));
        } catch (RejectedExecutionException e) {
            LOG.error("E-mail non envoyé : trop d'envois en attente");
        }
    }

    // Les journaux ne contiennent ni l'adresse ni le code.
    private void post(String to, String subject, String text) {
        try {
            http.post().uri("/v3/smtp/email").header("api-key", key).contentType(MediaType.APPLICATION_JSON)
                    .body(Map.of("sender", Map.of("name", "Pixolien", "email", from), "to", List.of(Map.of("email", to)),
                            "subject", subject, "textContent", text))
                    .retrieve().toBodilessEntity();
        } catch (RestClientResponseException e) {
            LOG.error("E-mail refusé par Brevo : statut {}", e.getStatusCode().value());
        } catch (RestClientException e) {
            LOG.error("Brevo ne répond pas : {}", e.getClass().getSimpleName());
        }
    }

    @PreDestroy
    void close() {
        outbox.shutdown();
    }
}
