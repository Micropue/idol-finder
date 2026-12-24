package com.idolfinder.admin;

import com.idolfinder.admin.AdminCatalog.ActorInput;
import com.idolfinder.admin.AdminCatalog.ActorWorkLink;
import com.idolfinder.admin.AdminCatalog.Alias;
import com.idolfinder.admin.AdminCatalog.CastInput;
import com.idolfinder.admin.AdminCatalog.CharacterInput;
import com.idolfinder.admin.AdminCatalog.RatingInput;
import com.idolfinder.admin.AdminCatalog.ViewingSourceInput;
import com.idolfinder.admin.AdminCatalog.WorkInput;
import com.idolfinder.catalog.ViewingSource;
import com.idolfinder.catalog.WatchProviderCatalog;

import java.net.URI;
import java.net.URISyntaxException;
import java.text.Normalizer;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

final class AdminInputValidator {
    static final List<String> MEDIA_TYPES = List.of(
            "MOVIE", "TV_SERIES", "VARIETY", "MUSIC", "OTHER"
    );
    static final List<String> ALIAS_TYPES = List.of(
            "ALIAS", "FOREIGN", "STAGE", "FORMER", "NICKNAME", "ALTERNATIVE", "OTHER"
    );
    static final List<String> RESOURCE_TYPES = List.of(
            "STREAM", "RENT", "BUY", "SEARCH", "LISTEN", "SOURCE_SEARCH"
    );
    static final List<String> GENDERS = List.of(
            "MALE", "FEMALE", "NON_BINARY", "OTHER"
    );

    private static final int MAX_QUERY_CODE_POINTS = 80;

    private AdminInputValidator() {
    }

    static String normalizeQuery(String rawQuery) {
        if (rawQuery == null || rawQuery.isBlank()) {
            return "";
        }
        String normalized = Normalizer.normalize(rawQuery, Normalizer.Form.NFKC).strip();
        if (normalized.codePointCount(0, normalized.length()) > MAX_QUERY_CODE_POINTS
                || normalized.codePoints().anyMatch(Character::isISOControl)) {
            throw AdminException.badRequest("搜索关键词无效");
        }
        return normalized;
    }

    static String normalizeStatus(String rawStatus) {
        String status = rawStatus == null
                ? "active"
                : rawStatus.strip().toLowerCase(Locale.ROOT);
        if (!Set.of("active", "deleted", "all").contains(status)) {
            throw AdminException.badRequest("状态筛选参数无效");
        }
        return status;
    }

    static String normalizeFilterText(String rawValue, int maxLength, String label) {
        String normalized = optionalText(rawValue, maxLength, label, false);
        if (normalized == null) {
            return "";
        }
        return Normalizer.normalize(normalized, Normalizer.Form.NFKC).strip();
    }

    static String normalizeSort(
            String rawSort,
            List<String> allowedSorts,
            String defaultSort
    ) {
        if (rawSort == null || rawSort.isBlank()) {
            return defaultSort;
        }
        String normalized = rawSort.strip().toLowerCase(Locale.ROOT);
        if (!allowedSorts.contains(normalized)) {
            throw AdminException.badRequest("排序参数无效");
        }
        return normalized;
    }

    static String normalizeGenderFilter(String rawGender) {
        String normalized = normalizeFilterText(rawGender, 16, "性别筛选")
                .toUpperCase(Locale.ROOT);
        if (normalized.isEmpty() || "UNSPECIFIED".equals(normalized)) {
            return normalized;
        }
        if (!GENDERS.contains(normalized)) {
            throw AdminException.badRequest("性别筛选无效");
        }
        return normalized;
    }

    static String normalizeLogDate(String rawDate, String label) {
        if (rawDate == null || rawDate.isBlank()) {
            return "";
        }
        try {
            LocalDate date = LocalDate.parse(rawDate.strip());
            if (date.getYear() < 2000 || date.getYear() > 2100) {
                throw AdminException.badRequest(label + "超出允许范围");
            }
            return date.toString();
        } catch (DateTimeParseException exception) {
            throw AdminException.badRequest(label + "必须为 YYYY-MM-DD 格式");
        }
    }

    static void validatePage(int page, int pageSize, int maxPageSize) {
        if (page < 1 || page > 100_000 || pageSize < 1 || pageSize > maxPageSize) {
            throw AdminException.badRequest("分页参数无效");
        }
    }

