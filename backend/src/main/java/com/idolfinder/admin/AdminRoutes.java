package com.idolfinder.admin;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.idolfinder.admin.AdminAuth.AdminLogin;
import com.idolfinder.admin.AdminAuth.AdminSession;
import com.idolfinder.admin.AdminCatalog.AdminMeta;
import com.idolfinder.admin.AdminCatalog.AdminOverview;
import com.idolfinder.admin.AdminCatalog.AdminPage;
import com.idolfinder.admin.AdminCatalog.ActorFilter;
import com.idolfinder.admin.AdminCatalog.Actor;
import com.idolfinder.admin.AdminCatalog.ActorInput;
import com.idolfinder.admin.AdminCatalog.ActorSummary;
import com.idolfinder.admin.AdminCatalog.Character;
import com.idolfinder.admin.AdminCatalog.CharacterFilter;
import com.idolfinder.admin.AdminCatalog.CharacterInput;
import com.idolfinder.admin.AdminCatalog.CharacterSummary;
import com.idolfinder.admin.AdminCatalog.FeaturedItem;
import com.idolfinder.admin.AdminCatalog.FilterOptions;
import com.idolfinder.admin.AdminCatalog.Genre;
import com.idolfinder.admin.AdminCatalog.GenreFilter;
import com.idolfinder.admin.AdminCatalog.LogItem;
import com.idolfinder.admin.AdminCatalog.LogFilter;
import com.idolfinder.admin.AdminCatalog.Work;
import com.idolfinder.admin.AdminCatalog.WorkFilter;
import com.idolfinder.admin.AdminCatalog.WorkInput;
import com.idolfinder.admin.AdminCatalog.WorkSummary;
import com.idolfinder.config.AppConfig;
import com.idolfinder.web.ApiError;
import io.javalin.config.RoutesConfig;
import io.javalin.http.Context;
import io.javalin.http.Handler;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Duration;
import java.util.Enumeration;
import java.util.List;
import java.util.Locale;
import java.util.Map;

public final class AdminRoutes {
    private static final Logger LOGGER = LoggerFactory.getLogger(AdminRoutes.class);
    private static final String COOKIE_NAME = "idol_admin_session";
    private static final int SESSION_MAX_AGE_SECONDS = 8 * 60 * 60;
    private static final int MAX_BODY_BYTES = 1_000_000;
    private static final int MAX_LOGIN_ATTEMPTS_PER_CLIENT = 20;
    private static final int MAX_LOGIN_ATTEMPTS_GLOBAL = 200;
    private static final Duration LOGIN_RATE_WINDOW = Duration.ofMinutes(10);
    private static final ObjectMapper JSON = new ObjectMapper()
            .configure(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES, false);

    private AdminRoutes() {
    }

