package com.pixolien.api.controller;

import com.pixolien.api.dto.Requests;
import com.pixolien.api.dto.Views;
import com.pixolien.api.repository.ListingRepository;
import com.pixolien.api.service.ApiException;
import com.pixolien.api.service.ListingService;
import jakarta.validation.Valid;
import java.io.IOException;
import java.time.Duration;
import java.util.List;
import java.util.UUID;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/listings")
public class ListingController {

    private final ListingService service;
    private final ListingRepository listings;

    public ListingController(ListingService service, ListingRepository listings) {
        this.service = service;
        this.listings = listings;
    }

    @GetMapping
    public List<Views.Listing> search(@AuthenticationPrincipal UUID me,
                                      @RequestParam(defaultValue = "") String kind,
                                      @RequestParam(defaultValue = "") String console,
                                      @RequestParam(defaultValue = "") String q,
                                      @RequestParam(defaultValue = "0") int page) {
        return listings.search(me, kind, console, q, Math.clamp(page, 0, 1000));
    }

    @GetMapping("/mine")
    public List<Views.Listing> mine(@AuthenticationPrincipal UUID me) {
        return listings.byOwner(me);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Views.Listing create(@AuthenticationPrincipal UUID me, @Valid @RequestBody Requests.NewListing form) {
        return service.create(me, form);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@AuthenticationPrincipal UUID me, @PathVariable("id") UUID id) {
        service.delete(me, id);
    }

    @PostMapping("/{id}/photo")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void upload(@AuthenticationPrincipal UUID me, @PathVariable("id") UUID id,
                       @RequestParam("photo") MultipartFile photo) throws IOException {
        service.savePhoto(me, id, photo.getBytes());
    }

    @GetMapping("/{id}/photo")
    public ResponseEntity<byte[]> photo(@PathVariable("id") UUID id) {
        return ResponseEntity.ok().contentType(MediaType.IMAGE_JPEG)
                .cacheControl(CacheControl.maxAge(Duration.ofHours(1)))
                .body(listings.photo(id).orElseThrow(ApiException::notFound));
    }
}
