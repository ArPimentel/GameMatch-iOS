package com.pixolien.api;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.request;

import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import javax.imageio.ImageIO;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

// Parcours complets, avec la vraie sécurité et une vraie base PostgreSQL.
@SpringBootTest
@AutoConfigureMockMvc
class ApiFlowTest {

    private static final JsonMapper JSON = JsonMapper.builder().build();

    private record Player(String token, String id, String email) {
    }

    private record Reply(int status, JsonNode body) {
    }

    @Autowired
    private MockMvc mvc;

    private Reply call(HttpMethod method, String path, Player as, String body) throws Exception {
        MockHttpServletRequestBuilder call = request(method, path);
        if (as != null) {
            call.header("Authorization", "Bearer " + as.token());
        }
        if (body != null) {
            call.contentType(MediaType.APPLICATION_JSON).content(body);
        }
        MockHttpServletResponse response = mvc.perform(call).andReturn().getResponse();
        String text = response.getContentAsString(java.nio.charset.StandardCharsets.UTF_8);
        return new Reply(response.getStatus(), text.isEmpty() ? null : JSON.readTree(text));
    }

    private static String registration(String name, boolean adult) {
        return """
                {"pseudo":"%s","email":"%s@Example.com","password":"motdepasse","console":"PS5","city":"Lille","adult":%s}
                """.formatted(name, name, adult);
    }

    private Player register() throws Exception {
        String name = "g" + UUID.randomUUID().toString().substring(0, 12);
        Reply reply = call(HttpMethod.POST, "/auth/register", null, registration(name, true));
        assertEquals(201, reply.status());
        return new Player(reply.body().get("token").asString(), reply.body().get("me").get("id").asString(),
                name + "@example.com");
    }

    private Reply swipe(Player from, Player to, boolean liked) throws Exception {
        return call(HttpMethod.POST, "/swipes", from,
                "{\"gamerId\":\"%s\",\"liked\":%s}".formatted(to.id(), liked));
    }

    private String match(Player a, Player b) throws Exception {
        assertFalse(swipe(a, b, true).body().get("matched").asBoolean());
        Reply second = swipe(b, a, true);
        assertTrue(second.body().get("matched").asBoolean());
        return second.body().get("matchId").asString();
    }

    private String listing(Player owner, String title) throws Exception {
        Reply reply = call(HttpMethod.POST, "/listings", owner, """
                {"kind":"SALE","title":"%s","productType":"Jeu vidéo","condition":"Bon état","console":"PS5","priceCents":2000}
                """.formatted(title));
        assertEquals(201, reply.status());
        return reply.body().get("id").asString();
    }

    private boolean contains(Reply list, String field, String value) {
        for (JsonNode item : list.body()) {
            if (value.equals(item.get(field).asString())) {
                return true;
            }
        }
        return false;
    }

    @Test
    void registersLogsInAndLogsOut() throws Exception {
        Player player = register();
        assertEquals(player.email(), call(HttpMethod.GET, "/me", player, null).body().get("email").asString());

        String login = "{\"email\":\"%s\",\"password\":\"%s\"}";
        Reply again = call(HttpMethod.POST, "/auth/login", null, login.formatted(player.email().toUpperCase(), "motdepasse"));
        assertEquals(200, again.status());
        assertEquals(401, call(HttpMethod.POST, "/auth/login", null, login.formatted(player.email(), "autre-mdp")).status());

        assertEquals(204, call(HttpMethod.POST, "/auth/logout", player, null).status());
        Reply closed = call(HttpMethod.GET, "/me", player, null);
        assertEquals(401, closed.status());
        assertEquals("Connecte-toi pour continuer.", closed.body().get("message").asString());
    }