    public static void register(
            RoutesConfig routes,
            AppConfig config,
            AdminAuth auth,
            AdminCatalog catalog
    ) {
        LoginRateLimiter loginRateLimiter = new LoginRateLimiter(
                MAX_LOGIN_ATTEMPTS_PER_CLIENT,
                MAX_LOGIN_ATTEMPTS_GLOBAL,
                LOGIN_RATE_WINDOW
        );
        routes.post("/api/admin/auth/login", publicHandler(context -> {
            if (!loginRateLimiter.tryAcquire(context.ip())) {
                throw AdminException.tooManyRequests("登录尝试过多，请稍后再试");
            }
            LoginRequest request = readJson(context, LoginRequest.class);
            AdminLogin login = auth.login(
                    request.username(),
                    request.password(),
                    context.ip(),
                    context.header("User-Agent")
            );
            setSessionCookie(context, config, login.sessionToken(), SESSION_MAX_AGE_SECONDS);
            context.json(sessionResponse(login.session()));
        }));

        routes.get(
                "/api/admin/auth/session",
                protectedHandler(auth, false, (context, session) ->
                        context.json(sessionResponse(session)))
        );

        routes.post(
                "/api/admin/auth/logout",
                protectedHandler(auth, true, (context, ignored) -> {
                    String token = readSessionToken(context);
                    if (token != null) {
                        auth.logout(token, context.ip());
                    }
                    clearSessionCookie(context, config);
                    context.json(Map.of("success", true));
                })
        );

        routes.put(
                "/api/admin/auth/password",
                protectedHandler(auth, true, (context, session) -> {
                    ChangePasswordRequest request = readJson(
                            context,
                            ChangePasswordRequest.class
                    );
                    auth.changePassword(
                            session.user(),
                            request.currentPassword(),
                            request.newPassword(),
                            context.ip()
                    );
                    clearSessionCookie(context, config);
                    context.json(Map.of("success", true));
                })
        );

        routes.get(
                "/api/admin/meta",
                protectedHandler(auth, false, (context, ignored) -> {
                    AdminMeta meta = catalog.meta();
                    context.json(meta);
                })
        );

        routes.get(
                "/api/admin/overview",
                protectedHandler(auth, false, (context, ignored) -> {
                    AdminOverview overview = catalog.overview();
                    context.json(overview);
                })
        );

        routes.get(
                "/api/admin/filter-options",
                protectedHandler(auth, false, (context, ignored) -> {
                    FilterOptions options = catalog.filterOptions();
                    context.json(options);
                })
        );

        routes.get(
                "/api/admin/works",
                protectedHandler(auth, false, (context, ignored) -> {
                    WorkFilter filter = parseWorkFilter(context);
                    context.json(catalog.listWorks(
                            filter,
                            parsePage(context),
                            parsePageSize(context, 20)
                    ));
                })
        );
        routes.get(
                "/api/admin/works/{id}",
                protectedHandler(auth, false, (context, ignored) -> {
                    Work work = catalog.findWork(parseId(context))
                            .orElseThrow(() -> AdminException.notFound("作品不存在"));
                    context.json(work);
                })
        );
        routes.post(
                "/api/admin/works",
                protectedHandler(auth, true, (context, session) -> {
                    WorkInput input = readJson(context, WorkInput.class);
                    Work work = catalog.createWork(
                            session.user(),
                            context.ip(),
                            input
                    );
                    context.status(201).json(work);
                })
        );
        routes.put(
                "/api/admin/works/{id}",
                protectedHandler(auth, true, (context, session) ->
                        context.json(catalog.updateWork(
                                session.user(),
                                context.ip(),
                                parseId(context),
                                readJson(context, WorkInput.class)
                        )))
        );
        routes.delete(
                "/api/admin/works/{id}",
                protectedHandler(auth, true, (context, session) ->
                        context.json(Map.of(
                                "success",
                                catalog.deleteWork(
                                        session.user(),
                                        context.ip(),
                                        parseId(context)
                                )
                        )))
        );
        routes.post(
                "/api/admin/works/{id}/restore",
                protectedHandler(auth, true, (context, session) ->
                        context.json(Map.of(
                                "success",
                                catalog.restoreWork(
                                        session.user(),
                                        context.ip(),
                                        parseId(context)
                                )
                        )))
        );

        routes.get(
                "/api/admin/actors",
                protectedHandler(auth, false, (context, ignored) -> {
                    ActorFilter filter = parseActorFilter(context);
                    context.json(catalog.listActors(
                            filter,
                            parsePage(context),
                            parsePageSize(context, 20)
                    ));
                })
        );
        routes.get(
                "/api/admin/actors/{id}",
                protectedHandler(auth, false, (context, ignored) -> {
                    Actor actor = catalog.findActor(parseId(context))
                            .orElseThrow(() -> AdminException.notFound("演员不存在"));
                    context.json(actor);
                })
        );
        routes.post(
                "/api/admin/actors",
                protectedHandler(auth, true, (context, session) -> {
                    Actor actor = catalog.createActor(
                            session.user(),
                            context.ip(),
                            readJson(context, ActorInput.class)
                    );
                    context.status(201).json(actor);
                })
        );
        routes.put(
                "/api/admin/actors/{id}",
                protectedHandler(auth, true, (context, session) ->
                        context.json(catalog.updateActor(
                                session.user(),
                                context.ip(),
                                parseId(context),
                                readJson(context, ActorInput.class)
                        )))
        );
        routes.delete(
                "/api/admin/actors/{id}",
                protectedHandler(auth, true, (context, session) ->
                        context.json(Map.of(
                                "success",
                                catalog.deleteActor(
                                        session.user(),
                                        context.ip(),
                                        parseId(context)
                                )
                        )))
        );
        routes.post(
                "/api/admin/actors/{id}/restore",
                protectedHandler(auth, true, (context, session) ->
                        context.json(Map.of(
                                "success",
                                catalog.restoreActor(
                                        session.user(),
                                        context.ip(),
                                        parseId(context)
                                )
                        )))
        );

        routes.get(
                "/api/admin/characters",
                protectedHandler(auth, false, (context, ignored) -> {
                    CharacterFilter filter = parseCharacterFilter(context);
                    context.json(catalog.listCharacters(
                            filter,
                            parsePage(context),
                            parsePageSize(context, 20)
                    ));
                })
        );
        routes.get(
                "/api/admin/characters/{id}",
                protectedHandler(auth, false, (context, ignored) -> {
                    Character character = catalog.findCharacter(parseId(context))
                            .orElseThrow(() -> AdminException.notFound("角色不存在"));
                    context.json(character);
                })
        );
        routes.post(
                "/api/admin/characters",
                protectedHandler(auth, true, (context, session) -> {
                    Character character = catalog.createCharacter(
                            session.user(),
                            context.ip(),
                            readJson(context, CharacterInput.class)
                    );
                    context.status(201).json(character);
                })
        );
        routes.put(
                "/api/admin/characters/{id}",
                protectedHandler(auth, true, (context, session) ->
                        context.json(catalog.updateCharacter(
                                session.user(),
                                context.ip(),
                                parseId(context),
                                readJson(context, CharacterInput.class)
                        )))
        );
        routes.delete(
                "/api/admin/characters/{id}",
                protectedHandler(auth, true, (context, session) ->
                        context.json(Map.of(
                                "success",
                                catalog.deleteCharacter(
                                        session.user(),
                                        context.ip(),
                                        parseId(context)
                                )
                        )))
        );
        routes.post(
                "/api/admin/characters/{id}/restore",
                protectedHandler(auth, true, (context, session) ->
                        context.json(Map.of(
                                "success",
                                catalog.restoreCharacter(
                                        session.user(),
                                        context.ip(),
                                        parseId(context)
                                )
                        )))
        );

        routes.get(
                "/api/admin/genres",
                protectedHandler(auth, false, (context, ignored) -> {
                    GenreFilter filter = parseGenreFilter(context);
                    context.json(catalog.listGenres(
                            filter,
                            parsePage(context),
                            parsePageSize(context, 50)
                    ));
                })
        );
        routes.post(
                "/api/admin/genres",
                protectedHandler(auth, true, (context, session) -> {
                    Genre genre = catalog.createGenre(
                            session.user(),
                            context.ip(),
                            readJson(context, GenreRequest.class).name()
                    );
                    context.status(201).json(genre);
                })
        );
        routes.put(
                "/api/admin/genres/{id}",
                protectedHandler(auth, true, (context, session) ->
                        context.json(catalog.updateGenre(
                                session.user(),
                                context.ip(),
                                parseId(context),
                                readJson(context, GenreRequest.class).name()
                        )))
        );
        routes.delete(
                "/api/admin/genres/{id}",
                protectedHandler(auth, true, (context, session) ->
                        context.json(Map.of(
                                "success",
                                catalog.deleteGenre(
                                        session.user(),
                                        context.ip(),
                                        parseId(context)
                                )
                        )))
        );
        routes.post(
                "/api/admin/genres/{id}/restore",
                protectedHandler(auth, true, (context, session) ->
                        context.json(Map.of(
                                "success",
                                catalog.restoreGenre(
                                        session.user(),
                                        context.ip(),
                                        parseId(context)
                                )
                        )))
        );

        routes.get(
                "/api/admin/home/featured",
                protectedHandler(auth, false, (context, ignored) ->
                        context.json(Map.of("items", catalog.featured())))
        );
        routes.put(
                "/api/admin/home/featured",
                protectedHandler(auth, true, (context, session) -> {
                    FeaturedRequest request = readJson(context, FeaturedRequest.class);
                    List<FeaturedItem> items = catalog.updateFeatured(
                            session.user(),
                            context.ip(),
                            request.movieIds()
                    );
                    context.json(Map.of("items", items));
                })
        );

        routes.get(
                "/api/admin/logs",
                protectedHandler(auth, false, (context, ignored) -> {
                    LogFilter filter = parseLogFilter(context);
                    AdminPage<LogItem> logs = catalog.listLogs(
                            filter,
                            parsePage(context),
                            parsePageSize(context, 20)
                    );
                    context.json(logs);
                })
        );
    }