    static WorkInput normalizeWork(WorkInput input) {
        if (input == null) {
            throw AdminException.badRequest("作品数据不能为空");
        }
        String mediaType = normalizeEnum(input.mediaType(), MEDIA_TYPES, "作品类型无效");

        List<String> directors = normalizeNameList(input.directors(), "导演", 500);
        List<String> writers = normalizeNameList(input.writers(), "编剧", 500);
        List<String> productionCompanies = normalizeNameList(
                input.productionCompanies(),
                "制片公司",
                500
        );

        return new WorkInput(
                requiredText(input.title(), 255, "作品名称"),
                optionalText(input.originalTitle(), 255, "原名", false),
                mediaType,
                optionalHttpsUrl(input.posterUrl(), "海报地址"),
                optionalHttpsUrl(input.backdropUrl(), "背景图地址"),
                optionalHttpsUrl(input.logoUrl(), "Logo 地址"),
                optionalText(input.synopsis(), 10_000, "简介", true),
                optionalDate(input.releaseDate(), "上映日期", false),
                optionalText(input.countryRegion(), 255, "国家或地区", false),
                optionalText(input.language(), 255, "语言", false),
                optionalInteger(input.runtimeMinutes(), 1, 10_000, "片长"),
                optionalInteger(input.durationSeconds(), 1, 360_000, "歌曲时长"),
                optionalText(input.albumName(), 255, "专辑名称", false),
                directors,
                writers,
                productionCompanies,
                normalizePositiveIds(input.genreIds(), 50, "作品类型"),
                normalizeAliases(input.aliases(), 100),
                normalizeViewingSources(input.viewingSources()),
                normalizeRatings(input.ratings()),
                normalizeCast(input.cast())
        );
    }

    static ActorInput normalizeActor(ActorInput input) {
        if (input == null) {
            throw AdminException.badRequest("演员数据不能为空");
        }
        String gender = input.gender() == null || input.gender().isBlank()
                ? null
                : normalizeEnum(input.gender(), GENDERS, "性别字段无效");
        String birthDate = optionalDate(input.birthDate(), "出生日期", true);

        List<ActorWorkLink> works = new ArrayList<>();
        Set<Long> seenMovies = new LinkedHashSet<>();
        List<ActorWorkLink> sourceWorks = input.works() == null ? List.of() : input.works();
        if (sourceWorks.size() > 500) {
            throw AdminException.badRequest("作品关联数量过多");
        }
        for (ActorWorkLink work : sourceWorks) {
            if (work == null || work.movieId() <= 0) {
                throw AdminException.badRequest("关联作品无效");
            }
            if (!seenMovies.add(work.movieId())) {
                throw AdminException.badRequest("关联作品不能重复");
            }
            if (work.characterId() != null && work.characterId() <= 0) {
                throw AdminException.badRequest("角色标识无效");
            }
            validateBillingOrder(work.billingOrder());
            works.add(new ActorWorkLink(
                    work.movieId(),
                    null,
                    work.characterId(),
                    null,
                    work.billingOrder(),
                    work.isRepresentative()
            ));
        }

        return new ActorInput(
                requiredText(input.name(), 150, "演员姓名"),
                optionalText(input.originalName(), 200, "外文名", false),
                optionalHttpsUrl(input.photoUrl(), "照片地址"),
                gender,
                birthDate,
                optionalText(input.countryRegion(), 100, "国家或地区", false),
                normalizeNameList(input.occupations(), "职业", 255),
                optionalText(input.biography(), 10_000, "个人简介", true),
                normalizeAliases(input.aliases(), 100),
                List.copyOf(works)
        );
    }

    static CharacterInput normalizeCharacter(CharacterInput input) {
        if (input == null) {
            throw AdminException.badRequest("角色数据不能为空");
        }
        return new CharacterInput(
                requiredText(input.name(), 150, "角色名称"),
                optionalHttpsUrl(input.imageUrl(), "角色图片地址"),
                optionalText(input.description(), 10_000, "角色简介", true),
                normalizeAliases(input.aliases(), 100)
        );
    }

    static String normalizeGenreName(String name) {
        return requiredText(name, 60, "类型名称");
    }

    static List<String> splitNames(String value) {
        if (value == null || value.isBlank()) {
            return List.of();
        }
        return List.of(value.split("、")).stream()
                .map(String::strip)
                .filter(part -> !part.isEmpty())
                .toList();
    }

    static String joinNames(List<String> values) {
        return values.isEmpty() ? null : String.join("、", values);
    }

    private static List<String> normalizeNameList(
            List<String> values,
            String label,
            int maxJoinedLength
    ) {
        List<String> source = values == null ? List.of() : values;
        if (source.size() > 50) {
            throw AdminException.badRequest(label + "数量过多");
        }
        Map<String, String> unique = new LinkedHashMap<>();
        for (String value : source) {
            String normalized = optionalText(value, 120, label, false);
            if (normalized != null) {
                unique.putIfAbsent(normalized.toLowerCase(Locale.ROOT), normalized);
            }
        }
        List<String> result = List.copyOf(unique.values());
        if (result.size() > 20) {
            throw AdminException.badRequest(label + "数量过多");
        }
        String joined = String.join("、", result);
        if (joined.length() > maxJoinedLength) {
            throw AdminException.badRequest(label + "内容过长");
        }
        return result;
    }

