package com.idolfinder.catalog;

import java.net.URI;
import java.net.URISyntaxException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.Set;

public final class WatchProviderCatalog {
    private static final int MAX_URL_LENGTH = 2048;
    private static final int MAX_REGION_LENGTH = 100;
    private static final Set<String> RESOURCE_TYPES =
            Set.of("STREAM", "RENT", "BUY", "SEARCH", "LISTEN", "SOURCE_SEARCH");
    private static final Map<String, Provider> PROVIDERS = createProviders();

    private WatchProviderCatalog() {
    }

    public static Optional<ViewingSource> sanitize(
            String platformCode,
            String watchUrl,
            String resourceType,
            String region
    ) {
        Provider provider = find(platformCode).orElse(null);
        if (provider == null) {
            return Optional.empty();
        }
        String normalizedResourceType = normalizeToken(resourceType);
        if (!RESOURCE_TYPES.contains(normalizedResourceType)) {
            return Optional.empty();
        }
        if (containsControlCharacters(region)) {
            return Optional.empty();
        }
        String normalizedRegion = region == null ? "" : region.strip();
        if (normalizedRegion.isEmpty()
                || normalizedRegion.length() > MAX_REGION_LENGTH) {
            return Optional.empty();
        }
        return normalizeHttpsUrl(watchUrl, provider.hosts())
                .map(url -> new ViewingSource(
                        provider.name(),
                        provider.key(),
                        url,
                        normalizedResourceType,
                        normalizedRegion
                ));
    }

    public static Optional<Provider> find(String platformCode) {
        String normalized = normalizeToken(platformCode);
        return Optional.ofNullable(PROVIDERS.get(normalized));
    }

    public static List<Provider> all() {
        return PROVIDERS.values().stream()
                .sorted((left, right) -> left.name().compareTo(right.name()))
                .toList();
    }

    static Optional<String> normalizeHttpsUrl(String value, Set<String> allowedHosts) {
        if (value == null || containsControlCharacters(value)) {
            return Optional.empty();
        }
        String trimmed = value.strip();
        if (trimmed.isEmpty()
                || trimmed.length() > MAX_URL_LENGTH
                || !trimmed.regionMatches(true, 0, "https://", 0, 8)
                || containsUnsafeCharacters(trimmed)) {
            return Optional.empty();
        }

        try {
            URI parsed = new URI(trimmed);
            String host = parsed.getHost() == null
                    ? ""
                    : parsed.getHost().toLowerCase(Locale.ROOT);
            if (parsed.isOpaque()
                    || !"https".equalsIgnoreCase(parsed.getScheme())
                    || parsed.getRawAuthority() == null
                    || parsed.getRawUserInfo() != null
                    || (parsed.getPort() != -1 && parsed.getPort() != 443)
                    || containsControlCharacters(parsed.getPath())
                    || containsControlCharacters(parsed.getQuery())
                    || containsControlCharacters(parsed.getFragment())
                    || !hostAllowed(host, allowedHosts)) {
                return Optional.empty();
            }

            String rawPath = parsed.getRawPath();
            StringBuilder canonical = new StringBuilder("https://").append(host);
            canonical.append(rawPath == null || rawPath.isEmpty() ? "/" : rawPath);
            if (parsed.getRawQuery() != null) {
                canonical.append('?').append(parsed.getRawQuery());
            }
            if (parsed.getRawFragment() != null) {
                canonical.append('#').append(parsed.getRawFragment());
            }
            URI asciiUri = new URI(canonical.toString());
            String asciiUrl = asciiUri.toASCIIString();
            return asciiUrl.length() <= MAX_URL_LENGTH
                    ? Optional.of(asciiUrl)
                    : Optional.empty();
        } catch (URISyntaxException exception) {
            return Optional.empty();
        }
    }

    private static boolean hostAllowed(String host, Set<String> allowedHosts) {
        if (host.isEmpty()) {
            return false;
        }
        for (String allowedHost : allowedHosts) {
            if (host.equals(allowedHost) || host.endsWith("." + allowedHost)) {
                return true;
            }
        }
        return false;
    }

    private static boolean containsUnsafeCharacters(String value) {
        if (value.indexOf('\\') >= 0) {
            return true;
        }
        return value.codePoints().anyMatch(codePoint ->
                Character.isISOControl(codePoint) || Character.isWhitespace(codePoint)
        );
    }

    private static boolean containsControlCharacters(String value) {
        return value != null && value.codePoints().anyMatch(Character::isISOControl);
    }

    private static String normalizeToken(String value) {
        return value == null ? "" : value.strip().toUpperCase(Locale.ROOT);
    }

    private static Map<String, Provider> createProviders() {
        List<Provider> providers = List.of(
                new Provider("IQIYI", "爱奇艺", Set.of("iqiyi.com")),
                new Provider("TENCENT_VIDEO", "腾讯视频", Set.of("v.qq.com")),
                new Provider("YOUKU", "优酷", Set.of("youku.com")),
                new Provider("MGTV", "芒果TV", Set.of("mgtv.com")),
                new Provider("ATLANTIC", "Atlantic", Set.of("atlantic.bz")),
                new Provider("BILIBILI", "哔哩哔哩", Set.of("bilibili.com")),
                new Provider("QQ_MUSIC", "QQ音乐", Set.of("y.qq.com")),
                new Provider("NETEASE_MUSIC", "网易云音乐", Set.of("music.163.com"))
        );
        Map<String, Provider> index = new LinkedHashMap<>();
        providers.forEach(provider -> index.put(provider.key(), provider));
        return Map.copyOf(index);
    }

    public record Provider(String key, String name, Set<String> hosts) {
        public Provider {
            hosts = Set.copyOf(hosts);
        }
    }
}
