package com.pixolien.api.config;

import java.net.URI;

/** Render donne « postgresql://nom:motdepasse@hôte/base » ; Java attend « jdbc:postgresql://hôte:port/base ». */
public final class DatabaseUrl {

    private DatabaseUrl() {
    }

    public static String toJdbc(String url) {
        URI uri = URI.create(url);
        int port = uri.getPort() == -1 ? 5432 : uri.getPort();
        String query = uri.getRawQuery() == null ? "" : "?" + uri.getRawQuery();
        return "jdbc:postgresql://" + uri.getHost() + ":" + port + uri.getRawPath() + query;
    }
}