    private static Handler publicHandler(PublicRequestHandler handler) {
        return context -> {
            applySecurityHeaders(context);
            try {
                handler.handle(context);
            } catch (AdminException exception) {
                writeError(context, exception.status(), exception.getMessage());
            } catch (RuntimeException exception) {
                LOGGER.error(
                        "Admin request failed: {}: {}",
                        exception.getClass().getSimpleName(),
                        exception.getMessage()
                );
                writeError(context, 500, "后台服务暂时不可用");
            }
        };
    }

    private static Handler protectedHandler(
            AdminAuth auth,
            boolean requireCsrf,
            AuthorizedHandler handler
    ) {
        return context -> {
            applySecurityHeaders(context);
            try {
                String token = readSessionToken(context);
                if (token == null || token.isBlank()) {
                    throw AdminException.unauthorized("请先登录");
                }
                AdminSession session = auth.authenticate(token)
                        .orElseThrow(() -> AdminException.unauthorized("登录状态已失效"));
                if (requireCsrf && !csrfMatches(
                        session.csrfToken(),
                        context.header("X-CSRF-Token")
                )) {
                    throw AdminException.forbidden("请求校验失败，请刷新后重试");
                }
                handler.handle(context, session);
            } catch (AdminException exception) {
                writeError(context, exception.status(), exception.getMessage());
            } catch (RuntimeException exception) {
                LOGGER.error(
                        "Admin request failed: {}: {}",
                        exception.getClass().getSimpleName(),
                        exception.getMessage()
                );
                writeError(context, 500, "后台服务暂时不可用");
            }
        };
    }

