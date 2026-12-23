package com.idolfinder.movie;

import com.idolfinder.catalog.EntitySlug;
import com.idolfinder.catalog.ViewingSource;
import com.idolfinder.catalog.WatchProviderCatalog;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

public final class JdbcMovieRepository implements MovieRepository {
    private static final int RELATED_MOVIE_LIMIT = 8;

    private static final String FEATURED_MOVIES_SQL = """
            SELECT
                id,
                title,
                original_title,
                backdrop_url,
                logo_url,
                YEAR(release_date) AS release_year
            FROM movies
            JOIN home_featured_movies hm ON hm.movie_id = movies.id
            WHERE movies.media_type = 'MOVIE'
              AND movies.deleted_at IS NULL
              AND movies.backdrop_url IS NOT NULL
              AND movies.backdrop_url <> ''
            ORDER BY hm.sort_order ASC, movies.id ASC
            LIMIT ?
            """;

    private static final String FEATURED_VIEWING_SOURCES_SQL = """
            SELECT
                movie_id,
                platform_code,
                watch_url,
                resource_type,
                region
            FROM viewing_sources
            WHERE movie_id IN (%s)
              AND deleted_at IS NULL
            ORDER BY movie_id ASC, platform_code ASC, id ASC
            """;

    private static final String MOVIE_DETAIL_SQL = """
            SELECT
                id,
                title,
                original_title,
                media_type,
                poster_url,
                backdrop_url,
                logo_url,
                synopsis,
                DATE_FORMAT(release_date, '%Y-%m-%d') AS release_date,
                YEAR(release_date) AS release_year,
                runtime_minutes,
                duration_seconds,
                album_name,
                country_region,
                language,
                directors,
                writers,
                production_companies
            FROM movies
            WHERE id = ?
              AND deleted_at IS NULL
            """;

    private static final String MOVIE_GENRES_SQL = """
            SELECT g.id, g.name
            FROM movie_genres g
            JOIN movie_genre_relations r ON r.genre_id = g.id
            WHERE r.movie_id = ?
              AND g.deleted_at IS NULL
            ORDER BY g.id ASC
            """;

    private static final String MOVIE_RATINGS_SQL = """
            SELECT source_name, score, max_score, rating_count
            FROM movie_ratings
            WHERE movie_id = ?
            ORDER BY source_name ASC, id ASC
            """;

    private static final String MOVIE_VIEWING_SOURCES_SQL = """
            SELECT platform_code, watch_url, resource_type, region
            FROM viewing_sources
            WHERE movie_id = ?
              AND deleted_at IS NULL
            ORDER BY platform_code ASC, id ASC
            """;

    private static final String MOVIE_CAST_SQL = """
            SELECT
                a.id,
                a.name,
                a.original_name,
                a.photo_url,
                ma.billing_order,
                ma.is_representative,
                GROUP_CONCAT(DISTINCT c.name ORDER BY c.name SEPARATOR ' / ') AS character_name
            FROM movie_actors ma
            JOIN actors a ON a.id = ma.actor_id
            LEFT JOIN actor_characters ac
              ON ac.movie_id = ma.movie_id
             AND ac.actor_id = ma.actor_id
            LEFT JOIN movie_characters mc
              ON mc.movie_id = ac.movie_id
             AND mc.character_id = ac.character_id
            LEFT JOIN characters c
              ON c.id = mc.character_id
             AND c.deleted_at IS NULL
            WHERE ma.movie_id = ?
              AND a.deleted_at IS NULL
            GROUP BY
                ma.id,
                a.id,
                a.name,
                a.original_name,
                a.photo_url,
                ma.billing_order,
                ma.is_representative
            ORDER BY ma.billing_order ASC, ma.id ASC
            """;

    private static final String RELATED_MOVIES_SQL = """
            SELECT
                m.id,
                m.title,
                m.original_title,
                m.poster_url,
                YEAR(m.release_date) AS release_year,
                m.media_type
            FROM movies current_movie
            JOIN movie_genre_relations r1 ON r1.movie_id = current_movie.id
            JOIN movie_genres g
              ON g.id = r1.genre_id
             AND g.deleted_at IS NULL
            JOIN movie_genre_relations r2
              ON r2.genre_id = r1.genre_id
             AND r2.movie_id <> current_movie.id
            JOIN movies m ON m.id = r2.movie_id
            WHERE current_movie.id = ?
              AND current_movie.deleted_at IS NULL
              AND m.media_type = current_movie.media_type
              AND m.deleted_at IS NULL
              AND m.poster_url IS NOT NULL
              AND m.poster_url <> ''
            GROUP BY m.id, m.title, m.original_title, m.poster_url, m.release_date, m.media_type
            ORDER BY RAND()
            LIMIT ?
            """;

