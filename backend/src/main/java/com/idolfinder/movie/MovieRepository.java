package com.idolfinder.movie;

import java.util.List;
import java.util.Optional;

public interface MovieRepository {
    List<FeaturedMovie> findFeaturedMovies(int limit);

    Optional<MovieDetail> findMovieDetail(long id);
}
