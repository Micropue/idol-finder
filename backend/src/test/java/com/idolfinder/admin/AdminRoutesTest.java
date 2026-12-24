package com.idolfinder.admin;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.idolfinder.admin.AdminAuth.AdminLogin;
import com.idolfinder.admin.AdminAuth.AdminSession;
import com.idolfinder.admin.AdminCatalog.AdminOverview;
import com.idolfinder.admin.AdminCatalog.AdminPage;
import com.idolfinder.admin.AdminCatalog.ActorFilter;
import com.idolfinder.admin.AdminCatalog.CharacterFilter;
import com.idolfinder.admin.AdminCatalog.FilterOptions;
import com.idolfinder.admin.AdminCatalog.GenreFilter;
import com.idolfinder.admin.AdminCatalog.LogFilter;
import com.idolfinder.admin.AdminCatalog.WorkFilter;
import com.idolfinder.admin.AdminCatalog.WorkSummary;
import com.idolfinder.config.AppConfig;
import com.idolfinder.home.HomeDiscovery;
import com.idolfinder.movie.MovieRepository;
import com.idolfinder.search.SearchRepository;
import com.idolfinder.search.SearchResponse;
import com.idolfinder.web.AppServer;
import io.javalin.Javalin;
import io.javalin.testtools.JavalinTest;
import io.javalin.testtools.TestConfig;
import org.junit.jupiter.api.Test;

import java.lang.reflect.Proxy;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.net.URI;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicReference;

import static org.assertj.core.api.Assertions.assertThat;

class AdminRoutesTest {
    private static final ObjectMapper JSON = new ObjectMapper();
    private static final AppConfig TEST_CONFIG = new AppConfig(
            0,
            "jdbc:mysql://localhost:3306/idol_finder_test",
            "test",
            "test",
            List.of("http://localhost:3458"),
            false
    );

    @Test
    void requiresAuthenticationAndCsrfForAdminMutations() {
        InMemoryAdminAuth auth = new InMemoryAdminAuth();
        Javalin app = createApp(auth);

        JavalinTest.test(app, directClientConfig(), (server, client) -> {
            var unauthorized = client.get("/api/admin/overview");
            assertThat(unauthorized.code()).isEqualTo(401);
            assertThat(unauthorized.headers().get("Cache-Control").toString())
                    .contains("no-store");

            var login = client.post("/api/admin/auth/login", Map.of(
                    "username", "root",
                    "password", "test-password"
            ));
            assertThat(login.code()).isEqualTo(200);
            String setCookie = String.join(",", login.headers().get("Set-Cookie"));
            assertThat(setCookie)
                    .contains("idol_admin_session=")
                    .contains("HttpOnly")
                    .contains("SameSite=Strict")
                    .contains("Path=/")
                    .doesNotContain("Secure");
            String cookie = setCookie.substring(0, setCookie.indexOf(';'));
            JsonNode sessionJson = JSON.readTree(login.body().string());
            String csrfToken = sessionJson.get("csrfToken").asText();
            assertThat(csrfToken).isNotBlank();
            assertThat(sessionJson.at("/user/username").asText()).isEqualTo("root");

            var overview = client.get("/api/admin/overview", request ->
                    request.header("Cookie", cookie));
            assertThat(overview.code()).isEqualTo(200);
            assertThat(overview.headers().get("X-Frame-Options").toString()).contains("DENY");

            var missingCsrf = client.put(
                    "/api/admin/home/featured",
                    Map.of("movieIds", List.of(1, 2, 3, 4, 5)),
                    request -> request.header("Cookie", cookie)
            );
            assertThat(missingCsrf.code()).isEqualTo(403);

            var wrongCsrf = client.put(
                    "/api/admin/home/featured",
                    Map.of("movieIds", List.of(1, 2, 3, 4, 5)),
                    request -> request
                            .header("Cookie", cookie)
                            .header("X-CSRF-Token", "wrong-token")
            );
            assertThat(wrongCsrf.code()).isEqualTo(403);

            var updated = client.put(
                    "/api/admin/home/featured",
                    Map.of("movieIds", List.of(1, 2, 3, 4, 5)),
                    request -> request
                            .header("Cookie", cookie)
                            .header("X-CSRF-Token", csrfToken)
            );
            assertThat(updated.code()).isEqualTo(200);
            assertThat(updated.body().string()).contains("\"items\":[]");
        });
    }

