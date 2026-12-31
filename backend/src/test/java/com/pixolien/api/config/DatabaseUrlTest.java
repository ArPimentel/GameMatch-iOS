package com.pixolien.api.config;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class DatabaseUrlTest {

    @Test
    void keepsHostPortAndBaseWithoutThePassword() {
        assertEquals("jdbc:postgresql://dpg-abc-a:5432/pixolien",
                DatabaseUrl.toJdbc("postgresql://pixolien:secret@dpg-abc-a/pixolien"));
        assertEquals("jdbc:postgresql://localhost:5433/pixolien?sslmode=require",
                DatabaseUrl.toJdbc("postgres://pixolien:secret@localhost:5433/pixolien?sslmode=require"));
    }
}
