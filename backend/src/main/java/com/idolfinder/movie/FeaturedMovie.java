package com.idolfinder.movie;

import com.idolfinder.catalog.ViewingSource;

import java.util.List;

public record FeaturedMovie(
        long id,
        String slug,
        String title,
        String originalTitle,
        String backdropUrl,
        String logoUrl,
        Integer releaseYear,
        List<ViewingSource> viewingSources
) {
}
