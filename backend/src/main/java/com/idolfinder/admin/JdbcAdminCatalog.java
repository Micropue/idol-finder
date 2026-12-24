package com.idolfinder.admin;

import com.idolfinder.admin.AdminCatalog.Actor;
import com.idolfinder.admin.AdminCatalog.ActorFilter;
import com.idolfinder.admin.AdminCatalog.ActorInput;
import com.idolfinder.admin.AdminCatalog.ActorSummary;
import com.idolfinder.admin.AdminCatalog.ActorWorkLink;
import com.idolfinder.admin.AdminCatalog.AdminMeta;
import com.idolfinder.admin.AdminCatalog.AdminOverview;
import com.idolfinder.admin.AdminCatalog.AdminPage;
import com.idolfinder.admin.AdminCatalog.Alias;
import com.idolfinder.admin.AdminCatalog.CastInput;
import com.idolfinder.admin.AdminCatalog.CastMember;
import com.idolfinder.admin.AdminCatalog.Character;
import com.idolfinder.admin.AdminCatalog.CharacterFilter;
import com.idolfinder.admin.AdminCatalog.CharacterAppearance;
import com.idolfinder.admin.AdminCatalog.CharacterInput;
import com.idolfinder.admin.AdminCatalog.CharacterSummary;
import com.idolfinder.admin.AdminCatalog.FeaturedItem;
import com.idolfinder.admin.AdminCatalog.FilterOptions;
import com.idolfinder.admin.AdminCatalog.Genre;
import com.idolfinder.admin.AdminCatalog.GenreFilter;
import com.idolfinder.admin.AdminCatalog.IdName;
import com.idolfinder.admin.AdminCatalog.LogItem;
import com.idolfinder.admin.AdminCatalog.LogFilter;
import com.idolfinder.admin.AdminCatalog.Provider;
import com.idolfinder.admin.AdminCatalog.RatingInput;
import com.idolfinder.admin.AdminCatalog.ViewingSourceInput;
import com.idolfinder.admin.AdminCatalog.Work;
import com.idolfinder.admin.AdminCatalog.WorkFilter;
import com.idolfinder.admin.AdminCatalog.WorkInput;
import com.idolfinder.admin.AdminCatalog.WorkSummary;
import com.idolfinder.catalog.ViewingSource;
import com.idolfinder.catalog.WatchProviderCatalog;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.text.Collator;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.Set;

public final class JdbcAdminCatalog implements AdminCatalog {
    private static final Logger LOGGER = LoggerFactory.getLogger(JdbcAdminCatalog.class);
    private static final int MAX_PAGE_SIZE = 50;
    private static final int FEATURED_SIZE = 5;
    private static final String UPDATED_AT_FORMAT = "%Y-%m-%d %H:%i:%s";
    private static final List<String> WORK_SORTS = List.of(
            "updated_desc",
            "updated_asc",
            "release_desc",
            "release_asc",
            "title_asc",
            "title_desc",
            "cast_desc",
            "source_desc"
    );
    private static final List<String> ACTOR_SORTS = List.of(
            "updated_desc",
            "updated_asc",
            "name_asc",
            "name_desc",
            "work_count_desc",
            "work_count_asc"
    );
    private static final List<String> CHARACTER_SORTS = List.of(
            "updated_desc",
            "updated_asc",
            "name_asc",
            "name_desc",
            "movie_count_desc",
            "actor_count_desc"
    );
    private static final List<String> GENRE_SORTS = List.of(
            "name_asc",
            "name_desc",
            "movie_count_desc",
            "movie_count_asc",
            "updated_desc"
    );
    private static final List<String> LOG_SORTS = List.of(
            "created_desc",
            "created_asc"
    );
    private static final Set<String> WORK_ASSETS = Set.of(
            "HAS_POSTER",
            "MISSING_POSTER",
            "HAS_BACKDROP",
            "MISSING_BACKDROP"
    );

    private final DataSource dataSource;

    public JdbcAdminCatalog(DataSource dataSource) {
        this.dataSource = dataSource;
    }

    @Override
    public AdminMeta meta() {
        try (Connection connection = dataSource.getConnection()) {
            List<Provider> providers = WatchProviderCatalog.all().stream()
                    .map(provider -> new Provider(
                            provider.key(),
                            provider.name(),
                            provider.hosts().stream().sorted().toList()
                    ))
                    .toList();
            return new AdminMeta(
                    AdminInputValidator.MEDIA_TYPES,
                    AdminInputValidator.ALIAS_TYPES,
                    AdminInputValidator.RESOURCE_TYPES,
                    AdminInputValidator.GENDERS,
                    providers,
                    readIdNames(
                            connection,
                            "SELECT id, name FROM movie_genres "
                                    + "WHERE deleted_at IS NULL ORDER BY name ASC, id ASC"
                    )
            );
        } catch (SQLException exception) {
            throw databaseFailure("读取后台元数据失败", exception);
        }
    }

