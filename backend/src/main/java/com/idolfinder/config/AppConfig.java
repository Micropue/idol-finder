package com.idolfinder.config;

import java.util.Arrays;
import java.util.List;

public record AppConfig(
        int port,
        String dbUrl,
        String dbUser,
        String dbPassword,
        List<String> corsOrigins,
        boolean adminCookieSecure
) {
    private static final String DEFAULT_DB_URL =
            "jdbc:mysql://localhost:3306/idol_finder"
                    + "?useSSL=false&allowPublicKeyRetrieval=true"
                    + "&serverTimezone=UTC&characterEncoding=utf8";
    private static final String DEFAULT_CORS_ORIGINS =
            "http://localhost:3458,http://127.0.0.1:3458";

    public AppConfig {
        corsOrigins = List.copyOf(corsOrigins);
    }

    public AppConfig(
            int port,
            String dbUrl,
            String dbUser,
            String dbPassword,
            List<String> corsOrigins
    ) {
        this(port, dbUrl, dbUser, dbPassword, corsOrigins, false);
    }

    public static AppConfig fromEnvironment() {
        return new AppConfig(
                parsePort(environment("PORT", "7070")),
                environment("DB_URL", DEFAULT_DB_URL),
                environment("DB_USER", "idol_finder"),
                environment("DB_PASSWORD", "idol_finder_dev"),
                parseOrigins(environmentAllowEmpty("CORS_ORIGINS", DEFAULT_CORS_ORIGINS)),
                parseBoolean("ADMIN_COOKIE_SECURE", false)
        );
    }

    private static String environment(String name, String fallback) {
        String value = System.getenv(name);
        return value == null || value.isBlank() ? fallback : value.trim();
    }

    private static String environmentAllowEmpty(String name, String fallback) {
        String value = System.getenv(name);
        return value == null ? fallback : value.trim();
    }

    private static int parsePort(String value) {
        try {
            int port = Integer.parseInt(value);
            if (port < 1 || port > 65535) {
                throw new IllegalArgumentException("PORT 必须在 1 到 65535 之间");
            }
            return port;
        } catch (NumberFormatException exception) {
            throw new IllegalArgumentException("PORT 必须是整数", exception);
        }
    }

    private static boolean parseBoolean(String name, boolean fallback) {
        String value = environment(name, Boolean.toString(fallback));
        return switch (value.toLowerCase(java.util.Locale.ROOT)) {
            case "true", "1", "yes" -> true;
            case "false", "0", "no" -> false;
            default -> throw new IllegalArgumentException(name + " 必须是 true 或 false");
        };
    }

    private static List<String> parseOrigins(String value) {
        return Arrays.stream(value.split(","))
                .map(String::trim)
                .filter(origin -> !origin.isEmpty())
                .toList();
    }
}

