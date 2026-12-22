package com.idolfinder.home;

import com.idolfinder.catalog.EntitySlug;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public final class JdbcHomeRepository implements HomeRepository {
    private static final int POPULAR_ACTOR_LIMIT = 30;
    private static final int POPULAR_MOVIE_LIMIT = 20;
    private static final int POPULAR_TV_LIMIT = 18;
    private static final int CATEGORY_LIMIT = 8;
    private static final int CATEGORY_MOVIE_LIMIT = 14;

    private static final String POPULAR_ACTORS_SQL = """
            SELECT
                a.id,
                a.name,
                a.original_name,
                a.photo_url,
                (
                    SELECT m2.title
                    FROM movie_actors ma2
                    JOIN movies m2 ON m2.id = ma2.movie_id
                    WHERE ma2.actor_id = a.id
                      AND m2.media_type = 'MOVIE'
                      AND m2.deleted_at IS NULL
                    ORDER BY ma2.is_representative DESC, ma2.billing_order ASC, m2.id ASC
                    LIMIT 1
                ) AS known_for,
                COUNT(DISTINCT ma.movie_id) AS movie_count
            FROM actors a
            JOIN movie_actors ma ON ma.actor_id = a.id
            JOIN movies m ON m.id = ma.movie_id
            WHERE a.deleted_at IS NULL
              AND a.photo_url IS NOT NULL
              AND a.photo_url <> ''
              AND m.media_type = 'MOVIE'
              AND m.deleted_at IS NULL
            GROUP BY a.id, a.name, a.original_name, a.photo_url
            ORDER BY a.id ASC
            LIMIT ?
            """;

    private static final String POPULAR_MEDIA_SQL = """
            SELECT id, title, original_title, poster_url, YEAR(release_date) AS release_year, media_type
            FROM movies
            WHERE media_type = ?
              AND deleted_at IS NULL
              AND poster_url IS NOT NULL
              AND poster_url <> ''
            ORDER BY id ASC
            LIMIT ?
            """;

    private static final String POPULAR_GENRES_SQL = """
            SELECT g.id, g.name
            FROM movie_genres g
            JOIN movie_genre_relations r ON r.genre_id = g.id
            JOIN movies m ON m.id = r.movie_id
            WHERE g.deleted_at IS NULL
              AND m.media_type = 'MOVIE'
              AND m.deleted_at IS NULL
            GROUP BY g.id, g.name
            ORDER BY COUNT(*) DESC, g.id ASC
            LIMIT ?
            """;

    private static final String MOVIES_BY_GENRE_SQL = """
            SELECT
                m.id,
                m.title,
                m.original_title,
                m.poster_url,
                YEAR(m.release_date) AS release_year,
                m.media_type
            FROM movies m
            JOIN movie_genre_relations r ON r.movie_id = m.id
            WHERE r.genre_id = ?
              AND m.media_type = 'MOVIE'
              AND m.deleted_at IS NULL
              AND m.poster_url IS NOT NULL
              AND m.poster_url <> ''
            ORDER BY m.id ASC
            LIMIT ?
            """;

    private final DataSource dataSource;

    public JdbcHomeRepository(DataSource dataSource) {
        this.dataSource = dataSource;
    }

    @Override
    public HomeDiscovery findHomeDiscovery() {
        try (Connection connection = dataSource.getConnection()) {
            return new HomeDiscovery(
                    findPopularActors(connection),
                    findMediaCards(connection, "MOVIE", POPULAR_MOVIE_LIMIT),
                    findMediaCards(connection, "TV_SERIES", POPULAR_TV_LIMIT),
                    findGenreCategories(connection)
            );
        } catch (SQLException exception) {
            throw new IllegalStateException("查询首页内容失败", exception);
        }
    }

    private List<HomeDiscovery.PopularActor> findPopularActors(Connection connection) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(POPULAR_ACTORS_SQL)) {
            statement.setInt(1, POPULAR_ACTOR_LIMIT);

            List<HomeDiscovery.PopularActor> actors = new ArrayList<>();
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    long id = resultSet.getLong("id");
                    String name = resultSet.getString("name");
                    actors.add(new HomeDiscovery.PopularActor(
                            id,
                            EntitySlug.actor(id, name, resultSet.getString("original_name")),
                            name,
                            resultSet.getString("photo_url"),
                            resultSet.getString("known_for"),
                            resultSet.getInt("movie_count")
                    ));
                }
            }
            return List.copyOf(actors);
        }
    }

    private List<HomeDiscovery.MovieCard> findMediaCards(
            Connection connection,
            String mediaType,
            int limit
    ) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(POPULAR_MEDIA_SQL)) {
            statement.setString(1, mediaType);
            statement.setInt(2, limit);
            return readMovieCards(statement);
        }
    }

    private List<HomeDiscovery.Category> findGenreCategories(Connection connection) throws SQLException {
        record GenreRow(long id, String name) {
        }

        List<GenreRow> genres = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(POPULAR_GENRES_SQL)) {
            statement.setInt(1, CATEGORY_LIMIT);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    genres.add(new GenreRow(resultSet.getLong("id"), resultSet.getString("name")));
                }
            }
        }

        List<HomeDiscovery.Category> categories = new ArrayList<>(genres.size());
        try (PreparedStatement statement = connection.prepareStatement(MOVIES_BY_GENRE_SQL)) {
            for (GenreRow genre : genres) {
                statement.setLong(1, genre.id());
                statement.setInt(2, CATEGORY_MOVIE_LIMIT);
                List<HomeDiscovery.MovieCard> items = readMovieCards(statement);
                if (!items.isEmpty()) {
                    categories.add(new HomeDiscovery.Category(
                            "genre-" + genre.id(),
                            categoryTitle(genre.name()),
                            items
                    ));
                }
            }
        }
        return List.copyOf(categories);
    }

    private List<HomeDiscovery.MovieCard> readMovieCards(PreparedStatement statement) throws SQLException {
        List<HomeDiscovery.MovieCard> movies = new ArrayList<>();
        try (ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                Integer releaseYear = resultSet.getObject("release_year", Integer.class);
                long id = resultSet.getLong("id");
                String title = resultSet.getString("title");
                String originalTitle = resultSet.getString("original_title");
                movies.add(new HomeDiscovery.MovieCard(
                        id,
                        EntitySlug.movie(id, title, originalTitle),
                        title,
                        originalTitle,
                        resultSet.getString("poster_url"),
                        releaseYear,
                        resultSet.getString("media_type")
                ));
            }
        }
        return List.copyOf(movies);
    }

    private static String categoryTitle(String genreName) {
        if (genreName.endsWith("片") || genreName.endsWith("电影")) {
            return genreName;
        }
        return genreName + "电影";
    }
}
