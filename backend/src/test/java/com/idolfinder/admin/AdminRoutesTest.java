package com.idolfinder.admin;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.idolfinder.admin.AdminAuth.AdminLogin;
import com.idolfinder.admin.AdminAuth.AdminSession;
import com.idolfinder.admin.AdminCatalog.AdminOverview;
import com.idolfinder.admin.AdminCatalog.AdminPage;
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
                        hasBackdrop.set((Boolean) arguments[3]);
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
                    Class<?> returnType = method.getReturnType();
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
