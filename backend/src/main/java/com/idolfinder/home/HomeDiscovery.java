package com.idolfinder.home;

import java.util.List;

public record HomeDiscovery(
        List<PopularActor> popularActors,
        List<SongCard> popularSongs,
        List<MovieCard> popularMovies,
        List<MovieCard> popularTvSeries,
        List<MovieCard> popularVarietyShows,
        List<StarCategory> starCategories,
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

    public record SongArtist(
            long id,
            String slug,
            String name
    ) {
    }

    public record SongCard(
            long id,
            String slug,
            String title,
            String posterUrl,
            Integer releaseYear,
            String albumName,
            List<SongArtist> artists
    ) {
    }

    public record StarCategory(
            String key,
            String title,
            List<PopularActor> items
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
