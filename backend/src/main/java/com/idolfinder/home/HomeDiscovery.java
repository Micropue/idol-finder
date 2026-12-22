package com.idolfinder.home;

import java.util.List;

public record HomeDiscovery(
        List<PopularActor> popularActors,
        List<MovieCard> popularMovies,
        List<MovieCard> popularTvSeries,
        List<Category> categories
) {
    public record PopularActor(
            long id,
            String slug,
            String name,
            String photoUrl,
            String knownFor,
            int movieCount
    ) {
    }

    public record MovieCard(
            long id,
            String slug,
            String title,
            String originalTitle,
            String posterUrl,
            Integer releaseYear,
            String mediaType
    ) {
    }

    public record Category(
            String key,
            String title,
            List<MovieCard> items
    ) {
    }
}
