package com.idolfinder.web;

import ch.qos.logback.classic.Logger;
import ch.qos.logback.classic.spi.ILoggingEvent;
import ch.qos.logback.core.read.ListAppender;
import com.idolfinder.actor.ActorDetail;
import com.idolfinder.actor.ActorRepository;
import com.idolfinder.catalog.ViewingSource;
import com.idolfinder.config.AppConfig;
import com.idolfinder.db.DatabaseHealth;
import com.idolfinder.home.HomeDiscovery;
import com.idolfinder.home.HomeRepository;
import com.idolfinder.movie.FeaturedMovie;
import com.idolfinder.movie.MovieDetail;
import com.idolfinder.movie.MovieRepository;
import com.idolfinder.search.SearchArtist;
import com.idolfinder.search.SearchItem;
import com.idolfinder.search.SearchRepository;
import com.idolfinder.search.SearchResponse;
import com.idolfinder.search.SearchScope;
import io.javalin.Javalin;
import io.javalin.testtools.JavalinTest;
import org.junit.jupiter.api.Test;
import org.slf4j.LoggerFactory;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Optional;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicReference;
import java.util.function.IntFunction;
import java.util.function.LongFunction;

import static org.assertj.core.api.Assertions.assertThat;

class AppServerTest {
    private static final AppConfig TEST_CONFIG = new AppConfig(
            0,
            "jdbc:mysql://localhost:3306/idol_finder_test",
            "test",
            "test",
            List.of("http://localhost:3458")
    );
    private static final HomeRepository EMPTY_HOME_REPOSITORY = () ->
            new HomeDiscovery(
                    List.of(),
                    List.of(),
                    List.of(),
                    List.of(),
                    List.of(),
                    List.of(),
                    List.of()
            );
    private static final ActorRepository EMPTY_ACTOR_REPOSITORY = id -> Optional.empty();
    private static final SearchRepository EMPTY_SEARCH_REPOSITORY =
            (query, scope, page, pageSize) ->
                    new SearchResponse(query, page, pageSize, 0, 0, List.of());