    @Test
    void refusesDuplicatesMinorsAndGuests() throws Exception {
        String name = "d" + UUID.randomUUID().toString().substring(0, 12);
        assertEquals(400, call(HttpMethod.POST, "/auth/register", null, registration(name, false)).status());
        assertEquals(201, call(HttpMethod.POST, "/auth/register", null, registration(name, true)).status());
        assertEquals(409, call(HttpMethod.POST, "/auth/register", null, registration(name.toUpperCase(), true)).status());
        for (String path : List.of("/me", "/listings", "/gamers/suggestions", "/matches")) {
            assertEquals(401, call(HttpMethod.GET, path, null, null).status(), path);
        }
        assertEquals(200, call(HttpMethod.GET, "/health", null, null).status());
    }

    @Test
    void locksTheAccountAfterTenWrongPasswords() throws Exception {
        Player player = register();
        String wrong = "{\"email\":\"%s\",\"password\":\"mauvais-mdp\"}".formatted(player.email());
        for (int i = 0; i < 10; i++) {
            assertEquals(401, call(HttpMethod.POST, "/auth/login", null, wrong).status());
        }
        assertEquals(429, call(HttpMethod.POST, "/auth/login", null, wrong).status());
    }

    @Test
    void matchesOnlyWhenBothLikeThenTheyTalk() throws Exception {
        Player a = register();
        Player b = register();
        Player stranger = register();
        assertTrue(contains(call(HttpMethod.GET, "/gamers/suggestions", a, null), "id", b.id()));
        String match = match(a, b);
        assertFalse(contains(call(HttpMethod.GET, "/gamers/suggestions", a, null), "id", b.id()));

        String path = "/matches/" + match + "/messages";
        Reply first = call(HttpMethod.POST, path, a, "{\"body\":\" Salut ! \"}");
        assertEquals(201, first.status());
        call(HttpMethod.POST, path, b, "{\"body\":\"On échange samedi ?\"}");
        Reply all = call(HttpMethod.GET, path, b, null);
        assertEquals(2, all.body().size());
        assertEquals("Salut !", all.body().get(0).get("body").asString());
        Reply next = call(HttpMethod.GET, path + "?after=" + first.body().get("id").asLong(), a, null);
        assertEquals(1, next.body().size());
        assertEquals("On échange samedi ?",
                call(HttpMethod.GET, "/matches", a, null).body().get(0).get("lastMessage").asString());

        assertEquals(404, call(HttpMethod.GET, path, stranger, null).status());
        assertEquals(404, call(HttpMethod.POST, path, stranger, "{\"body\":\"coucou\"}").status());
    }

    @Test
    void crossedLikesAtTheSameInstantAlwaysMatchOnce() throws Exception {
        try (ExecutorService pool = Executors.newFixedThreadPool(2)) {
            for (int i = 0; i < 15; i++) {
                Player a = register();
                Player b = register();
                List<Callable<Reply>> both = List.of(() -> swipe(a, b, true), () -> swipe(b, a, true));
                int matched = 0;
                for (Future<Reply> reply : pool.invokeAll(both)) {
                    matched += reply.get().body().get("matched").asBoolean() ? 1 : 0;
                }
                assertEquals(1, matched);
                assertEquals(1, call(HttpMethod.GET, "/matches", a, null).body().size());
            }
        }
    }

    @Test
    void blockingHidesEverythingBetweenTwoGamers() throws Exception {
        Player a = register();
        Player b = register();
        String match = match(a, b);
        String id = listing(b, "Bloqué " + b.id());
        assertEquals(204, call(HttpMethod.POST, "/gamers/" + b.id() + "/block", a, null).status());

        assertEquals(0, call(HttpMethod.GET, "/matches", a, null).body().size());
        assertEquals(0, call(HttpMethod.GET, "/matches", b, null).body().size());
        assertEquals(404, call(HttpMethod.POST, "/matches/" + match + "/messages", b, "{\"body\":\"?\"}").status());
        assertFalse(contains(call(HttpMethod.GET, "/listings?q=" + b.id(), a, null), "id", id));
        assertEquals(404, swipe(b, a, true).status());
    }

