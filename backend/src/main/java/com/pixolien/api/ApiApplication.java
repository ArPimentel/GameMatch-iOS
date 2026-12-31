package com.pixolien.api;

import com.pixolien.api.config.DatabaseUrl;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class ApiApplication {

    public static void main(String[] args) {
        String databaseUrl = System.getenv("DATABASE_URL");
        if (databaseUrl != null && !databaseUrl.isBlank()) {
            System.setProperty("spring.datasource.url", DatabaseUrl.toJdbc(databaseUrl));
        }
        SpringApplication.run(ApiApplication.class, args);
    }
}
