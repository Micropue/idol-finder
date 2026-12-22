package com.idolfinder.web;

import com.idolfinder.config.AppConfig;
import com.idolfinder.db.DatabaseHealth;
import io.javalin.Javalin;
import io.javalin.event.LifecycleEventListener;
import io.javalin.router.EndpointNotFound;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.util.List;

public final class AppServer {
    private static final Logger LOGGER = LoggerFactory.getLogger(AppServer.class);

    private AppServer() {
    }

    public static Javalin create(
            AppConfig config,
            DatabaseHealth databaseHealth,
            LifecycleEventListener onShutdown
    ) {
        return Javalin.create(javalinConfig -> {
            javalinConfig.startup.showJavalinBanner = false;

            if (!config.corsOrigins().isEmpty()) {
                List<String> origins = config.corsOrigins();
                javalinConfig.bundledPlugins.enableCors(cors -> cors.addRule(rule -> {
                    String firstOrigin = origins.getFirst();
                    String[] remainingOrigins = origins.subList(1, origins.size()).toArray(String[]::new);
                    rule.allowHost(firstOrigin, remainingOrigins);
                }));
            }

            javalinConfig.events.serverStopped(onShutdown);

            javalinConfig.routes.get("/api/health", context -> {
                boolean healthy = false;
                try {
                    healthy = databaseHealth.isHealthy();
                } catch (RuntimeException exception) {
                    LOGGER.warn("Database health check threw an exception", exception);
                }

                context.status(healthy ? 200 : 503).json(new HealthResponse(
                        healthy ? "ok" : "degraded",
                        "idol-finder-api",
                        healthy ? "up" : "down"
                ));
            });

            javalinConfig.routes.exception(EndpointNotFound.class, (ignored, context) ->
                    context.status(404).json(new ApiError(404, "接口不存在"))
            );
        });
    }
}