    @Override
    public AdminOverview overview() {
        try (Connection connection = dataSource.getConnection()) {
            long movies = 0;
            long tvSeries = 0;
            long varietyShows = 0;
            long songs = 0;
            long otherWorks = 0;
            long missingPoster = 0;
            long missingBackdrop = 0;

            try (PreparedStatement statement = connection.prepareStatement("""
                    SELECT
                        SUM(media_type = 'MOVIE') AS movies,
                        SUM(media_type = 'TV_SERIES') AS tv_series,
                        SUM(media_type = 'VARIETY') AS variety_shows,
                        SUM(media_type = 'MUSIC') AS songs,
                        SUM(media_type NOT IN ('MOVIE', 'TV_SERIES', 'VARIETY', 'MUSIC')) AS other_works,
                        SUM(poster_url IS NULL OR poster_url = '') AS missing_poster,
                        SUM(backdrop_url IS NULL OR backdrop_url = '') AS missing_backdrop
                    FROM movies
                    WHERE deleted_at IS NULL
                    """);
                 ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    movies = resultSet.getLong("movies");
                    tvSeries = resultSet.getLong("tv_series");
                    varietyShows = resultSet.getLong("variety_shows");
                    songs = resultSet.getLong("songs");
                    otherWorks = resultSet.getLong("other_works");
                    missingPoster = resultSet.getLong("missing_poster");
                    missingBackdrop = resultSet.getLong("missing_backdrop");
                }
            }

            long actors = scalarLong(
                    connection,
                    "SELECT COUNT(*) FROM actors WHERE deleted_at IS NULL"
            );
            long characters = scalarLong(
                    connection,
                    "SELECT COUNT(*) FROM characters WHERE deleted_at IS NULL"
            );
            long genres = scalarLong(
                    connection,
                    "SELECT COUNT(*) FROM movie_genres WHERE deleted_at IS NULL"
            );
            long sources = scalarLong(
                    connection,
                    """
                    SELECT COUNT(*)
                    FROM viewing_sources vs
                    JOIN movies m ON m.id = vs.movie_id
                    WHERE vs.deleted_at IS NULL
                      AND m.deleted_at IS NULL
                    """
            );
            long featured = scalarLong(
                    connection,
                    """
                    SELECT COUNT(*)
                    FROM home_featured_movies hm
                    JOIN movies m ON m.id = hm.movie_id
                    WHERE m.deleted_at IS NULL
                    """
            );
            AdminPage<LogItem> recent = findLogs(
                    connection,
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "created_desc",
                    1,
                    8
            );
            return new AdminOverview(
                    movies,
                    tvSeries,
                    varietyShows,
                    songs,
                    otherWorks,
                    actors,
                    characters,
                    genres,
                    sources,
                    featured,
                    missingPoster,
                    missingBackdrop,
                    recent.items()
            );
        } catch (SQLException exception) {
            throw databaseFailure("读取后台概览失败", exception);
        }
    }

    @Override
    public AdminPage<WorkSummary> listWorks(
            WorkFilter filter,
            int page,
            int pageSize
    ) {
        AdminInputValidator.validatePage(page, pageSize, MAX_PAGE_SIZE);
        String normalizedQuery = AdminInputValidator.normalizeQuery(filter.query());
        String normalizedStatus = AdminInputValidator.normalizeStatus(filter.status());
        String normalizedMediaType = AdminInputValidator.normalizeFilterText(
                filter.mediaType(),
                16,
                "作品类型筛选"
        ).toUpperCase(Locale.ROOT);
        if (!normalizedMediaType.isEmpty()
                && !AdminInputValidator.MEDIA_TYPES.contains(normalizedMediaType)) {
            throw AdminException.badRequest("作品类型筛选无效");
        }
        String normalizedAsset = AdminInputValidator.normalizeFilterText(
                filter.asset(),
                32,
                "素材筛选"
        ).toUpperCase(Locale.ROOT);
        if (!normalizedAsset.isEmpty() && !WORK_ASSETS.contains(normalizedAsset)) {
            throw AdminException.badRequest("素材筛选无效");
        }
        String normalizedProvider = "";
        String providerInput = AdminInputValidator.normalizeFilterText(
                filter.provider(),
                32,
                "观看渠道筛选"
        ).toUpperCase(Locale.ROOT);
        if (!providerInput.isEmpty()) {
            WatchProviderCatalog.Provider provider = WatchProviderCatalog.find(providerInput)
                    .orElseThrow(() -> AdminException.badRequest("观看渠道筛选无效"));
            normalizedProvider = provider.key();
        }
        String orderBy = workOrderBy(filter.sort());

        StringBuilder where = new StringBuilder(" WHERE 1 = 1");
        List<Object> parameters = new ArrayList<>();
        appendStatusFilter(where, parameters, normalizedStatus, "m.deleted_at");
        if (!normalizedMediaType.isEmpty()) {
            where.append(" AND m.media_type = ?");
            parameters.add(normalizedMediaType);
        }
        if (filter.hasBackdrop()) {
            where.append(" AND m.backdrop_url IS NOT NULL AND TRIM(m.backdrop_url) <> ''");
        }
        if ("HAS_POSTER".equals(normalizedAsset)) {
            where.append(" AND m.poster_url IS NOT NULL AND TRIM(m.poster_url) <> ''");
        } else if ("MISSING_POSTER".equals(normalizedAsset)) {
            where.append(" AND (m.poster_url IS NULL OR TRIM(m.poster_url) = '')");
        } else if ("HAS_BACKDROP".equals(normalizedAsset)) {
            where.append(" AND m.backdrop_url IS NOT NULL AND TRIM(m.backdrop_url) <> ''");
        } else if ("MISSING_BACKDROP".equals(normalizedAsset)) {
            where.append(" AND (m.backdrop_url IS NULL OR TRIM(m.backdrop_url) = '')");
        }
        if (filter.featured() != null) {
            where.append(
                    filter.featured()
                            ? " AND EXISTS (SELECT 1 FROM home_featured_movies hm"
                              + " WHERE hm.movie_id = m.id)"
                            : " AND NOT EXISTS (SELECT 1 FROM home_featured_movies hm"
                              + " WHERE hm.movie_id = m.id)"
            );
        }
        if (filter.genreId() != null) {
            where.append("""
                     AND EXISTS (
                         SELECT 1
                         FROM movie_genre_relations mgr
                         WHERE mgr.movie_id = m.id
                           AND mgr.genre_id = ?
                     )
                    """);
            parameters.add(filter.genreId());
        }
        if (filter.actorId() != null) {
            where.append("""
                     AND EXISTS (
                         SELECT 1
                         FROM movie_actors mfa
                         JOIN actors fa ON fa.id = mfa.actor_id
                         WHERE mfa.movie_id = m.id
                           AND mfa.actor_id = ?
                           AND fa.deleted_at IS NULL
                     )
                    """);
            parameters.add(filter.actorId());
        }
        if (!normalizedProvider.isEmpty()) {
            where.append("""
                     AND EXISTS (
                         SELECT 1
                         FROM viewing_sources fvs
                         WHERE fvs.movie_id = m.id
                           AND fvs.platform_code = ?
                           AND fvs.deleted_at IS NULL
                     )
                    """);
            parameters.add(normalizedProvider);
        }
        if (filter.yearFrom() != null) {
            where.append(" AND YEAR(m.release_date) >= ?");
            parameters.add(filter.yearFrom());
        }
        if (filter.yearTo() != null) {
            where.append(" AND YEAR(m.release_date) <= ?");
            parameters.add(filter.yearTo());
        }
        if (!normalizedQuery.isEmpty()) {
            where.append("""
                     AND (
                         LOCATE(
                             LOWER(?),
                             LOWER(CONCAT_WS(' ', m.title, COALESCE(m.original_title, '')))
                         ) > 0
                         OR EXISTS (
                             SELECT 1
                             FROM movie_aliases fma
                             WHERE fma.movie_id = m.id
                               AND LOCATE(LOWER(?), LOWER(fma.alias)) > 0
                         )
                     )
                    """);
            parameters.add(normalizedQuery);
            parameters.add(normalizedQuery);
        }

        try (Connection connection = dataSource.getConnection()) {
            long total = count(
                    connection,
                    "SELECT COUNT(*) FROM movies m" + where,
                    parameters
            );
            List<WorkSummary> items = new ArrayList<>();
            String sql = """
                    SELECT
                        m.id,
                        m.title,
                        m.original_title,
                        m.media_type,
                        m.poster_url,
                        m.backdrop_url,
                        DATE_FORMAT(m.release_date, '%%Y-%%m-%%d') AS release_date,
                        YEAR(m.release_date) AS release_year,
                        (
                            SELECT COUNT(*)
                            FROM movie_actors ma
                            JOIN actors a ON a.id = ma.actor_id
                            WHERE ma.movie_id = m.id
                              AND a.deleted_at IS NULL
                        ) AS cast_count,
                        (
                            SELECT COUNT(*)
                            FROM viewing_sources vs
                            WHERE vs.movie_id = m.id
                              AND vs.deleted_at IS NULL
                        ) AS source_count,
                        EXISTS (
                            SELECT 1
                            FROM home_featured_movies hm
                            WHERE hm.movie_id = m.id
                        ) AS featured,
                        m.deleted_at IS NOT NULL AS deleted,
                        DATE_FORMAT(m.updated_at, '%s') AS updated_at
                    FROM movies m
                    %s
                    ORDER BY %s
                    LIMIT ? OFFSET ?
                    """.formatted(UPDATED_AT_FORMAT, where, orderBy);

            try (PreparedStatement statement = connection.prepareStatement(sql)) {
                int parameterIndex = bindParameters(statement, parameters, 1);
                statement.setInt(parameterIndex++, pageSize);
                statement.setLong(parameterIndex, (long) (page - 1) * pageSize);
                try (ResultSet resultSet = statement.executeQuery()) {
                    while (resultSet.next()) {
                        items.add(new WorkSummary(
                                resultSet.getLong("id"),
                                resultSet.getString("title"),
                                resultSet.getString("original_title"),
                                resultSet.getString("media_type"),
                                resultSet.getString("poster_url"),
                                resultSet.getString("backdrop_url"),
                                resultSet.getString("release_date"),
                                resultSet.getObject("release_year", Integer.class),
                                resultSet.getInt("cast_count"),
                                resultSet.getInt("source_count"),
                                resultSet.getBoolean("featured"),
                                resultSet.getBoolean("deleted"),
                                resultSet.getString("updated_at")
                        ));
                    }
                }
            }
            return page(items, page, pageSize, total);
        } catch (SQLException exception) {
            throw databaseFailure("读取作品列表失败", exception);
        }
    }

    @Override
    public Optional<Work> findWork(long id) {
        try (Connection connection = dataSource.getConnection()) {
            return findWork(connection, id);
        } catch (SQLException exception) {
            throw databaseFailure("读取作品详情失败", exception);
        }
    }

    @Override
    public Work createWork(AdminUser operator, String ipAddress, WorkInput input) {
        WorkInput normalized = AdminInputValidator.normalizeWork(input);
        long id;
        try (Connection connection = dataSource.getConnection()) {
            id = inTransaction(connection, () -> {
                validateWorkReferences(connection, normalized);
                long movieId = insertWork(connection, normalized);
                syncWorkChildren(connection, movieId, normalized);
                insertAudit(
                        connection,
                        operator,
                        "CREATE",
                        "WORK",
                        movieId,
                        "新建作品：" + normalized.title(),
                        ipAddress
                );
                return movieId;
            });
        } catch (SQLException exception) {
            throw databaseFailure("新建作品失败", exception);
        }
        return findWork(id).orElseThrow(() -> AdminException.notFound("作品不存在"));
    }

    @Override
    public Work updateWork(
            AdminUser operator,
            String ipAddress,
            long id,
            WorkInput input
    ) {
        WorkInput normalized = AdminInputValidator.normalizeWork(input);
        try (Connection connection = dataSource.getConnection()) {
            inTransaction(connection, () -> {
                Set<Long> featuredMovieIds = lockFeaturedMovieIds(connection);
                Boolean deleted = lockMovieDeleted(connection, id);
                if (deleted == null) {
                    throw AdminException.notFound("作品不存在");
                }
                if (deleted) {
                    throw AdminException.conflict("已删除作品请先恢复再编辑");
                }
                if (featuredMovieIds.contains(id)
                        && normalized.backdropUrl() == null) {
                    throw AdminException.conflict(
                            "首页精选作品必须保留横版背景图，请先更换轮播作品"
                    );
                }
                if (featuredMovieIds.contains(id)
                        && !"MOVIE".equals(normalized.mediaType())) {
                    throw AdminException.conflict(
                            "首页精选作品必须保留电影类型，请先更换轮播作品"
                    );
                }
                validateWorkReferences(connection, normalized);
                updateWorkRow(connection, id, normalized);
                syncWorkChildren(connection, id, normalized);
                touchMovie(connection, id);
                insertAudit(
                        connection,
                        operator,
                        "UPDATE",
                        "WORK",
                        id,
                        "更新作品：" + normalized.title(),
                        ipAddress
                );
                return null;
            });
        } catch (SQLException exception) {
            throw databaseFailure("更新作品失败", exception);
        }
        return findWork(id).orElseThrow(() -> AdminException.notFound("作品不存在"));
    }

    @Override
    public boolean deleteWork(AdminUser operator, String ipAddress, long id) {
        try (Connection connection = dataSource.getConnection()) {
            return inTransaction(connection, () -> {
                Set<Long> featuredMovieIds = lockFeaturedMovieIds(connection);
                Boolean deleted = lockMovieDeleted(connection, id);
                if (deleted == null) {
                    throw AdminException.notFound("作品不存在");
                }
                if (deleted) {
                    return true;
                }
                if (featuredMovieIds.contains(id)) {
                    throw AdminException.conflict("请先从首页精选轮播中移除该作品");
                }
                executeUpdate(
                        connection,
                        "UPDATE movies SET deleted_at = CURRENT_TIMESTAMP(3) WHERE id = ?",
                        id
                );
                insertAudit(
                        connection,
                        operator,
                        "DELETE",
                        "WORK",
                        id,
                        "删除作品 #" + id,
                        ipAddress
                );
                return true;
            });
        } catch (SQLException exception) {
            throw databaseFailure("删除作品失败", exception);
        }
    }

    @Override
    public boolean restoreWork(AdminUser operator, String ipAddress, long id) {
        try (Connection connection = dataSource.getConnection()) {
            return inTransaction(connection, () -> {
                Boolean deleted = lockMovieDeleted(connection, id);
                if (deleted == null) {
                    throw AdminException.notFound("作品不存在");
                }
                if (!deleted) {
                    return true;
                }
                executeUpdate(
                        connection,
                        "UPDATE movies SET deleted_at = NULL WHERE id = ?",
                        id
                );
                insertAudit(
                        connection,
                        operator,
                        "RESTORE",
                        "WORK",
                        id,
                        "恢复作品 #" + id,
                        ipAddress
                );
                return true;
            });
        } catch (SQLException exception) {
            throw databaseFailure("恢复作品失败", exception);
        }
    }

    @Override
    public AdminPage<ActorSummary> listActors(
            ActorFilter filter,
            int page,
            int pageSize
    ) {
        AdminInputValidator.validatePage(page, pageSize, MAX_PAGE_SIZE);
        String normalizedQuery = AdminInputValidator.normalizeQuery(filter.query());
        String normalizedStatus = AdminInputValidator.normalizeStatus(filter.status());
        String normalizedOccupation = AdminInputValidator.normalizeFilterText(
                filter.occupation(),
                120,
                "职业筛选"
        );
        String normalizedCountry = AdminInputValidator.normalizeFilterText(
                filter.countryRegion(),
                100,
                "地区筛选"
        );
        String normalizedGender = AdminInputValidator.normalizeGenderFilter(filter.gender());
        String orderBy = actorOrderBy(filter.sort());

        StringBuilder where = new StringBuilder(" WHERE 1 = 1");
        List<Object> parameters = new ArrayList<>();
        appendStatusFilter(where, parameters, normalizedStatus, "a.deleted_at");
        if (!normalizedOccupation.isEmpty()) {
            where.append("""
                     AND LOCATE(
                         CONCAT('、', ?, '、'),
                         CONCAT('、', COALESCE(a.occupations, ''), '、')
                     ) > 0
                    """);
            parameters.add(normalizedOccupation);
        }
        if (!normalizedCountry.isEmpty()) {
            where.append("""
                     AND LOCATE(
                         CONCAT('、', ?, '、'),
                         CONCAT('、', COALESCE(a.country_region, ''), '、')
                     ) > 0
                    """);
            parameters.add(normalizedCountry);
        }
        if ("UNSPECIFIED".equals(normalizedGender)) {
            where.append(" AND (a.gender IS NULL OR TRIM(a.gender) = '')");
        } else if (!normalizedGender.isEmpty()) {
            where.append(" AND a.gender = ?");
            parameters.add(normalizedGender);
        }
        if (filter.hasPhoto() != null) {
            where.append(
                    filter.hasPhoto()
                            ? " AND a.photo_url IS NOT NULL AND TRIM(a.photo_url) <> ''"
                            : " AND (a.photo_url IS NULL OR TRIM(a.photo_url) = '')"
            );
        }
        if (!normalizedQuery.isEmpty()) {
            where.append("""
                     AND (
                         LOCATE(
                             LOWER(?),
                             LOWER(CONCAT_WS(
                                 ' ',
                                 a.name,
                                 COALESCE(a.original_name, ''),
                                 COALESCE(a.occupations, '')
                             ))
                         ) > 0
                         OR EXISTS (
                             SELECT 1
                             FROM actor_aliases faa
                             WHERE faa.actor_id = a.id
                               AND LOCATE(LOWER(?), LOWER(faa.alias)) > 0
                         )
                     )
                    """);
            parameters.add(normalizedQuery);
            parameters.add(normalizedQuery);
        }

        try (Connection connection = dataSource.getConnection()) {
            long total = count(
                    connection,
                    "SELECT COUNT(*) FROM actors a" + where,
                    parameters
            );
            String sql = """
                    SELECT
                        a.id,
                        a.name,
                        a.original_name,
                        a.photo_url,
                        a.country_region,
                        a.occupations,
                        (
                            SELECT COUNT(*)
                            FROM movie_actors ma
                            JOIN movies m ON m.id = ma.movie_id
                            WHERE ma.actor_id = a.id
                              AND m.deleted_at IS NULL
                        ) AS work_count,
                        a.deleted_at IS NOT NULL AS deleted,
                        DATE_FORMAT(a.updated_at, '%s') AS updated_at
                    FROM actors a
                    %s
                    ORDER BY %s
                    LIMIT ? OFFSET ?
                    """.formatted(UPDATED_AT_FORMAT, where, orderBy);
            List<ActorSummary> items = new ArrayList<>();
            try (PreparedStatement statement = connection.prepareStatement(sql)) {
                int index = bindParameters(statement, parameters, 1);
                statement.setInt(index++, pageSize);
                statement.setLong(index, (long) (page - 1) * pageSize);
                try (ResultSet resultSet = statement.executeQuery()) {
                    while (resultSet.next()) {
                        items.add(new ActorSummary(
                                resultSet.getLong("id"),
                                resultSet.getString("name"),
                                resultSet.getString("original_name"),
                                resultSet.getString("photo_url"),
                                resultSet.getString("country_region"),
                                AdminInputValidator.splitNames(resultSet.getString("occupations")),
                                resultSet.getInt("work_count"),
                                resultSet.getBoolean("deleted"),
                                resultSet.getString("updated_at")
                        ));
                    }
                }
            }
            return page(items, page, pageSize, total);
        } catch (SQLException exception) {
            throw databaseFailure("读取演员列表失败", exception);
        }
    }

    @Override
    public Optional<Actor> findActor(long id) {
        try (Connection connection = dataSource.getConnection()) {
            return findActor(connection, id);
        } catch (SQLException exception) {
            throw databaseFailure("读取演员详情失败", exception);
        }
    }

    @Override
    public Actor createActor(AdminUser operator, String ipAddress, ActorInput input) {
        ActorInput normalized = AdminInputValidator.normalizeActor(input);
        long id;
        try (Connection connection = dataSource.getConnection()) {
            id = inTransaction(connection, () -> {
                validateActorReferences(connection, normalized);
                long actorId;
                try (PreparedStatement statement = connection.prepareStatement("""
                        INSERT INTO actors (
                            name, original_name, photo_url, gender, birth_date,
                            country_region, occupations, biography
                        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                        """, Statement.RETURN_GENERATED_KEYS)) {
                    bindActor(statement, normalized);
                    statement.executeUpdate();
                    actorId = generatedId(statement);
                }
                syncActorAliases(connection, actorId, normalized.aliases());
                syncActorWorks(connection, actorId, normalized.works());
                insertAudit(
                        connection,
                        operator,
                        "CREATE",
                        "ACTOR",
                        actorId,
                        "新建演员：" + normalized.name(),
                        ipAddress
                );
                return actorId;
            });
        } catch (SQLException exception) {
            throw databaseFailure("新建演员失败", exception);
        }
        return findActor(id).orElseThrow(() -> AdminException.notFound("演员不存在"));
    }

    @Override
    public Actor updateActor(
            AdminUser operator,
            String ipAddress,
            long id,
            ActorInput input
    ) {
        ActorInput normalized = AdminInputValidator.normalizeActor(input);
        try (Connection connection = dataSource.getConnection()) {
            inTransaction(connection, () -> {
                Boolean deleted = lockActorDeleted(connection, id);
                if (deleted == null) {
                    throw AdminException.notFound("演员不存在");
                }
                if (deleted) {
                    throw AdminException.conflict("已删除演员请先恢复再编辑");
                }
                validateActorReferences(connection, normalized);
                try (PreparedStatement statement = connection.prepareStatement("""
                        UPDATE actors
                        SET name = ?, original_name = ?, photo_url = ?, gender = ?,
                            birth_date = ?, country_region = ?, occupations = ?, biography = ?
                        WHERE id = ?
                        """)) {
                    bindActor(statement, normalized);
                    statement.setLong(9, id);
                    statement.executeUpdate();
                }
                syncActorAliases(connection, id, normalized.aliases());
                syncActorWorks(connection, id, normalized.works());
                insertAudit(
                        connection,
                        operator,
                        "UPDATE",
                        "ACTOR",
                        id,
                        "更新演员：" + normalized.name(),
                        ipAddress
                );
                return null;
            });
        } catch (SQLException exception) {
            throw databaseFailure("更新演员失败", exception);
        }
        return findActor(id).orElseThrow(() -> AdminException.notFound("演员不存在"));
    }

    @Override
    public boolean deleteActor(AdminUser operator, String ipAddress, long id) {
        return setActorDeleted(operator, ipAddress, id, true);
    }

    @Override
    public boolean restoreActor(AdminUser operator, String ipAddress, long id) {
        return setActorDeleted(operator, ipAddress, id, false);
    }

    private boolean setActorDeleted(
            AdminUser operator,
            String ipAddress,
            long id,
            boolean deleted
    ) {
        try (Connection connection = dataSource.getConnection()) {
            return inTransaction(connection, () -> {
                Boolean current = lockActorDeleted(connection, id);
                if (current == null) {
                    throw AdminException.notFound("演员不存在");
                }
                if (current == deleted) {
                    return true;
                }
                executeUpdate(
                        connection,
                        deleted
                                ? "UPDATE actors SET deleted_at = CURRENT_TIMESTAMP(3) WHERE id = ?"
                                : "UPDATE actors SET deleted_at = NULL WHERE id = ?",
                        id
                );
                insertAudit(
                        connection,
                        operator,
                        deleted ? "DELETE" : "RESTORE",
                        "ACTOR",
                        id,
                        (deleted ? "删除演员 #" : "恢复演员 #") + id,
                        ipAddress
                );
                return true;
            });
        } catch (SQLException exception) {
            throw databaseFailure(deleted ? "删除演员失败" : "恢复演员失败", exception);
        }
    }

    @Override
    public AdminPage<CharacterSummary> listCharacters(
            CharacterFilter filter,
            int page,
            int pageSize
    ) {
        AdminInputValidator.validatePage(page, pageSize, MAX_PAGE_SIZE);
        String normalizedQuery = AdminInputValidator.normalizeQuery(filter.query());
        String normalizedStatus = AdminInputValidator.normalizeStatus(filter.status());
        String orderBy = characterOrderBy(filter.sort());

        StringBuilder where = new StringBuilder(" WHERE 1 = 1");
        List<Object> parameters = new ArrayList<>();
        appendStatusFilter(where, parameters, normalizedStatus, "c.deleted_at");
        if (filter.movieId() != null) {
            where.append("""
                     AND EXISTS (
                         SELECT 1
                         FROM movie_characters fmc
                         JOIN movies fm ON fm.id = fmc.movie_id
                         WHERE fmc.character_id = c.id
                           AND fmc.movie_id = ?
                           AND fm.deleted_at IS NULL
                     )
                    """);
            parameters.add(filter.movieId());
        }
        if (filter.actorId() != null) {
            where.append("""
                     AND EXISTS (
                         SELECT 1
                         FROM actor_characters fac
                         JOIN actors fa ON fa.id = fac.actor_id
                         JOIN movies fm ON fm.id = fac.movie_id
                         WHERE fac.character_id = c.id
                           AND fac.actor_id = ?
                           AND fa.deleted_at IS NULL
                           AND fm.deleted_at IS NULL
                     )
                    """);
            parameters.add(filter.actorId());
        }
        if (filter.hasImage() != null) {
            where.append(
                    filter.hasImage()
                            ? " AND c.image_url IS NOT NULL AND TRIM(c.image_url) <> ''"
                            : " AND (c.image_url IS NULL OR TRIM(c.image_url) = '')"
            );
        }
        if (!normalizedQuery.isEmpty()) {
            where.append("""
                     AND (
                         LOCATE(
                             LOWER(?),
                             LOWER(CONCAT_WS(' ', c.name, COALESCE(c.description, '')))
                         ) > 0
                         OR EXISTS (
                             SELECT 1
                             FROM character_aliases fca
                             WHERE fca.character_id = c.id
                               AND LOCATE(LOWER(?), LOWER(fca.alias)) > 0
                         )
                     )
                    """);
            parameters.add(normalizedQuery);
            parameters.add(normalizedQuery);
        }

        try (Connection connection = dataSource.getConnection()) {
            long total = count(
                    connection,
                    "SELECT COUNT(*) FROM characters c" + where,
                    parameters
            );
            String sql = """
                    SELECT
                        c.id,
                        c.name,
                        c.image_url,
                        c.description,
                        (
                            SELECT COUNT(DISTINCT mc.movie_id)
                            FROM movie_characters mc
                            JOIN movies m ON m.id = mc.movie_id
                            WHERE mc.character_id = c.id
                              AND m.deleted_at IS NULL
                        ) AS movie_count,
                        (
                            SELECT COUNT(DISTINCT ac.actor_id)
                            FROM actor_characters ac
                            JOIN actors a ON a.id = ac.actor_id
                            JOIN movies m ON m.id = ac.movie_id
                            WHERE ac.character_id = c.id
                              AND a.deleted_at IS NULL
                              AND m.deleted_at IS NULL
                        ) AS actor_count,
                        c.deleted_at IS NOT NULL AS deleted,
                        DATE_FORMAT(c.updated_at, '%s') AS updated_at
                    FROM characters c
                    %s
                    ORDER BY %s
                    LIMIT ? OFFSET ?
                    """.formatted(UPDATED_AT_FORMAT, where, orderBy);
            List<CharacterSummary> items = new ArrayList<>();
            try (PreparedStatement statement = connection.prepareStatement(sql)) {
                int index = bindParameters(statement, parameters, 1);
                statement.setInt(index++, pageSize);
                statement.setLong(index, (long) (page - 1) * pageSize);
                try (ResultSet resultSet = statement.executeQuery()) {
                    while (resultSet.next()) {
                        items.add(new CharacterSummary(
                                resultSet.getLong("id"),
                                resultSet.getString("name"),
                                resultSet.getString("image_url"),
                                resultSet.getString("description"),
                                resultSet.getInt("movie_count"),
                                resultSet.getInt("actor_count"),
                                resultSet.getBoolean("deleted"),
                                resultSet.getString("updated_at")
                        ));
                    }
                }
            }
            return page(items, page, pageSize, total);
        } catch (SQLException exception) {
            throw databaseFailure("读取角色列表失败", exception);
        }
    }

    @Override
    public Optional<Character> findCharacter(long id) {
        try (Connection connection = dataSource.getConnection()) {
            return findCharacter(connection, id);
        } catch (SQLException exception) {
            throw databaseFailure("读取角色详情失败", exception);
        }
    }

    @Override
    public Character createCharacter(
            AdminUser operator,
            String ipAddress,
            CharacterInput input
    ) {
        CharacterInput normalized = AdminInputValidator.normalizeCharacter(input);
        long id;
        try (Connection connection = dataSource.getConnection()) {
            id = inTransaction(connection, () -> {
                long characterId;
                try (PreparedStatement statement = connection.prepareStatement("""
                        INSERT INTO characters (name, image_url, description)
                        VALUES (?, ?, ?)
                        """, Statement.RETURN_GENERATED_KEYS)) {
                    bindCharacter(statement, normalized);
                    statement.executeUpdate();
                    characterId = generatedId(statement);
                }
                syncCharacterAliases(connection, characterId, normalized.aliases());
                insertAudit(
                        connection,
                        operator,
                        "CREATE",
                        "CHARACTER",
                        characterId,
                        "新建角色：" + normalized.name(),
                        ipAddress
                );
                return characterId;
            });
        } catch (SQLException exception) {
            throw databaseFailure("新建角色失败", exception);
        }
        return findCharacter(id).orElseThrow(() -> AdminException.notFound("角色不存在"));
    }

    @Override
    public Character updateCharacter(
            AdminUser operator,
            String ipAddress,
            long id,
            CharacterInput input
    ) {
        CharacterInput normalized = AdminInputValidator.normalizeCharacter(input);
        try (Connection connection = dataSource.getConnection()) {
            inTransaction(connection, () -> {
                Boolean deleted = lockCharacterDeleted(connection, id);
                if (deleted == null) {
                    throw AdminException.notFound("角色不存在");
                }
                if (deleted) {
                    throw AdminException.conflict("已删除角色请先恢复再编辑");
                }
                try (PreparedStatement statement = connection.prepareStatement("""
                        UPDATE characters
                        SET name = ?, image_url = ?, description = ?
                        WHERE id = ?
                        """)) {
                    bindCharacter(statement, normalized);
                    statement.setLong(4, id);
                    statement.executeUpdate();
                }
                syncCharacterAliases(connection, id, normalized.aliases());
                insertAudit(
                        connection,
                        operator,
                        "UPDATE",
                        "CHARACTER",
                        id,
                        "更新角色：" + normalized.name(),
                        ipAddress
                );
                return null;
            });
        } catch (SQLException exception) {
            throw databaseFailure("更新角色失败", exception);
        }
        return findCharacter(id).orElseThrow(() -> AdminException.notFound("角色不存在"));
    }

    @Override
    public boolean deleteCharacter(AdminUser operator, String ipAddress, long id) {
        return setCharacterDeleted(operator, ipAddress, id, true);
    }

    @Override
    public boolean restoreCharacter(AdminUser operator, String ipAddress, long id) {
        return setCharacterDeleted(operator, ipAddress, id, false);
    }

    private boolean setCharacterDeleted(
            AdminUser operator,
            String ipAddress,
            long id,
            boolean deleted
    ) {
        try (Connection connection = dataSource.getConnection()) {
            return inTransaction(connection, () -> {
                Boolean current = lockCharacterDeleted(connection, id);
                if (current == null) {
                    throw AdminException.notFound("角色不存在");
                }
                if (current == deleted) {
                    return true;
                }
                executeUpdate(
                        connection,
                        deleted
                                ? "UPDATE characters SET deleted_at = CURRENT_TIMESTAMP(3) WHERE id = ?"
                                : "UPDATE characters SET deleted_at = NULL WHERE id = ?",
                        id
                );
                insertAudit(
                        connection,
                        operator,
                        deleted ? "DELETE" : "RESTORE",
                        "CHARACTER",
                        id,
                        (deleted ? "删除角色 #" : "恢复角色 #") + id,
                        ipAddress
                );
                return true;
            });
        } catch (SQLException exception) {
            throw databaseFailure(deleted ? "删除角色失败" : "恢复角色失败", exception);
        }
    }

    @Override
    public AdminPage<Genre> listGenres(
            GenreFilter filter,
            int page,
            int pageSize
    ) {
        AdminInputValidator.validatePage(page, pageSize, MAX_PAGE_SIZE);
        String normalizedQuery = AdminInputValidator.normalizeQuery(filter.query());
        String normalizedStatus = AdminInputValidator.normalizeStatus(filter.status());
        String orderBy = genreOrderBy(filter.sort());

        StringBuilder where = new StringBuilder(" WHERE 1 = 1");
        List<Object> parameters = new ArrayList<>();
        appendStatusFilter(where, parameters, normalizedStatus, "g.deleted_at");
        if (filter.hasMovies() != null) {
            where.append(
                    filter.hasMovies()
                            ? """
                              AND EXISTS (
                                  SELECT 1
                                  FROM movie_genre_relations r
                                  JOIN movies m ON m.id = r.movie_id
                                  WHERE r.genre_id = g.id
                                    AND m.deleted_at IS NULL
                              )
                              """
                            : """
                              AND NOT EXISTS (
                                  SELECT 1
                                  FROM movie_genre_relations r
                                  JOIN movies m ON m.id = r.movie_id
                                  WHERE r.genre_id = g.id
                                    AND m.deleted_at IS NULL
                              )
                              """
            );
        }
        if (!normalizedQuery.isEmpty()) {
            where.append(" AND LOCATE(LOWER(?), LOWER(g.name)) > 0");
            parameters.add(normalizedQuery);
        }

        try (Connection connection = dataSource.getConnection()) {
            long total = count(
                    connection,
                    "SELECT COUNT(*) FROM movie_genres g" + where,
                    parameters
            );
            String sql = """
                    SELECT
                        g.id,
                        g.name,
                        (
                            SELECT COUNT(DISTINCT r.movie_id)
                            FROM movie_genre_relations r
                            JOIN movies m ON m.id = r.movie_id
                            WHERE r.genre_id = g.id
                              AND m.deleted_at IS NULL
                        ) AS movie_count,
                        g.deleted_at IS NOT NULL AS deleted,
                        DATE_FORMAT(g.updated_at, '%s') AS updated_at
                    FROM movie_genres g
                    %s
                    ORDER BY %s
                    LIMIT ? OFFSET ?
                    """.formatted(UPDATED_AT_FORMAT, where, orderBy);
            List<Genre> items = new ArrayList<>();
            try (PreparedStatement statement = connection.prepareStatement(sql)) {
                int index = bindParameters(statement, parameters, 1);
                statement.setInt(index++, pageSize);
                statement.setLong(index, (long) (page - 1) * pageSize);
                try (ResultSet resultSet = statement.executeQuery()) {
                    while (resultSet.next()) {
                        items.add(new Genre(
                                resultSet.getLong("id"),
                                resultSet.getString("name"),
                                resultSet.getInt("movie_count"),
                                resultSet.getBoolean("deleted"),
                                resultSet.getString("updated_at")
                        ));
                    }
                }
            }
            return page(items, page, pageSize, total);
        } catch (SQLException exception) {
            throw databaseFailure("读取类型列表失败", exception);
        }
    }

    @Override
    public Genre createGenre(AdminUser operator, String ipAddress, String name) {
        String normalizedName = AdminInputValidator.normalizeGenreName(name);
        try (Connection connection = dataSource.getConnection()) {
            long id = inTransaction(connection, () -> {
                Long existingId = null;
                boolean existingDeleted = false;
                try (PreparedStatement statement = connection.prepareStatement("""
                        SELECT id, deleted_at IS NOT NULL AS deleted
                        FROM movie_genres
                        WHERE name = ?
                        LIMIT 1
                        FOR UPDATE
                        """)) {
                    statement.setString(1, normalizedName);
                    try (ResultSet resultSet = statement.executeQuery()) {
                        if (resultSet.next()) {
                            existingId = resultSet.getLong("id");
                            existingDeleted = resultSet.getBoolean("deleted");
                        }
                    }
                }
                long genreId;
                if (existingId != null) {
                    if (!existingDeleted) {
                        throw AdminException.conflict("该类型已存在");
                    }
                    genreId = existingId;
                    executeUpdate(
                            connection,
                            "UPDATE movie_genres SET name = ?, deleted_at = NULL WHERE id = ?",
                            normalizedName,
                            genreId
                    );
                } else {
                    try (PreparedStatement statement = connection.prepareStatement(
                            "INSERT INTO movie_genres (name) VALUES (?)",
                            Statement.RETURN_GENERATED_KEYS
                    )) {
                        statement.setString(1, normalizedName);
                        statement.executeUpdate();
                        genreId = generatedId(statement);
                    }
                }
                insertAudit(
                        connection,
                        operator,
                        existingId == null ? "CREATE" : "RESTORE",
                        "GENRE",
                        genreId,
                        "新增类型：" + normalizedName,
                        ipAddress
                );
                return genreId;
            });
            return findGenre(connection, id).orElseThrow();
        } catch (SQLException exception) {
            throw databaseFailure("新增类型失败", exception);
        }
    }

    @Override
    public Genre updateGenre(
            AdminUser operator,
            String ipAddress,
            long id,
            String name
    ) {
        String normalizedName = AdminInputValidator.normalizeGenreName(name);
        try (Connection connection = dataSource.getConnection()) {
            inTransaction(connection, () -> {
                Boolean deleted = lockGenreDeleted(connection, id);
                if (deleted == null) {
                    throw AdminException.notFound("类型不存在");
                }
                if (deleted) {
                    throw AdminException.conflict("已删除类型请先恢复再编辑");
                }
                if (scalarLong(
                        connection,
                        "SELECT COUNT(*) FROM movie_genres WHERE name = ? AND id <> ?",
                        normalizedName,
                        id
                ) > 0) {
                    throw AdminException.conflict("该类型名称已存在");
                }
                executeUpdate(
                        connection,
                        "UPDATE movie_genres SET name = ? WHERE id = ?",
                        normalizedName,
                        id
                );
                insertAudit(
                        connection,
                        operator,
                        "UPDATE",
                        "GENRE",
                        id,
                        "重命名类型为：" + normalizedName,
                        ipAddress
                );
                return null;
            });
            return findGenre(connection, id).orElseThrow();
        } catch (SQLException exception) {
            throw databaseFailure("更新类型失败", exception);
        }
    }

    @Override
    public boolean deleteGenre(AdminUser operator, String ipAddress, long id) {
        return setGenreDeleted(operator, ipAddress, id, true);
    }

    @Override
    public boolean restoreGenre(AdminUser operator, String ipAddress, long id) {
        return setGenreDeleted(operator, ipAddress, id, false);
    }

    private boolean setGenreDeleted(
            AdminUser operator,
            String ipAddress,
            long id,
            boolean deleted
    ) {
        try (Connection connection = dataSource.getConnection()) {
            return inTransaction(connection, () -> {
                Boolean current = lockGenreDeleted(connection, id);
                if (current == null) {
                    throw AdminException.notFound("类型不存在");
                }
                if (current == deleted) {
                    return true;
                }
                executeUpdate(
                        connection,
                        deleted
                                ? "UPDATE movie_genres SET deleted_at = CURRENT_TIMESTAMP(3) WHERE id = ?"
                                : "UPDATE movie_genres SET deleted_at = NULL WHERE id = ?",
                        id
                );
                insertAudit(
                        connection,
                        operator,
                        deleted ? "DELETE" : "RESTORE",
                        "GENRE",
                        id,
                        (deleted ? "停用类型 #" : "恢复类型 #") + id,
                        ipAddress
                );
                return true;
            });
        } catch (SQLException exception) {
            throw databaseFailure(deleted ? "停用类型失败" : "恢复类型失败", exception);
        }
    }

    @Override
    public List<FeaturedItem> featured() {
        try (Connection connection = dataSource.getConnection()) {
            return findFeatured(connection);
        } catch (SQLException exception) {
            throw databaseFailure("读取首页精选失败", exception);
        }
    }

    @Override
    public List<FeaturedItem> updateFeatured(
            AdminUser operator,
            String ipAddress,
            List<Long> movieIds
    ) {
        List<Long> ids = movieIds == null ? List.of() : movieIds;
        if (ids.size() != FEATURED_SIZE
                || ids.stream().anyMatch(id -> id == null || id <= 0)
                || new LinkedHashSet<>(ids).size() != FEATURED_SIZE) {
            throw AdminException.badRequest("首页精选必须包含 5 部不重复作品");
        }
        try (Connection connection = dataSource.getConnection()) {
            inTransaction(connection, () -> {
                lockFeaturedMovieIds(connection);
                Set<Long> eligibleMovieIds = lockEligibleFeaturedMovies(connection, ids);
                if (eligibleMovieIds.size() != FEATURED_SIZE) {
                    throw AdminException.badRequest(
                            "首页精选只能选择拥有横版背景图的电影"
                    );
                }
                executeUpdate(connection, "DELETE FROM home_featured_movies");
                try (PreparedStatement statement = connection.prepareStatement("""
                        INSERT INTO home_featured_movies (movie_id, sort_order)
                        VALUES (?, ?)
                        """)) {
                    for (int index = 0; index < ids.size(); index++) {
                        statement.setLong(1, ids.get(index));
                        statement.setInt(2, index);
                        statement.addBatch();
                    }
                    statement.executeBatch();
                }
                insertAudit(
                        connection,
                        operator,
                        "UPDATE",
                        "HOME_FEATURED",
                        null,
                        "更新首页精选顺序：" + ids,
                        ipAddress
                );
                return null;
            });
            return findFeatured(connection);
        } catch (SQLException exception) {
            throw databaseFailure("更新首页精选失败", exception);
        }
    }

    @Override
    public AdminPage<LogItem> listLogs(
            LogFilter filter,
            int page,
            int pageSize
    ) {
        AdminInputValidator.validatePage(page, pageSize, MAX_PAGE_SIZE);
        String normalizedQuery = AdminInputValidator.normalizeQuery(filter.query());
        String normalizedAction = AdminInputValidator.normalizeFilterText(
                filter.action(),
                32,
                "操作类型筛选"
        ).toUpperCase(Locale.ROOT);
        if (!normalizedAction.isEmpty() && !normalizedAction.matches("[A-Z_]{1,32}")) {
            throw AdminException.badRequest("操作类型筛选无效");
        }
        String normalizedResult = AdminInputValidator.normalizeFilterText(
                filter.result(),
                16,
                "结果筛选"
        ).toUpperCase(Locale.ROOT);
        if (!normalizedResult.isEmpty()
                && !normalizedResult.equals("SUCCESS")
                && !normalizedResult.equals("FAILURE")) {
            throw AdminException.badRequest("结果筛选无效");
        }
        String normalizedOperator = AdminInputValidator.normalizeFilterText(
                filter.operator(),
                64,
                "操作人筛选"
        );
        String normalizedEntityType = AdminInputValidator.normalizeFilterText(
                filter.entityType(),
                32,
                "操作对象筛选"
        ).toUpperCase(Locale.ROOT);
        if (!normalizedEntityType.isEmpty()
                && !normalizedEntityType.matches("[A-Z_]{1,32}")) {
            throw AdminException.badRequest("操作对象筛选无效");
        }
        String normalizedDateFrom = AdminInputValidator.normalizeLogDate(
                filter.dateFrom(),
                "开始日期"
        );
        String normalizedDateTo = AdminInputValidator.normalizeLogDate(
                filter.dateTo(),
                "结束日期"
        );
        if (!normalizedDateFrom.isEmpty()
                && !normalizedDateTo.isEmpty()
                && normalizedDateFrom.compareTo(normalizedDateTo) > 0) {
            throw AdminException.badRequest("日期范围无效");
        }
        logOrderBy(filter.sort());
        try (Connection connection = dataSource.getConnection()) {
            return findLogs(
                    connection,
                    normalizedQuery,
                    normalizedAction,
                    normalizedResult,
                    normalizedOperator,
                    normalizedEntityType,
                    normalizedDateFrom,
                    normalizedDateTo,
                    filter.sort(),
                    page,
                    pageSize
            );
        } catch (SQLException exception) {
            throw databaseFailure("读取操作日志失败", exception);
        }
    }

    @Override
    public FilterOptions filterOptions() {
        try (Connection connection = dataSource.getConnection()) {
            List<String> occupations = readSplitFilterOptions(
                    connection,
                    """
                    SELECT DISTINCT occupations
                    FROM actors
                    WHERE deleted_at IS NULL
                      AND occupations IS NOT NULL
                      AND TRIM(occupations) <> ''
                    """
            );
            List<String> countries = readSplitFilterOptions(
                    connection,
                    """
                    SELECT DISTINCT country_region
                    FROM actors
                    WHERE deleted_at IS NULL
                      AND country_region IS NOT NULL
                      AND TRIM(country_region) <> ''
                    """
            );
            List<String> operators = readTextFilterOptions(
                    connection,
                    """
                    SELECT DISTINCT operator_username
                    FROM admin_logs
                    WHERE operator_username IS NOT NULL
                      AND operator_username <> ''
                    ORDER BY operator_username ASC
                    LIMIT 200
                    """
            );
            List<String> entityTypes = readTextFilterOptions(
                    connection,
                    """
                    SELECT DISTINCT entity_type
                    FROM admin_logs
                    WHERE entity_type IS NOT NULL
                      AND entity_type <> ''
                    ORDER BY entity_type ASC
                    LIMIT 200
                    """
            );
            return new FilterOptions(occupations, countries, operators, entityTypes);
        } catch (SQLException exception) {
            throw databaseFailure("读取筛选选项失败", exception);
        }
    }

    private AdminPage<LogItem> findLogs(
            Connection connection,
            String query,
            String action,
            String result,
            String operator,
            String entityType,
            String dateFrom,
            String dateTo,
            String sort,
            int page,
            int pageSize
    ) throws SQLException {
        String orderBy = logOrderBy(sort);
        StringBuilder where = new StringBuilder(" WHERE 1 = 1");
        List<Object> parameters = new ArrayList<>();
        if (!query.isEmpty()) {
            where.append("""
                     AND LOCATE(
                         LOWER(?),
                         LOWER(CONCAT_WS(
                             ' ',
                             operator_username,
                             action,
                             entity_type,
                             entity_id,
                             ip_address,
                             summary
                         ))
                     ) > 0
                    """);
            parameters.add(query);
        }
        if (!action.isEmpty()) {
            where.append(" AND action = ?");
            parameters.add(action);
        }
        if (!result.isEmpty()) {
            where.append(" AND result = ?");
            parameters.add(result);
        }
        if (!operator.isEmpty()) {
            where.append(" AND operator_username = ?");
            parameters.add(operator);
        }
        if (!entityType.isEmpty()) {
            where.append(" AND entity_type = ?");
            parameters.add(entityType);
        }
        if (!dateFrom.isEmpty()) {
            where.append(" AND created_at >= STR_TO_DATE(?, '%Y-%m-%d')");
            parameters.add(dateFrom);
        }
        if (!dateTo.isEmpty()) {
            where.append(
                    " AND created_at < DATE_ADD(STR_TO_DATE(?, '%Y-%m-%d'), INTERVAL 1 DAY)"
            );
            parameters.add(dateTo);
        }

        long total = count(
                connection,
                "SELECT COUNT(*) FROM admin_logs" + where,
                parameters
        );
        String sql = """
                SELECT
                    id,
                    operator_username,
                    action,
                    entity_type,
                    entity_id,
                    result,
                    summary,
                    ip_address,
                    DATE_FORMAT(created_at, '%s') AS created_at
                FROM admin_logs
                %s
                ORDER BY %s
                LIMIT ? OFFSET ?
                """.formatted(UPDATED_AT_FORMAT, where, orderBy);
        List<LogItem> items = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            int index = bindParameters(statement, parameters, 1);
            statement.setInt(index++, pageSize);
            statement.setLong(index, (long) (page - 1) * pageSize);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    items.add(mapLog(resultSet));
                }
            }
        }
        return page(items, page, pageSize, total);
    }

    private static String workOrderBy(String sort) {
        return switch (AdminInputValidator.normalizeSort(
                sort,
                WORK_SORTS,
                "updated_desc"
        )) {
            case "updated_asc" -> "m.updated_at ASC, m.id ASC";
            case "release_desc" ->
                    "(m.release_date IS NULL) ASC, m.release_date DESC, m.id DESC";
            case "release_asc" ->
                    "(m.release_date IS NULL) ASC, m.release_date ASC, m.id ASC";
            case "title_asc" -> "m.title ASC, m.id ASC";
            case "title_desc" -> "m.title DESC, m.id DESC";
            case "cast_desc" -> "cast_count DESC, m.id DESC";
            case "source_desc" -> "source_count DESC, m.id DESC";
            default -> "m.updated_at DESC, m.id DESC";
        };
    }

    private static String actorOrderBy(String sort) {
        return switch (AdminInputValidator.normalizeSort(
                sort,
                ACTOR_SORTS,
                "updated_desc"
        )) {
            case "updated_asc" -> "a.updated_at ASC, a.id ASC";
            case "name_asc" -> "a.name ASC, a.id ASC";
            case "name_desc" -> "a.name DESC, a.id DESC";
            case "work_count_desc" -> "work_count DESC, a.id DESC";
            case "work_count_asc" -> "work_count ASC, a.id ASC";
            default -> "a.updated_at DESC, a.id DESC";
        };
    }

    private static String characterOrderBy(String sort) {
        return switch (AdminInputValidator.normalizeSort(
                sort,
                CHARACTER_SORTS,
                "updated_desc"
        )) {
            case "updated_asc" -> "c.updated_at ASC, c.id ASC";
            case "name_asc" -> "c.name ASC, c.id ASC";
            case "name_desc" -> "c.name DESC, c.id DESC";
            case "movie_count_desc" -> "movie_count DESC, c.id DESC";
            case "actor_count_desc" -> "actor_count DESC, c.id DESC";
            default -> "c.updated_at DESC, c.id DESC";
        };
    }

    private static String genreOrderBy(String sort) {
        return switch (AdminInputValidator.normalizeSort(
                sort,
                GENRE_SORTS,
                "name_asc"
        )) {
            case "name_desc" -> "g.name DESC, g.id DESC";
            case "movie_count_desc" -> "movie_count DESC, g.id DESC";
            case "movie_count_asc" -> "movie_count ASC, g.id ASC";
            case "updated_desc" -> "g.updated_at DESC, g.id DESC";
            default -> "g.name ASC, g.id ASC";
        };
    }

    private static String logOrderBy(String sort) {
        return switch (AdminInputValidator.normalizeSort(
                sort,
                LOG_SORTS,
                "created_desc"
        )) {
            case "created_asc" -> "created_at ASC, id ASC";
            default -> "created_at DESC, id DESC";
        };
    }

    private Optional<Work> findWork(Connection connection, long id) throws SQLException {
        WorkRow row;
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT
                    id,
                    title,
                    original_title,
                    media_type,
                    poster_url,
                    backdrop_url,
                    logo_url,
                    synopsis,
                    DATE_FORMAT(release_date, '%%Y-%%m-%%d') AS release_date,
                    country_region,
                    language,
                    runtime_minutes,
                    duration_seconds,
                    album_name,
                    directors,
                    writers,
                    production_companies,
                    deleted_at IS NOT NULL AS deleted,
                    DATE_FORMAT(updated_at, '%s') AS updated_at
                FROM movies
                WHERE id = ?
                """.formatted(UPDATED_AT_FORMAT))) {
            statement.setLong(1, id);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (!resultSet.next()) {
                    return Optional.empty();
                }
                row = new WorkRow(
                        resultSet.getLong("id"),
                        resultSet.getString("title"),
                        resultSet.getString("original_title"),
                        resultSet.getString("media_type"),
                        resultSet.getString("poster_url"),
                        resultSet.getString("backdrop_url"),
                        resultSet.getString("logo_url"),
                        resultSet.getString("synopsis"),
                        resultSet.getString("release_date"),
                        resultSet.getString("country_region"),
                        resultSet.getString("language"),
                        resultSet.getObject("runtime_minutes", Integer.class),
                        resultSet.getObject("duration_seconds", Integer.class),
                        resultSet.getString("album_name"),
                        resultSet.getString("directors"),
                        resultSet.getString("writers"),
                        resultSet.getString("production_companies"),
                        resultSet.getBoolean("deleted"),
                        resultSet.getString("updated_at")
                );
            }
        }

        return Optional.of(new Work(
                row.id(),
                row.title(),
                row.originalTitle(),
                row.mediaType(),
                row.posterUrl(),
                row.backdropUrl(),
                row.logoUrl(),
                row.synopsis(),
                row.releaseDate(),
                row.countryRegion(),
                row.language(),
                row.runtimeMinutes(),
                row.durationSeconds(),
                row.albumName(),
                AdminInputValidator.splitNames(row.directors()),
                AdminInputValidator.splitNames(row.writers()),
                AdminInputValidator.splitNames(row.productionCompanies()),
                findWorkGenres(connection, id),
                findAliases(connection, "movie_aliases", "movie_id", id),
                findViewingSources(connection, id),
                findRatings(connection, id),
                findCast(connection, id),
                row.deleted(),
                row.updatedAt()
        ));
    }

    private List<Long> findWorkGenres(Connection connection, long movieId) throws SQLException {
        List<Long> ids = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT r.genre_id
                FROM movie_genre_relations r
                JOIN movie_genres g ON g.id = r.genre_id
                WHERE r.movie_id = ?
                  AND g.deleted_at IS NULL
                ORDER BY r.genre_id ASC
                """)) {
            statement.setLong(1, movieId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    ids.add(resultSet.getLong(1));
                }
            }
        }
        return List.copyOf(ids);
    }

    private List<Alias> findAliases(
            Connection connection,
            String table,
            String foreignKey,
            long entityId
    ) throws SQLException {
        String sql = "SELECT alias, alias_type FROM " + table
                + " WHERE " + foreignKey + " = ? ORDER BY id ASC";
        List<Alias> aliases = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, entityId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    aliases.add(new Alias(
                            resultSet.getString("alias"),
                            resultSet.getString("alias_type")
                    ));
                }
            }
        }
        return List.copyOf(aliases);
    }

    private List<ViewingSourceInput> findViewingSources(
            Connection connection,
            long movieId
    ) throws SQLException {
        List<ViewingSourceInput> sources = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT platform_code, watch_url, resource_type, region
                FROM viewing_sources
                WHERE movie_id = ?
                  AND deleted_at IS NULL
                ORDER BY id ASC
                """)) {
            statement.setLong(1, movieId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    sources.add(new ViewingSourceInput(
                            resultSet.getString("platform_code"),
                            resultSet.getString("watch_url"),
                            resultSet.getString("resource_type"),
                            resultSet.getString("region")
                    ));
                }
            }
        }
        return List.copyOf(sources);
    }

    private List<RatingInput> findRatings(Connection connection, long movieId)
            throws SQLException {
        List<RatingInput> ratings = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT
                    source_name,
                    score,
                    max_score,
                    rating_count,
                    source_url,
                    authorization_note
                FROM movie_ratings
                WHERE movie_id = ?
                ORDER BY source_name ASC, id ASC
                """)) {
            statement.setLong(1, movieId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    ratings.add(new RatingInput(
                            resultSet.getString("source_name"),
                            resultSet.getBigDecimal("score").doubleValue(),
                            resultSet.getBigDecimal("max_score").doubleValue(),
                            resultSet.getObject("rating_count", Integer.class),
                            resultSet.getString("source_url"),
                            resultSet.getString("authorization_note")
                    ));
                }
            }
        }
        return List.copyOf(ratings);
    }

    private List<CastMember> findCast(Connection connection, long movieId)
            throws SQLException {
        List<CastMember> cast = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT
                    a.id AS actor_id,
                    a.name AS actor_name,
                    ma.billing_order,
                    ma.is_representative,
                    MIN(CASE WHEN c.deleted_at IS NULL THEN c.id END) AS character_id,
                    GROUP_CONCAT(
                        DISTINCT CASE WHEN c.deleted_at IS NULL THEN c.name END
                        ORDER BY c.name SEPARATOR ' / '
                    ) AS character_name
                FROM movie_actors ma
                JOIN actors a ON a.id = ma.actor_id
                LEFT JOIN actor_characters ac
                  ON ac.movie_id = ma.movie_id
                 AND ac.actor_id = ma.actor_id
                LEFT JOIN movie_characters mc
                  ON mc.movie_id = ac.movie_id
                 AND mc.character_id = ac.character_id
                LEFT JOIN characters c
                  ON c.id = ac.character_id
                WHERE ma.movie_id = ?
                  AND a.deleted_at IS NULL
                GROUP BY
                    ma.id,
                    a.id,
                    a.name,
                    ma.billing_order,
                    ma.is_representative
                ORDER BY ma.billing_order ASC, ma.id ASC
                """)) {
            statement.setLong(1, movieId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    Long characterId = resultSet.getObject("character_id", Long.class);
                    cast.add(new CastMember(
                            resultSet.getLong("actor_id"),
                            resultSet.getString("actor_name"),
                            characterId,
                            characterId == null ? null : resultSet.getString("character_name"),
                            resultSet.getInt("billing_order"),
                            resultSet.getBoolean("is_representative")
                    ));
                }
            }
        }
        return List.copyOf(cast);
    }

    private void validateWorkReferences(Connection connection, WorkInput input)
            throws SQLException {
        ensureActiveIds(connection, "movie_genres", input.genreIds(), "作品类型");
        ensureActiveIds(
                connection,
                "actors",
                input.cast().stream().map(CastInput::actorId).toList(),
                "演员"
        );
        ensureActiveIds(
                connection,
                "characters",
                input.cast().stream()
                        .map(CastInput::characterId)
                        .filter(id -> id != null)
                        .toList(),
                "角色"
        );
    }

    private long insertWork(Connection connection, WorkInput input) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement("""
                INSERT INTO movies (
                    title, original_title, media_type, poster_url, backdrop_url,
                    logo_url, synopsis, release_date, country_region, language,
                    runtime_minutes, duration_seconds, album_name, directors,
                    writers, production_companies
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """, Statement.RETURN_GENERATED_KEYS)) {
            bindWorkMain(statement, input);
            statement.executeUpdate();
            return generatedId(statement);
        }
    }

    private void updateWorkRow(Connection connection, long id, WorkInput input)
            throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement("""
                UPDATE movies
                SET title = ?,
                    original_title = ?,
                    media_type = ?,
                    poster_url = ?,
                    backdrop_url = ?,
                    logo_url = ?,
                    synopsis = ?,
                    release_date = ?,
                    country_region = ?,
                    language = ?,
                    runtime_minutes = ?,
                    duration_seconds = ?,
                    album_name = ?,
                    directors = ?,
                    writers = ?,
                    production_companies = ?
                WHERE id = ?
                """)) {
            bindWorkMain(statement, input);
            statement.setLong(17, id);
            statement.executeUpdate();
        }
    }

    private void bindWorkMain(PreparedStatement statement, WorkInput input)
            throws SQLException {
        int index = 1;
        statement.setString(index++, input.title());
        setNullableString(statement, index++, input.originalTitle());
        statement.setString(index++, input.mediaType());
        setNullableString(statement, index++, input.posterUrl());
        setNullableString(statement, index++, input.backdropUrl());
        setNullableString(statement, index++, input.logoUrl());
        setNullableString(statement, index++, input.synopsis());
        setNullableString(statement, index++, input.releaseDate());
        setNullableString(statement, index++, input.countryRegion());
        setNullableString(statement, index++, input.language());
        setNullableInteger(statement, index++, input.runtimeMinutes());
        setNullableInteger(statement, index++, input.durationSeconds());
        setNullableString(statement, index++, input.albumName());
        setNullableString(statement, index++, AdminInputValidator.joinNames(input.directors()));
        setNullableString(statement, index++, AdminInputValidator.joinNames(input.writers()));
        setNullableString(
                statement,
                index,
                AdminInputValidator.joinNames(input.productionCompanies())
        );
    }

    private void syncWorkChildren(Connection connection, long movieId, WorkInput input)
            throws SQLException {
        executeUpdate(connection, "DELETE FROM movie_aliases WHERE movie_id = ?", movieId);
        if (!input.aliases().isEmpty()) {
            try (PreparedStatement statement = connection.prepareStatement("""
                    INSERT INTO movie_aliases (movie_id, alias, alias_type)
                    VALUES (?, ?, ?)
                    """)) {
                for (Alias alias : input.aliases()) {
                    statement.setLong(1, movieId);
                    statement.setString(2, alias.alias());
                    statement.setString(3, alias.aliasType());
                    statement.addBatch();
                }
                statement.executeBatch();
            }
        }

        executeUpdate(
                connection,
                "DELETE FROM movie_genre_relations WHERE movie_id = ?",
                movieId
        );
        if (!input.genreIds().isEmpty()) {
            try (PreparedStatement statement = connection.prepareStatement("""
                    INSERT INTO movie_genre_relations (movie_id, genre_id)
                    VALUES (?, ?)
                    """)) {
                for (Long genreId : input.genreIds()) {
                    statement.setLong(1, movieId);
                    statement.setLong(2, genreId);
                    statement.addBatch();
                }
                statement.executeBatch();
            }
        }

        executeUpdate(
                connection,
                "DELETE FROM viewing_sources WHERE movie_id = ?",
                movieId
        );
        if (!input.viewingSources().isEmpty()) {
            try (PreparedStatement statement = connection.prepareStatement("""
                    INSERT INTO viewing_sources (
                        movie_id, platform_name, platform_code, watch_url,
                        resource_type, region
                    ) VALUES (?, ?, ?, ?, ?, ?)
                    """)) {
                for (ViewingSourceInput inputSource : input.viewingSources()) {
                    ViewingSource source = WatchProviderCatalog.sanitize(
                            inputSource.platformCode(),
                            inputSource.watchUrl(),
                            inputSource.resourceType(),
                            inputSource.region()
                    ).orElseThrow(() -> AdminException.badRequest("观看渠道无效"));
                    statement.setLong(1, movieId);
                    statement.setString(2, source.platformName());
                    statement.setString(3, source.platformKey());
                    statement.setString(4, source.watchUrl());
                    statement.setString(5, source.resourceType());
                    statement.setString(6, source.region());
                    statement.addBatch();
                }
                statement.executeBatch();
            }
        }

        executeUpdate(connection, "DELETE FROM movie_ratings WHERE movie_id = ?", movieId);
        if (!input.ratings().isEmpty()) {
            try (PreparedStatement statement = connection.prepareStatement("""
                    INSERT INTO movie_ratings (
                        movie_id, source_name, score, max_score, rating_count,
                        source_url, authorization_note
                    ) VALUES (?, ?, ?, ?, ?, ?, ?)
                    """)) {
                for (RatingInput rating : input.ratings()) {
                    statement.setLong(1, movieId);
                    statement.setString(2, rating.sourceName());
                    statement.setBigDecimal(3, java.math.BigDecimal.valueOf(rating.score()));
                    statement.setBigDecimal(4, java.math.BigDecimal.valueOf(rating.maxScore()));
                    statement.setObject(5, rating.ratingCount(), Types.INTEGER);
                    setNullableString(statement, 6, rating.sourceUrl());
                    setNullableString(statement, 7, rating.authorizationNote());
                    statement.addBatch();
                }
                statement.executeBatch();
            }
        }

        executeUpdate(connection, "DELETE FROM actor_characters WHERE movie_id = ?", movieId);
        executeUpdate(connection, "DELETE FROM movie_actors WHERE movie_id = ?", movieId);

        Set<Long> characterIds = new LinkedHashSet<>();
        for (CastInput cast : input.cast()) {
            if (cast.characterId() != null) {
                characterIds.add(cast.characterId());
            }
        }
        if (characterIds.isEmpty()) {
            executeUpdate(
                    connection,
                    "DELETE FROM movie_characters WHERE movie_id = ?",
                    movieId
            );
        } else {
            List<Long> characterIdList = List.copyOf(characterIds);
            String placeholders = placeholders(characterIdList.size());
            String deleteSql = """
                    DELETE FROM movie_characters
                    WHERE movie_id = ?
                      AND character_id NOT IN (%s)
                    """.formatted(placeholders);
            try (PreparedStatement statement = connection.prepareStatement(deleteSql)) {
                statement.setLong(1, movieId);
                bindLongs(statement, characterIdList, 2);
                statement.executeUpdate();
            }
            try (PreparedStatement statement = connection.prepareStatement("""
                    INSERT INTO movie_characters (
                        movie_id, character_id, is_main, sort_order
                    ) VALUES (?, ?, FALSE, ?)
                    ON DUPLICATE KEY UPDATE sort_order = VALUES(sort_order)
                    """)) {
                for (CastInput cast : input.cast()) {
                    if (cast.characterId() == null) {
                        continue;
                    }
                    statement.setLong(1, movieId);
                    statement.setLong(2, cast.characterId());
                    statement.setInt(3, cast.billingOrder());
                    statement.addBatch();
                }
                statement.executeBatch();
            }
        }

        if (!input.cast().isEmpty()) {
            try (PreparedStatement insertActor = connection.prepareStatement("""
                    INSERT INTO movie_actors (
                        movie_id, actor_id, billing_order, is_representative
                    ) VALUES (?, ?, ?, ?)
                    """);
                 PreparedStatement insertRole = connection.prepareStatement("""
                    INSERT INTO actor_characters (movie_id, actor_id, character_id)
                    VALUES (?, ?, ?)
                    """)) {
                for (CastInput cast : input.cast()) {
                    insertActor.setLong(1, movieId);
                    insertActor.setLong(2, cast.actorId());
                    insertActor.setInt(3, cast.billingOrder());
                    insertActor.setBoolean(4, cast.isRepresentative());
                    insertActor.addBatch();
                    if (cast.characterId() != null) {
                        insertRole.setLong(1, movieId);
                        insertRole.setLong(2, cast.actorId());
                        insertRole.setLong(3, cast.characterId());
                        insertRole.addBatch();
                    }
                }
                insertActor.executeBatch();
                if (!characterIds.isEmpty()) {
                    insertRole.executeBatch();
                }
            }
        }
        touchMovie(connection, movieId);
    }

    private Optional<Actor> findActor(Connection connection, long id) throws SQLException {
        ActorRow row;
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT
                    id,
                    name,
                    original_name,
                    photo_url,
                    gender,
                    DATE_FORMAT(birth_date, '%%Y-%%m-%%d') AS birth_date,
                    country_region,
                    occupations,
                    biography,
                    deleted_at IS NOT NULL AS deleted,
                    DATE_FORMAT(updated_at, '%s') AS updated_at
                FROM actors
                WHERE id = ?
                """.formatted(UPDATED_AT_FORMAT))) {
            statement.setLong(1, id);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (!resultSet.next()) {
                    return Optional.empty();
                }
                row = new ActorRow(
                        resultSet.getLong("id"),
                        resultSet.getString("name"),
                        resultSet.getString("original_name"),
                        resultSet.getString("photo_url"),
                        resultSet.getString("gender"),
                        resultSet.getString("birth_date"),
                        resultSet.getString("country_region"),
                        resultSet.getString("occupations"),
                        resultSet.getString("biography"),
                        resultSet.getBoolean("deleted"),
                        resultSet.getString("updated_at")
                );
            }
        }
        return Optional.of(new Actor(
                row.id(),
                row.name(),
                row.originalName(),
                row.photoUrl(),
                row.gender(),
                row.birthDate(),
                row.countryRegion(),
                AdminInputValidator.splitNames(row.occupations()),
                row.biography(),
                findAliases(connection, "actor_aliases", "actor_id", id),
                findActorWorks(connection, id),
                row.deleted(),
                row.updatedAt()
        ));
    }

    private List<ActorWorkLink> findActorWorks(Connection connection, long actorId)
            throws SQLException {
        List<ActorWorkLink> works = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT
                    ma.movie_id,
                    m.title AS movie_title,
                    ma.billing_order,
                    ma.is_representative,
                    MIN(CASE WHEN c.deleted_at IS NULL THEN c.id END) AS character_id,
                    GROUP_CONCAT(
                        DISTINCT CASE WHEN c.deleted_at IS NULL THEN c.name END
                        ORDER BY c.name SEPARATOR ' / '
                    ) AS character_name
                FROM movie_actors ma
                JOIN movies m ON m.id = ma.movie_id
                LEFT JOIN actor_characters ac
                  ON ac.movie_id = ma.movie_id
                 AND ac.actor_id = ma.actor_id
                LEFT JOIN movie_characters mc
                  ON mc.movie_id = ac.movie_id
                 AND mc.character_id = ac.character_id
                LEFT JOIN characters c ON c.id = ac.character_id
                WHERE ma.actor_id = ?
                  AND m.deleted_at IS NULL
                GROUP BY
                    ma.id,
                    ma.movie_id,
                    m.title,
                    ma.billing_order,
                    ma.is_representative
                ORDER BY
                    ma.is_representative DESC,
                    ma.billing_order ASC,
                    ma.movie_id ASC
                """)) {
            statement.setLong(1, actorId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    Long characterId = resultSet.getObject("character_id", Long.class);
                    works.add(new ActorWorkLink(
                            resultSet.getLong("movie_id"),
                            resultSet.getString("movie_title"),
                            characterId,
                            characterId == null ? null : resultSet.getString("character_name"),
                            resultSet.getInt("billing_order"),
                            resultSet.getBoolean("is_representative")
                    ));
                }
            }
        }
        return List.copyOf(works);
    }

    private void validateActorReferences(Connection connection, ActorInput input)
            throws SQLException {
        ensureActiveIds(
                connection,
                "movies",
                input.works().stream().map(ActorWorkLink::movieId).toList(),
                "作品"
        );
        ensureActiveIds(
                connection,
                "characters",
                input.works().stream()
                        .map(ActorWorkLink::characterId)
                        .filter(id -> id != null)
                        .toList(),
                "角色"
        );
    }

    private void bindActor(PreparedStatement statement, ActorInput input)
            throws SQLException {
        int index = 1;
        statement.setString(index++, input.name());
        setNullableString(statement, index++, input.originalName());
        setNullableString(statement, index++, input.photoUrl());
        setNullableString(statement, index++, input.gender());
        setNullableString(statement, index++, input.birthDate());
        setNullableString(statement, index++, input.countryRegion());
        setNullableString(
                statement,
                index++,
                AdminInputValidator.joinNames(input.occupations())
        );
        setNullableString(statement, index, input.biography());
    }

    private void syncActorAliases(
            Connection connection,
            long actorId,
            List<Alias> aliases
    ) throws SQLException {
        executeUpdate(connection, "DELETE FROM actor_aliases WHERE actor_id = ?", actorId);
        if (aliases.isEmpty()) {
            return;
        }
        try (PreparedStatement statement = connection.prepareStatement("""
                INSERT INTO actor_aliases (actor_id, alias, alias_type)
                VALUES (?, ?, ?)
                """)) {
            for (Alias alias : aliases) {
                statement.setLong(1, actorId);
                statement.setString(2, alias.alias());
                statement.setString(3, alias.aliasType());
                statement.addBatch();
            }
            statement.executeBatch();
        }
    }

    private void syncActorWorks(
            Connection connection,
            long actorId,
            List<ActorWorkLink> works
    ) throws SQLException {
        Set<Long> affectedMovies = new LinkedHashSet<>();
        Set<RolePair> previousRoles = new LinkedHashSet<>();
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT movie_id, character_id
                FROM actor_characters
                WHERE actor_id = ?
                """)) {
            statement.setLong(1, actorId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    previousRoles.add(new RolePair(
                            resultSet.getLong("movie_id"),
                            resultSet.getLong("character_id")
                    ));
                }
            }
        }
        Set<RolePair> nextRoles = new LinkedHashSet<>();
        for (ActorWorkLink work : works) {
            if (work.characterId() != null) {
                nextRoles.add(new RolePair(work.movieId(), work.characterId()));
            }
        }
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT movie_id
                FROM movie_actors
                WHERE actor_id = ?
                """)) {
            statement.setLong(1, actorId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    affectedMovies.add(resultSet.getLong(1));
                }
            }
        }
        works.forEach(work -> affectedMovies.add(work.movieId()));

        executeUpdate(
                connection,
                "DELETE FROM actor_characters WHERE actor_id = ?",
                actorId
        );
        executeUpdate(
                connection,
                "DELETE FROM movie_actors WHERE actor_id = ?",
                actorId
        );

        for (RolePair removedRole : previousRoles) {
            if (nextRoles.contains(removedRole)) {
                continue;
            }
            try (PreparedStatement statement = connection.prepareStatement("""
                    DELETE mc
                    FROM movie_characters mc
                    WHERE mc.movie_id = ?
                      AND mc.character_id = ?
                      AND NOT EXISTS (
                          SELECT 1
                          FROM actor_characters ac
                          WHERE ac.movie_id = mc.movie_id
                            AND ac.character_id = mc.character_id
                      )
                    """)) {
                statement.setLong(1, removedRole.movieId());
                statement.setLong(2, removedRole.characterId());
                statement.executeUpdate();
            }
        }

        if (!works.isEmpty()) {
            try (PreparedStatement insertMovieCharacter = connection.prepareStatement("""
                    INSERT INTO movie_characters (
                        movie_id, character_id, is_main, sort_order
                    ) VALUES (?, ?, FALSE, ?)
                    ON DUPLICATE KEY UPDATE sort_order = VALUES(sort_order)
                    """);
                 PreparedStatement insertMovieActor = connection.prepareStatement("""
                    INSERT INTO movie_actors (
                        movie_id, actor_id, billing_order, is_representative
                    ) VALUES (?, ?, ?, ?)
                    """);
                 PreparedStatement insertActorCharacter = connection.prepareStatement("""
                    INSERT INTO actor_characters (movie_id, actor_id, character_id)
                    VALUES (?, ?, ?)
                    """)) {
                for (ActorWorkLink work : works) {
                    if (work.characterId() != null) {
                        insertMovieCharacter.setLong(1, work.movieId());
                        insertMovieCharacter.setLong(2, work.characterId());
                        insertMovieCharacter.setInt(3, work.billingOrder());
                        insertMovieCharacter.addBatch();
                        insertActorCharacter.setLong(1, work.movieId());
                        insertActorCharacter.setLong(2, actorId);
                        insertActorCharacter.setLong(3, work.characterId());
                        insertActorCharacter.addBatch();
                    }
                    insertMovieActor.setLong(1, work.movieId());
                    insertMovieActor.setLong(2, actorId);
                    insertMovieActor.setInt(3, work.billingOrder());
                    insertMovieActor.setBoolean(4, work.isRepresentative());
                    insertMovieActor.addBatch();
                }
                insertMovieActor.executeBatch();
                if (works.stream().anyMatch(work -> work.characterId() != null)) {
                    insertMovieCharacter.executeBatch();
                    insertActorCharacter.executeBatch();
                }
            }
        }
        for (long movieId : affectedMovies) {
            touchMovie(connection, movieId);
        }
    }

    private Optional<Character> findCharacter(Connection connection, long id)
            throws SQLException {
        CharacterRow row;
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT
                    id,
                    name,
                    image_url,
                    description,
                    deleted_at IS NOT NULL AS deleted,
                    DATE_FORMAT(updated_at, '%s') AS updated_at
                FROM characters
                WHERE id = ?
                """.formatted(UPDATED_AT_FORMAT))) {
            statement.setLong(1, id);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (!resultSet.next()) {
                    return Optional.empty();
                }
                row = new CharacterRow(
                        resultSet.getLong("id"),
                        resultSet.getString("name"),
                        resultSet.getString("image_url"),
                        resultSet.getString("description"),
                        resultSet.getBoolean("deleted"),
                        resultSet.getString("updated_at")
                );
            }
        }
        return Optional.of(new Character(
                row.id(),
                row.name(),
                row.imageUrl(),
                row.description(),
                findAliases(connection, "character_aliases", "character_id", id),
                findCharacterAppearances(connection, id),
                row.deleted(),
                row.updatedAt()
        ));
    }

    private List<CharacterAppearance> findCharacterAppearances(
            Connection connection,
            long characterId
    ) throws SQLException {
        Map<Long, AppearanceBuilder> grouped = new LinkedHashMap<>();
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT
                    mc.movie_id,
                    m.title,
                    a.id AS actor_id,
                    a.name AS actor_name
                FROM movie_characters mc
                JOIN movies m ON m.id = mc.movie_id
                LEFT JOIN actor_characters ac
                  ON ac.movie_id = mc.movie_id
                 AND ac.character_id = mc.character_id
                LEFT JOIN actors a
                  ON a.id = ac.actor_id
                 AND a.deleted_at IS NULL
                WHERE mc.character_id = ?
                  AND m.deleted_at IS NULL
                ORDER BY m.id DESC, a.name ASC, a.id ASC
                """)) {
            statement.setLong(1, characterId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    long movieId = resultSet.getLong("movie_id");
                    AppearanceBuilder builder = grouped.get(movieId);
                    if (builder == null) {
                        builder = new AppearanceBuilder(
                                movieId,
                                resultSet.getString("title")
                        );
                        grouped.put(movieId, builder);
                    }
                    Long actorId = resultSet.getObject("actor_id", Long.class);
                    if (actorId != null) {
                        builder.actorMap().putIfAbsent(
                                actorId,
                                new IdName(actorId, resultSet.getString("actor_name"))
                        );
                    }
                }
            }
        }
        return grouped.values().stream()
                .map(builder -> new CharacterAppearance(
                        builder.movieId(),
                        builder.movieTitle(),
                        List.copyOf(builder.actorMap().values())
                ))
                .toList();
    }

    private void bindCharacter(PreparedStatement statement, CharacterInput input)
            throws SQLException {
        statement.setString(1, input.name());
        setNullableString(statement, 2, input.imageUrl());
        setNullableString(statement, 3, input.description());
    }

    private void syncCharacterAliases(
            Connection connection,
            long characterId,
            List<Alias> aliases
    ) throws SQLException {
        executeUpdate(
                connection,
                "DELETE FROM character_aliases WHERE character_id = ?",
                characterId
        );
        if (aliases.isEmpty()) {
            return;
        }
        try (PreparedStatement statement = connection.prepareStatement("""
                INSERT INTO character_aliases (character_id, alias, alias_type)
                VALUES (?, ?, ?)
                """)) {
            for (Alias alias : aliases) {
                statement.setLong(1, characterId);
                statement.setString(2, alias.alias());
                statement.setString(3, alias.aliasType());
                statement.addBatch();
            }
            statement.executeBatch();
        }
    }

    private Optional<Genre> findGenre(Connection connection, long id)
            throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT
                    g.id,
                    g.name,
                    (
                        SELECT COUNT(DISTINCT r.movie_id)
                        FROM movie_genre_relations r
                        JOIN movies m ON m.id = r.movie_id
                        WHERE r.genre_id = g.id
                          AND m.deleted_at IS NULL
                    ) AS movie_count,
                    g.deleted_at IS NOT NULL AS deleted,
                    DATE_FORMAT(g.updated_at, '%s') AS updated_at
                FROM movie_genres g
                WHERE g.id = ?
                """.formatted(UPDATED_AT_FORMAT))) {
            statement.setLong(1, id);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (!resultSet.next()) {
                    return Optional.empty();
                }
                return Optional.of(new Genre(
                        resultSet.getLong("id"),
                        resultSet.getString("name"),
                        resultSet.getInt("movie_count"),
                        resultSet.getBoolean("deleted"),
                        resultSet.getString("updated_at")
                ));
            }
        }
    }

    private List<FeaturedItem> findFeatured(Connection connection) throws SQLException {
        List<FeaturedItem> items = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT
                    hm.sort_order,
                    m.id AS movie_id,
                    m.title,
                    m.original_title,
                    m.poster_url,
                    m.backdrop_url,
                    YEAR(m.release_date) AS release_year
                FROM home_featured_movies hm
                JOIN movies m ON m.id = hm.movie_id
                WHERE m.deleted_at IS NULL
                ORDER BY hm.sort_order ASC, m.id ASC
                """)) {
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    items.add(new FeaturedItem(
                            resultSet.getInt("sort_order"),
                            resultSet.getLong("movie_id"),
                            resultSet.getString("title"),
                            resultSet.getString("original_title"),
                            resultSet.getString("poster_url"),
                            resultSet.getString("backdrop_url"),
                            resultSet.getObject("release_year", Integer.class)
                    ));
                }
            }
        }
        return List.copyOf(items);
    }

    private List<IdName> readIdNames(Connection connection, String sql) throws SQLException {
        List<IdName> items = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                items.add(new IdName(resultSet.getLong(1), resultSet.getString(2)));
            }
        }
        return List.copyOf(items);
    }

    private List<String> readSplitFilterOptions(Connection connection, String sql)
            throws SQLException {
        Map<String, String> values = new LinkedHashMap<>();
        try (PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                for (String value : AdminInputValidator.splitNames(resultSet.getString(1))) {
                    if (value.codePointCount(0, value.length()) > 120) {
                        continue;
                    }
                    values.putIfAbsent(value.toLowerCase(Locale.ROOT), value);
                }
            }
        }
        List<String> sorted = new ArrayList<>(values.values());
        Collator collator = Collator.getInstance(Locale.SIMPLIFIED_CHINESE);
        sorted.sort(collator::compare);
        if (sorted.size() > 200) {
            return List.copyOf(sorted.subList(0, 200));
        }
        return List.copyOf(sorted);
    }

    private List<String> readTextFilterOptions(Connection connection, String sql)
            throws SQLException {
        List<String> values = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                String value = resultSet.getString(1);
                if (value != null && !value.isBlank()) {
                    values.add(value.strip());
                }
            }
        }
        return List.copyOf(values);
    }

    private void ensureActiveIds(
            Connection connection,
            String table,
            List<Long> ids,
            String label
    ) throws SQLException {
        if (ids.isEmpty()) {
            return;
        }
        List<Long> uniqueIds = ids.stream().filter(id -> id != null && id > 0).distinct().toList();
        if (uniqueIds.size() != ids.stream().distinct().count()) {
            throw AdminException.badRequest(label + "包含无效标识");
        }
        String sql = "SELECT id FROM " + table
                + " WHERE deleted_at IS NULL AND id IN (" + placeholders(uniqueIds.size()) + ")";
        Set<Long> existing = new LinkedHashSet<>();
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            bindLongs(statement, uniqueIds, 1);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    existing.add(resultSet.getLong(1));
                }
            }
        }
        if (!existing.containsAll(uniqueIds)) {
            throw AdminException.badRequest(label + "包含不存在或已删除的数据");
        }
    }

    private Boolean lockMovieDeleted(Connection connection, long id) throws SQLException {
        return lockDeleted(connection, "movies", id);
    }

    private Set<Long> lockFeaturedMovieIds(Connection connection) throws SQLException {
        Set<Long> ids = new LinkedHashSet<>();
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT movie_id
                FROM home_featured_movies
                ORDER BY sort_order ASC
                FOR UPDATE
                """);
             ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                ids.add(resultSet.getLong(1));
            }
        }
        return Collections.unmodifiableSet(ids);
    }

    private Set<Long> lockEligibleFeaturedMovies(
            Connection connection,
            List<Long> requestedIds
    ) throws SQLException {
        List<Long> sortedIds = requestedIds.stream().sorted().toList();
        Set<Long> eligibleIds = new LinkedHashSet<>();
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT id
                FROM movies
                WHERE id IN (%s)
                  AND deleted_at IS NULL
                  AND media_type = 'MOVIE'
                  AND backdrop_url IS NOT NULL
                  AND backdrop_url <> ''
                ORDER BY id ASC
                FOR UPDATE
                """.formatted(placeholders(sortedIds.size())))) {
            bindLongs(statement, sortedIds, 1);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    eligibleIds.add(resultSet.getLong(1));
                }
            }
        }
        return eligibleIds;
    }

    private Boolean lockActorDeleted(Connection connection, long id) throws SQLException {
        return lockDeleted(connection, "actors", id);
    }

    private Boolean lockCharacterDeleted(Connection connection, long id) throws SQLException {
        return lockDeleted(connection, "characters", id);
    }

    private Boolean lockGenreDeleted(Connection connection, long id) throws SQLException {
        return lockDeleted(connection, "movie_genres", id);
    }

    private Boolean lockDeleted(Connection connection, String table, long id)
            throws SQLException {
        String sql = "SELECT deleted_at IS NOT NULL AS deleted FROM " + table
                + " WHERE id = ? FOR UPDATE";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, id);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? resultSet.getBoolean("deleted") : null;
            }
        }
    }

    private void touchMovie(Connection connection, long movieId) throws SQLException {
        executeUpdate(
                connection,
                "UPDATE movies SET updated_at = CURRENT_TIMESTAMP(3) WHERE id = ?",
                movieId
        );
    }

    private void insertAudit(
            Connection connection,
            AdminUser operator,
            String action,
            String entityType,
            Long entityId,
            String summary,
            String ipAddress
    ) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement("""
                INSERT INTO admin_logs (
                    user_id, operator_username, action, entity_type,
                    entity_id, result, summary, ip_address
                ) VALUES (?, ?, ?, ?, ?, 'SUCCESS', ?, ?)
                """)) {
            if (operator == null || operator.id() <= 0) {
                statement.setNull(1, Types.BIGINT);
                statement.setString(2, "unknown");
            } else {
                statement.setLong(1, operator.id());
                statement.setString(2, operator.username());
            }
            statement.setString(3, action);
            statement.setString(4, entityType);
            if (entityId == null) {
                statement.setNull(5, Types.BIGINT);
            } else {
                statement.setLong(5, entityId);
            }
            statement.setString(6, truncate(summary, 500));
            statement.setString(7, truncate(ipAddress, 45));
            statement.executeUpdate();
        }
    }

    private long count(Connection connection, String sql, List<Object> parameters)
            throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            bindParameters(statement, parameters, 1);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? resultSet.getLong(1) : 0;
            }
        }
    }

    private long scalarLong(Connection connection, String sql) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            return resultSet.next() ? resultSet.getLong(1) : 0;
        }
    }

    private long scalarLong(Connection connection, String sql, long parameter)
            throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, parameter);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? resultSet.getLong(1) : 0;
            }
        }
    }

    private long scalarLong(
            Connection connection,
            String sql,
            String firstParameter,
            long secondParameter
    ) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, firstParameter);
            statement.setLong(2, secondParameter);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? resultSet.getLong(1) : 0;
            }
        }
    }

    private int executeUpdate(Connection connection, String sql, Object... parameters)
            throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            for (int index = 0; index < parameters.length; index++) {
                statement.setObject(index + 1, parameters[index]);
            }
            return statement.executeUpdate();
        }
    }

    private int bindParameters(
            PreparedStatement statement,
            List<Object> parameters,
            int startIndex
    ) throws SQLException {
        int index = startIndex;
        for (Object parameter : parameters) {
            statement.setObject(index++, parameter);
        }
        return index;
    }

    private void bindLongs(PreparedStatement statement, List<Long> values, int startIndex)
            throws SQLException {
        int index = startIndex;
        for (Long value : values) {
            statement.setLong(index++, value);
        }
    }

    private <T> T inTransaction(Connection connection, TransactionBody<T> body)
            throws SQLException {
        boolean originalAutoCommit = connection.getAutoCommit();
        connection.setAutoCommit(false);
        try {
            T result = body.run();
            connection.commit();
            return result;
        } catch (SQLException | RuntimeException exception) {
            try {
                connection.rollback();
            } catch (SQLException rollbackException) {
                exception.addSuppressed(rollbackException);
            }
            throw exception;
        } finally {
            connection.setAutoCommit(originalAutoCommit);
        }
    }

    private static long generatedId(PreparedStatement statement) throws SQLException {
        try (ResultSet keys = statement.getGeneratedKeys()) {
            if (!keys.next()) {
                throw new SQLException("Generated ID was not returned");
            }
            return keys.getLong(1);
        }
    }

    private static void setNullableString(
            PreparedStatement statement,
            int index,
            String value
    ) throws SQLException {
        if (value == null) {
            statement.setNull(index, Types.VARCHAR);
        } else {
            statement.setString(index, value);
        }
    }

    private static void setNullableInteger(
            PreparedStatement statement,
            int index,
            Integer value
    ) throws SQLException {
        if (value == null) {
            statement.setNull(index, Types.INTEGER);
        } else {
            statement.setInt(index, value);
        }
    }

    private static void appendStatusFilter(
            StringBuilder where,
            List<Object> parameters,
            String status,
            String column
    ) {
        if ("active".equals(status)) {
            where.append(" AND ").append(column).append(" IS NULL");
        } else if ("deleted".equals(status)) {
            where.append(" AND ").append(column).append(" IS NOT NULL");
        }
    }

    private static <T> AdminPage<T> page(
            List<T> items,
            int page,
            int pageSize,
            long total
    ) {
        int totalPages = total == 0
                ? 0
                : (int) ((total + pageSize - 1) / pageSize);
        return new AdminPage<>(List.copyOf(items), page, pageSize, total, totalPages);
    }

    private static String placeholders(int count) {
        return String.join(", ", Collections.nCopies(count, "?"));
    }

    private static String truncate(String value, int maxLength) {
        if (value == null) {
            return null;
        }
        return value.length() <= maxLength
                ? value
                : value.substring(0, maxLength);
    }

    private static LogItem mapLog(ResultSet resultSet) throws SQLException {
        return new LogItem(
                resultSet.getLong("id"),
                resultSet.getString("operator_username"),
                resultSet.getString("action"),
                resultSet.getString("entity_type"),
                resultSet.getObject("entity_id", Long.class),
                resultSet.getString("result"),
                resultSet.getString("summary"),
                resultSet.getString("ip_address"),
                resultSet.getString("created_at")
        );
    }

    private static RuntimeException databaseFailure(String message, SQLException exception) {
        LOGGER.error(
                "{}: {} [SQLState={}, errorCode={}, message={}]",
                message,
                exception.getClass().getSimpleName(),
                exception.getSQLState(),
                exception.getErrorCode(),
                exception.getMessage()
        );
        String sqlState = exception.getSQLState();
        if (sqlState != null && sqlState.startsWith("23")) {
            return AdminException.conflict("数据与现有记录冲突，请检查重复项或关联项");
        }
        return new IllegalStateException(message, exception);
    }

    @FunctionalInterface
    private interface TransactionBody<T> {
        T run() throws SQLException;
    }

    private record WorkRow(
            long id,
            String title,
            String originalTitle,
            String mediaType,
            String posterUrl,
            String backdropUrl,
            String logoUrl,
            String synopsis,
            String releaseDate,
            String countryRegion,
            String language,
            Integer runtimeMinutes,
            Integer durationSeconds,
            String albumName,
            String directors,
            String writers,
            String productionCompanies,
            boolean deleted,
            String updatedAt
    ) {
    }

    private record ActorRow(
            long id,
            String name,
            String originalName,
            String photoUrl,
            String gender,
            String birthDate,
            String countryRegion,
            String occupations,
            String biography,
            boolean deleted,
            String updatedAt
    ) {
    }

    private record CharacterRow(
            long id,
            String name,
            String imageUrl,
            String description,
            boolean deleted,
            String updatedAt
    ) {
    }

    private record AppearanceBuilder(
            long movieId,
            String movieTitle,
            Map<Long, IdName> actorMap
    ) {
        AppearanceBuilder(long movieId, String movieTitle) {
            this(movieId, movieTitle, new LinkedHashMap<>());
        }
    }

    private record RolePair(long movieId, long characterId) {
    }
}
