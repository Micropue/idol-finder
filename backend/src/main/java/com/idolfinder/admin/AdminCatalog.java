package com.idolfinder.admin;

import java.util.List;
import java.util.Optional;

public interface AdminCatalog {
    AdminMeta meta();

    AdminOverview overview();

    AdminPage<WorkSummary> listWorks(
            WorkFilter filter,
            int page,
            int pageSize
    );

    Optional<Work> findWork(long id);

    Work createWork(AdminUser operator, String ipAddress, WorkInput input);

    Work updateWork(AdminUser operator, String ipAddress, long id, WorkInput input);

    boolean deleteWork(AdminUser operator, String ipAddress, long id);

    boolean restoreWork(AdminUser operator, String ipAddress, long id);

    AdminPage<ActorSummary> listActors(
            ActorFilter filter,
            int page,
            int pageSize
    );

    Optional<Actor> findActor(long id);

    Actor createActor(AdminUser operator, String ipAddress, ActorInput input);

    Actor updateActor(AdminUser operator, String ipAddress, long id, ActorInput input);

    boolean deleteActor(AdminUser operator, String ipAddress, long id);

    boolean restoreActor(AdminUser operator, String ipAddress, long id);

    AdminPage<CharacterSummary> listCharacters(
            CharacterFilter filter,
            int page,
            int pageSize
    );

    Optional<Character> findCharacter(long id);

    Character createCharacter(AdminUser operator, String ipAddress, CharacterInput input);

    Character updateCharacter(
            AdminUser operator,
            String ipAddress,
            long id,
            CharacterInput input
    );

    boolean deleteCharacter(AdminUser operator, String ipAddress, long id);

    boolean restoreCharacter(AdminUser operator, String ipAddress, long id);

    AdminPage<Genre> listGenres(
            GenreFilter filter,
            int page,
            int pageSize
    );

    Genre createGenre(AdminUser operator, String ipAddress, String name);

    Genre updateGenre(AdminUser operator, String ipAddress, long id, String name);

    boolean deleteGenre(AdminUser operator, String ipAddress, long id);

    boolean restoreGenre(AdminUser operator, String ipAddress, long id);

    List<FeaturedItem> featured();

    List<FeaturedItem> updateFeatured(
            AdminUser operator,
            String ipAddress,
            List<Long> movieIds
    );

    AdminPage<LogItem> listLogs(
            LogFilter filter,
            int page,
            int pageSize
    );

    FilterOptions filterOptions();

    record AdminMeta(
            List<String> mediaTypes,
            List<String> aliasTypes,
            List<String> resourceTypes,
            List<String> genders,
            List<Provider> providers,
            List<IdName> genres
    ) {
    }

    record Provider(String key, String name, List<String> hosts) {
    }

    record IdName(long id, String name) {
    }

    record AdminOverview(
            long movies,
            long tvSeries,
            long varietyShows,
            long songs,
            long otherWorks,
            long actors,
            long characters,
            long genres,
            long viewingSources,
            long featuredSlots,
            long missingPoster,
            long missingBackdrop,
            List<LogItem> recentLogs
    ) {
    }

    record AdminPage<T>(
            List<T> items,
            int page,
            int pageSize,
            long total,
            int totalPages
    ) {
    }

    record WorkFilter(
            String query,
            String mediaType,
            String status,
            boolean hasBackdrop,
            Long genreId,
            Long actorId,
            String provider,
            Integer yearFrom,
            Integer yearTo,
            String asset,
            Boolean featured,
            String sort
    ) {
    }

    record ActorFilter(
            String query,
            String status,
            String occupation,
            String countryRegion,
            String gender,
            Boolean hasPhoto,
            String sort
    ) {
    }

    record CharacterFilter(
            String query,
            String status,
            Long movieId,
            Long actorId,
            Boolean hasImage,
            String sort
    ) {
    }

    record GenreFilter(
            String query,
            String status,
            Boolean hasMovies,
            String sort
    ) {
    }

