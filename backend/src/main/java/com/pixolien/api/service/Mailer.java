package com.pixolien.api.service;

public interface Mailer {

    /** Faux tant que la clé d'envoi n'est pas réglée : l'app marche alors sans confirmation d'e-mail. */
    boolean enabled();

    void send(String to, String subject, String text);
}
