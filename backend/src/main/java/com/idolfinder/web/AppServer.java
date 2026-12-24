package com.idolfinder.web;

import com.idolfinder.actor.ActorRepository;
import com.idolfinder.admin.AdminAuth;
import com.idolfinder.admin.AdminCatalog;
import com.idolfinder.admin.AdminRoutes;
import com.idolfinder.catalog.EntitySlug;
import com.idolfinder.config.AppConfig;
import com.idolfinder.db.DatabaseHealth;
import com.idolfinder.home.HomeRepository;
import com.idolfinder.movie.MovieRepository;
import com.idolfinder.search.SearchRepository;
import com.idolfinder.search.SearchScope;
import io.javalin.Javalin;
import io.javalin.event.LifecycleEventListener;
import io.javalin.http.Context;
import io.javalin.http.HandlerType;
import io.javalin.http.Header;
import io.javalin.router.EndpointNotFound;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.text.Normalizer;
import java.util.Arrays;
import java.util.List;
import java.util.Locale;
import java.util.OptionalLong;

public final class AppServer {
    private static final Logger LOGGER = LoggerFactory.getLogger(AppServer.class);
    private static final int SEARCH_QUERY_MAX_CODE_POINTS = 80;
    private static final int SEARCH_PAGE_MIN = 1;
    private static final int SEARCH_PAGE_MAX = 100;
    private static final int SEARCH_PAGE_SIZE_DEFAULT = 12;
    private static final int SEARCH_PAGE_SIZE_MIN = 1;
    private static final int SEARCH_PAGE_SIZE_MAX = 24;
    private static final String CORS_ALLOW_METHODS =
            "GET, POST, PUT, PATCH, DELETE, OPTIONS";
    private static final String CORS_ALLOW_HEADERS =
            "Content-Type, X-CSRF-Token";

    private AppServer() {
    }

    public static Javalin create(
            AppConfig config,
            DatabaseHealth databaseHealth,
            MovieRepository movieRepository,
            HomeRepository homeRepository,
            ActorRepository actorRepository,
            SearchRepository searchRepository,
            LifecycleEventListener onShutdown
    ) {
        return create(
                config,
                databaseHealth,
                movieRepository,
                homeRepository,
                actorRepository,
                searchRepository,
                null,
                null,
                onShutdown
        );
    }