    @Test
    void logoutRevokesSessionAndClearsCookie() {
        InMemoryAdminAuth auth = new InMemoryAdminAuth();
        Javalin app = createApp(auth);

        JavalinTest.test(app, directClientConfig(), (server, client) -> {
            var login = client.post("/api/admin/auth/login", Map.of(
                    "username", "root",
                    "password", "test-password"
            ));
            String setCookie = String.join(",", login.headers().get("Set-Cookie"));
            String cookie = setCookie.substring(0, setCookie.indexOf(';'));
            String csrfToken = JSON.readTree(login.body().string())
                    .get("csrfToken")
                    .asText();

            var logout = client.post("/api/admin/auth/logout", Map.of(), request ->
                    request
                            .header("Cookie", cookie)
                            .header("X-CSRF-Token", csrfToken)
            );
            assertThat(logout.code()).isEqualTo(200);
            assertThat(String.join(",", logout.headers().get("Set-Cookie")))
                    .contains("Max-Age=0")
                    .contains("HttpOnly");

            var afterLogout = client.get("/api/admin/auth/session", request ->
                    request.header("Cookie", cookie));
            assertThat(afterLogout.code()).isEqualTo(401);
        });
    }

    @Test
    void rejectsWrongCredentialsAndOversizedBodies() {
        InMemoryAdminAuth auth = new InMemoryAdminAuth();
        Javalin app = createApp(auth);

        JavalinTest.test(app, (server, client) -> {
            var rejected = client.post("/api/admin/auth/login", Map.of(
                    "username", "root",
                    "password", "wrong-password"
            ));
            assertThat(rejected.code()).isEqualTo(401);
            assertThat(rejected.body().string()).contains("用户名或密码错误");

            String oversized = "{\"username\":\"root\",\"password\":\""
                    + "x".repeat(1_000_001)
                    + "\"}";
            var tooLarge = client.post("/api/admin/auth/login", oversized);
            assertThat(tooLarge.code()).isEqualTo(413);
        });
    }

    @Test
    void validatesAndForwardsBackdropFilterToWorkListing() {
        InMemoryAdminAuth auth = new InMemoryAdminAuth();
        AtomicReference<Boolean> hasBackdrop = new AtomicReference<>();
        AdminCatalog catalog = (AdminCatalog) Proxy.newProxyInstance(
                AdminCatalog.class.getClassLoader(),
                new Class<?>[]{AdminCatalog.class},
                (proxy, method, arguments) -> {
                    if ("listWorks".equals(method.getName())) {
                        hasBackdrop.set(((WorkFilter) arguments[0]).hasBackdrop());
                        return new AdminPage<WorkSummary>(List.of(), 1, 30, 0, 0);
                    }
                    if ("updateFeatured".equals(method.getName())) {
                        return List.of();
                    }
                    Class<?> returnType = method.getReturnType();
                    if (returnType == Optional.class) {
                        return Optional.empty();
                    }
                    if (returnType == List.class) {
                        return List.of();
                    }
                    return null;
                }
        );
        Javalin app = createApp(auth, catalog);

        JavalinTest.test(app, directClientConfig(), (server, client) -> {
            var login = client.post("/api/admin/auth/login", Map.of(
                    "username", "root",
                    "password", "test-password"
            ));
            String setCookie = String.join(",", login.headers().get("Set-Cookie"));
            String cookie = setCookie.substring(0, setCookie.indexOf(';'));

            var filtered = client.get(
                    "/api/admin/works?hasBackdrop=true&pageSize=30",
                    request -> request.header("Cookie", cookie)
            );
            assertThat(filtered.code()).isEqualTo(200);
            assertThat(hasBackdrop.get()).isTrue();

            var invalid = client.get(
                    "/api/admin/works?hasBackdrop=maybe",
                    request -> request.header("Cookie", cookie)
            );
            assertThat(invalid.code()).isEqualTo(400);
        });
    }

