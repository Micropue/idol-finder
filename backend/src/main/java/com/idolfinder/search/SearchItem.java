package com.idolfinder.search;

import java.util.List;

public record SearchItem(
        String type,
        long id,
        String slug,
        String title,
        String originalTitle,
        String imageUrl,
        Integer releaseYear,
        String subtitle,
        String albumName,
        List<SearchArtist> artists,
        Long movieId,
        String movieSlug,
        String movieTitle,
        Long actorId,
        String actorSlug,
        String actorName,
        String characterName
) {
}
