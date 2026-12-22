package com.idolfinder.search;

import com.idolfinder.catalog.EntitySlug;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.Normalizer;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

public final class JdbcSearchRepository implements SearchRepository {
    private static final String SEARCH_CTE = """
            WITH input AS (
                SELECT LOWER(?) AS needle, ? AS scope
            ),
            candidates AS (
                SELECT
                    m.media_type AS type,
                    m.id AS entity_id,
                    m.title AS title,
                    m.original_title AS original_title,
                    m.poster_url AS image_url,
                    YEAR(m.release_date) AS release_year,
                    CAST(NULL AS CHAR(255)) AS subtitle,
                    m.album_name AS album_name,
                    CAST(NULL AS UNSIGNED) AS movie_id,
                    CAST(NULL AS CHAR(255)) AS movie_title,
                    CAST(NULL AS CHAR(255)) AS movie_original_title,
                    CAST(NULL AS UNSIGNED) AS actor_id,
                    CAST(NULL AS CHAR(255)) AS actor_name,
                    CAST(NULL AS CHAR(255)) AS actor_original_name,
                    CAST(NULL AS CHAR(255)) AS character_name,
                    (
                        (
                            m.original_title IS NOT NULL
                            AND LOCATE(i.needle, LOWER(m.original_title)) > 0
                        )
                        OR (
                            m.album_name IS NOT NULL
                            AND LOCATE(i.needle, LOWER(m.album_name)) > 0
                        )
                        OR EXISTS (
                            SELECT 1
                            FROM movie_aliases mal
                            WHERE mal.movie_id = m.id
                              AND LOCATE(i.needle, LOWER(mal.alias)) > 0
                        )
                        OR EXISTS (
                            SELECT 1
                            FROM movie_actors msa
                            JOIN actors sa ON sa.id = msa.actor_id
                            WHERE msa.movie_id = m.id
                              AND sa.deleted_at IS NULL
                              AND (
                                  LOCATE(i.needle, LOWER(sa.name)) > 0
                                  OR (
                                      sa.original_name IS NOT NULL
                                      AND LOCATE(i.needle, LOWER(sa.original_name)) > 0
                                  )
                                  OR EXISTS (
                                      SELECT 1
                                      FROM actor_aliases saa
                                      WHERE saa.actor_id = sa.id
                                        AND LOCATE(i.needle, LOWER(saa.alias)) > 0
                                  )
                              )
                        )
                    ) AS auxiliary_match
                FROM movies m
                CROSS JOIN input i
                WHERE m.deleted_at IS NULL
                  AND (i.scope = 'ALL' OR i.scope = m.media_type)
                UNION ALL
                SELECT
                    'ACTOR' AS type,
                    a.id AS entity_id,
                    a.name AS title,
                    a.original_name AS original_title,
                    a.photo_url AS image_url,
                    CAST(NULL AS SIGNED) AS release_year,
                    (
                        SELECT m2.title
                        FROM movie_actors ma2
                        JOIN movies m2 ON m2.id = ma2.movie_id
                        WHERE ma2.actor_id = a.id
                          AND m2.deleted_at IS NULL
                        ORDER BY
                            ma2.is_representative DESC,
                            ma2.billing_order ASC,
                            m2.id ASC
                        LIMIT 1
                    ) AS subtitle,
                    CAST(NULL AS CHAR(255)) AS album_name,
                    CAST(NULL AS UNSIGNED) AS movie_id,
                    CAST(NULL AS CHAR(255)) AS movie_title,
                    CAST(NULL AS CHAR(255)) AS movie_original_title,
                    CAST(NULL AS UNSIGNED) AS actor_id,
                    CAST(NULL AS CHAR(255)) AS actor_name,
                    CAST(NULL AS CHAR(255)) AS actor_original_name,
                    CAST(NULL AS CHAR(255)) AS character_name,
                    (
                        (
                            a.original_name IS NOT NULL
                            AND LOCATE(i.needle, LOWER(a.original_name)) > 0
                        )
                        OR EXISTS (
                            SELECT 1
                            FROM actor_aliases aal
                            WHERE aal.actor_id = a.id
                              AND LOCATE(i.needle, LOWER(aal.alias)) > 0
                        )
                    ) AS auxiliary_match
                FROM actors a
                CROSS JOIN input i
                WHERE a.deleted_at IS NULL
                  AND i.scope IN ('ALL', 'ACTOR')
                UNION ALL
                SELECT
                    'CHARACTER' AS type,
                    c.id AS entity_id,
                    c.name AS title,
                    CAST(NULL AS CHAR(255)) AS original_title,
                    m.poster_url AS image_url,
                    YEAR(m.release_date) AS release_year,
                    CAST(NULL AS CHAR(255)) AS subtitle,
                    CAST(NULL AS CHAR(255)) AS album_name,
                    m.id AS movie_id,
                    m.title AS movie_title,
                    m.original_title AS movie_original_title,
                    actor_link.actor_id AS actor_id,
                    actor_link.actor_name AS actor_name,
                    actor_link.actor_original_name AS actor_original_name,
                    c.name AS character_name,
                    EXISTS (
                        SELECT 1
                        FROM character_aliases cal
                        WHERE cal.character_id = c.id
                          AND LOCATE(i.needle, LOWER(cal.alias)) > 0
                    ) AS auxiliary_match
                FROM characters c
                CROSS JOIN input i
                JOIN movie_characters mc ON mc.character_id = c.id
                JOIN movies m ON m.id = mc.movie_id
                LEFT JOIN (
                    SELECT
                        ac.movie_id,
                        ac.character_id,
                        a.id AS actor_id,
                        a.name AS actor_name,
                        a.original_name AS actor_original_name
                    FROM actor_characters ac
                    JOIN actors a
                      ON a.id = ac.actor_id
                     AND a.deleted_at IS NULL
                ) actor_link
                  ON actor_link.movie_id = mc.movie_id
                 AND actor_link.character_id = mc.character_id
                WHERE c.deleted_at IS NULL
                  AND m.deleted_at IS NULL
                  AND i.scope IN ('ALL', 'CHARACTER')
            )
            """;