    @Test
    void forwardsAdminListFiltersAndReturnsFilterOptions() {
        InMemoryAdminAuth auth = new InMemoryAdminAuth();
        AtomicReference<WorkFilter> workFilter = new AtomicReference<>();
        AtomicReference<ActorFilter> actorFilter = new AtomicReference<>();
        AtomicReference<CharacterFilter> characterFilter = new AtomicReference<>();
        AtomicReference<GenreFilter> genreFilter = new AtomicReference<>();
        AtomicReference<LogFilter> logFilter = new AtomicReference<>();
        AdminCatalog catalog = (AdminCatalog) Proxy.newProxyInstance(
                AdminCatalog.class.getClassLoader(),
                new Class<?>[]{AdminCatalog.class},
                (proxy, method, arguments) -> {
                    switch (method.getName()) {
                        case "listWorks" -> {
                            workFilter.set((WorkFilter) arguments[0]);
                            return new AdminPage<WorkSummary>(List.of(), 1, 20, 0, 0);
                        }
                        case "listActors" -> {
                            actorFilter.set((ActorFilter) arguments[0]);
                            return new AdminPage<>(List.of(), 1, 20, 0, 0);
                        }
                        case "listCharacters" -> {
                            characterFilter.set((CharacterFilter) arguments[0]);
                            return new AdminPage<>(List.of(), 1, 20, 0, 0);
                        }
                        case "listGenres" -> {
                            genreFilter.set((GenreFilter) arguments[0]);
                            return new AdminPage<>(List.of(), 1, 50, 0, 0);
                        }
                        case "listLogs" -> {
                            logFilter.set((LogFilter) arguments[0]);
                            return new AdminPage<>(List.of(), 1, 20, 0, 0);
                        }
                        case "filterOptions" -> {
                            return new FilterOptions(
                                    List.of("演员"),
                                    List.of("中国"),
                                    List.of("root"),
                                    List.of("WORK")
                            );
                        }
                        default -> {
                            return null;
                        }
                    }
                }
        );
        Javalin app = createApp(auth, catalog);

        JavalinTest.test(app, directClientConfig(), (server, client) -> {
            var login = client.post("/api/admin/auth/login", Map.of(
                    "username", "root",
                    "password", "test-password"
            ));
            String setCookie = String.join(",", login.headers().get("Set-Cookie"));
            String cookie = setCookie.substring(0, setCookie.indexOf(';'));

            var works = client.get(
                    "/api/admin/works?genreId=3&actorId=9&provider=IQIYI"
                            + "&yearFrom=2010&yearTo=2020&asset=MISSING_POSTER"
                            + "&featured=true&sort=release_desc",
                    request -> request.header("Cookie", cookie)
            );
            assertThat(works.code()).isEqualTo(200);
            assertThat(workFilter.get().genreId()).isEqualTo(3L);
            assertThat(workFilter.get().actorId()).isEqualTo(9L);
            assertThat(workFilter.get().provider()).isEqualTo("IQIYI");
            assertThat(workFilter.get().yearFrom()).isEqualTo(2010);
            assertThat(workFilter.get().yearTo()).isEqualTo(2020);
            assertThat(workFilter.get().asset()).isEqualTo("MISSING_POSTER");
            assertThat(workFilter.get().featured()).isTrue();
            assertThat(workFilter.get().sort()).isEqualTo("release_desc");

            var actors = client.get(
                    "/api/admin/actors?occupation=actor&countryRegion=US"
                            + "&gender=FEMALE&hasPhoto=false&sort=work_count_desc",
                    request -> request.header("Cookie", cookie)
            );
            assertThat(actors.code()).isEqualTo(200);
            assertThat(actorFilter.get().occupation()).isEqualTo("actor");
            assertThat(actorFilter.get().countryRegion()).isEqualTo("US");
            assertThat(actorFilter.get().gender()).isEqualTo("FEMALE");
            assertThat(actorFilter.get().hasPhoto()).isFalse();
            assertThat(actorFilter.get().sort()).isEqualTo("work_count_desc");

            var characters = client.get(
                    "/api/admin/characters?movieId=12&actorId=8&hasImage=true"
                            + "&sort=movie_count_desc",
                    request -> request.header("Cookie", cookie)
            );
            assertThat(characters.code()).isEqualTo(200);
            assertThat(characterFilter.get().movieId()).isEqualTo(12L);
            assertThat(characterFilter.get().actorId()).isEqualTo(8L);
            assertThat(characterFilter.get().hasImage()).isTrue();
            assertThat(characterFilter.get().sort()).isEqualTo("movie_count_desc");

            var genres = client.get(
                    "/api/admin/genres?hasMovies=false&sort=movie_count_desc",
                    request -> request.header("Cookie", cookie)
            );
            assertThat(genres.code()).isEqualTo(200);
            assertThat(genreFilter.get().hasMovies()).isFalse();
            assertThat(genreFilter.get().sort()).isEqualTo("movie_count_desc");

            var logs = client.get(
                    "/api/admin/logs?operator=root&entityType=WORK"
                            + "&dateFrom=2026-01-01&dateTo=2026-12-31&sort=created_asc",
                    request -> request.header("Cookie", cookie)
            );
            assertThat(logs.code()).isEqualTo(200);
            assertThat(logFilter.get().operator()).isEqualTo("root");
            assertThat(logFilter.get().entityType()).isEqualTo("WORK");
            assertThat(logFilter.get().dateFrom()).isEqualTo("2026-01-01");
            assertThat(logFilter.get().dateTo()).isEqualTo("2026-12-31");
            assertThat(logFilter.get().sort()).isEqualTo("created_asc");

            var options = client.get(
                    "/api/admin/filter-options",
                    request -> request.header("Cookie", cookie)
            );
            assertThat(options.code()).isEqualTo(200);
            assertThat(options.body().string()).contains("\"actorOccupations\":[\"演员\"]");

            var invalidRange = client.get(
                    "/api/admin/works?yearFrom=2025&yearTo=2020",
                    request -> request.header("Cookie", cookie)
            );
            assertThat(invalidRange.code()).isEqualTo(400);

            var invalidBoolean = client.get(
                    "/api/admin/actors?hasPhoto=maybe",
                    request -> request.header("Cookie", cookie)
            );
            assertThat(invalidBoolean.code()).isEqualTo(400);

            var invalidId = client.get(
                    "/api/admin/characters?movieId=0",
                    request -> request.header("Cookie", cookie)
            );
            assertThat(invalidId.code()).isEqualTo(400);
        });
    }