    public static Javalin create(
            AppConfig config,
            DatabaseHealth databaseHealth,
            MovieRepository movieRepository,
            HomeRepository homeRepository,
            ActorRepository actorRepository,
            SearchRepository searchRepository,
            AdminAuth adminAuth,
            AdminCatalog adminCatalog,
            LifecycleEventListener onShutdown
    ) {
        return Javalin.create(javalinConfig -> {
            javalinConfig.startup.showJavalinBanner = false;
            javalinConfig.http.maxRequestSize = 1_000_000L;

            List<String> allowedOrigins = List.copyOf(config.corsOrigins());
            javalinConfig.routes.before("*", context -> applyCorsHeaders(context, allowedOrigins));

            javalinConfig.events.serverStopped(onShutdown);

            javalinConfig.routes.get("/api/health", context -> {
                context.header("Cache-Control", "no-store");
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
                context.header("Cache-Control", "no-store");
                try {
                    context.json(new FeaturedMoviesResponse(movieRepository.findFeaturedMovies(5)));
                } catch (RuntimeException exception) {
                    LOGGER.error("Failed to load featured movies", exception);
                    context.status(500).json(new ApiError(500, "获取精选电影失败"));
                }
            });

            javalinConfig.routes.get("/api/home/discovery", context -> {
                context.header("Cache-Control", "no-store");
                try {
                    context.json(homeRepository.findHomeDiscovery());
                } catch (RuntimeException exception) {
                    LOGGER.error("Failed to load home discovery content", exception);
                    context.status(500).json(new ApiError(500, "获取首页内容失败"));
                }
            });

            javalinConfig.routes.get("/api/movies/{slug}", context -> {
                context.header("Cache-Control", "no-store");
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
                context.header("Cache-Control", "no-store");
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

            javalinConfig.routes.get("/api/search", context -> {
                context.header("Cache-Control", "no-store");
                SearchParameters parameters = parseSearchParameters(context);
                if (parameters == null) {
                    context.status(400).json(new ApiError(400, "搜索参数无效"));
                    return;
                }
                try {
                    context.json(searchRepository.search(
                            parameters.query(),
                            parameters.scope(),
                            parameters.page(),
                            parameters.pageSize()
                    ));
                } catch (RuntimeException exception) {
                    LOGGER.error(
                            "Failed to search catalog: {}",
                            exception.getClass().getSimpleName()
                    );
                    context.status(500).json(new ApiError(500, "搜索失败"));
                }
            });

            if (adminAuth != null && adminCatalog != null) {
                AdminRoutes.register(
                        javalinConfig.routes,
                        config,
                        adminAuth,
                        adminCatalog
                );
            }

            javalinConfig.routes.exception(EndpointNotFound.class, (ignored, context) -> {
                context.header("Cache-Control", "no-store");
                context.status(404).json(new ApiError(404, "接口不存在"));
            });
        });
    }

    private static void applyCorsHeaders(Context context, List<String> allowedOrigins) {
        String origin = context.header(Header.ORIGIN);
        if (origin == null || origin.isBlank()) {
            return;
        }

        appendVaryOrigin(context);
        if ("null".equalsIgnoreCase(origin) || !allowedOrigins.contains(origin)) {
            return;
        }

        context.header(Header.ACCESS_CONTROL_ALLOW_ORIGIN, origin);
        if (context.method() != HandlerType.OPTIONS) {
            return;
        }

        context.header(Header.ACCESS_CONTROL_ALLOW_METHODS, CORS_ALLOW_METHODS);
        context.header(Header.ACCESS_CONTROL_ALLOW_HEADERS, CORS_ALLOW_HEADERS);
        context.status(204);
        context.skipRemainingHandlers();
    }

    private static void appendVaryOrigin(Context context) {
        String existing = context.header(Header.VARY);
        if (existing == null || existing.isBlank()) {
            context.header(Header.VARY, Header.ORIGIN);
            return;
        }
        boolean alreadyPresent = Arrays.stream(existing.split(","))
                .map(String::strip)
                .anyMatch(value -> "*".equals(value) || Header.ORIGIN.equalsIgnoreCase(value));
        if (!alreadyPresent) {
            context.header(Header.VARY, existing + ", " + Header.ORIGIN);
        }
    }

    private static SearchParameters parseSearchParameters(Context context) {
        String rawQuery = context.queryParam("q");
        if (rawQuery == null) {
            return null;
        }
        String normalizedQuery = Normalizer.normalize(rawQuery.strip(), Normalizer.Form.NFKC).strip();
        if (normalizedQuery.isEmpty()
                || normalizedQuery.codePointCount(0, normalizedQuery.length()) > SEARCH_QUERY_MAX_CODE_POINTS
                || normalizedQuery.codePoints().anyMatch(Character::isISOControl)) {
            return null;
        }

        Integer page = parseBoundedInteger(
                context.queryParam("page"),
                1,
                SEARCH_PAGE_MIN,
                SEARCH_PAGE_MAX
        );
        Integer pageSize = parseBoundedInteger(
                context.queryParam("pageSize"),
                SEARCH_PAGE_SIZE_DEFAULT,
                SEARCH_PAGE_SIZE_MIN,
                SEARCH_PAGE_SIZE_MAX
        );
        if (page == null || pageSize == null) {
            return null;
        }

        String rawType = context.queryParam("type");
        SearchScope scope = SearchScope.ALL;
        if (rawType != null) {
            String normalizedType = rawType.strip().toUpperCase(Locale.ROOT);
            try {
                scope = SearchScope.valueOf(normalizedType);
            } catch (IllegalArgumentException exception) {
                return null;
            }
        }

        return new SearchParameters(normalizedQuery, scope, page, pageSize);
    }

    private static Integer parseBoundedInteger(
            String rawValue,
            int defaultValue,
            int minimum,
            int maximum
    ) {
        if (rawValue == null) {
            return defaultValue;
        }
        if (rawValue.isEmpty() || rawValue.length() > 9) {
            return null;
        }
        for (int index = 0; index < rawValue.length(); index++) {
            char character = rawValue.charAt(index);
            if (character < '0' || character > '9') {
                return null;
            }
        }
        try {
            int value = Integer.parseInt(rawValue);
            return value >= minimum && value <= maximum ? value : null;
        } catch (NumberFormatException exception) {
            return null;
        }
    }

    private record SearchParameters(
            String query,
            SearchScope scope,
            int page,
            int pageSize
    ) {
    }
}