    record LogFilter(
            String query,
            String action,
            String result,
            String operator,
            String entityType,
            String dateFrom,
            String dateTo,
            String sort
    ) {
    }

    record FilterOptions(
            List<String> actorOccupations,
            List<String> actorCountries,
            List<String> logOperators,
            List<String> logEntityTypes
    ) {
    }

    record WorkSummary(
            long id,
            String title,
            String originalTitle,
            String mediaType,
            String posterUrl,
            String backdropUrl,
            String releaseDate,
            Integer releaseYear,
            int castCount,
            int sourceCount,
            boolean featured,
            boolean deleted,
            String updatedAt
    ) {
    }

    record Alias(String alias, String aliasType) {
    }

    record ViewingSourceInput(
            String platformCode,
            String watchUrl,
            String resourceType,
            String region
    ) {
    }

    record RatingInput(
            String sourceName,
            double score,
            double maxScore,
            Integer ratingCount,
            String sourceUrl,
            String authorizationNote
    ) {
    }

    record CastInput(
            long actorId,
            Long characterId,
            int billingOrder,
            boolean isRepresentative
    ) {
    }

    record CastMember(
            long actorId,
            String actorName,
            Long characterId,
            String characterName,
            int billingOrder,
            boolean isRepresentative
    ) {
    }

    record WorkInput(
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
            List<String> directors,
            List<String> writers,
            List<String> productionCompanies,
            List<Long> genreIds,
            List<Alias> aliases,
            List<ViewingSourceInput> viewingSources,
            List<RatingInput> ratings,
            List<CastInput> cast
    ) {
    }

    record Work(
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
            List<String> directors,
            List<String> writers,
            List<String> productionCompanies,
            List<Long> genreIds,
            List<Alias> aliases,
            List<ViewingSourceInput> viewingSources,
            List<RatingInput> ratings,
            List<CastMember> cast,
            boolean deleted,
            String updatedAt
    ) {
    }

    record ActorSummary(
            long id,
            String name,
            String originalName,
            String photoUrl,
            String countryRegion,
            List<String> occupations,
            int workCount,
            boolean deleted,
            String updatedAt
    ) {
    }

    record ActorWorkLink(
            long movieId,
            String movieTitle,
            Long characterId,
            String characterName,
            int billingOrder,
            boolean isRepresentative
    ) {
    }

    record ActorInput(
            String name,
            String originalName,
            String photoUrl,
            String gender,
            String birthDate,
            String countryRegion,
            List<String> occupations,
            String biography,
            List<Alias> aliases,
            List<ActorWorkLink> works
    ) {
    }

    record Actor(
            long id,
            String name,
            String originalName,
            String photoUrl,
            String gender,
            String birthDate,
            String countryRegion,
            List<String> occupations,
            String biography,
            List<Alias> aliases,
            List<ActorWorkLink> works,
            boolean deleted,
            String updatedAt
    ) {
    }

    record CharacterAppearance(long movieId, String movieTitle, List<IdName> actors) {
    }

    record CharacterSummary(
            long id,
            String name,
            String imageUrl,
            String description,
            int movieCount,
            int actorCount,
            boolean deleted,
            String updatedAt
    ) {
    }

    record CharacterInput(
            String name,
            String imageUrl,
            String description,
            List<Alias> aliases
    ) {
    }

    record Character(
            long id,
            String name,
            String imageUrl,
            String description,
            List<Alias> aliases,
            List<CharacterAppearance> appearances,
            boolean deleted,
            String updatedAt
    ) {
    }

    record Genre(
            long id,
            String name,
            int movieCount,
            boolean deleted,
            String updatedAt
    ) {
    }

    record FeaturedItem(
            int sortOrder,
            long movieId,
            String title,
            String originalTitle,
            String posterUrl,
            String backdropUrl,
            Integer releaseYear
    ) {
    }

    record LogItem(
            long id,
            String operatorUsername,
            String action,
            String entityType,
            Long entityId,
            String result,
            String summary,
            String ipAddress,
            String createdAt
    ) {
    }
}
