package com.idolfinder.web;

import com.idolfinder.config.AppConfig;
import com.idolfinder.db.DatabaseHealth;
import io.javalin.Javalin;
import io.javalin.testtools.JavalinTest;
import org.junit.jupiter.api.Test;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

class AppServerTest {
    private static final AppConfig TEST_CONFIG = new AppConfig(
            0,
            "jdbc:mysql://localhost:3306/idol_finder_test",
            "test",
            "test",
            List.of("http://localhost:3458")
    );

    @Test
    void healthEndpointReportsHealthyDatabase() {
        Javalin app = createApp(() -> true);

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/health");

            assertThat(response.code()).isEqualTo(200);
            assertThat(response.body().string())
                    .contains("\"status\":\"ok\"")
                    .contains("\"database\":\"up\"");
        });
    }

    @Test
    void healthEndpointReturnsServiceUnavailableWhenDatabaseIsDown() {
        Javalin app = createApp(() -> false);

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/health");

            assertThat(response.code()).isEqualTo(503);
            assertThat(response.body().string())
                    .contains("\"status\":\"degraded\"")
                    .contains("\"database\":\"down\"");
        });
    }

    @Test
    void unknownRouteReturnsJsonNotFound() {
        Javalin app = createApp(() -> true);

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/unknown");

            assertThat(response.code()).isEqualTo(404);
            assertThat(response.body().string())
                    .contains("\"status\":404")
                    .contains("\"message\":\"接口不存在\"");
        });
    }

    private Javalin createApp(DatabaseHealth health) {
        return AppServer.create(
                TEST_CONFIG,
                health,
                () -> {
                }
        );
    }
}