    private final DataSource dataSource;

    public JdbcMovieRepository(DataSource dataSource) {
        this.dataSource = dataSource;
    }

    @Override
    public List<FeaturedMovie> findFeaturedMovies(int limit) {
        if (limit <= 0) {
            return List.of();
        }

        try (Connection connection = dataSource.getConnection();
             PreparedStatement statement = connection.prepareStatement(FEATURED_MOVIES_SQL)) {
            statement.setInt(1, limit);

            List<FeaturedMovieRow> movies = new ArrayList<>(limit);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    long id = resultSet.getLong("id");
                    String title = resultSet.getString("title");
                    String originalTitle = resultSet.getString("original_title");
                    movies.add(new FeaturedMovieRow(
                            id,
                            EntitySlug.movie(id, title, originalTitle),
                            title,
                            originalTitle,
                            resultSet.getString("backdrop_url"),
                            resultSet.getString("logo_url"),
                            resultSet.getObject("release_year", Integer.class)
                    ));
                }
            }

            if (movies.isEmpty()) {
                return List.of();
            }

            Map<Long, List<ViewingSource>> viewingSources = findFeaturedViewingSources(
                    connection,
                    movies.stream().map(FeaturedMovieRow::id).toList()
            );
            return movies.stream()
                    .map(movie -> new FeaturedMovie(
                            movie.id(),
                            movie.slug(),
                            movie.title(),
                            movie.originalTitle(),
                            movie.backdropUrl(),
                            movie.logoUrl(),
                            movie.releaseYear(),
                            viewingSources.getOrDefault(movie.id(), List.of())
                    ))
                    .toList();
        } catch (SQLException exception) {
            throw new IllegalStateException("查询精选电影失败", exception);
        }
    }

    @Override
    public Optional<MovieDetail> findMovieDetail(long id) {
        try (Connection connection = dataSource.getConnection()) {
            MovieRow movie = findMovieRow(connection, id);
            if (movie == null) {
                return Optional.empty();
            }

            return Optional.of(new MovieDetail(
                    movie.id(),
                    EntitySlug.movie(movie.id(), movie.title(), movie.originalTitle()),
                    movie.title(),
                    movie.originalTitle(),
                    movie.mediaType(),
                    movie.posterUrl(),
                    movie.backdropUrl(),
                    movie.logoUrl(),
                    movie.synopsis(),
                    movie.releaseDate(),
                    movie.releaseYear(),
                    movie.runtimeMinutes(),
                    movie.durationSeconds(),
                    movie.albumName(),
                    movie.countryRegion(),
                    movie.language(),
                    splitNames(movie.directors()),
                    splitNames(movie.writers()),
                    splitNames(movie.productionCompanies()),
                    findGenres(connection, id),
                    findRatings(connection, id),
                    findViewingSources(connection, id),
                    findCast(connection, id),
                    findRelatedMovies(connection, id)
            ));
        } catch (SQLException exception) {
            throw new IllegalStateException("查询电影详情失败", exception);
        }
    }

    private MovieRow findMovieRow(Connection connection, long id) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(MOVIE_DETAIL_SQL)) {
            statement.setLong(1, id);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (!resultSet.next()) {
                    return null;
                }
                return new MovieRow(
                        resultSet.getLong("id"),
                        resultSet.getString("title"),
                        resultSet.getString("original_title"),
                        resultSet.getString("media_type"),
                        resultSet.getString("poster_url"),
                        resultSet.getString("backdrop_url"),
                        resultSet.getString("logo_url"),
                        resultSet.getString("synopsis"),
                        resultSet.getString("release_date"),
                        resultSet.getObject("release_year", Integer.class),
                        resultSet.getObject("runtime_minutes", Integer.class),
                        resultSet.getObject("duration_seconds", Integer.class),
                        resultSet.getString("album_name"),
                        resultSet.getString("country_region"),
                        resultSet.getString("language"),
                        resultSet.getString("directors"),
                        resultSet.getString("writers"),
                        resultSet.getString("production_companies")
                );
            }
        }
    }

    private List<MovieDetail.Genre> findGenres(Connection connection, long movieId) throws SQLException {
        List<MovieDetail.Genre> genres = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(MOVIE_GENRES_SQL)) {
            statement.setLong(1, movieId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    genres.add(new MovieDetail.Genre(
                            resultSet.getLong("id"),
                            resultSet.getString("name")
                    ));
                }
            }
        }
        return List.copyOf(genres);
    }

    private List<MovieDetail.Rating> findRatings(Connection connection, long movieId) throws SQLException {
        List<MovieDetail.Rating> ratings = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(MOVIE_RATINGS_SQL)) {
            statement.setLong(1, movieId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    ratings.add(new MovieDetail.Rating(
                            resultSet.getString("source_name"),
                            resultSet.getBigDecimal("score").doubleValue(),
                            resultSet.getBigDecimal("max_score").doubleValue(),
                            resultSet.getObject("rating_count", Integer.class)
                    ));
                }
            }
        }
        return List.copyOf(ratings);
    }

    private List<ViewingSource> findViewingSources(
            Connection connection,
            long movieId
    ) throws SQLException {
        List<ViewingSource> sources = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(MOVIE_VIEWING_SOURCES_SQL)) {
            statement.setLong(1, movieId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    WatchProviderCatalog.sanitize(
                            resultSet.getString("platform_code"),
                            resultSet.getString("watch_url"),
                            resultSet.getString("resource_type"),
                            resultSet.getString("region")
                    ).ifPresent(sources::add);
                }
            }
        }
        return List.copyOf(sources);
    }

    private List<MovieDetail.CastMember> findCast(Connection connection, long movieId) throws SQLException {
        List<MovieDetail.CastMember> cast = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(MOVIE_CAST_SQL)) {
            statement.setLong(1, movieId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    long actorId = resultSet.getLong("id");
                    String name = resultSet.getString("name");
                    String originalName = resultSet.getString("original_name");
                    cast.add(new MovieDetail.CastMember(
                            actorId,
                            EntitySlug.actor(actorId, name, originalName),
                            name,
                            originalName,
                            resultSet.getString("photo_url"),
                            resultSet.getInt("billing_order"),
                            resultSet.getBoolean("is_representative"),
                            normalizeNullable(resultSet.getString("character_name"))
                    ));
                }
            }
        }
        return List.copyOf(cast);
    }

    private List<MovieDetail.RelatedMovie> findRelatedMovies(
            Connection connection,
            long movieId
    ) throws SQLException {
        List<MovieDetail.RelatedMovie> movies = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(RELATED_MOVIES_SQL)) {
            statement.setLong(1, movieId);
            statement.setInt(2, RELATED_MOVIE_LIMIT);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    long id = resultSet.getLong("id");
                    String title = resultSet.getString("title");
                    String originalTitle = resultSet.getString("original_title");
                    movies.add(new MovieDetail.RelatedMovie(
                            id,
                            EntitySlug.movie(id, title, originalTitle),
                            title,
                            originalTitle,
                            resultSet.getString("poster_url"),
                            resultSet.getObject("release_year", Integer.class),
                            resultSet.getString("media_type")
                    ));
                }
            }
        }
        return List.copyOf(movies);
    }

    private Map<Long, List<ViewingSource>> findFeaturedViewingSources(
            Connection connection,
            List<Long> movieIds
    ) throws SQLException {
        String placeholders = String.join(", ", Collections.nCopies(movieIds.size(), "?"));
        String sql = FEATURED_VIEWING_SOURCES_SQL.formatted(placeholders);
        Map<Long, List<ViewingSource>> sourcesByMovie = new HashMap<>();

        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            for (int index = 0; index < movieIds.size(); index++) {
                statement.setLong(index + 1, movieIds.get(index));
            }
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    long movieId = resultSet.getLong("movie_id");
                    WatchProviderCatalog.sanitize(
                            resultSet.getString("platform_code"),
                            resultSet.getString("watch_url"),
                            resultSet.getString("resource_type"),
                            resultSet.getString("region")
                    ).ifPresent(source -> sourcesByMovie
                            .computeIfAbsent(movieId, ignored -> new ArrayList<>())
                            .add(source));
                }
            }
        }

        Map<Long, List<ViewingSource>> immutableSources = new LinkedHashMap<>();
        sourcesByMovie.forEach((movieId, sources) ->
                immutableSources.put(movieId, List.copyOf(sources))
        );
        return immutableSources;
    }

    private static List<String> splitNames(String value) {
        if (value == null || value.isBlank()) {
            return List.of();
        }
        return Arrays.stream(value.split("、"))
                .map(String::trim)
                .filter(part -> !part.isEmpty())
                .toList();
    }

    private static String normalizeNullable(String value) {
        if (value == null) {
            return null;
        }
        String stripped = value.strip();
        return stripped.isEmpty() ? null : stripped;
    }

    private record FeaturedMovieRow(
            long id,
            String slug,
            String title,
            String originalTitle,
            String backdropUrl,
            String logoUrl,
            Integer releaseYear
    ) {
    }

    private record MovieRow(
            long id,
            String title,
            String originalTitle,
            String mediaType,
            String posterUrl,
            String backdropUrl,
            String logoUrl,
            String synopsis,
            String releaseDate,
            Integer releaseYear,
            Integer runtimeMinutes,
            Integer durationSeconds,
            String albumName,
            String countryRegion,
            String language,
            String directors,
            String writers,
            String productionCompanies
    ) {
    }
}
