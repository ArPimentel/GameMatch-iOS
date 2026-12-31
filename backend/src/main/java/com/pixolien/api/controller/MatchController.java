package com.pixolien.api.controller;

import com.pixolien.api.dto.Requests;
import com.pixolien.api.dto.Views;
import com.pixolien.api.repository.GamerRepository;
import com.pixolien.api.repository.MatchRepository;
import com.pixolien.api.service.MatchService;
import jakarta.validation.Valid;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class MatchController {

    private final MatchService service;
    private final MatchRepository matches;
    private final GamerRepository gamers;

    public MatchController(MatchService service, MatchRepository matches, GamerRepository gamers) {
        this.service = service;
        this.matches = matches;
        this.gamers = gamers;
    }

    @GetMapping("/gamers/suggestions")
    public List<Views.Gamer> suggestions(@AuthenticationPrincipal UUID me) {
        return gamers.suggestions(me);
    }

    @PostMapping("/swipes")
    public Views.SwipeResult swipe(@AuthenticationPrincipal UUID me, @Valid @RequestBody Requests.Swipe form) {
        return service.swipe(me, form);
    }

    @GetMapping("/matches")
    public List<Views.Match> matches(@AuthenticationPrincipal UUID me) {
        return matches.matches(me);
    }

    @GetMapping("/matches/{id}/messages")
    public List<Views.Message> messages(@AuthenticationPrincipal UUID me, @PathVariable("id") UUID id,
                                        @RequestParam(defaultValue = "0") long after) {
        return service.messages(me, id, after);
    }

    @PostMapping("/matches/{id}/messages")
    @ResponseStatus(HttpStatus.CREATED)
    public Views.Message send(@AuthenticationPrincipal UUID me, @PathVariable("id") UUID id,
                              @Valid @RequestBody Requests.NewMessage form) {
        return service.send(me, id, form.body());
    }

    @PostMapping("/gamers/{id}/block")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void block(@AuthenticationPrincipal UUID me, @PathVariable("id") UUID id) {
        service.block(me, id);
    }

    @PostMapping("/reports")
    @ResponseStatus(HttpStatus.CREATED)
    public void report(@AuthenticationPrincipal UUID me, @Valid @RequestBody Requests.Report form) {
        service.report(me, form);
    }
}
