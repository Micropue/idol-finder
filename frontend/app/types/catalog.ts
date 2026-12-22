export type MediaType = 'MOVIE' | 'TV_SERIES' | 'OTHER';

export interface MovieCardSummary {
  id: number;
  slug: string;
  title: string;
  originalTitle: string | null;
  posterUrl: string | null;
  releaseYear: number | null;
  mediaType?: MediaType | string | null;
}

export interface FeaturedMovieSummary {
  id: number;
  slug?: string;
  title: string;
  originalTitle: string | null;
  backdropUrl: string;
}

export interface PopularActorSummary {
  id: number;
  slug: string;
  name: string;
  photoUrl: string | null;
  knownFor: string;
  movieCount: number;
}

export interface HomeCategory {
  key: string;
  title: string;
  items: MovieCardSummary[];
}

export interface FeaturedMoviesResponse {
  items: FeaturedMovieSummary[];
}

export interface HomeDiscoveryResponse {
  popularActors: PopularActorSummary[];
  popularMovies: MovieCardSummary[];
  popularTvSeries: MovieCardSummary[];
  categories: HomeCategory[];
}

export interface MovieGenre {
  id: number;
  name: string;
}

export interface MovieRating {
  sourceName: string;
  score: number;
  maxScore: number;
  ratingCount: number | null;
}

export interface ViewingSource {
  platformName: string;
  watchUrl: string;
  resourceType: string;
  region: string;
}

export interface MovieCastMember {
  id: number;
  slug: string;
  name: string;
  originalName: string | null;
  photoUrl: string | null;
  billingOrder: number;
  isRepresentative: boolean;
}

export interface ActorFilmographyItem extends MovieCardSummary {
  isRepresentative: boolean;
  billingOrder: number;
}

export interface ActorCollaborator {
  id: number;
  slug: string;
  name: string;
  originalName: string | null;
  photoUrl: string | null;
  sharedMovieCount: number;
}

export interface MovieDetail {
  id: number;
  slug: string;
  title: string;
  originalTitle: string | null;
  mediaType: MediaType | string;
  posterUrl: string | null;
  backdropUrl: string | null;
  synopsis: string | null;
  releaseDate: string | null;
  releaseYear: number | null;
  runtimeMinutes: number | null;
  countryRegion: string | null;
  language: string | null;
  directors: string[];
  writers: string[];
  productionCompanies: string[];
  genres: MovieGenre[];
  ratings: MovieRating[];
  viewingSources: ViewingSource[];
  cast: MovieCastMember[];
  relatedMovies: MovieCardSummary[];
}

export interface ActorDetail {
  id: number;
  slug: string;
  name: string;
  originalName: string | null;
  photoUrl: string | null;
  gender: string | null;
  birthDate: string | null;
  countryRegion: string | null;
  occupations: string[];
  biography: string | null;
  knownFor: string | null;
  movieCount: number;
  movies: ActorFilmographyItem[];
  coActors: ActorCollaborator[];
}
