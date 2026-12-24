export type AdminMediaType = 'MOVIE' | 'TV_SERIES' | 'VARIETY' | 'MUSIC' | 'OTHER'
export type AdminAliasType =
  | 'ALIAS'
  | 'FOREIGN'
  | 'STAGE'
  | 'FORMER'
  | 'NICKNAME'
  | 'ALTERNATIVE'
  | 'OTHER'

export interface AdminUser {
  id: number
  username: string
  displayName: string
  role: string
}

export interface AdminAuthSession {
  user: AdminUser
  csrfToken: string
}

export interface AdminAlias {
  alias: string
  aliasType: AdminAliasType
}

export interface AdminProvider {
  key: string
  name: string
  hosts: string[]
}

export interface AdminIdNameOption {
  id: number
  name: string
}

export interface AdminRemoteOption {
  value: number
  label: string
  description?: string
  mediaType?: AdminMediaType
  posterUrl?: string | null
  backdropUrl?: string | null
  hasBackdrop?: boolean
}

export interface AdminMeta {
  mediaTypes: AdminMediaType[]
  aliasTypes: AdminAliasType[]
  resourceTypes: string[]
  genders: string[]
  providers: AdminProvider[]
  genres: AdminIdNameOption[]
}

export interface AdminFilterOptions {
  actorOccupations: string[]
  actorCountries: string[]
  logOperators: string[]
  logEntityTypes: string[]
}

export interface AdminFilterChip {
  key: string
  label: string
}

export interface AdminLogItem {
  id: number
  operatorUsername: string
  action: string
  entityType: string
  entityId: number | null
  result: string
  summary: string | null
  ipAddress: string | null
  createdAt: string
}

export interface AdminOverview {
  movies: number
  tvSeries: number
  varietyShows: number
  songs: number
  otherWorks: number
  actors: number
  characters: number
  genres: number
  viewingSources: number
  featuredSlots: number
  missingPoster: number
  missingBackdrop: number
  recentLogs: AdminLogItem[]
}

export interface AdminPage<T> {
  items: T[]
  page: number
  pageSize: number
  total: number
  totalPages: number
}

export interface AdminWorkSummary {
  id: number
  title: string
  originalTitle: string | null
  mediaType: AdminMediaType
  posterUrl: string | null
  backdropUrl: string | null
  releaseDate: string | null
  releaseYear: number | null
  castCount: number
  sourceCount: number
  featured: boolean
  deleted: boolean
  updatedAt: string
}

export interface AdminViewingSource {
  platformCode: string
  watchUrl: string
  resourceType: string
  region: string
}

export interface AdminRating {
  sourceName: string
  score: number
  maxScore: number
  ratingCount: number | null
  sourceUrl: string | null
  authorizationNote: string | null
}

export interface AdminCastMember {
  actorId: number
  actorName?: string
  characterId: number | null
  characterName?: string | null
  billingOrder: number
  isRepresentative: boolean
}

export interface AdminWorkInput {
  title: string
  originalTitle: string | null
  mediaType: AdminMediaType
  posterUrl: string | null
  backdropUrl: string | null
  logoUrl: string | null
  synopsis: string | null
  releaseDate: string | null
  countryRegion: string | null
  language: string | null
  runtimeMinutes: number | null
  durationSeconds: number | null
  albumName: string | null
  directors: string[]
  writers: string[]
  productionCompanies: string[]
  genreIds: number[]
  aliases: AdminAlias[]
  viewingSources: AdminViewingSource[]
  ratings: AdminRating[]
  cast: AdminCastMember[]
}

export interface AdminWork extends AdminWorkInput {
  id: number
  deleted: boolean
  updatedAt: string
  cast: AdminCastMember[]
}

export interface AdminActorSummary {
  id: number
  name: string
  originalName: string | null
  photoUrl: string | null
  countryRegion: string | null
  occupations: string[]
  workCount: number
  deleted: boolean
  updatedAt: string
}

export interface AdminActorWorkLink {
  movieId: number
  movieTitle?: string
  characterId: number | null
  characterName?: string | null
  billingOrder: number
  isRepresentative: boolean
}

export interface AdminActorInput {
  name: string
  originalName: string | null
  photoUrl: string | null
  gender: string | null
  birthDate: string | null
  countryRegion: string | null
  occupations: string[]
  biography: string | null
  aliases: AdminAlias[]
  works: AdminActorWorkLink[]
}

export interface AdminActor extends AdminActorInput {
  id: number
  deleted: boolean
  updatedAt: string
}

export interface AdminCharacterAppearance {
  movieId: number
  movieTitle: string
  actors: AdminIdNameOption[]
}

export interface AdminCharacterSummary {
  id: number
  name: string
  imageUrl: string | null
  description: string | null
  movieCount: number
  actorCount: number
  deleted: boolean
  updatedAt: string
}

export interface AdminCharacterInput {
  name: string
  imageUrl: string | null
  description: string | null
  aliases: AdminAlias[]
}

export interface AdminCharacter extends AdminCharacterInput {
  id: number
  deleted: boolean
  updatedAt: string
  appearances: AdminCharacterAppearance[]
}

export interface AdminGenre {
  id: number
  name: string
  movieCount: number
  deleted: boolean
  updatedAt: string
}

export interface AdminFeaturedItem {
  sortOrder: number
  movieId: number
  title: string
  originalTitle: string | null
  posterUrl: string | null
  backdropUrl: string | null
  releaseYear: number | null
}

export interface AdminFeaturedResponse {
  items: AdminFeaturedItem[]
}

export type AdminSectionKey =
  | 'overview'
  | 'works'
  | 'actors'
  | 'characters'
  | 'genres'
  | 'featured'
  | 'logs'
  | 'account'
