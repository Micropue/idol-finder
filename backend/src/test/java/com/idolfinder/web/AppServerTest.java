package com.idolfinder.web;

import com.idolfinder.actor.ActorDetail;
import com.idolfinder.actor.ActorRepository;
import com.idolfinder.config.AppConfig;
import com.idolfinder.db.DatabaseHealth;
import com.idolfinder.home.HomeDiscovery;
import com.idolfinder.home.HomeRepository;
import com.idolfinder.movie.FeaturedMovie;
import com.idolfinder.movie.MovieDetail;
import com.idolfinder.movie.MovieRepository;
import io.javalin.Javalin;
import io.javalin.testtools.JavalinTest;
import org.junit.jupiter.api.Test;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Optional;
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
            new HomeDiscovery(List.of(), List.of(), List.of(), List.of());
    private static final ActorRepository EMPTY_ACTOR_REPOSITORY = id -> Optional.empty();

    @Test
    void healthEndpointReportsHealthyDatabase() {
        Javalin app = createApp(() -> true, emptyMovieRepository());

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
            assertThat(response.body().string())
                    .contains("\"status\":404")
                    .contains("\"message\":\"接口不存在\"");
        });
    }

    @Test
    void featuredMoviesEndpointReturnsFiveHomeBackdrops() {
        MovieRepository movieRepository = featuredMovieRepository(limit -> {
            assertThat(limit).isEqualTo(5);
            return List.of(
                    new FeaturedMovie(
                            1L,
                            "1-星际穿越-interstellar",
                            "星际穿越",
                            "Interstellar",
                            "https://image.tmdb.org/t/p/original/backdrop-1.jpg"
                    ),
                    new FeaturedMovie(
                            2L,
                            "2-盗梦空间-inception",
                            "盗梦空间",
                            "Inception",
                            "https://image.tmdb.org/t/p/original/backdrop-2.jpg"
                    )
            );
        });
        Javalin app = createApp(() -> true, movieRepository);

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/movies/featured");

            assertThat(response.code()).isEqualTo(200);
            assertThat(response.body().string())
                    .contains("\"items\":[")
                    .contains("\"slug\":\"1-星际穿越-interstellar\"")
                    .contains("\"title\":\"星际穿越\"")
                    .contains("\"originalTitle\":\"Interstellar\"")
                    .contains("\"backdropUrl\":\"https://image.tmdb.org/t/p/original/backdrop-1.jpg\"");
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
            assertThat(requestedId[0]).isEqualTo(1L);
            assertThat(response.body().string())
                    .contains("\"slug\":\"1-星际穿越-interstellar\"")
                    .contains("\"title\":\"星际穿越\"")
                    .contains("\"originalTitle\":\"Interstellar\"")
                    .contains("\"mediaType\":\"MOVIE\"")
                    .contains("\"releaseDate\":\"2014-11-04\"")
                    .contains("\"releaseYear\":2014")
                    .contains("\"runtimeMinutes\":169")
                    .contains("\"directors\":[\"克里斯托弗·诺兰\"]")
                    .contains("\"genres\":[{\"id\":4,\"name\":\"科幻\"}]")
                    .contains("\"ratings\":[{\"sourceName\":\"IMDb\",\"score\":8.7,\"maxScore\":10.0,")
                    .contains("\"viewingSources\":[{\"platformName\":\"示例平台\"")
                    .contains("\"cast\":[")
                    .contains("\"slug\":\"18-马修-麦康纳\"")
                    .contains("\"isRepresentative\":true")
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
    void actorDetailEndpointReturnsPreviewInformationWithNullableFields() {
        ActorDetail detail = sampleActorDetail();
        long[] requestedId = new long[1];
        ActorRepository actorRepository = id -> {
            requestedId[0] = id;
            return Optional.of(detail);
        };
        Javalin app = createApp(() -> true, emptyMovieRepository(), EMPTY_HOME_REPOSITORY, actorRepository);

        JavalinTest.test(app, (server, client) -> {
            String path = URLEncoder.encode(detail.slug(), StandardCharsets.UTF_8);
            var response = client.get("/api/actors/" + path);

            assertThat(response.code()).isEqualTo(200);
            assertThat(requestedId[0]).isEqualTo(1L);
            assertThat(response.body().string())
                    .contains("\"slug\":\"1-莱昂纳多-迪卡普里奥-leonardo-dicaprio\"")
                    .contains("\"name\":\"莱昂纳多·迪卡普里奥\"")
                    .contains("\"originalName\":\"Leonardo DiCaprio\"")
                    .contains("\"gender\":null")
                    .contains("\"birthDate\":null")
                    .contains("\"biography\":null")
                    .contains("\"occupations\":[\"演员\"]")
                    .contains("\"knownFor\":\"盗梦空间\"")
                    .contains("\"movieCount\":2")
                    .contains("\"slug\":\"2-盗梦空间-inception\"")
                    .contains("\"isRepresentative\":true")
                    .contains("\"coActors\":[")
                    .contains("\"sharedMovieCount\":2");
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
    void homeDiscoveryEndpointReturnsCuratedRailsWithSlugs() {
        HomeRepository homeRepository = () -> new HomeDiscovery(
                List.of(new HomeDiscovery.PopularActor(
                        7L,
                        "7-小罗伯特-唐尼-robert-downey-jr",
                        "小罗伯特·唐尼",
                        "https://image.tmdb.org/t/p/w185/actor.jpg",
                        "复仇者联盟3：无限战争",
                        2
                )),
                List.of(new HomeDiscovery.MovieCard(
                        1L,
                        "1-星际穿越-interstellar",
                        "星际穿越",
                        "Interstellar",
                        "https://image.tmdb.org/t/p/w500/poster.jpg",
                        2014,
                        "MOVIE"
                )),
                List.of(),
                List.of(new HomeDiscovery.Category(
                        "genre-4",
                        "科幻电影",
                        List.of(new HomeDiscovery.MovieCard(
                                1L,
                                "1-星际穿越-interstellar",
                                "星际穿越",
                                "Interstellar",
                                "https://image.tmdb.org/t/p/w500/poster.jpg",
                                2014,
                                "MOVIE"
                        ))
                ))
        );
        Javalin app = createApp(() -> true, emptyMovieRepository(), homeRepository);

        JavalinTest.test(app, (server, client) -> {
            var response = client.get("/api/home/discovery");

            assertThat(response.code()).isEqualTo(200);
            assertThat(response.body().string())
                    .contains("\"popularActors\":[")
                    .contains("\"slug\":\"7-小罗伯特-唐尼-robert-downey-jr\"")
                    .contains("\"name\":\"小罗伯特·唐尼\"")
                    .contains("\"knownFor\":\"复仇者联盟3：无限战争\"")
                    .contains("\"popularMovies\":[")
                    .contains("\"slug\":\"1-星际穿越-interstellar\"")
                    .contains("\"posterUrl\":\"https://image.tmdb.org/t/p/w500/poster.jpg\"")
                    .contains("\"mediaType\":\"MOVIE\"")
                    .contains("\"popularTvSeries\":[]")
                    .contains("\"key\":\"genre-4\"")
                    .contains("\"title\":\"科幻电影\"");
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
        return AppServer.create(
                TEST_CONFIG,
                health,
                movieRepository,
                homeRepository,
                actorRepository,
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
                "一支探险队穿越虫洞，为人类寻找新的家园。",
                "2014-11-04",
                2014,
                169,
                "美国",
                "英语",
                List.of("克里斯托弗·诺兰"),
                List.of("乔纳森·诺兰", "克里斯托弗·诺兰"),
                List.of("华纳兄弟", "派拉蒙电影公司"),
                List.of(new MovieDetail.Genre(4L, "科幻")),
                List.of(new MovieDetail.Rating("IMDb", 8.7, 10.0, 2_000_000)),
                List.of(new MovieDetail.ViewingSource(
                        "示例平台",
                        "https://example.com/watch",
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
                        true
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
                                0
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
                                1
                        )
                ),
                List.of(new ActorDetail.CoActor(
                        22L,
                        "22-约瑟夫-高登-莱维特",
                        "约瑟夫·高登-莱维特",
                        null,
                        "https://image.tmdb.org/t/p/w300/co-actor.jpg",
                        2
                ))
        );
    }
}
