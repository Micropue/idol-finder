package com.idolfinder.web;

import com.idolfinder.movie.FeaturedMovie;

import java.util.List;

public record FeaturedMoviesResponse(List<FeaturedMovie> items) {
}