    @Test
    void appliesCorsOnlyToAllowlistedOriginsWithoutOverridingBusinessStatus() {
        InMemoryAdminAuth auth = new InMemoryAdminAuth();
        Javalin app = createApp(auth);
        String publicOrigin = "https://gldpf-111-40-45-43.run.pinggy-free.link";

        JavalinTest.test(app, directClientConfig(), (server, client) -> {
            var login = client.post("/api/admin/auth/login", Map.of(
                    "username", "root",
                    "password", "test-password"
            ), request -> request.header("Origin", publicOrigin));

            assertThat(login.code()).isEqualTo(200);
            assertThat(login.headers().get("Access-Control-Allow-Origin")).isNull();
            assertThat(login.headers().get("Vary").toString()).contains("Origin");
            String setCookie = String.join(",", login.headers().get("Set-Cookie"));
            assertThat(setCookie).contains("HttpOnly").contains("SameSite=Strict");
            String cookie = setCookie.substring(0, setCookie.indexOf(';'));

            var overview = client.get("/api/admin/overview", request -> request
                    .header("Cookie", cookie)
                    .header("Origin", publicOrigin));
            assertThat(overview.code()).isEqualTo(200);
            assertThat(overview.headers().get("Access-Control-Allow-Origin")).isNull();

            var allowedLogin = client.post("/api/admin/auth/login", Map.of(
                    "username", "root",
                    "password", "test-password"
            ), request -> request.header("Origin", "http://localhost:3458"));
            assertThat(allowedLogin.code()).isEqualTo(200);
            assertThat(allowedLogin.headers().get("Access-Control-Allow-Origin").toString())
                    .contains("http://localhost:3458");
            assertThat(allowedLogin.headers().get("Vary").toString()).contains("Origin");

            var preflight = sendOptions(
                    client.getOrigin() + "/api/admin/auth/login",
                    Map.of(
                            "Origin", "http://localhost:3458",
                            "Access-Control-Request-Method", "POST",
                            "Access-Control-Request-Headers", "content-type,x-csrf-token"
                    )
            );
            assertThat(preflight.statusCode()).isEqualTo(204);
            assertThat(preflight.headers().allValues("Access-Control-Allow-Origin"))
                    .containsExactly("http://localhost:3458");
            assertThat(preflight.headers().allValues("Access-Control-Allow-Methods").toString())
                    .contains("POST");
            assertThat(preflight.headers().allValues("Access-Control-Allow-Headers").toString())
                    .contains("Content-Type")
                    .contains("X-CSRF-Token");
            assertThat(preflight.headers().allValues("Vary").toString()).contains("Origin");

            var disallowedPreflight = sendOptions(
                    client.getOrigin() + "/api/admin/auth/login",
                    Map.of(
                            "Origin", publicOrigin,
                            "Access-Control-Request-Method", "POST"
                    )
            );
            assertThat(disallowedPreflight.headers().allValues("Access-Control-Allow-Origin"))
                    .isEmpty();
        });
    }