    private static final String SEARCH_COUNT_SQL = SEARCH_CTE + """
            SELECT COUNT(*) AS total
            FROM candidates c
            CROSS JOIN input i
            WHERE LOWER(c.title) = i.needle
               OR LOCATE(i.needle, LOWER(c.title)) > 0
               OR c.auxiliary_match = 1
            """;

    private static final String SEARCH_PAGE_SQL = SEARCH_CTE + """
            SELECT
                c.type,
                c.entity_id,
                c.title,
                c.original_title,
                c.image_url,
                c.release_year,
                c.subtitle,
                c.album_name,
                c.movie_id,
                c.movie_title,
                c.movie_original_title,
                c.actor_id,
                c.actor_name,
                c.actor_original_name,
                c.character_name
            FROM candidates c
            CROSS JOIN input i
            WHERE LOWER(c.title) = i.needle
               OR LOCATE(i.needle, LOWER(c.title)) > 0
               OR c.auxiliary_match = 1
            ORDER BY
                CASE
                    WHEN LOWER(c.title) = i.needle THEN 0
                    WHEN c.original_title IS NOT NULL
                         AND LOWER(c.original_title) = i.needle THEN 0
                    WHEN LOCATE(i.needle, LOWER(c.title)) = 1 THEN 1
                    WHEN c.original_title IS NOT NULL
                         AND LOCATE(i.needle, LOWER(c.original_title)) = 1 THEN 1
                    WHEN LOCATE(i.needle, LOWER(c.title)) > 0 THEN 2
                    WHEN c.original_title IS NOT NULL
                         AND LOCATE(i.needle, LOWER(c.original_title)) > 0 THEN 2
                    ELSE 3
                END ASC,
                c.type ASC,
                c.entity_id ASC,
                c.movie_id ASC,
                c.actor_id ASC
            LIMIT ? OFFSET ?
            """;