    private static void applySecurityHeaders(Context context) {
        context.header("Cache-Control", "no-store");
        context.header("Pragma", "no-cache");
        context.header("X-Content-Type-Options", "nosniff");
        context.header("X-Frame-Options", "DENY");
        context.header("Referrer-Policy", "no-referrer");
        context.header(
                "Content-Security-Policy",
                "default-src 'none'; frame-ancestors 'none'"
        );
    }

    private static void writeError(Context context, int status, String message) {
        applySecurityHeaders(context);
        context.status(status).json(new ApiError(status, message));
    }

    private static void setSessionCookie(
            Context context,
            AppConfig config,
            String token,
            int maxAge
    ) {
        StringBuilder header = new StringBuilder()
                .append(COOKIE_NAME)
                .append('=')
                .append(token)
                .append("; Path=/; Max-Age=")
                .append(maxAge)
                .append("; HttpOnly; SameSite=Strict");
        if (config.adminCookieSecure()) {
            header.append("; Secure");
        }
        context.header("Set-Cookie", header.toString());
    }

    private static String readSessionToken(Context context) {
        Enumeration<String> cookieHeaders = context.req().getHeaders("Cookie");
        if (cookieHeaders == null) {
            return null;
        }
        while (cookieHeaders.hasMoreElements()) {
            String header = cookieHeaders.nextElement();
            if (header == null) {
                continue;
            }
            for (String part : header.split(";")) {
                int separator = part.indexOf('=');
                if (separator <= 0) {
                    continue;
                }
                String name = part.substring(0, separator).strip();
                if (COOKIE_NAME.equals(name)) {
                    String value = part.substring(separator + 1).strip();
                    return value.isEmpty() ? null : value;
                }
            }
        }
        return null;
    }

    private static void clearSessionCookie(Context context, AppConfig config) {
        setSessionCookie(context, config, "", 0);
    }

    private static Map<String, Object> sessionResponse(AdminSession session) {
        return Map.of(
                "user",
                session.user(),
                "csrfToken",
                session.csrfToken()
        );
    }

