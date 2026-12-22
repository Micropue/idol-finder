package com.idolfinder.actor;

import java.util.List;

public record ActorDetail(
        long id,
        String slug,
        String name,
        String originalName,
        String photoUrl,
        String gender,
        String birthDate,
        String countryRegion,
        List<String> occupations,
        String biography,
        String knownFor,
        int movieCount,
        List<Movie> movies,
        List<CoActor> coActors
) {
    public record Movie(
            long id,
            String slug,
            String title,
            String originalTitle,
            String posterUrl,
            Integer releaseYear,
            String mediaType,
            boolean isRepresentative,
            int billingOrder
    ) {
    }

    public record CoActor(
            long id,
            String slug,
            String name,
            String originalName,
            String photoUrl,
            int sharedMovieCount
    ) {
    }
}
