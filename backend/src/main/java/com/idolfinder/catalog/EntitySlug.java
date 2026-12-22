package com.idolfinder.catalog;

import java.text.Normalizer;
import java.util.LinkedHashSet;
import java.util.Locale;
import java.util.OptionalLong;
import java.util.Set;

public final class EntitySlug {
    private static final String SEPARATOR_PATTERN = "[^\\p{L}\\p{N}]+";
    private static final String EDGE_HYPHENS_PATTERN = "^-+|-+$";

    private EntitySlug() {
    }

    public static String movie(long id, String title, String originalTitle) {
        return numbered(id, title, originalTitle);
    }

    public static String actor(long id, String name, String originalName) {
        return numbered(id, name, originalName);
    }

    public static String slugify(String value) {
        if (value == null) {
            return "";
        }
        String normalized = Normalizer.normalize(value, Normalizer.Form.NFKC)
                .toLowerCase(Locale.ROOT);
        return normalized
                .replaceAll(SEPARATOR_PATTERN, "-")
                .replaceAll(EDGE_HYPHENS_PATTERN, "");
    }

    public static OptionalLong parseId(String slug) {
        if (slug == null) {
            return OptionalLong.empty();
        }
        String trimmed = slug.trim();
        int separator = trimmed.indexOf('-');
        String prefix = separator >= 0 ? trimmed.substring(0, separator) : trimmed;
        if (prefix.isEmpty()) {
            return OptionalLong.empty();
        }
        for (int index = 0; index < prefix.length(); index++) {
            char character = prefix.charAt(index);
            if (character < '0' || character > '9') {
                return OptionalLong.empty();
            }
        }
        try {
            long id = Long.parseLong(prefix);
            return id > 0 ? OptionalLong.of(id) : OptionalLong.empty();
        } catch (NumberFormatException exception) {
            return OptionalLong.empty();
        }
    }

    private static String numbered(long id, String primary, String secondary) {
        Set<String> parts = new LinkedHashSet<>();
        String primarySlug = slugify(primary);
        if (!primarySlug.isEmpty()) {
            parts.add(primarySlug);
        }
        String secondarySlug = slugify(secondary);
        if (!secondarySlug.isEmpty()) {
            parts.add(secondarySlug);
        }
        if (parts.isEmpty()) {
            return Long.toString(id);
        }
        return id + "-" + String.join("-", parts);
    }
}
