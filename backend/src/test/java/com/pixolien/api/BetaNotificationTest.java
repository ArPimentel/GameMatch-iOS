package com.pixolien.api;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.pixolien.api.dto.Requests;
import com.pixolien.api.controller.BetaController;
import com.pixolien.api.repository.BetaSignupRepository;
import com.pixolien.api.service.BrevoMailer;
import com.sun.net.httpserver.HttpServer;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.util.UUID;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.TimeUnit;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

// Ce qui part vraiment vers Brevo à chaque inscription, avec un faux serveur Brevo.
@SpringBootTest
class BetaNotificationTest {

    private static final String OWNER = "proprietaire@example.com";

    private final BlockingQueue<JsonNode> sent = new LinkedBlockingQueue<>();
    private final String email = UUID.randomUUID() + "@example.com";
    private HttpServer brevo;

    @Autowired
    private BetaSignupRepository signups;

    @BeforeEach
    void start() throws Exception {
        brevo = HttpServer.create(new InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0);
        brevo.createContext("/v3/smtp/email", call -> {
            sent.add(JsonMapper.builder().build().readTree(call.getRequestBody().readAllBytes()));
            call.sendResponseHeaders(201, -1);
            call.close();
        });
        brevo.start();
    }

    @AfterEach
    void stop() {
        brevo.stop(0);
    }

    private BrevoMailer mailer(String key, String owner) {
        return new BrevoMailer(key, "", owner, "http://127.0.0.1:" + brevo.getAddress().getPort());
    }

    private void signUp(BrevoMailer mailer) {
        new BetaController(signups, mailer, "").signUp(new Requests.BetaSignup("Léa\nB", email, "Lille",
                "Nintendo Switch", true, false, "", true));
    }

    @Test
    void tellsTheOwnerOnceAndRepliesToTheTester() throws Exception {
        BrevoMailer mailer = mailer("cle", OWNER);
        signUp(mailer);
        signUp(mailer);
        JsonNode mail = sent.poll(10, TimeUnit.SECONDS);
        assertNotNull(mail);
        assertEquals(OWNER, mail.get("to").get(0).get("email").asString());
        assertEquals(OWNER, mail.get("sender").get("email").asString());
        assertEquals(email, mail.get("replyTo").get("email").asString());
        assertEquals("Nouvel inscrit à la bêta Pixolien : Léa B", mail.get("subject").asString());
        assertTrue(mail.get("textContent").asString().contains("Veut l'app iPhone : oui"));
        assertNull(sent.poll(1, TimeUnit.SECONDS));
    }

    @Test
    void staysQuietAndKeepsAccountsOpenUntilItIsSetUp() throws Exception {
        signUp(mailer("", OWNER));
        assertNull(sent.poll(1, TimeUnit.SECONDS));
        mailer("cle", "").notifyOwner(email, "x", "x");
        assertNull(sent.poll(1, TimeUnit.SECONDS));
        assertTrue(!mailer("cle", OWNER).enabled());
    }
}