    private static <T> T readJson(Context context, Class<T> type) {
        if (context.req().getContentLengthLong() > MAX_BODY_BYTES) {
            throw AdminException.payloadTooLarge("请求数据过大");
        }
        String body = context.body();
        if (body == null || body.isBlank()) {
            throw AdminException.badRequest("请求数据无效");
        }
        if (body.getBytes(StandardCharsets.UTF_8).length > MAX_BODY_BYTES) {
            throw AdminException.payloadTooLarge("请求数据过大");
        }
        try {
            T value = JSON.readValue(body, type);
            if (value == null) {
                throw AdminException.badRequest("请求数据不能为空");
            }
            return value;
        } catch (JsonProcessingException exception) {
            throw AdminException.badRequest("请求数据格式无效");
        }
    }

    private static long parseId(Context context) {
        String raw = context.pathParam("id");
        if (raw == null || raw.isEmpty() || raw.length() > 18) {
            throw AdminException.badRequest("记录标识无效");
        }
        for (int index = 0; index < raw.length(); index++) {
            char character = raw.charAt(index);
            if (character < '0' || character > '9') {
                throw AdminException.badRequest("记录标识无效");
            }
        }
        try {
            long value = Long.parseLong(raw);
            if (value <= 0) {
                throw AdminException.badRequest("记录标识无效");
            }
            return value;
        } catch (NumberFormatException exception) {
            throw AdminException.badRequest("记录标识无效");
        }
    }

    private static int parsePage(Context context) {
        return parseIntegerQuery(context.queryParam("page"), 1, 1, 100_000, "页码无效");
    }

    private static int parsePageSize(Context context, int defaultSize) {
        return parseIntegerQuery(
                context.queryParam("pageSize"),
                defaultSize,
                1,
                50,
                "分页大小无效"
        );
    }

    private static WorkFilter parseWorkFilter(Context context) {
        Integer yearFrom = parseOptionalIntegerQuery(
                context,
                "yearFrom",
                1800,
                2200,
                "起始年份筛选无效"
        );
        Integer yearTo = parseOptionalIntegerQuery(
                context,
                "yearTo",
                1800,
                2200,
                "结束年份筛选无效"
        );
        if (yearFrom != null && yearTo != null && yearFrom > yearTo) {
            throw AdminException.badRequest("年份范围无效");
        }
        return new WorkFilter(
                context.queryParam("q"),
                context.queryParam("mediaType"),
                context.queryParam("status"),
                parseBooleanQuery(
                        context.queryParam("hasBackdrop"),
                        "背景图筛选参数无效"
                ),
                parseOptionalPositiveLongQuery(context, "genreId", "题材筛选参数无效"),
                parseOptionalPositiveLongQuery(context, "actorId", "演员筛选参数无效"),
                context.queryParam("provider"),
                yearFrom,
                yearTo,
                context.queryParam("asset"),
                parseOptionalBooleanQuery(context, "featured", "轮播筛选参数无效"),
                context.queryParam("sort")
        );
    }

    private static ActorFilter parseActorFilter(Context context) {
        return new ActorFilter(
                context.queryParam("q"),
                context.queryParam("status"),
                context.queryParam("occupation"),
                context.queryParam("countryRegion"),
                context.queryParam("gender"),
                parseOptionalBooleanQuery(context, "hasPhoto", "照片筛选参数无效"),
                context.queryParam("sort")
        );
    }

    private static CharacterFilter parseCharacterFilter(Context context) {
        return new CharacterFilter(
                context.queryParam("q"),
                context.queryParam("status"),
                parseOptionalPositiveLongQuery(context, "movieId", "作品筛选参数无效"),
                parseOptionalPositiveLongQuery(context, "actorId", "演员筛选参数无效"),
                parseOptionalBooleanQuery(context, "hasImage", "图片筛选参数无效"),
                context.queryParam("sort")
        );
    }

    private static GenreFilter parseGenreFilter(Context context) {
        return new GenreFilter(
                context.queryParam("q"),
                context.queryParam("status"),
                parseOptionalBooleanQuery(context, "hasMovies", "作品筛选参数无效"),
                context.queryParam("sort")
        );
    }

    private static LogFilter parseLogFilter(Context context) {
        return new LogFilter(
                context.queryParam("q"),
                context.queryParam("action"),
                context.queryParam("result"),
                context.queryParam("operator"),
                context.queryParam("entityType"),
                context.queryParam("dateFrom"),
                context.queryParam("dateTo"),
                context.queryParam("sort")
        );
    }

