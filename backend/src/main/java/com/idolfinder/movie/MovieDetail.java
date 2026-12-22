package com.idolfinder.movie;

import java.util.List;

public record MovieDetail(
        long id,
        String slug,
        String title,
        String originalTitle,
        String mediaType,
        String posterUrl,
        String backdropUrl,
        String synopsis,
        String releaseDate,
        Integer releaseYear,
        Integer runtimeMinutes,
        String countryRegion,
        String language,
        List<String> directors,
        List<String> writers,
        List<String> productionCompanies,
        List<Genre> genres,
        List<Rating> ratings,
        List<ViewingSource> viewingSources,
        List<CastMember> cast,
        List<RelatedMovie> relatedMovies
) {
    public record Genre(long id, String name) {
    }

    public record Rating(
            String sourceName,
            double score,
            double maxScore,
            Integer ratingCount
    ) {
    }

    public record ViewingSource(
            String platformName,
            String watchUrl,
            String resourceType,
            String region
    ) {
    }

    public record CastMember(
            long id,
            String slug,
            String name,
            String originalName,
            String photoUrl,
            int billingOrder,
            boolean isRepresentative
    ) {
    }

    public record RelatedMovie(
            long id,
            String slug,
            String title,
            String originalTitle,
            String posterUrl,
            Integer releaseYear,
            String mediaType
    ) {
    }
}
