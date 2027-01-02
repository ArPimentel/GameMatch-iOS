package com.pixolien.api;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.request;

import com.pixolien.api.service.Mailer;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

// Confirmation de l'e-mail et mot de passe oublié, avec une boîte aux lettres de test.
@SpringBootTest
@AutoConfigureMockMvc
class EmailFlowTest {

    private static final JsonMapper JSON = JsonMapper.builder().build();
    private static final Map<String, String> INBOX = new ConcurrentHashMap<>();

    @TestConfiguration
    static class TestMail {
        @Bean
        @Primary
        Mailer testMailer() {
            return new Mailer() {
                @Override
                public boolean enabled() {
                    return true;
                }

                @Override
                public void send(String to, String subject, String text) {
                    INBOX.put(to, text);
                }

                @Override
                public void notifyOwner(String replyTo, String subject, String text) {
                }
            };
        }
    }

    private record Reply(int status, JsonNode body) {
    }

    @Autowired
    private MockMvc mvc;
    @Autowired
    private JdbcClient db;

    private final String name = "e" + UUID.randomUUID().toString().substring(0, 12);
    private final String email = name + "@example.com";

    private Reply call(HttpMethod method, String path, String token, String body) throws Exception {
        MockHttpServletRequestBuilder call = request(method, path);
        if (token != null) {
            call.header("Authorization", "Bearer " + token);
        }
        if (body != null) {
            call.contentType(MediaType.APPLICATION_JSON).content(body);
        }
        MockHttpServletResponse response = mvc.perform(call).andReturn().getResponse();
        String text = response.getContentAsString(StandardCharsets.UTF_8);
        return new Reply(response.getStatus(), text.isEmpty() ? null : JSON.readTree(text));
    }

    private String register() throws Exception {
        Reply reply = call(HttpMethod.POST, "/auth/register", null, """
                {"pseudo":"%s","email":"%s","password":"motdepasse","console":"PC","city":"Lille","adult":true}
                """.formatted(name, email));
        assertEquals(201, reply.status());
        assertFalse(reply.body().get("me").get("emailVerified").asBoolean());
        return reply.body().get("token").asString();
    }

    private String code() {
        Matcher digits = Pattern.compile("\\b[0-9]{6}\\b").matcher(INBOX.get(email));
        assertTrue(digits.find());
        return digits.group();
    }

    private static String other(String code) {
        return code.equals("000000") ? "000001" : "000000";
    }

    private int verify(String token, String code) throws Exception {
        return call(HttpMethod.POST, "/auth/verify", token, "{\"code\":\"%s\"}".formatted(code)).status();
    }

    private int login(String password) throws Exception {
        return call(HttpMethod.POST, "/auth/login", null,
                "{\"email\":\"%s\",\"password\":\"%s\"}".formatted(email, password)).status();
    }

    private Reply reset(String address, String code) throws Exception {
        return call(HttpMethod.POST, "/auth/reset", null,
                "{\"email\":\"%s\",\"code\":\"%s\",\"password\":\"nouveau-mdp\"}".formatted(address, code));
    }

    private int forgot(String address) throws Exception {
        return call(HttpMethod.POST, "/auth/forgot", null, "{\"email\":\"%s\"}".formatted(address)).status();
    }

    private void minutesLater(int minutes) {
        db.sql("""
                update email_code set sent_at = sent_at - make_interval(mins => :m),
                    expires_at = expires_at - make_interval(mins => :m)
                where gamer_id = (select id from gamer where email = :email)
                """).param("m", minutes).param("email", email).update();
    }

    @Test
    void opensTheAppOnlyOnceTheEmailIsConfirmed() throws Exception {
        String token = register();
        Reply closed = call(HttpMethod.GET, "/listings", token, null);
        assertEquals(403, closed.status());
        assertEquals("email-not-verified", closed.body().get("error").asString());
        assertEquals(200, call(HttpMethod.GET, "/me", token, null).status());
        assertEquals(401, call(HttpMethod.GET, "/listings", null, null).status());
        assertEquals(401, verify(null, code()));

        assertEquals(400, verify(token, other(code())));
        assertEquals(200, verify(token, code()));
        assertEquals(200, call(HttpMethod.GET, "/listings", token, null).status());
        assertTrue(call(HttpMethod.GET, "/me", token, null).body().get("emailVerified").asBoolean());
    }

    @Test
    void locksACodeAfterFiveWrongTries() throws Exception {
        String token = register();
        String good = code();
        for (int i = 0; i < 5; i++) {
            assertEquals(400, verify(token, other(good)));
        }
        assertEquals(400, verify(token, good));
    }

    @Test
    void limitsEmailsAndExpiresCodes() throws Exception {
        String token = register();
        assertEquals(429, call(HttpMethod.POST, "/auth/verify/resend", token, null).status());
        String old = code();
        minutesLater(16);
        assertEquals(400, verify(token, old));
        for (int i = 0; i < 4; i++) {
            assertEquals(204, call(HttpMethod.POST, "/auth/verify/resend", token, null).status());
            minutesLater(2);
        }
        assertEquals(429, call(HttpMethod.POST, "/auth/verify/resend", token, null).status());
        assertEquals(200, verify(token, code()));
    }

    @Test
    void resetsAForgottenPasswordAndClosesOldSessions() throws Exception {
        String token = register();
        assertEquals(204, forgot(email.toUpperCase()));
        String code = code();
        assertEquals(400, reset(email, other(code)).status());
        assertEquals(200, login("motdepasse"));

        Reply done = reset(email, code);
        assertEquals(200, done.status());
        assertTrue(done.body().get("me").get("emailVerified").asBoolean());
        assertEquals(200, call(HttpMethod.GET, "/listings", done.body().get("token").asString(), null).status());
        assertEquals(401, call(HttpMethod.GET, "/me", token, null).status());
        assertEquals(401, login("motdepasse"));
        assertEquals(200, login("nouveau-mdp"));
        assertEquals(400, reset(email, code).status());
    }

    @Test
    void neverSaysWhetherAnAccountExists() throws Exception {
        String unknown = "inconnu-" + email;
        assertEquals(204, forgot(unknown));
        assertNull(INBOX.get(unknown));
        Reply refused = reset(unknown, "123456");
        assertEquals(400, refused.status());
        assertEquals("bad-code", refused.body().get("error").asString());
    }

    @Test
    void aConfirmationCodeCannotChangeThePassword() throws Exception {
        register();
        assertEquals(400, reset(email, code()).status());
        assertEquals(200, login("motdepasse"));
    }
}
