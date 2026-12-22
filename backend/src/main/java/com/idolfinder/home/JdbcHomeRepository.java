package com.idolfinder.home;

import com.idolfinder.catalog.EntitySlug;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public final class JdbcHomeRepository implements HomeRepository {
    private static final int POPULAR_ACTOR_LIMIT = 12;
    private static final int PREFERRED_POPULAR_ACTOR_LIMIT = 6;
    private static final int POPULAR_ACTOR_CANDIDATE_LIMIT =
            POPULAR_ACTOR_LIMIT + PREFERRED_POPULAR_ACTOR_LIMIT;
    private static final int POPULAR_SONG_LIMIT = 12;
    private static final int POPULAR_MOVIE_LIMIT = 12;
    private static final int POPULAR_TV_SERIES_LIMIT = 12;
    private static final int POPULAR_VARIETY_LIMIT = 10;
    private static final int STAR_CATEGORY_LIMIT = 8;
    private static final int POPULAR_GENRE_POOL_LIMIT = 8;
    private static final int CATEGORY_LIMIT = 4;
    private static final int CATEGORY_MOVIE_LIMIT = 8;

    private static final String PREFERRED_POPULAR_ACTORS_SQL = """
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
                      AND m2.deleted_at IS NULL
                    ORDER BY
                        CASE WHEN m2.media_type IN ('MUSIC', 'TV_SERIES', 'VARIETY') THEN 0 ELSE 1 END,
                        ma2.is_representative DESC,
                        ma2.billing_order ASC,
                        m2.id ASC
                    LIMIT 1
                ) AS known_for,
                COUNT(DISTINCT ma.movie_id) AS movie_count
            FROM actors a
            JOIN movie_actors ma ON ma.actor_id = a.id
            JOIN movies m ON m.id = ma.movie_id
            WHERE a.deleted_at IS NULL
              AND a.photo_url IS NOT NULL
              AND a.photo_url <> ''
              AND m.deleted_at IS NULL
              AND EXISTS (
                  SELECT 1
                  FROM movie_actors preferred_ma
                  JOIN movies preferred_m ON preferred_m.id = preferred_ma.movie_id
                  WHERE preferred_ma.actor_id = a.id
                    AND preferred_m.deleted_at IS NULL
                    AND preferred_m.media_type IN ('MUSIC', 'TV_SERIES', 'VARIETY')
              )
            GROUP BY a.id, a.name, a.original_name, a.photo_url
            ORDER BY RAND()
            LIMIT ?
            """;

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
                      AND m2.deleted_at IS NULL
                    ORDER BY
                        CASE WHEN m2.media_type IN ('MUSIC', 'TV_SERIES', 'VARIETY') THEN 0 ELSE 1 END,
                        ma2.is_representative DESC,
                        ma2.billing_order ASC,
                        m2.id ASC
                    LIMIT 1
                ) AS known_for,
                COUNT(DISTINCT ma.movie_id) AS movie_count
            FROM actors a
            JOIN movie_actors ma ON ma.actor_id = a.id
            JOIN movies m ON m.id = ma.movie_id
            WHERE a.deleted_at IS NULL
              AND a.photo_url IS NOT NULL
              AND a.photo_url <> ''
              AND m.deleted_at IS NULL
            GROUP BY a.id, a.name, a.original_name, a.photo_url
            ORDER BY RAND()
            LIMIT ?
            """;

    private static final String STAR_CATEGORY_ACTORS_SQL = """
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
                      AND m2.deleted_at IS NULL
                      AND m2.media_type = ?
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
              AND m.deleted_at IS NULL
              AND m.media_type = ?
            GROUP BY a.id, a.name, a.original_name, a.photo_url
            ORDER BY RAND()
            LIMIT ?
            """;

    private static final String POPULAR_SONGS_SQL = """
            SELECT
                id,
                title,
                original_title,
                poster_url,
                YEAR(release_date) AS release_year,
                album_name
            FROM movies
            WHERE media_type = 'MUSIC'
              AND deleted_at IS NULL
              AND poster_url IS NOT NULL
              AND poster_url <> ''
            ORDER BY RAND()
            LIMIT ?
            """;

    private static final String SONG_ARTISTS_SQL = """
            SELECT
                ma.movie_id,
                a.id,
                a.name,
                a.original_name
            FROM movie_actors ma
            JOIN actors a ON a.id = ma.actor_id
            WHERE ma.movie_id IN (%s)
              AND a.deleted_at IS NULL
            ORDER BY ma.movie_id ASC, ma.billing_order ASC, ma.id ASC
            """;

    private static final String POPULAR_MEDIA_SQL = """
            SELECT
                id,
                title,
                original_title,
                poster_url,
                YEAR(release_date) AS release_year,
                media_type
            FROM movies
            WHERE media_type = ?
              AND deleted_at IS NULL
              AND poster_url IS NOT NULL
              AND poster_url <> ''
            ORDER BY RAND()
            LIMIT ?
            """;

    private static final String POPULAR_GENRES_SQL = """
            WITH ranked_genres AS (
                SELECT g.id, g.name
                FROM movie_genres g
                JOIN movie_genre_relations r ON r.genre_id = g.id
                JOIN movies m ON m.id = r.movie_id
                WHERE g.deleted_at IS NULL
                  AND m.media_type = 'MOVIE'
                  AND m.deleted_at IS NULL
                  AND m.poster_url IS NOT NULL
                  AND m.poster_url <> ''
                GROUP BY g.id, g.name
                ORDER BY COUNT(DISTINCT r.movie_id) DESC, g.id ASC
                LIMIT ?
            )
            SELECT id, name
            FROM ranked_genres
            ORDER BY RAND()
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
            JOIN movie_genres g ON g.id = r.genre_id
            WHERE r.genre_id = ?
              AND g.deleted_at IS NULL
              AND m.media_type = 'MOVIE'
              AND m.deleted_at IS NULL
              AND m.poster_url IS NOT NULL
              AND m.poster_url <> ''
            ORDER BY RAND()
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
                    findPopularSongs(connection),
                    findMediaCards(connection, "MOVIE", POPULAR_MOVIE_LIMIT),
                    findMediaCards(connection, "TV_SERIES", POPULAR_TV_SERIES_LIMIT),
                    findMediaCards(connection, "VARIETY", POPULAR_VARIETY_LIMIT),
                    findStarCategories(connection),
                    findGenreCategories(connection)
            );
        } catch (SQLException exception) {
            throw new IllegalStateException("查询首页内容失败", exception);
        }
    }

    private List<HomeDiscovery.PopularActor> findPopularActors(Connection connection) throws SQLException {
        Map<Long, HomeDiscovery.PopularActor> actors = new LinkedHashMap<>();
        try (PreparedStatement statement = connection.prepareStatement(PREFERRED_POPULAR_ACTORS_SQL)) {
            statement.setInt(1, PREFERRED_POPULAR_ACTOR_LIMIT);
            readPopularActors(statement, actors, POPULAR_ACTOR_LIMIT);
        }

        try (PreparedStatement statement = connection.prepareStatement(POPULAR_ACTORS_SQL)) {
            statement.setInt(1, POPULAR_ACTOR_CANDIDATE_LIMIT);
            readPopularActors(statement, actors, POPULAR_ACTOR_LIMIT);
        }

        return List.copyOf(actors.values());
    }

    private void readPopularActors(
            PreparedStatement statement,
            Map<Long, HomeDiscovery.PopularActor> actors,
            int limit
    ) throws SQLException {
        try (ResultSet resultSet = statement.executeQuery()) {
            while (actors.size() < limit && resultSet.next()) {
                long id = resultSet.getLong("id");
                String name = resultSet.getString("name");
                actors.putIfAbsent(id, new HomeDiscovery.PopularActor(
                        id,
                        EntitySlug.actor(id, name, resultSet.getString("original_name")),
                        name,
                        resultSet.getString("photo_url"),
                        resultSet.getString("known_for"),
                        resultSet.getInt("movie_count")
                ));
            }
        }
    }

    private List<HomeDiscovery.SongCard> findPopularSongs(Connection connection) throws SQLException {
        List<SongRow> songs = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(POPULAR_SONGS_SQL)) {
            statement.setInt(1, POPULAR_SONG_LIMIT);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    songs.add(new SongRow(
                            resultSet.getLong("id"),
                            resultSet.getString("title"),
                            resultSet.getString("original_title"),
                            resultSet.getString("poster_url"),
                            resultSet.getObject("release_year", Integer.class),
                            resultSet.getString("album_name")
                    ));
                }
            }
        }

        if (songs.isEmpty()) {
            return List.of();
        }

        Map<Long, List<HomeDiscovery.SongArtist>> artistsBySong = findSongArtists(
                connection,
                songs.stream().map(SongRow::id).toList()
        );
        return songs.stream()
                .map(song -> new HomeDiscovery.SongCard(
                        song.id(),
                        EntitySlug.movie(song.id(), song.title(), song.originalTitle()),
                        song.title(),
                        song.posterUrl(),
                        song.releaseYear(),
                        song.albumName(),
                        artistsBySong.getOrDefault(song.id(), List.of())
                ))
                .toList();
    }

    private Map<Long, List<HomeDiscovery.SongArtist>> findSongArtists(
            Connection connection,
            List<Long> songIds
    ) throws SQLException {
        String placeholders = String.join(", ", Collections.nCopies(songIds.size(), "?"));
        String sql = SONG_ARTISTS_SQL.formatted(placeholders);
        Map<Long, List<HomeDiscovery.SongArtist>> artistsBySong = new HashMap<>();

        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            for (int index = 0; index < songIds.size(); index++) {
                statement.setLong(index + 1, songIds.get(index));
            }
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    long songId = resultSet.getLong("movie_id");
                    long artistId = resultSet.getLong("id");
                    String name = resultSet.getString("name");
                    artistsBySong.computeIfAbsent(songId, ignored -> new ArrayList<>())
                            .add(new HomeDiscovery.SongArtist(
                                    artistId,
                                    EntitySlug.actor(
                                            artistId,
                                            name,
                                            resultSet.getString("original_name")
                                    ),
                                    name
                            ));
                }
            }
        }

        Map<Long, List<HomeDiscovery.SongArtist>> immutableArtists = new HashMap<>();
        artistsBySong.forEach((songId, artists) ->
                immutableArtists.put(songId, List.copyOf(artists))
        );
        return immutableArtists;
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

    private List<HomeDiscovery.StarCategory> findStarCategories(Connection connection) throws SQLException {
        List<HomeDiscovery.StarCategory> categories = new ArrayList<>(3);
        addStarCategory(connection, categories, "singers", "华语歌手", "MUSIC");
        addStarCategory(connection, categories, "actors", "人气演员", "MOVIE");
        addStarCategory(connection, categories, "variety", "综艺明星", "VARIETY");
        return List.copyOf(categories);
    }

    private void addStarCategory(
            Connection connection,
            List<HomeDiscovery.StarCategory> categories,
            String key,
            String title,
            String mediaType
    ) throws SQLException {
        List<HomeDiscovery.PopularActor> items = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(STAR_CATEGORY_ACTORS_SQL)) {
            statement.setString(1, mediaType);
            statement.setString(2, mediaType);
            statement.setInt(3, STAR_CATEGORY_LIMIT);
            Map<Long, HomeDiscovery.PopularActor> uniqueItems = new LinkedHashMap<>();
            readPopularActors(statement, uniqueItems, STAR_CATEGORY_LIMIT);
            items.addAll(uniqueItems.values());
        }
        if (!items.isEmpty()) {
            categories.add(new HomeDiscovery.StarCategory(key, title, List.copyOf(items)));
        }
    }

    private List<HomeDiscovery.Category> findGenreCategories(Connection connection) throws SQLException {
        record GenreRow(long id, String name) {
        }

        List<GenreRow> genres = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(POPULAR_GENRES_SQL)) {
            statement.setInt(1, POPULAR_GENRE_POOL_LIMIT);
            statement.setInt(2, CATEGORY_LIMIT);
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

    private record SongRow(
            long id,
            String title,
            String originalTitle,
            String posterUrl,
            Integer releaseYear,
            String albumName
    ) {
    }
}