    @Test
    void publishesSearchesAndDeletesListings() throws Exception {
        Player owner = register();
        Player other = register();
        String id = listing(owner, "100% Course " + owner.id());
        assertTrue(contains(call(HttpMethod.GET, "/listings?kind=SALE&console=PS5&q=" + owner.id(), other, null), "id", id));
        assertEquals(0, call(HttpMethod.GET, "/listings?kind=RENTAL&q=" + owner.id(), other, null).body().size());
        // « _ » est une lettre comme une autre, pas un joker.
        assertEquals(0, call(HttpMethod.GET, "/listings?q=1_0% Course " + owner.id(), other, null).body().size());

        assertEquals(400, call(HttpMethod.POST, "/listings", owner, """
                {"kind":"RENTAL","title":"Sans dates","productType":"Console","condition":"Neuf","console":"PC","priceCents":500}
                """).status());
        assertEquals(201, call(HttpMethod.POST, "/listings", owner, """
                {"kind":"RENTAL","title":"Week-end","productType":"Console","condition":"Neuf","console":"PC",
                 "priceCents":500,"rentalFrom":"2027-01-08","rentalTo":"2027-01-10"}
                """).status());
        assertEquals(201, call(HttpMethod.POST, "/listings", owner, """
                {"kind":"EXCHANGE","title":"Contre un autre","productType":"Jeu vidéo","condition":"Neuf","console":"Switch","wanted":"Un jeu de sport"}
                """).status());
        assertEquals(3, call(HttpMethod.GET, "/listings/mine", owner, null).body().size());

        assertEquals(404, call(HttpMethod.DELETE, "/listings/" + id, other, null).status());
        assertEquals(204, call(HttpMethod.DELETE, "/listings/" + id, owner, null).status());
    }

    @Test
    void redrawsPhotosAndRefusesOtherFiles() throws Exception {
        Player owner = register();
        Player other = register();
        String path = "/listings/" + listing(owner, "Avec photo") + "/photo";
        ByteArrayOutputStream png = new ByteArrayOutputStream();
        ImageIO.write(new BufferedImage(2400, 1200, BufferedImage.TYPE_INT_ARGB), "png", png);

        assertEquals(404, upload(path, other, png.toByteArray()));
        assertEquals(400, upload(path, owner, "pas une image".getBytes()));
        assertEquals(204, upload(path, owner, png.toByteArray()));
        MockHttpServletResponse photo = mvc.perform(get(path)).andReturn().getResponse();
        assertEquals("image/jpeg", photo.getContentType());
        BufferedImage saved = ImageIO.read(new ByteArrayInputStream(photo.getContentAsByteArray()));
        assertEquals(1200, saved.getWidth());
        assertEquals(600, saved.getHeight());
    }

    private int upload(String path, Player as, byte[] bytes) throws Exception {
        return mvc.perform(multipart(path).file(new MockMultipartFile("photo", "p.png", "image/png", bytes))
                .header("Authorization", "Bearer " + as.token())).andReturn().getResponse().getStatus();
    }

    @Test
    void updatesProfileReportsAndDeletesTheAccount() throws Exception {
        Player a = register();
        Player b = register();
        match(a, b);
        assertEquals("Rétro", call(HttpMethod.PUT, "/me", a,
                "{\"console\":\"Rétro\",\"city\":\"Roubaix\",\"bio\":\"Fan de puzzle\"}").body().get("console").asString());
        assertEquals(201, call(HttpMethod.POST, "/reports", a,
                "{\"gamerId\":\"%s\",\"reason\":\"Insultes\"}".formatted(b.id())).status());
        assertEquals(400, call(HttpMethod.POST, "/reports", a, "{\"reason\":\"Rien\"}").status());
        assertEquals(404, call(HttpMethod.POST, "/reports", a,
                "{\"gamerId\":\"%s\",\"reason\":\"Inconnu\"}".formatted(UUID.randomUUID())).status());

        assertEquals(403, call(HttpMethod.POST, "/me/delete", b, "{\"password\":\"mauvais-mdp\"}").status());
        assertEquals(204, call(HttpMethod.POST, "/me/delete", b, "{\"password\":\"motdepasse\"}").status());
        assertEquals(401, call(HttpMethod.GET, "/me", b, null).status());
        assertEquals(0, call(HttpMethod.GET, "/matches", a, null).body().size());
    }
}