    private static boolean parseBooleanQuery(String raw, String errorMessage) {
        if (raw == null || raw.isBlank()) {
            return false;
        }
        if ("true".equalsIgnoreCase(raw)) {
            return true;
        }
        if ("false".equalsIgnoreCase(raw)) {
            return false;
        }
        throw AdminException.badRequest(errorMessage);
    }

    private static Boolean parseOptionalBooleanQuery(
            Context context,
            String name,
            String errorMessage
    ) {
        String raw = context.queryParam(name);
        if (raw == null || raw.isBlank()) {
            return null;
        }
        if ("true".equalsIgnoreCase(raw.strip())) {
            return true;
        }
        if ("false".equalsIgnoreCase(raw.strip())) {
            return false;
        }
        throw AdminException.badRequest(errorMessage);
    }

    private static Long parseOptionalPositiveLongQuery(
            Context context,
            String name,
            String errorMessage
    ) {
        String raw = context.queryParam(name);
        if (raw == null || raw.isBlank()) {
            return null;
        }
        String trimmed = raw.strip();
        if (trimmed.length() > 18) {
            throw AdminException.badRequest(errorMessage);
        }
        for (int index = 0; index < trimmed.length(); index++) {
            char character = trimmed.charAt(index);
            if (character < '0' || character > '9') {
                throw AdminException.badRequest(errorMessage);
            }
        }
        try {
            long value = Long.parseLong(trimmed);
            if (value <= 0) {
                throw AdminException.badRequest(errorMessage);
            }
            return value;
        } catch (NumberFormatException exception) {
            throw AdminException.badRequest(errorMessage);
        }
    }

    private static Integer parseOptionalIntegerQuery(
            Context context,
            String name,
            int minimum,
            int maximum,
            String errorMessage
    ) {
        String raw = context.queryParam(name);
        if (raw == null || raw.isBlank()) {
            return null;
        }
        String trimmed = raw.strip();
        if (trimmed.isEmpty() || trimmed.length() > 6) {
            throw AdminException.badRequest(errorMessage);
        }
        for (int index = 0; index < trimmed.length(); index++) {
            char character = trimmed.charAt(index);
            if (character < '0' || character > '9') {
                throw AdminException.badRequest(errorMessage);
            }
        }
        try {
            int value = Integer.parseInt(trimmed);
            if (value < minimum || value > maximum) {
                throw AdminException.badRequest(errorMessage);
            }
            return value;
        } catch (NumberFormatException exception) {
            throw AdminException.badRequest(errorMessage);
        }
    }

    private static int parseIntegerQuery(
            String raw,
            int defaultValue,
            int minimum,
            int maximum,
            String errorMessage
    ) {
        if (raw == null) {
            return defaultValue;
        }
        if (raw.isEmpty() || raw.length() > 9) {
            throw AdminException.badRequest(errorMessage);
        }
        for (int index = 0; index < raw.length(); index++) {
            char character = raw.charAt(index);
            if (character < '0' || character > '9') {
                throw AdminException.badRequest(errorMessage);
            }
        }
        try {
            int value = Integer.parseInt(raw);
            if (value < minimum || value > maximum) {
                throw AdminException.badRequest(errorMessage);
            }
            return value;
        } catch (NumberFormatException exception) {
            throw AdminException.badRequest(errorMessage);
        }
    }

    private static boolean csrfMatches(String expected, String actual) {
        if (expected == null || actual == null) {
            return false;
        }
        return MessageDigest.isEqual(
                expected.getBytes(StandardCharsets.UTF_8),
                actual.getBytes(StandardCharsets.UTF_8)
        );
    }

    @FunctionalInterface
    private interface PublicRequestHandler {
        void handle(Context context) throws Exception;
    }

    @FunctionalInterface
    private interface AuthorizedHandler {
        void handle(Context context, AdminSession session) throws Exception;
    }

    private record LoginRequest(String username, String password) {
    }

    private record ChangePasswordRequest(String currentPassword, String newPassword) {
    }

    private record GenreRequest(String name) {
    }

    private record FeaturedRequest(List<Long> movieIds) {
    }
}