    private static List<Long> normalizePositiveIds(
            List<Long> values,
            int maxSize,
            String label
    ) {
        List<Long> source = values == null ? List.of() : values;
        if (source.size() > maxSize) {
            throw AdminException.badRequest(label + "数量过多");
        }
        Set<Long> unique = new LinkedHashSet<>();
        for (Long value : source) {
            if (value == null || value <= 0) {
                throw AdminException.badRequest(label + "包含无效标识");
            }
            unique.add(value);
        }
        return List.copyOf(unique);
    }

    private static List<Alias> normalizeAliases(List<Alias> aliases, int maxSize) {
        List<Alias> source = aliases == null ? List.of() : aliases;
        if (source.size() > maxSize) {
            throw AdminException.badRequest("别名数量过多");
        }
        Map<String, Alias> unique = new LinkedHashMap<>();
        for (Alias alias : source) {
            if (alias == null) {
                throw AdminException.badRequest("别名不能为空");
            }
            String text = requiredText(alias.alias(), 255, "别名");
            String type = alias.aliasType() == null || alias.aliasType().isBlank()
                    ? "ALIAS"
                    : normalizeEnum(alias.aliasType(), ALIAS_TYPES, "别名类型无效");
            unique.putIfAbsent(text.toLowerCase(Locale.ROOT), new Alias(text, type));
        }
        return List.copyOf(unique.values());
    }

    private static List<ViewingSourceInput> normalizeViewingSources(
            List<ViewingSourceInput> sources
    ) {
        List<ViewingSourceInput> source = sources == null ? List.of() : sources;
        if (source.size() > 30) {
            throw AdminException.badRequest("观看渠道数量过多");
        }
        Map<String, ViewingSourceInput> unique = new LinkedHashMap<>();
        for (ViewingSourceInput item : source) {
            if (item == null) {
                throw AdminException.badRequest("观看渠道不能为空");
            }
            ViewingSource sanitized = WatchProviderCatalog.sanitize(
                    item.platformCode(),
                    item.watchUrl(),
                    item.resourceType(),
                    item.region()
            ).orElseThrow(() -> AdminException.badRequest("观看渠道平台、链接或类型无效"));
            String key = sanitized.platformKey()
                    + "|" + sanitized.resourceType()
                    + "|" + sanitized.region();
            if (unique.putIfAbsent(key, new ViewingSourceInput(
                    sanitized.platformKey(),
                    sanitized.watchUrl(),
                    sanitized.resourceType(),
                    sanitized.region()
            )) != null) {
                throw AdminException.badRequest("观看渠道不能重复");
            }
        }
        return List.copyOf(unique.values());
    }

    private static List<RatingInput> normalizeRatings(List<RatingInput> ratings) {
        List<RatingInput> source = ratings == null ? List.of() : ratings;
        if (source.size() > 20) {
            throw AdminException.badRequest("评分来源数量过多");
        }
        Map<String, RatingInput> unique = new LinkedHashMap<>();
        for (RatingInput rating : source) {
            if (rating == null) {
                throw AdminException.badRequest("评分不能为空");
            }
            String sourceName = requiredText(rating.sourceName(), 64, "评分来源");
            double maxScore = rating.maxScore();
            double score = rating.score();
            if (!Double.isFinite(score)
                    || !Double.isFinite(maxScore)
                    || maxScore <= 0
                    || maxScore > 100
                    || score < 0
                    || score > maxScore) {
                throw AdminException.badRequest("评分值或满分无效");
            }
            Integer ratingCount = rating.ratingCount();
            if (ratingCount != null && ratingCount < 0) {
                throw AdminException.badRequest("评分人数无效");
            }
            String sourceUrl = optionalHttpsUrl(rating.sourceUrl(), "评分来源地址");
            String note = optionalText(
                    rating.authorizationNote(),
                    500,
                    "评分授权说明",
                    false
            );
            String key = sourceName.toLowerCase(Locale.ROOT);
            if (unique.putIfAbsent(key, new RatingInput(
                    sourceName,
                    score,
                    maxScore,
                    ratingCount,
                    sourceUrl,
                    note
            )) != null) {
                throw AdminException.badRequest("评分来源不能重复");
            }
        }
        return List.copyOf(unique.values());
    }

