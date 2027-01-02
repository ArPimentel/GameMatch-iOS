package com.pixolien.api.service;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.sun.net.httpserver.HttpServer;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

class BrevoMailerTest {

    @Test
    void sendsWhatBrevoExpects() throws Exception {
        CompletableFuture<String> key = new CompletableFuture<>();
        CompletableFuture<String> body = new CompletableFuture<>();
        HttpServer brevo = HttpServer.create(new InetSocketAddress("localhost", 0), 0);
        brevo.createContext("/v3/smtp/email", exchange -> {
            key.complete(exchange.getRequestHeaders().getFirst("api-key"));
            body.complete(new String(exchange.getRequestBody().readAllBytes(), StandardCharsets.UTF_8));
            exchange.sendResponseHeaders(201, -1);
            exchange.close();
        });
        brevo.start();
        BrevoMailer mailer = new BrevoMailer("cle", "jeu@example.com", "", "http://localhost:" + brevo.getAddress().getPort());
        try {
            assertTrue(mailer.enabled());
            mailer.send("gamer@example.com", "Sujet", "Ton code : 123456");
            JsonNode sent = JsonMapper.builder().build().readTree(body.get(10, TimeUnit.SECONDS));
            assertEquals("cle", key.get());
            assertEquals("jeu@example.com", sent.get("sender").get("email").asString());
            assertEquals("gamer@example.com", sent.get("to").get(0).get("email").asString());
            assertEquals("Ton code : 123456", sent.get("textContent").asString());
        } finally {
            mailer.close();
            brevo.stop(0);
        }
    }

    @Test
    void staysOffWithoutAKeyOrASender() {
        assertFalse(new BrevoMailer("", "jeu@example.com", "", "http://localhost").enabled());
        assertFalse(new BrevoMailer("cle", " ", "", "http://localhost").enabled());
    }
}