    private static HttpResponse<String> sendOptions(
            String url,
            Map<String, String> headers
    ) {
        HttpRequest.Builder builder = HttpRequest.newBuilder()
                .uri(URI.create(url))
                .method("OPTIONS", HttpRequest.BodyPublishers.noBody());
        headers.forEach(builder::header);
        try {
            return HttpClient.newHttpClient().send(
                    builder.build(),
                    HttpResponse.BodyHandlers.ofString()
            );
        } catch (Exception exception) {
            throw new RuntimeException(exception);
        }
    }

    private static Javalin createApp(AdminAuth auth) {
        return createApp(auth, stubCatalog());
    }

    private static Javalin createApp(AdminAuth auth, AdminCatalog catalog) {
        return AppServer.create(
                TEST_CONFIG,
                () -> true,
                new MovieRepository() {
                    @Override
                    public List<com.idolfinder.movie.FeaturedMovie> findFeaturedMovies(int limit) {
                        return List.of();
                    }

                    @Override
                    public Optional<com.idolfinder.movie.MovieDetail> findMovieDetail(long id) {
                        return Optional.empty();
                    }
                },
                () -> new HomeDiscovery(
                        List.of(),
                        List.of(),
                        List.of(),
                        List.of(),
                        List.of(),
                        List.of(),
                        List.of()
                ),
                id -> Optional.empty(),
                (query, scope, page, pageSize) ->
                        new SearchResponse(query, page, pageSize, 0, 0, List.of()),
                auth,
                catalog,
                () -> {
                }
        );
    }

    private static TestConfig directClientConfig() {
        return new TestConfig(false, true, HttpClient.newHttpClient(), Map.of());
    }

    private static AdminCatalog stubCatalog() {
        return (AdminCatalog) Proxy.newProxyInstance(
                AdminCatalog.class.getClassLoader(),
                new Class<?>[]{AdminCatalog.class},
                (proxy, method, arguments) -> {
                    if ("overview".equals(method.getName())) {
                        return new AdminOverview(
                                0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, List.of()
                        );
                    }
                    if ("updateFeatured".equals(method.getName())) {
                        return List.of();
                    }
                    if ("filterOptions".equals(method.getName())) {
                        return new FilterOptions(List.of(), List.of(), List.of(), List.of());
                    }
                    Class<?> returnType = method.getReturnType();
                    if (returnType == AdminPage.class) {
                        return new AdminPage<>(List.of(), 1, 20, 0, 0);
                    }
                    if (returnType == Optional.class) {
                        return Optional.empty();
                    }
                    if (returnType == List.class) {
                        return List.of();
                    }
                    if (returnType == boolean.class) {
                        return false;
                    }
                    if (returnType == int.class) {
                        return 0;
                    }
                    if (returnType == long.class) {
                        return 0L;
                    }
                    return null;
                }
        );
    }

    private static final class InMemoryAdminAuth implements AdminAuth {
        private final Map<String, AdminSession> sessions = new ConcurrentHashMap<>();
        private final AtomicInteger sequence = new AtomicInteger();
        private final AdminUser user = new AdminUser(1L, "root", "管理员", "ADMIN");

        @Override
        public AdminLogin login(
                String username,
                String password,
                String ipAddress,
                String userAgent
        ) {
            if (!"root".equals(username) || !"test-password".equals(password)) {
                throw AdminException.unauthorized("用户名或密码错误");
            }
            int current = sequence.incrementAndGet();
            String token = "t".repeat(40) + String.format("%03d", current);
            AdminSession session = new AdminSession(
                    current,
                    user,
                    "c".repeat(40) + String.format("%03d", current)
            );
            sessions.put(token, session);
            return new AdminLogin(token, session);
        }

        @Override
        public Optional<AdminSession> authenticate(String sessionToken) {
            return Optional.ofNullable(sessions.get(sessionToken));
        }

        @Override
        public void logout(String sessionToken, String ipAddress) {
            sessions.remove(sessionToken);
        }

        @Override
        public void changePassword(
                AdminUser adminUser,
                String currentPassword,
                String newPassword,
                String ipAddress
        ) {
            sessions.clear();
        }
    }
}