    private static List<CastInput> normalizeCast(List<CastInput> cast) {
        List<CastInput> source = cast == null ? List.of() : cast;
        if (source.size() > 300) {
            throw AdminException.badRequest("演职员数量过多");
        }
        Map<Long, CastInput> unique = new LinkedHashMap<>();
        for (CastInput member : source) {
            if (member == null || member.actorId() <= 0) {
                throw AdminException.badRequest("演职员标识无效");
            }
            if (member.characterId() != null && member.characterId() <= 0) {
                throw AdminException.badRequest("角色标识无效");
            }
            validateBillingOrder(member.billingOrder());
            if (unique.putIfAbsent(member.actorId(), new CastInput(
                    member.actorId(),
                    member.characterId(),
                    member.billingOrder(),
                    member.isRepresentative()
            )) != null) {
                throw AdminException.badRequest("同一演员不能重复加入演员阵容");
            }
        }
        return List.copyOf(unique.values());
    }

    private static void validateBillingOrder(int billingOrder) {
        if (billingOrder < 0 || billingOrder > 9_999) {
            throw AdminException.badRequest("排序值必须在 0 到 9999 之间");
        }
    }

    private static String requiredText(String value, int maxLength, String label) {
        String normalized = optionalText(value, maxLength, label, false);
        if (normalized == null) {
            throw AdminException.badRequest(label + "不能为空");
        }
        return normalized;
    }

    static String optionalText(
            String value,
            int maxLength,
            String label,
            boolean allowNewlines
    ) {
        if (value == null) {
            return null;
        }
        String stripped = value.strip();
        if (stripped.isEmpty()) {
            return null;
        }
        if (stripped.codePointCount(0, stripped.length()) > maxLength) {
            throw AdminException.badRequest(label + "过长");
        }
        boolean hasUnsafeControl = stripped.codePoints().anyMatch(codePoint ->
                Character.isISOControl(codePoint)
                        && !(allowNewlines && codePoint == '\n')
        );
        if (hasUnsafeControl) {
            throw AdminException.badRequest(label + "包含非法控制字符");
        }
        return stripped;
    }

    static String optionalHttpsUrl(String value, String label) {
        if (value == null || value.isBlank()) {
            return null;
        }
        String trimmed = value.strip();
        if (trimmed.length() > 2048
                || trimmed.indexOf('\\') >= 0
                || trimmed.codePoints().anyMatch(codePoint ->
                Character.isISOControl(codePoint) || Character.isWhitespace(codePoint))) {
            throw AdminException.badRequest(label + "格式无效");
        }
        try {
            URI parsed = new URI(trimmed);
            String host = parsed.getHost() == null
                    ? ""
                    : parsed.getHost().toLowerCase(Locale.ROOT);
            if (!"https".equalsIgnoreCase(parsed.getScheme())
                    || parsed.isOpaque()
                    || parsed.getRawUserInfo() != null
                    || host.isEmpty()
                    || isLocalHost(host)
                    || (parsed.getPort() != -1 && parsed.getPort() != 443)) {
                throw AdminException.badRequest(label + "必须为安全的 HTTPS 地址");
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
            String url = new URI(canonical.toString()).toASCIIString();
            if (url.length() > 2048) {
                throw AdminException.badRequest(label + "过长");
            }
            return url;
        } catch (URISyntaxException exception) {
            throw AdminException.badRequest(label + "格式无效");
        }
    }

    private static boolean isLocalHost(String host) {
        return "localhost".equals(host)
                || host.endsWith(".localhost")
                || host.endsWith(".local")
                || "127.0.0.1".equals(host)
                || "0.0.0.0".equals(host)
                || "::1".equals(host);
    }

    private static String optionalDate(String value, String label, boolean notFuture) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            LocalDate date = LocalDate.parse(value.strip());
            if (date.getYear() < 1800 || date.getYear() > 2200) {
                throw AdminException.badRequest(label + "超出允许范围");
            }
            if (notFuture && date.isAfter(LocalDate.now())) {
                throw AdminException.badRequest(label + "不能晚于今天");
            }
            return date.toString();
        } catch (DateTimeParseException exception) {
            throw AdminException.badRequest(label + "必须为 YYYY-MM-DD 格式");
        }
    }

    private static Integer optionalInteger(
            Integer value,
            int minimum,
            int maximum,
            String label
    ) {
        if (value == null) {
            return null;
        }
        if (value < minimum || value > maximum) {
            throw AdminException.badRequest(
                    label + "必须在 " + minimum + " 到 " + maximum + " 之间"
            );
        }
        return value;
    }

    private static String normalizeEnum(String rawValue, List<String> allowed, String message) {
        if (rawValue == null) {
            throw AdminException.badRequest(message);
        }
        String normalized = rawValue.strip().toUpperCase(Locale.ROOT);
        if (!allowed.contains(normalized)) {
            throw AdminException.badRequest(message);
        }
        return normalized;
    }
}
