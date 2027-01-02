package com.pixolien.api;

import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.options;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.Base64;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

@SpringBootTest(properties = "beta.admin-key=cle-de-test")
@AutoConfigureMockMvc
class BetaFlowTest {

    private static final String SITE = "https://arpimentel.github.io";

    @Autowired
    private MockMvc mvc;

    private final String email = UUID.randomUUID() + "@example.com";

    private ResultActions signUp(String address, String pseudo, boolean consent) throws Exception {
        return mvc.perform(post("/beta").header("Origin", SITE).contentType(MediaType.APPLICATION_JSON).content("""
                {"pseudo":"%s","email":"%s","city":"Lille","console":"Nintendo Switch","wantsIphone":true,
                 "wantsExchange":false,"feedback":"Mario\\nKart","consent":%s}
                """.formatted(pseudo, address, consent)));
    }

    private ResultActions list(String key) throws Exception {
        return mvc.perform(get("/beta").header("Authorization",
                "Basic " + Base64.getEncoder().encodeToString(("arturo:" + key).getBytes())));
    }

    @Test
    void keepsASignupFromTheSiteAndShowsItToTheOwner() throws Exception {
        signUp(email, "premier", true).andExpect(status().isNoContent())
                .andExpect(header().string("Access-Control-Allow-Origin", SITE));
        String second = "second-" + email.substring(0, 8);
        signUp(email.toUpperCase(), second, true).andExpect(status().isNoContent());
        list("cle-de-test").andExpect(status().isOk())
                .andExpect(content().string(containsString("premier  <" + email + ">")))
                .andExpect(content().string(containsString("Message : Mario Kart")))
                .andExpect(content().string(not(containsString(second))));
    }

    @Test
    void refusesABadEmailOrNoConsent() throws Exception {
        signUp("pas-un-email", "x", true).andExpect(status().isBadRequest());
        signUp(email, "x", false).andExpect(status().isBadRequest());
    }

    @Test
    void hidesTheListWithoutTheKey() throws Exception {
        signUp(email, "x", true).andExpect(status().isNoContent());
        mvc.perform(get("/beta")).andExpect(status().isUnauthorized())
                .andExpect(header().exists("WWW-Authenticate")).andExpect(content().string(not(containsString("@"))));
        list("faux").andExpect(status().isUnauthorized());
        list("").andExpect(status().isUnauthorized());
    }

    @Test
    void opensOnlyTheFormToTheSite() throws Exception {
        mvc.perform(options("/beta").header("Origin", SITE).header("Access-Control-Request-Method", "POST")
                .header("Access-Control-Request-Headers", "content-type")).andExpect(status().isOk());
        mvc.perform(options("/beta").header("Origin", "https://ailleurs.example")
                .header("Access-Control-Request-Method", "POST")).andExpect(status().isForbidden());
    }
}
