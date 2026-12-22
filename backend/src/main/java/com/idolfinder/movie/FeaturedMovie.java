package com.idolfinder.movie;

public record FeaturedMovie(
        long id,
        String slug,
        String title,
        String originalTitle,
        String backdropUrl
) {
}
