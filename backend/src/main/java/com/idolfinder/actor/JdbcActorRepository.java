package com.idolfinder.actor;

import com.idolfinder.catalog.EntitySlug;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;

public final class JdbcActorRepository implements ActorRepository {
    private static final String ACTOR_DETAIL_SQL = """
            SELECT
                a.id,
                a.name,
                a.original_name,
                a.photo_url,
                a.gender,
                DATE_FORMAT(a.birth_date, '%Y-%m-%d') AS birth_date,
                DATE_FORMAT(a.death_date, '%Y-%m-%d') AS death_date,
                a.country_region,
                a.occupations,
                a.biography,
                (
                    SELECT m2.title
                    FROM movie_actors ma2
                    JOIN movies m2 ON m2.id = ma2.movie_id
                    WHERE ma2.actor_id = a.id
                      AND m2.deleted_at IS NULL
                    ORDER BY ma2.is_representative DESC, ma2.billing_order ASC, m2.id ASC
                    LIMIT 1
                ) AS known_for
            FROM actors a
            WHERE a.id = ?
              AND a.deleted_at IS NULL
            """;

    private static final String ACTOR_MOVIES_SQL = """
            SELECT
                m.id,
                m.title,
                m.original_title,
                m.poster_url,
                YEAR(m.release_date) AS release_year,
                m.media_type,
                ma.is_representative,
                ma.billing_order,
                GROUP_CONCAT(DISTINCT c.name ORDER BY c.name SEPARATOR ' / ') AS character_name
            FROM movie_actors ma
            JOIN movies m ON m.id = ma.movie_id
            LEFT JOIN actor_characters ac
              ON ac.movie_id = ma.movie_id
             AND ac.actor_id = ma.actor_id
            LEFT JOIN movie_characters mc
              ON mc.movie_id = ac.movie_id
             AND mc.character_id = ac.character_id
            LEFT JOIN characters c
              ON c.id = mc.character_id
             AND c.deleted_at IS NULL
            WHERE ma.actor_id = ?
              AND m.deleted_at IS NULL
            GROUP BY
                m.id,
                m.title,
                m.original_title,
                m.poster_url,
                m.release_date,
                m.media_type,
                ma.id,
                ma.is_representative,
                ma.billing_order
            ORDER BY ma.is_representative DESC, ma.billing_order ASC, m.release_date DESC, m.id ASC
            """;

    private final DataSource dataSource;

    public JdbcActorRepository(DataSource dataSource) {
        this.dataSource = dataSource;
    }

    @Override
    public Optional<ActorDetail> findActorDetail(long id) {
        try (Connection connection = dataSource.getConnection()) {
            ActorRow actor = findActorRow(connection, id);
            if (actor == null) {
                return Optional.empty();
            }
            List<ActorDetail.Movie> movies = findMovies(connection, id);
            return Optional.of(new ActorDetail(
                    actor.id(),
                    EntitySlug.actor(actor.id(), actor.name(), actor.originalName()),
                    actor.name(),
                    actor.originalName(),
                    actor.photoUrl(),
                    actor.gender(),
                    actor.birthDate(),
                    actor.deathDate(),
                    actor.countryRegion(),
                    splitOccupations(actor.occupations()),
                    actor.biography(),
                    actor.knownFor(),
                    movies.size(),
                    movies
            ));
        } catch (SQLException exception) {
            throw new IllegalStateException("查询演员详情失败", exception);
        }
    }

    private ActorRow findActorRow(Connection connection, long id) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(ACTOR_DETAIL_SQL)) {
            statement.setLong(1, id);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (!resultSet.next()) {
                    return null;
                }
                return new ActorRow(
                        resultSet.getLong("id"),
                        resultSet.getString("name"),
                        resultSet.getString("original_name"),
                        resultSet.getString("photo_url"),
                        resultSet.getString("gender"),
                        resultSet.getString("birth_date"),
                        resultSet.getString("death_date"),
                        resultSet.getString("country_region"),
                        resultSet.getString("occupations"),
                        resultSet.getString("biography"),
                        resultSet.getString("known_for")
                );
            }
        }
    }

    private List<ActorDetail.Movie> findMovies(Connection connection, long actorId) throws SQLException {
        List<ActorDetail.Movie> movies = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(ACTOR_MOVIES_SQL)) {
            statement.setLong(1, actorId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    long movieId = resultSet.getLong("id");
                    String title = resultSet.getString("title");
                    String originalTitle = resultSet.getString("original_title");
                    movies.add(new ActorDetail.Movie(
                            movieId,
                            EntitySlug.movie(movieId, title, originalTitle),
                            title,
                            originalTitle,
                            resultSet.getString("poster_url"),
                            resultSet.getObject("release_year", Integer.class),
                            resultSet.getString("media_type"),
                            resultSet.getBoolean("is_representative"),
                            resultSet.getInt("billing_order"),
                            normalizeNullable(resultSet.getString("character_name"))
                    ));
                }
            }
        }
        return List.copyOf(movies);
    }

    private static List<String> splitOccupations(String value) {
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

    private record ActorRow(
            long id,
            String name,
            String originalName,
            String photoUrl,
            String gender,
            String birthDate,
            String deathDate,
            String countryRegion,
            String occupations,
            String biography,
            String knownFor
    ) {
    }
}