    @Test
    void healthEndpointReportsHealthyDatabase() {
        Javalin app = createApp(() -> true, emptyMovieRepository());

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/health");

            assertThat(response.code()).isEqualTo(200);
            assertThat(response.headers().get("Cache-Control")).contains("no-store");
            assertThat(response.body().string())
                    .contains("\"status\":\"ok\"")
                    .contains("\"database\":\"up\"");
        });
    }

    @Test
    void healthEndpointReturnsServiceUnavailableWhenDatabaseIsDown() {
        Javalin app = createApp(() -> false, emptyMovieRepository());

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
        Javalin app = createApp(() -> true, emptyMovieRepository());

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/unknown");

            assertThat(response.code()).isEqualTo(404);
            assertThat(response.headers().get("Cache-Control")).contains("no-store");
            assertThat(response.body().string())
                    .contains("\"status\":404")
                    .contains("\"message\":\"接口不存在\"");
        });
    }

    @Test
    void featuredMoviesEndpointReturnsHomeBackdropsWithLogoAndViewingSources() {
        MovieRepository movieRepository = featuredMovieRepository(limit -> {
            assertThat(limit).isEqualTo(5);
            return List.of(
                    new FeaturedMovie(
                            1L,
                            "1-星际穿越-interstellar",
                            "星际穿越",
                            "Interstellar",
                            "https://image.tmdb.org/t/p/original/backdrop-1.jpg",
                            "https://image.tmdb.org/t/p/w500/logo-1.png",
                            2014,
                            List.of(new ViewingSource(
                                    "爱奇艺",
                                    "IQIYI",
                                    "https://www.iqiyi.com/v_19rr7pt3u4.html",
                                    "STREAM",
                                    "中国大陆"
                            ))
                    ),
                    new FeaturedMovie(
                            2L,
                            "2-盗梦空间-inception",
                            "盗梦空间",
                            "Inception",
                            "https://image.tmdb.org/t/p/original/backdrop-2.jpg",
                            null,
                            2010,
                            List.of()
                    )
            );
        });
        Javalin app = createApp(() -> true, movieRepository);

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/movies/featured");

            assertThat(response.code()).isEqualTo(200);
            assertThat(response.headers().get("Cache-Control")).contains("no-store");
            assertThat(response.body().string())
                    .contains("\"items\":[")
                    .contains("\"slug\":\"1-星际穿越-interstellar\"")
                    .contains("\"title\":\"星际穿越\"")
                    .contains("\"originalTitle\":\"Interstellar\"")
                    .contains("\"backdropUrl\":\"https://image.tmdb.org/t/p/original/backdrop-1.jpg\"")
                    .contains("\"logoUrl\":\"https://image.tmdb.org/t/p/w500/logo-1.png\"")
                    .contains("\"releaseYear\":2014")
                    .contains("\"viewingSources\":[{\"platformName\":\"爱奇艺\",\"platformKey\":\"IQIYI\"")
                    .contains("\"watchUrl\":\"https://www.iqiyi.com/v_19rr7pt3u4.html\"")
                    .contains("\"resourceType\":\"STREAM\"")
                    .contains("\"region\":\"中国大陆\"");
        });
    }

    @Test
    void featuredMoviesEndpointReturnsJsonErrorWhenQueryFails() {
        MovieRepository movieRepository = featuredMovieRepository(limit -> {
            throw new IllegalStateException("database unavailable");
        });
        Javalin app = createApp(() -> true, movieRepository);

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/movies/featured");

            assertThat(response.code()).isEqualTo(500);
            assertThat(response.body().string())
                    .contains("\"status\":500")
                    .contains("\"message\":\"获取精选电影失败\"");
        });
    }

    @Test
    void movieDetailEndpointReturnsFullPreviewInformation() {
        MovieDetail detail = sampleMovieDetail();
        long[] requestedId = new long[1];
        MovieRepository movieRepository = movieDetailRepository(id -> {
            requestedId[0] = id;
            return Optional.of(detail);
        });
        Javalin app = createApp(() -> true, movieRepository);

        JavalinTest.test(app, (server, client) -> {
            String path = URLEncoder.encode(detail.slug(), StandardCharsets.UTF_8);
            var response = client.get("/api/movies/" + path);

            assertThat(response.code()).isEqualTo(200);
            assertThat(response.headers().get("Cache-Control")).contains("no-store");
            assertThat(requestedId[0]).isEqualTo(1L);
            assertThat(response.body().string())
                    .contains("\"slug\":\"1-星际穿越-interstellar\"")
                    .contains("\"title\":\"星际穿越\"")
                    .contains("\"originalTitle\":\"Interstellar\"")
                    .contains("\"mediaType\":\"MOVIE\"")
                    .contains("\"backdropUrl\":\"https://image.tmdb.org/t/p/original/backdrop.jpg\"")
                    .contains("\"logoUrl\":\"https://image.tmdb.org/t/p/w500/logo.png\"")
                    .contains("\"releaseDate\":\"2014-11-04\"")
                    .contains("\"releaseYear\":2014")
                    .contains("\"runtimeMinutes\":169")
                    .contains("\"durationSeconds\":10140")
                    .contains("\"albumName\":\"星际穿越：电影原声带\"")
                    .contains("\"directors\":[\"克里斯托弗·诺兰\"]")
                    .contains("\"genres\":[{\"id\":4,\"name\":\"科幻\"}]")
                    .contains("\"ratings\":[{\"sourceName\":\"IMDb\",\"score\":8.7,\"maxScore\":10.0,")
                    .contains("\"viewingSources\":[{\"platformName\":\"爱奇艺\",\"platformKey\":\"IQIYI\"")
                    .contains("\"resourceType\":\"STREAM\"")
                    .contains("\"cast\":[")
                    .contains("\"slug\":\"18-马修-麦康纳\"")
                    .contains("\"isRepresentative\":true")
                    .contains("\"characterName\":\"库珀\"")
                    .contains("\"relatedMovies\":[")
                    .contains("\"slug\":\"2-盗梦空间-inception\"");
        });
    }

    @Test
    void movieDetailEndpointReturnsNotFoundForUnknownMovie() {
        Javalin app = createApp(() -> true, movieDetailRepository(id -> Optional.empty()));

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/movies/9999");

            assertThat(response.code()).isEqualTo(404);
            assertThat(response.body().string())
                    .contains("\"status\":404")
                    .contains("\"message\":\"电影不存在\"");
        });
    }

    @Test
    void movieDetailEndpointReturnsBadRequestForInvalidIdentifier() {
        Javalin app = createApp(() -> true, movieDetailRepository(id -> {
            throw new AssertionError("invalid slug must not query the repository");
        }));

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/movies/not-a-movie");

            assertThat(response.code()).isEqualTo(400);
            assertThat(response.body().string())
                    .contains("\"status\":400")
                    .contains("\"message\":\"电影标识无效\"");
        });
    }

    @Test
    void movieDetailEndpointReturnsJsonErrorWhenQueryFails() {
        Javalin app = createApp(() -> true, movieDetailRepository(id -> {
            throw new IllegalStateException("database unavailable");
        }));

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/movies/1");

            assertThat(response.code()).isEqualTo(500);
            assertThat(response.body().string())
                    .contains("\"status\":500")
                    .contains("\"message\":\"获取电影详情失败\"");
        });
    }

    @Test
    void actorDetailEndpointReturnsPreviewInformationWithoutCoActors() {
        ActorDetail detail = sampleActorDetail();
        long[] requestedId = new long[1];
        ActorRepository actorRepository = id -> {
            requestedId[0] = id;
            return Optional.of(detail);
        };
        Javalin app = createApp(
                () -> true,
                emptyMovieRepository(),
                EMPTY_HOME_REPOSITORY,
                actorRepository
        );

        JavalinTest.test(app, (server, client) -> {
            String path = URLEncoder.encode(detail.slug(), StandardCharsets.UTF_8);
            var response = client.get("/api/actors/" + path);

            assertThat(response.code()).isEqualTo(200);
            assertThat(response.headers().get("Cache-Control")).contains("no-store");
            assertThat(requestedId[0]).isEqualTo(1L);
            assertThat(response.body().string())
                    .contains("\"slug\":\"1-莱昂纳多-迪卡普里奥-leonardo-dicaprio\"")
                    .contains("\"name\":\"莱昂纳多·迪卡普里奥\"")
                    .contains("\"originalName\":\"Leonardo DiCaprio\"")
                    .contains("\"gender\":null")
                    .contains("\"birthDate\":null")
                    .contains("\"deathDate\":null")
                    .contains("\"biography\":null")
                    .contains("\"occupations\":[\"演员\"]")
                    .contains("\"knownFor\":\"盗梦空间\"")
                    .contains("\"movieCount\":2")
                    .contains("\"slug\":\"2-盗梦空间-inception\"")
                    .contains("\"isRepresentative\":true")
                    .contains("\"characterName\":\"多姆·科布\"")
                    .doesNotContain("\"coActors\"");
        });
    }

    @Test
    void actorDetailEndpointReturnsNotFoundForUnknownActor() {
        Javalin app = createApp(
                () -> true,
                emptyMovieRepository(),
                EMPTY_HOME_REPOSITORY,
                id -> Optional.empty()
        );

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/actors/9999");

            assertThat(response.code()).isEqualTo(404);
            assertThat(response.body().string())
                    .contains("\"status\":404")
                    .contains("\"message\":\"演员不存在\"");
        });
    }

    @Test
    void actorDetailEndpointReturnsBadRequestForInvalidIdentifier() {
        Javalin app = createApp(
                () -> true,
                emptyMovieRepository(),
                EMPTY_HOME_REPOSITORY,
                id -> {
                    throw new AssertionError("invalid slug must not query the repository");
                }
        );

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/actors/invalid-actor");

            assertThat(response.code()).isEqualTo(400);
            assertThat(response.body().string())
                    .contains("\"status\":400")
                    .contains("\"message\":\"演员标识无效\"");
        });
    }

    @Test
    void actorDetailEndpointReturnsJsonErrorWhenQueryFails() {
        Javalin app = createApp(
                () -> true,
                emptyMovieRepository(),
                EMPTY_HOME_REPOSITORY,
                id -> {
                    throw new IllegalStateException("database unavailable");
                }
        );

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/actors/1");

            assertThat(response.code()).isEqualTo(500);
            assertThat(response.body().string())
                    .contains("\"status\":500")
                    .contains("\"message\":\"获取演员详情失败\"");
        });
    }

    @Test
    void homeDiscoveryEndpointReturnsSongsStarsAndCuratedRailsWithSlugs() {
        HomeDiscovery.PopularActor popularActor = new HomeDiscovery.PopularActor(
                501L,
                "501-邓紫棋-g-e-m",
                "邓紫棋",
                "https://image.tmdb.org/t/p/w300/artist.jpg",
                "光年之外",
                4
        );
        HomeDiscovery.MovieCard movieCard = new HomeDiscovery.MovieCard(
                1L,
                "1-星际穿越-interstellar",
                "星际穿越",
                "Interstellar",
                "https://image.tmdb.org/t/p/w500/poster.jpg",
                2014,
                "MOVIE"
        );
        HomeRepository homeRepository = () -> new HomeDiscovery(
                List.of(popularActor),
                List.of(new HomeDiscovery.SongCard(
                        301L,
                        "301-光年之外-g-e-m",
                        "光年之外",
                        "https://image.tmdb.org/t/p/w500/song.jpg",
                        2016,
                        "新的心跳",
                        List.of(new HomeDiscovery.SongArtist(
                                501L,
                                "501-邓紫棋-g-e-m",
                                "邓紫棋"
                        ))
                )),
                List.of(movieCard),
                List.of(new HomeDiscovery.MovieCard(
                        101L,
                        "101-漫长的季节-the-long-season",
                        "漫长的季节",
                        "The Long Season",
                        "https://image.tmdb.org/t/p/w500/tv.jpg",
                        2023,
                        "TV_SERIES"
                )),
                List.of(new HomeDiscovery.MovieCard(
                        201L,
                        "201-奔跑吧-keep-running",
                        "奔跑吧",
                        "Keep Running",
                        "https://image.tmdb.org/t/p/w500/variety.jpg",
                        2014,
                        "VARIETY"
                )),
                List.of(new HomeDiscovery.StarCategory(
                        "singers",
                        "华语歌手",
                        List.of(popularActor)
                )),
                List.of(new HomeDiscovery.Category(
                        "genre-4",
                        "科幻电影",
                        List.of(movieCard)
                ))
        );
        Javalin app = createApp(() -> true, emptyMovieRepository(), homeRepository);

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/home/discovery");

            assertThat(response.code()).isEqualTo(200);
            assertThat(response.headers().get("Cache-Control")).contains("no-store");
            String body = response.body().string();
            assertThat(body)
                    .contains("\"popularActors\":[")
                    .contains("\"slug\":\"501-邓紫棋-g-e-m\"")
                    .contains("\"knownFor\":\"光年之外\"")
                    .contains("\"popularSongs\":[")
                    .contains("\"title\":\"光年之外\"")
                    .contains("\"albumName\":\"新的心跳\"")
                    .contains("\"artists\":[{\"id\":501,\"slug\":\"501-邓紫棋-g-e-m\",\"name\":\"邓紫棋\"}]")
                    .contains("\"popularMovies\":[")
                    .contains("\"slug\":\"1-星际穿越-interstellar\"")
                    .contains("\"posterUrl\":\"https://image.tmdb.org/t/p/w500/poster.jpg\"")
                    .contains("\"mediaType\":\"MOVIE\"")
                    .contains("\"popularTvSeries\":[")
                    .contains("\"mediaType\":\"TV_SERIES\"")
                    .contains("\"popularVarietyShows\":[")
                    .contains("\"mediaType\":\"VARIETY\"")
                    .contains("\"starCategories\":[{\"key\":\"singers\",\"title\":\"华语歌手\",\"items\":[")
                    .contains("\"key\":\"genre-4\"")
                    .contains("\"title\":\"科幻电影\"");
            assertThat(body.indexOf("\"popularSongs\""))
                    .isGreaterThan(body.indexOf("\"popularActors\""));
            assertThat(body.indexOf("\"popularMovies\""))
                    .isGreaterThan(body.indexOf("\"popularSongs\""));
            assertThat(body.indexOf("\"popularTvSeries\""))
                    .isGreaterThan(body.indexOf("\"popularMovies\""));
            assertThat(body.indexOf("\"popularVarietyShows\""))
                    .isGreaterThan(body.indexOf("\"popularTvSeries\""));
            assertThat(body.indexOf("\"starCategories\""))
                    .isGreaterThan(body.indexOf("\"popularVarietyShows\""));
            assertThat(body.indexOf("\"categories\""))
                    .isGreaterThan(body.indexOf("\"starCategories\""));
        });
    }

    @Test
    void homeDiscoveryEndpointReturnsJsonErrorWhenQueryFails() {
        HomeRepository homeRepository = () -> {
            throw new IllegalStateException("database unavailable");
        };
        Javalin app = createApp(() -> true, emptyMovieRepository(), homeRepository);

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/home/discovery");

            assertThat(response.code()).isEqualTo(500);
            assertThat(response.body().string())
                    .contains("\"status\":500")
                    .contains("\"message\":\"获取首页内容失败\"");
        });
    }

    @Test
    void searchEndpointReturnsPaginatedResults() {
        AtomicReference<String> capturedQuery = new AtomicReference<>();
        AtomicReference<SearchScope> capturedScope = new AtomicReference<>();
        AtomicInteger capturedPage = new AtomicInteger();
        AtomicInteger capturedPageSize = new AtomicInteger();
        SearchResponse searchResponse = new SearchResponse(
                "邓紫棋",
                2,
                2,
                5,
                3,
                List.of(
                        new SearchItem(
                                "ACTOR",
                                501L,
                                "501-邓紫棋-g-e-m",
                                "邓紫棋",
                                "G.E.M.",
                                "https://image.tmdb.org/t/p/w300/artist.jpg",
                                null,
                                "光年之外",
                                null,
                                List.of(),
                                null,
                                null,
                                null,
                                null,
                                null,
                                null,
                                null
                        ),
                        new SearchItem(
                                "MUSIC",
                                301L,
                                "301-光年之外-g-e-m",
                                "光年之外",
                                "Light Years Away",
                                "https://image.tmdb.org/t/p/w500/song.jpg",
                                2016,
                                null,
                                "新的心跳",
                                List.of(new SearchArtist(
                                        501L,
                                        "501-邓紫棋-g-e-m",
                                        "邓紫棋"
                                )),
                                null,
                                null,
                                null,
                                null,
                                null,
                                null,
                                null
                        )
                )
        );
        SearchRepository searchRepository = (query, scope, page, pageSize) -> {
            capturedQuery.set(query);
            capturedScope.set(scope);
            capturedPage.set(page);
            capturedPageSize.set(pageSize);
            return searchResponse;
        };
        Javalin app = createApp(
                () -> true,
                emptyMovieRepository(),
                EMPTY_HOME_REPOSITORY,
                EMPTY_ACTOR_REPOSITORY,
                searchRepository
        );

        JavalinTest.test(app, (server, client) -> {
            String query = URLEncoder.encode("邓紫棋", StandardCharsets.UTF_8);
            var response = client.get(
                    "/api/search?q=" + query + "&page=2&pageSize=2&type=music"
            );

            assertThat(response.code()).isEqualTo(200);
            assertThat(response.headers().get("Cache-Control")).contains("no-store");
            assertThat(capturedQuery).hasValue("邓紫棋");
            assertThat(capturedScope).hasValue(SearchScope.MUSIC);
            assertThat(capturedPage).hasValue(2);
            assertThat(capturedPageSize).hasValue(2);
            assertThat(response.body().string())
                    .contains("\"query\":\"邓紫棋\"")
                    .contains("\"page\":2")
                    .contains("\"pageSize\":2")
                    .contains("\"total\":5")
                    .contains("\"totalPages\":3")
                    .contains("\"type\":\"ACTOR\"")
                    .contains("\"subtitle\":\"光年之外\"")
                    .contains("\"type\":\"MUSIC\"")
                    .contains("\"albumName\":\"新的心跳\"")
                    .contains("\"artists\":[{\"id\":501,\"slug\":\"501-邓紫棋-g-e-m\",\"name\":\"邓紫棋\"}]");
        });
    }

    @Test
    void searchEndpointNormalizesQueryAndUsesDefaults() {
        AtomicReference<String> capturedQuery = new AtomicReference<>();
        AtomicReference<SearchScope> capturedScope = new AtomicReference<>();
        AtomicInteger capturedPage = new AtomicInteger();
        AtomicInteger capturedPageSize = new AtomicInteger();
        SearchRepository searchRepository = (query, scope, page, pageSize) -> {
            capturedQuery.set(query);
            capturedScope.set(scope);
            capturedPage.set(page);
            capturedPageSize.set(pageSize);
            return new SearchResponse(query, page, pageSize, 0, 0, List.of());
        };
        Javalin app = createApp(
                () -> true,
                emptyMovieRepository(),
                EMPTY_HOME_REPOSITORY,
                EMPTY_ACTOR_REPOSITORY,
                searchRepository
        );

        JavalinTest.test(app, (server, client) -> {
            String query = URLEncoder.encode("　Ａｖｅｎｇｅｒｓ　", StandardCharsets.UTF_8);
            String type = URLEncoder.encode(" movie ", StandardCharsets.UTF_8);
            var response = client.get("/api/search?q=" + query + "&type=" + type);

            assertThat(response.code()).isEqualTo(200);
            assertThat(capturedQuery).hasValue("Avengers");
            assertThat(capturedScope).hasValue(SearchScope.MOVIE);
            assertThat(capturedPage).hasValue(1);
            assertThat(capturedPageSize).hasValue(12);
            assertThat(response.body().string())
                    .contains("\"query\":\"Avengers\"")
                    .contains("\"page\":1")
                    .contains("\"pageSize\":12")
                    .contains("\"total\":0")
                    .contains("\"totalPages\":0")
                    .contains("\"items\":[]");
        });
    }

    @Test
    void searchEndpointAcceptsEightyCodePointQuery() {
        String eightyEmojiQuery = "😀".repeat(80);
        AtomicReference<String> capturedQuery = new AtomicReference<>();
        SearchRepository searchRepository = (query, scope, page, pageSize) -> {
            capturedQuery.set(query);
            return new SearchResponse(query, page, pageSize, 0, 0, List.of());
        };
        Javalin app = createApp(
                () -> true,
                emptyMovieRepository(),
                EMPTY_HOME_REPOSITORY,
                EMPTY_ACTOR_REPOSITORY,
                searchRepository
        );

        JavalinTest.test(app, (server, client) -> {
            String encodedQuery = URLEncoder.encode(eightyEmojiQuery, StandardCharsets.UTF_8);
            var response = client.get("/api/search?q=" + encodedQuery);

            assertThat(response.code()).isEqualTo(200);
            assertThat(capturedQuery).hasValue(eightyEmojiQuery);
        });
    }

    @Test
    void searchEndpointRejectsInvalidParametersWithoutCallingRepository() {
        AtomicInteger calls = new AtomicInteger();
        SearchRepository searchRepository = (query, scope, page, pageSize) -> {
            calls.incrementAndGet();
            throw new AssertionError("invalid parameters must not query the repository");
        };
        Javalin app = createApp(
                () -> true,
                emptyMovieRepository(),
                EMPTY_HOME_REPOSITORY,
                EMPTY_ACTOR_REPOSITORY,
                searchRepository
        );
        List<String> invalidPaths = List.of(
                "/api/search",
                "/api/search?q=",
                "/api/search?q=%20%20%20",
                "/api/search?q=" + "a".repeat(81),
                "/api/search?q=bad%0Aquery",
                "/api/search?q=ok&page=0",
                "/api/search?q=ok&page=101",
                "/api/search?q=ok&page=abc",
                "/api/search?q=ok&pageSize=0",
                "/api/search?q=ok&pageSize=25",
                "/api/search?q=ok&pageSize=abc",
                "/api/search?q=ok&type=OTHER",
                "/api/search?q=ok&type=MOVIES",
                "/api/search?q=ok&type="
        );

        JavalinTest.test(app, (server, client) -> {
            for (String path : invalidPaths) {
                var response = client.get(path);

                assertThat(response.code()).as(path).isEqualTo(400);
                assertThat(response.headers().get("Cache-Control")).contains("no-store");
                assertThat(response.body().string())
                        .as(path)
                        .contains("\"status\":400")
                        .contains("\"message\":\"搜索参数无效\"");
            }
        });
        assertThat(calls).hasValue(0);
    }

    @Test
    void searchEndpointHidesRepositoryFailureAndQueryFromLogs() {
        String secretQuery = "绝密查询词XYZ";
        SearchRepository searchRepository = (query, scope, page, pageSize) -> {
            throw new IllegalStateException("database failed for " + query);
        };
        Javalin app = createApp(
                () -> true,
                emptyMovieRepository(),
                EMPTY_HOME_REPOSITORY,
                EMPTY_ACTOR_REPOSITORY,
                searchRepository
        );
        Logger logger = (Logger) LoggerFactory.getLogger(AppServer.class);
        ListAppender<ILoggingEvent> appender = new ListAppender<>();
        appender.start();
        logger.addAppender(appender);

        try {
            JavalinTest.test(app, (server, client) -> {
                String encodedQuery = URLEncoder.encode(secretQuery, StandardCharsets.UTF_8);
                var response = client.get("/api/search?q=" + encodedQuery);

                assertThat(response.code()).isEqualTo(500);
                assertThat(response.headers().get("Cache-Control")).contains("no-store");
                assertThat(response.body().string())
                        .contains("\"status\":500")
                        .contains("\"message\":\"搜索失败\"")
                        .doesNotContain(secretQuery);
            });
            assertThat(appender.list)
                    .extracting(ILoggingEvent::getFormattedMessage)
                    .contains("Failed to search catalog: IllegalStateException")
                    .allMatch(message -> !message.contains(secretQuery));
            assertThat(appender.list)
                    .allMatch(event -> event.getThrowableProxy() == null);
        } finally {
            logger.detachAppender(appender);
            appender.stop();
        }
    }

    private Javalin createApp(DatabaseHealth health, MovieRepository movieRepository) {
        return createApp(health, movieRepository, EMPTY_HOME_REPOSITORY);
    }

    private Javalin createApp(
            DatabaseHealth health,
            MovieRepository movieRepository,
            HomeRepository homeRepository
    ) {
        return createApp(health, movieRepository, homeRepository, EMPTY_ACTOR_REPOSITORY);
    }

    private Javalin createApp(
            DatabaseHealth health,
            MovieRepository movieRepository,
            HomeRepository homeRepository,
            ActorRepository actorRepository
    ) {
        return createApp(
                health,
                movieRepository,
                homeRepository,
                actorRepository,
                EMPTY_SEARCH_REPOSITORY
        );
    }

    private Javalin createApp(
            DatabaseHealth health,
            MovieRepository movieRepository,
            HomeRepository homeRepository,
            ActorRepository actorRepository,
            SearchRepository searchRepository
    ) {
        return AppServer.create(
                TEST_CONFIG,
                health,
                movieRepository,
                homeRepository,
                actorRepository,
                searchRepository,
                () -> {
                }
        );
    }

    private static MovieRepository emptyMovieRepository() {
        return movieRepository(limit -> List.of(), id -> Optional.empty());
    }

    private static MovieRepository featuredMovieRepository(IntFunction<List<FeaturedMovie>> featured) {
        return movieRepository(featured, id -> Optional.empty());
    }

    private static MovieRepository movieDetailRepository(LongFunction<Optional<MovieDetail>> detail) {
        return movieRepository(limit -> List.of(), detail);
    }

    private static MovieRepository movieRepository(
            IntFunction<List<FeaturedMovie>> featured,
            LongFunction<Optional<MovieDetail>> detail
    ) {
        return new MovieRepository() {
            @Override
            public List<FeaturedMovie> findFeaturedMovies(int limit) {
                return featured.apply(limit);
            }

            @Override
            public Optional<MovieDetail> findMovieDetail(long id) {
                return detail.apply(id);
            }
        };
    }

    private static MovieDetail sampleMovieDetail() {
        return new MovieDetail(
                1L,
                "1-星际穿越-interstellar",
                "星际穿越",
                "Interstellar",
                "MOVIE",
                "https://image.tmdb.org/t/p/w500/poster.jpg",
                "https://image.tmdb.org/t/p/original/backdrop.jpg",
                "https://image.tmdb.org/t/p/w500/logo.png",
                "一支探险队穿越虫洞，为人类寻找新的家园。",
                "2014-11-04",
                2014,
                169,
                10140,
                "星际穿越：电影原声带",
                "美国",
                "英语",
                List.of("克里斯托弗·诺兰"),
                List.of("乔纳森·诺兰", "克里斯托弗·诺兰"),
                List.of("华纳兄弟", "派拉蒙电影公司"),
                List.of(new MovieDetail.Genre(4L, "科幻")),
                List.of(new MovieDetail.Rating("IMDb", 8.7, 10.0, 2_000_000)),
                List.of(new ViewingSource(
                        "爱奇艺",
                        "IQIYI",
                        "https://www.iqiyi.com/v_19rr7pt3u4.html",
                        "STREAM",
                        "中国大陆"
                )),
                List.of(new MovieDetail.CastMember(
                        18L,
                        "18-马修-麦康纳",
                        "马修·麦康纳",
                        null,
                        "https://image.tmdb.org/t/p/w300/actor.jpg",
                        0,
                        true,
                        "库珀"
                )),
                List.of(new MovieDetail.RelatedMovie(
                        2L,
                        "2-盗梦空间-inception",
                        "盗梦空间",
                        "Inception",
                        "https://image.tmdb.org/t/p/w500/poster-2.jpg",
                        2010,
                        "MOVIE"
                ))
        );
    }

    private static ActorDetail sampleActorDetail() {
        return new ActorDetail(
                1L,
                "1-莱昂纳多-迪卡普里奥-leonardo-dicaprio",
                "莱昂纳多·迪卡普里奥",
                "Leonardo DiCaprio",
                "https://image.tmdb.org/t/p/w300/actor.jpg",
                null,
                null,
                null,
                null,
                List.of("演员"),
                null,
                "盗梦空间",
                2,
                List.of(
                        new ActorDetail.Movie(
                                2L,
                                "2-盗梦空间-inception",
                                "盗梦空间",
                                "Inception",
                                "https://image.tmdb.org/t/p/w500/poster.jpg",
                                2010,
                                "MOVIE",
                                true,
                                0,
                                "多姆·科布"
                        ),
                        new ActorDetail.Movie(
                                9L,
                                "9-复仇者联盟4-终局之战-avengers-endgame",
                                "复仇者联盟4：终局之战",
                                "Avengers: Endgame",
                                "https://image.tmdb.org/t/p/w500/poster-9.jpg",
                                2019,
                                "MOVIE",
                                false,
                                1,
                                null
                        )
                )
        );
    }
}
