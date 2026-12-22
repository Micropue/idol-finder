package com.idolfinder.web;

import com.idolfinder.actor.ActorRepository;
import com.idolfinder.catalog.EntitySlug;
import com.idolfinder.config.AppConfig;
import com.idolfinder.db.DatabaseHealth;
import com.idolfinder.home.HomeRepository;
import com.idolfinder.movie.MovieRepository;
import io.javalin.Javalin;
import io.javalin.event.LifecycleEventListener;
import io.javalin.router.EndpointNotFound;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.util.List;
import java.util.OptionalLong;

public final class AppServer {
    private static final Logger LOGGER = LoggerFactory.getLogger(AppServer.class);

    private AppServer() {
    }

    public static Javalin create(
            AppConfig config,
            DatabaseHealth databaseHealth,
            MovieRepository movieRepository,
            HomeRepository homeRepository,
            ActorRepository actorRepository,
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

            javalinConfig.routes.get("/api/movies/featured", context -> {
                try {
                    context.json(new FeaturedMoviesResponse(movieRepository.findFeaturedMovies(5)));
                } catch (RuntimeException exception) {
                    LOGGER.error("Failed to load featured movies", exception);
                    context.status(500).json(new ApiError(500, "获取精选电影失败"));
                }
            });

            javalinConfig.routes.get("/api/home/discovery", context -> {
                try {
                    context.json(homeRepository.findHomeDiscovery());
                } catch (RuntimeException exception) {
                    LOGGER.error("Failed to load home discovery content", exception);
                    context.status(500).json(new ApiError(500, "获取首页内容失败"));
                }
            });

            javalinConfig.routes.get("/api/movies/{slug}", context -> {
                OptionalLong movieId = EntitySlug.parseId(context.pathParam("slug"));
                if (movieId.isEmpty()) {
                    context.status(400).json(new ApiError(400, "电影标识无效"));
                    return;
                }
                try {
                    movieRepository.findMovieDetail(movieId.getAsLong())
                            .ifPresentOrElse(
                                    context::json,
                                    () -> context.status(404).json(new ApiError(404, "电影不存在"))
                            );
                } catch (RuntimeException exception) {
                    LOGGER.error("Failed to load movie detail", exception);
                    context.status(500).json(new ApiError(500, "获取电影详情失败"));
                }
            });

            javalinConfig.routes.get("/api/actors/{slug}", context -> {
                OptionalLong actorId = EntitySlug.parseId(context.pathParam("slug"));
                if (actorId.isEmpty()) {
                    context.status(400).json(new ApiError(400, "演员标识无效"));
                    return;
                }
                try {
                    actorRepository.findActorDetail(actorId.getAsLong())
                            .ifPresentOrElse(
                                    context::json,
                                    () -> context.status(404).json(new ApiError(404, "演员不存在"))
                            );
                } catch (RuntimeException exception) {
                    LOGGER.error("Failed to load actor detail", exception);
                    context.status(500).json(new ApiError(500, "获取演员详情失败"));
                }
            });

            javalinConfig.routes.exception(EndpointNotFound.class, (ignored, context) ->
                    context.status(404).json(new ApiError(404, "接口不存在"))
            );
        });
    }
}