    private static final String MUSIC_ARTISTS_SQL = """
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

    private final DataSource dataSource;

    public JdbcSearchRepository(DataSource dataSource) {
        this.dataSource = dataSource;
    }

    @Override
    public SearchResponse search(String query, SearchScope scope, int page, int pageSize) {
        String searchQuery = query == null
                ? ""
                : Normalizer.normalize(query, Normalizer.Form.NFKC).strip();
        if (searchQuery.isEmpty() || page < 1 || pageSize < 1) {
            return new SearchResponse(searchQuery, page, pageSize, 0, 0, List.of());
        }

        SearchScope effectiveScope = scope == null ? SearchScope.ALL : scope;
        try (Connection connection = dataSource.getConnection()) {
            long total = countMatches(connection, searchQuery, effectiveScope);
            if (total == 0) {
                return new SearchResponse(searchQuery, page, pageSize, 0, 0, List.of());
            }

            List<SearchRow> rows = findPage(connection, searchQuery, effectiveScope, page, pageSize);
            if (rows.isEmpty()) {
                return new SearchResponse(
                        searchQuery,
                        page,
                        pageSize,
                        total,
                        totalPages(total, pageSize),
                        List.of()
                );
            }

            Set<Long> musicIds = new LinkedHashSet<>();
            for (SearchRow row : rows) {
                if ("MUSIC".equals(row.type())) {
                    musicIds.add(row.entityId());
                }
            }
            Map<Long, List<SearchArtist>> artistsBySong = findMusicArtists(connection, musicIds);
            List<SearchItem> items = rows.stream()
                    .map(row -> toSearchItem(row, artistsBySong))
                    .toList();
            return new SearchResponse(
                    searchQuery,
                    page,
                    pageSize,
                    total,
                    totalPages(total, pageSize),
                    items
            );
        } catch (SQLException exception) {
            throw new IllegalStateException("搜索目录失败", exception);
        }
    }

    private long countMatches(
            Connection connection,
            String query,
            SearchScope scope
    ) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(SEARCH_COUNT_SQL)) {
            statement.setString(1, query);
            statement.setString(2, scope.name());
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? resultSet.getLong("total") : 0;
            }
        }
    }

    private List<SearchRow> findPage(
            Connection connection,
            String query,
            SearchScope scope,
            int page,
            int pageSize
    ) throws SQLException {
        long offset = (long) (page - 1) * pageSize;
        try (PreparedStatement statement = connection.prepareStatement(SEARCH_PAGE_SQL)) {
            statement.setString(1, query);
            statement.setString(2, scope.name());
            statement.setInt(3, pageSize);
            statement.setLong(4, offset);
            List<SearchRow> rows = new ArrayList<>(pageSize);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    rows.add(new SearchRow(
                            resultSet.getString("type"),
                            resultSet.getLong("entity_id"),
                            resultSet.getString("title"),
                            resultSet.getString("original_title"),
                            resultSet.getString("image_url"),
                            resultSet.getObject("release_year", Integer.class),
                            resultSet.getString("subtitle"),
                            resultSet.getString("album_name"),
                            resultSet.getObject("movie_id", Long.class),
                            resultSet.getString("movie_title"),
                            resultSet.getString("movie_original_title"),
                            resultSet.getObject("actor_id", Long.class),
                            resultSet.getString("actor_name"),
                            resultSet.getString("actor_original_name"),
                            resultSet.getString("character_name")
                    ));
                }
            }
            return List.copyOf(rows);
        }
    }

    private Map<Long, List<SearchArtist>> findMusicArtists(
            Connection connection,
            Set<Long> musicIds
    ) throws SQLException {
        if (musicIds.isEmpty()) {
            return Map.of();
        }

        String placeholders = String.join(", ", Collections.nCopies(musicIds.size(), "?"));
        String sql = MUSIC_ARTISTS_SQL.formatted(placeholders);
        Map<Long, List<SearchArtist>> artistsBySong = new HashMap<>();
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            int parameterIndex = 1;
            for (long musicId : musicIds) {
                statement.setLong(parameterIndex++, musicId);
            }
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    long movieId = resultSet.getLong("movie_id");
                    long artistId = resultSet.getLong("id");
                    String name = resultSet.getString("name");
                    artistsBySong.computeIfAbsent(movieId, ignored -> new ArrayList<>())
                            .add(new SearchArtist(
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

        Map<Long, List<SearchArtist>> immutableArtists = new HashMap<>();
        artistsBySong.forEach((movieId, artists) ->
                immutableArtists.put(movieId, List.copyOf(artists))
        );
        return immutableArtists;
    }

    private static SearchItem toSearchItem(
            SearchRow row,
            Map<Long, List<SearchArtist>> artistsBySong
    ) {
        if ("ACTOR".equals(row.type())) {
            return new SearchItem(
                    "ACTOR",
                    row.entityId(),
                    EntitySlug.actor(row.entityId(), row.title(), row.originalTitle()),
                    row.title(),
                    row.originalTitle(),
                    row.imageUrl(),
                    null,
                    row.subtitle(),
                    null,
                    List.of(),
                    null,
                    null,
                    null,
                    null,
                    null,
                    null,
                    null
            );
        }

        if ("CHARACTER".equals(row.type())) {
            String movieSlug = EntitySlug.movie(
                    row.movieId(),
                    row.movieTitle(),
                    row.movieOriginalTitle()
            );
            String actorSlug = row.actorId() == null
                    ? null
                    : EntitySlug.actor(row.actorId(), row.actorName(), row.actorOriginalName());
            return new SearchItem(
                    "CHARACTER",
                    row.entityId(),
                    movieSlug,
                    row.title(),
                    null,
                    row.imageUrl(),
                    row.releaseYear(),
                    null,
                    null,
                    List.of(),
                    row.movieId(),
                    movieSlug,
                    row.movieTitle(),
                    row.actorId(),
                    actorSlug,
                    row.actorName(),
                    row.characterName()
            );
        }

        List<SearchArtist> artists = "MUSIC".equals(row.type())
                ? artistsBySong.getOrDefault(row.entityId(), List.of())
                : List.of();
        return new SearchItem(
                row.type(),
                row.entityId(),
                EntitySlug.movie(row.entityId(), row.title(), row.originalTitle()),
                row.title(),
                row.originalTitle(),
                row.imageUrl(),
                row.releaseYear(),
                row.subtitle(),
                row.albumName(),
                artists,
                null,
                null,
                null,
                null,
                null,
                null,
                null
        );
    }

    private static int totalPages(long total, int pageSize) {
        if (total <= 0) {
            return 0;
        }
        return (int) ((total + pageSize - 1) / pageSize);
    }

    private record SearchRow(
            String type,
            long entityId,
            String title,
            String originalTitle,
            String imageUrl,
            Integer releaseYear,
            String subtitle,
            String albumName,
            Long movieId,
            String movieTitle,
            String movieOriginalTitle,
            Long actorId,
            String actorName,
            String actorOriginalName,
            String characterName
    ) {
    }
}
