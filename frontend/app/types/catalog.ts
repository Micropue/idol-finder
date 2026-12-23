export type MediaType = 'MOVIE' | 'TV_SERIES' | 'VARIETY' | 'MUSIC' | 'OTHER';

export type SearchType = MediaType | 'ACTOR' | 'CHARACTER';
export type SearchScope = 'ALL' | SearchType;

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
  slug: string;
  title: string;
  originalTitle: string | null;
  backdropUrl: string;
  logoUrl: string | null;
  releaseYear: number | null;
  viewingSources: ViewingSource[];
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
  popularSongs: SongCardSummary[];
  popularMovies: MovieCardSummary[];
  popularTvSeries: MovieCardSummary[];
  popularVarietyShows: MovieCardSummary[];
  starCategories: StarCategory[];
  categories: HomeCategory[];
}

export interface SongArtistSummary {
  id: number;
  slug: string;
  name: string;
}

export interface SongCardSummary {
  id: number;
  slug: string;
  title: string;
  posterUrl: string | null;
  releaseYear: number | null;
  albumName: string | null;
  artists: SongArtistSummary[];
}

export interface StarCategory {
  key: string;
  title: string;
  items: PopularActorSummary[];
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
  platformKey: string;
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
  characterName: string | null;
}

export interface ActorFilmographyItem extends MovieCardSummary {
  isRepresentative: boolean;
  billingOrder: number;
  characterName: string | null;
}

export interface MovieDetail {
  id: number;
  slug: string;
  title: string;
  originalTitle: string | null;
  mediaType: MediaType | string;
  posterUrl: string | null;
  backdropUrl: string | null;
  logoUrl: string | null;
  synopsis: string | null;
  releaseDate: string | null;
  releaseYear: number | null;
  runtimeMinutes: number | null;
  durationSeconds: number | null;
  albumName: string | null;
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
  deathDate: string | null;
  countryRegion: string | null;
  occupations: string[];
  biography: string | null;
  knownFor: string | null;
  movieCount: number;
  movies: ActorFilmographyItem[];
}

export interface SearchItem {
  type: SearchType | string;
  id: number;
  slug: string;
  title: string;
  originalTitle: string | null;
  imageUrl: string | null;
  releaseYear: number | null;
  subtitle: string | null;
  albumName: string | null;
  artists: SongArtistSummary[];
  movieId: number | null;
  movieSlug: string | null;
  movieTitle: string | null;
  actorId: number | null;
  actorSlug: string | null;
  actorName: string | null;
  characterName: string | null;
}

export interface SearchResponse {
  query: string;
  page: number;
  pageSize: number;
  total: number;
  totalPages: number;
  items: SearchItem[];
}
