<script setup lang="ts">
import type { MovieDetail } from '~/types/catalog'
import {
  formatFullDate,
  formatMediaEyebrow,
  formatMediaType,
  formatResourceType,
  formatRuntime,
  formatScore,
  imagePlaceholderUrl,
  moviePathBySlug,
  safeExternalUrl,
  safeDecodeRouteParam,
  truncateText,
} from '~/utils/media'

definePageMeta({
  key: route => route.fullPath,
})

const route = useRoute()
const runtimeConfig = useRuntimeConfig()

const requestedSlug = computed(() => {
  const raw = route.params.slug
  const value = Array.isArray(raw) ? raw[0] : raw
  return safeDecodeRouteParam(value ?? '')
})

const { data, error } = await useFetch<MovieDetail>(
  () => `/api/movies/${encodeURIComponent(requestedSlug.value)}`,
  {
    baseURL: runtimeConfig.public.apiBase as string,
    key: `movie-detail-${requestedSlug.value}`,
  },
)

if (error.value || !data.value) {
  const responseStatus = error.value?.statusCode
  const statusCode = responseStatus === 400 || responseStatus === 404 ? 404 : 500
  throw createError({
    statusCode,
    statusMessage: statusCode === 404 ? '未找到这部电影' : '电影资料加载失败',
    fatal: true,
  })
}

const movie = data.value

if (requestedSlug.value !== movie.slug) {
  await navigateTo(moviePathBySlug(movie.slug), { redirectCode: 301, replace: true })
}

const posterFailed = ref(false)
const posterLoaded = ref(false)
const posterPlaceholderFailed = ref(false)
const posterImage = ref<HTMLImageElement | null>(null)
const posterPlaceholderUrl = computed(() => imagePlaceholderUrl(movie.posterUrl))
watch(
  () => movie.posterUrl,
  () => {
    posterFailed.value = false
    posterLoaded.value = false
    posterPlaceholderFailed.value = false
  },
)

onMounted(() => {
  const image = posterImage.value
  if (!image?.complete) return
  if (image.naturalWidth > 0) posterLoaded.value = true
  else posterFailed.value = true
})

const runtimeLabel = formatRuntime(movie.runtimeMinutes)
const releaseDateLabel = formatFullDate(movie.releaseDate)
const genres = (movie.genres ?? []).filter(genre => genre.name)
const cast = (movie.cast ?? []).filter(person => person.slug)
const relatedMovies = (movie.relatedMovies ?? []).filter(item => item.slug)
const ratings = (movie.ratings ?? []).filter(rating => rating.sourceName)
const viewingSources = (movie.viewingSources ?? []).flatMap((source) => {
  const href = safeExternalUrl(source.watchUrl)
  return href ? [{ ...source, href }] : []
})

const heroFacts = [
  movie.releaseYear ? `${movie.releaseYear}` : '',
  runtimeLabel,
  movie.countryRegion ?? '',
  movie.language ?? '',
].filter(Boolean)

const archiveRows = [
  { label: '上映日期', value: releaseDateLabel },
  { label: '片长', value: runtimeLabel },
  { label: '国家 / 地区', value: movie.countryRegion ?? '' },
  { label: '语言', value: movie.language ?? '' },
  { label: '导演', value: movie.directors.join('、') },
  { label: '编剧', value: movie.writers.join('、') },
  { label: '制片公司', value: movie.productionCompanies.join('、'), wide: true },
].filter(row => row.value)

const metaTitle = movie.releaseYear ? `${movie.title} (${movie.releaseYear})` : movie.title
const metaDescription = truncateText(movie.synopsis, 150)
  || `${movie.title}的电影详情、主创阵容与相关作品。`

useSeoMeta({
  title: `${metaTitle} · Idol Finder`,
  description: metaDescription,
  ogTitle: `${metaTitle} · Idol Finder`,
  ogDescription: metaDescription,
  ogType: 'video.movie',
  ogImage: movie.posterUrl || movie.backdropUrl || '',
})
</script>

<template>
  <div class="detail-page">
    <DetailBackdrop :src="movie.backdropUrl" variant="movie" />

    <main class="detail-main">
      <div class="detail-shell">
        <nav class="detail-breadcrumb" aria-label="面包屑导航">
          <NuxtLink to="/" class="detail-breadcrumb__back">
            <UIcon name="i-mdi-arrow-left" aria-hidden="true" />
            <span>首页</span>
          </NuxtLink>
          <span class="detail-breadcrumb__sep" aria-hidden="true">/</span>
          <span>{{ formatMediaType(movie.mediaType) }}</span>
          <span class="detail-breadcrumb__sep" aria-hidden="true">/</span>
          <span class="detail-breadcrumb__current" aria-current="page">{{ movie.title }}</span>
        </nav>

        <header class="movie-hero">
          <div class="movie-poster">
            <img
              v-if="posterPlaceholderUrl && !posterFailed && !posterPlaceholderFailed"
              :src="posterPlaceholderUrl"
              alt=""
              aria-hidden="true"
              class="movie-poster__blur"
              :class="{ 'is-hidden': posterLoaded }"
              loading="eager"
              decoding="async"
              @error="posterPlaceholderFailed = true"
            >
            <img
              v-if="movie.posterUrl && !posterFailed"
              ref="posterImage"
              :src="movie.posterUrl"
              :alt="`《${movie.title}》电影海报`"
              class="movie-poster__image"
              :class="{ 'is-loaded': posterLoaded }"
              width="500"
              height="750"
              loading="eager"
              decoding="async"
              fetchpriority="high"
              @load="posterLoaded = true"
              @error="posterFailed = true"
            >
            <div v-else class="movie-poster__placeholder" aria-hidden="true">
              <UIcon name="i-mdi-movie-open-outline" />
            </div>
            <div class="movie-poster__glow" aria-hidden="true" />
          </div>

          <div class="movie-hero__content">
            <p class="detail-eyebrow">
              <UIcon name="i-mdi-movie-open-star-outline" aria-hidden="true" />
              <span>{{ formatMediaEyebrow(movie.mediaType) }}</span>
            </p>

            <h1 class="detail-title">
              {{ movie.title }}
            </h1>
            <p v-if="movie.originalTitle" class="detail-original">
              {{ movie.originalTitle }}
            </p>

            <ul v-if="genres.length" class="genre-tags" aria-label="影片类型">
              <li v-for="genre in genres" :key="genre.id">
                {{ genre.name }}
              </li>
            </ul>

            <p v-if="heroFacts.length" class="movie-hero__facts">
              <template v-for="(fact, index) in heroFacts" :key="`${index}-${fact}`">
                <span v-if="index > 0" class="movie-hero__dot" aria-hidden="true">·</span>
                <span>{{ fact }}</span>
              </template>
            </p>

            <p v-if="movie.synopsis" class="movie-hero__synopsis">
              {{ movie.synopsis }}
            </p>
          </div>
        </header>

        <section
          v-if="archiveRows.length"
          class="detail-section"
          aria-labelledby="movie-archive-title"
        >
          <header class="detail-section__header">
            <div>
              <p class="detail-eyebrow">
                <span>Dossier</span>
              </p>
              <h2 id="movie-archive-title" class="detail-section__title">
                影片档案
              </h2>
            </div>
            <span class="detail-section__meta">{{ formatMediaType(movie.mediaType) }}资料</span>
          </header>

          <div class="archive-panel">
            <div
              v-for="row in archiveRows"
              :key="row.label"
              class="archive-item"
              :class="{ 'archive-item--wide': 'wide' in row && row.wide }"
            >
              <span class="archive-item__label">{{ row.label }}</span>
              <span class="archive-item__value">{{ row.value }}</span>
            </div>
          </div>
        </section>

        <section
          v-if="ratings.length"
          class="detail-section"
          aria-labelledby="movie-ratings-title"
        >
          <header class="detail-section__header">
            <div>
              <p class="detail-eyebrow">
                <span>Ratings</span>
              </p>
              <h2 id="movie-ratings-title" class="detail-section__title">
                评分口碑
              </h2>
            </div>
            <span class="detail-section__meta">{{ ratings.length }} 个来源</span>
          </header>

          <div class="rating-grid">
            <article
              v-for="rating in ratings"
              :key="rating.sourceName"
              class="rating-card"
            >
              <div class="rating-card__head">
                <span class="rating-card__source">{{ rating.sourceName }}</span>
                <span class="rating-card__scale">
                  原始 {{ rating.score }} / {{ rating.maxScore }}
                </span>
              </div>
              <p class="rating-card__score">
                {{ formatScore(rating.score, rating.maxScore) }}
                <span>/ 10</span>
              </p>
              <p v-if="rating.ratingCount != null" class="rating-card__count">
                {{ rating.ratingCount.toLocaleString('zh-CN') }} 人评分
              </p>
            </article>
          </div>
        </section>

        <section
          v-if="viewingSources.length"
          class="detail-section"
          aria-labelledby="movie-sources-title"
        >
          <header class="detail-section__header">
            <div>
              <p class="detail-eyebrow">
                <span>Where to Watch</span>
              </p>
              <h2 id="movie-sources-title" class="detail-section__title">
                合法观看渠道
              </h2>
            </div>
            <span class="detail-section__meta">{{ viewingSources.length }} 个入口</span>
          </header>

          <div class="source-grid">
            <a
              v-for="source in viewingSources"
              :key="`${source.platformName}-${source.resourceType}-${source.region}`"
              :href="source.href"
              class="source-card"
              target="_blank"
              rel="noopener noreferrer"
            >
              <span class="source-card__icon" aria-hidden="true">
                <UIcon name="i-mdi-play-circle-outline" />
              </span>
              <span class="source-card__body">
                <span class="source-card__platform">{{ source.platformName }}</span>
                <span class="source-card__meta">
                  {{ formatResourceType(source.resourceType) }} · {{ source.region }}
                </span>
              </span>
              <UIcon
                name="i-mdi-open-in-new"
                class="source-card__arrow"
                aria-hidden="true"
              />
            </a>
          </div>
        </section>

        <section
          v-if="cast.length"
          class="detail-section"
          aria-labelledby="movie-cast-title"
        >
          <header class="detail-section__header">
            <div>
              <p class="detail-eyebrow">
                <span>Cast</span>
              </p>
              <h2 id="movie-cast-title" class="detail-section__title">
                演员阵容
              </h2>
            </div>
            <span class="detail-section__meta">{{ cast.length }} 位演职人员</span>
          </header>

          <div class="detail-rail">
            <PersonDiscoveryCard
              v-for="person in cast"
              :key="person.id"
              :person="person"
            />
          </div>
        </section>

        <section
          v-if="relatedMovies.length"
          class="detail-section"
          aria-labelledby="movie-related-title"
        >
          <header class="detail-section__header">
            <div>
              <p class="detail-eyebrow">
                <span>More Like This</span>
              </p>
              <h2 id="movie-related-title" class="detail-section__title">
                同类型推荐
              </h2>
            </div>
            <span class="detail-section__meta">{{ relatedMovies.length }} 部</span>
          </header>

          <div class="detail-rail detail-rail--movies">
            <MovieDiscoveryCard
              v-for="item in relatedMovies"
              :key="item.id"
              :movie="item"
            />
          </div>
        </section>
      </div>
    </main>
  </div>
</template>

<style scoped>
.detail-page {
  position: relative;
  min-height: 100vh;
  background: #000;
  color: #fff;
}

.detail-main {
  position: relative;
  z-index: 10;
  min-height: 100vh;
  padding: clamp(108px, 13vh, 148px) 0 clamp(72px, 8vw, 112px);
}

.detail-shell {
  width: 100%;
  max-width: 1400px;
  margin: 0 auto;
  padding: 0 clamp(20px, 5vw, 72px);
}

.detail-breadcrumb {
  display: flex;
  align-items: center;
  gap: 9px;
  min-width: 0;
  margin-bottom: clamp(28px, 3.6vw, 48px);
  color: rgb(232 239 248 / 48%);
  font-size: 12px;
  font-weight: 500;
  line-height: 1.4;
  letter-spacing: 0.02em;
}

.detail-breadcrumb__back {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  flex: none;
  padding: 6px 10px;
  margin-left: -10px;
  border-radius: 999px;
  outline: none;
  color: rgb(255 255 255 / 76%);
  text-decoration: none;
  transition:
    color 180ms ease,
    background-color 180ms ease;
}

.detail-breadcrumb__back:hover {
  background: rgb(255 255 255 / 7%);
  color: #fff;
}

.detail-breadcrumb__back:focus-visible {
  outline: 2px solid rgb(215 235 255 / 86%);
  outline-offset: 2px;
}

.detail-breadcrumb__sep {
  flex: none;
  color: rgb(255 255 255 / 22%);
}

.detail-breadcrumb__current {
  min-width: 0;
  overflow: hidden;
  color: rgb(244 248 255 / 76%);
  text-overflow: ellipsis;
  white-space: nowrap;
}

.movie-hero {
  display: grid;
  grid-template-columns: clamp(230px, 24vw, 340px) minmax(0, 1fr);
  gap: clamp(32px, 4.6vw, 68px);
  align-items: start;
}

.movie-poster {
  position: relative;
  width: 100%;
  aspect-ratio: 2 / 3;
  overflow: hidden;
  border: 1px solid rgb(255 255 255 / 14%);
  border-radius: 24px;
  background:
    radial-gradient(circle at 50% 18%, rgb(255 255 255 / 13%), transparent 58%),
    linear-gradient(155deg, #20242b, #07080a);
  box-shadow:
    0 36px 96px rgb(0 0 0 / 58%),
    0 8px 24px rgb(0 0 0 / 34%),
    inset 0 1px 0 rgb(255 255 255 / 12%);
  isolation: isolate;
}

.movie-poster__image {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  opacity: 0.42;
  filter: blur(22px) saturate(0.8) contrast(0.98);
  transform: scale(1.06);
  transition:
    opacity 460ms ease,
    filter 760ms cubic-bezier(0.22, 1, 0.36, 1),
    transform 760ms cubic-bezier(0.22, 1, 0.36, 1);
}

.movie-poster__image.is-loaded {
  opacity: 1;
  filter: blur(0) saturate(1) contrast(1);
  transform: scale(1);
}

.movie-poster__blur {
  position: absolute;
  inset: 0;
  z-index: -1;
  width: 100%;
  height: 100%;
  object-fit: cover;
  opacity: 0.72;
  filter: blur(28px) saturate(0.82) brightness(0.76);
  transform: scale(1.15);
  transition:
    opacity 460ms ease,
    filter 760ms cubic-bezier(0.22, 1, 0.36, 1),
    transform 760ms cubic-bezier(0.22, 1, 0.36, 1);
  pointer-events: none;
}

.movie-poster__blur.is-hidden {
  opacity: 0;
}

.movie-poster__placeholder {
  position: absolute;
  inset: 0;
  display: grid;
  place-items: center;
  color: rgb(255 255 255 / 24%);
  font-size: 76px;
}

.movie-poster__glow {
  position: absolute;
  inset: 0;
  background:
    linear-gradient(180deg, rgb(255 255 255 / 6%) 0%, transparent 22%, transparent 78%, rgb(0 0 0 / 24%) 100%);
  pointer-events: none;
}

.movie-hero__content {
  min-width: 0;
  padding-top: clamp(2px, 0.8vw, 12px);
}

.detail-eyebrow {
  display: flex;
  align-items: center;
  gap: 7px;
  margin: 0;
  color: rgb(226 236 248 / 56%);
  font-family: var(--font-display), var(--font-sans);
  font-size: 10px;
  font-weight: 650;
  line-height: 1.2;
  letter-spacing: 0.2em;
  text-transform: uppercase;
}

.detail-title {
  margin: 14px 0 0;
  color: #fff;
  font-family: var(--font-display), var(--font-sans);
  font-size: clamp(40px, 5.6vw, 72px);
  font-variation-settings: "wght" 760;
  font-weight: 760;
  line-height: 1.03;
  letter-spacing: -0.05em;
  text-wrap: balance;
  overflow-wrap: anywhere;
  text-shadow: 0 6px 34px rgb(0 0 0 / 55%);
}

.detail-original {
  max-width: 62ch;
  margin: 12px 0 0;
  color: rgb(232 239 248 / 58%);
  font-family: var(--font-sans);
  font-size: clamp(16px, 1.55vw, 21px);
  font-weight: 450;
  line-height: 1.42;
  letter-spacing: 0.01em;
  overflow-wrap: anywhere;
  text-shadow: 0 2px 16px rgb(0 0 0 / 46%);
}

.genre-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  padding: 0;
  margin: 20px 0 0;
  list-style: none;
}

.genre-tags li {
  padding: 7px 11px;
  border: 1px solid rgb(255 255 255 / 15%);
  border-radius: 999px;
  background: rgb(255 255 255 / 6%);
  color: rgb(255 255 255 / 82%);
  font-size: 11px;
  font-weight: 540;
  line-height: 1;
  letter-spacing: 0.04em;
  backdrop-filter: blur(12px);
}

.movie-hero__facts {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 9px;
  margin: 18px 0 0;
  color: rgb(240 245 252 / 72%);
  font-size: 14px;
  font-weight: 500;
  line-height: 1.6;
  letter-spacing: 0.01em;
}

.movie-hero__dot {
  color: rgb(255 255 255 / 28%);
}

.movie-hero__synopsis {
  max-width: 68ch;
  margin: 22px 0 0;
  color: rgb(235 241 248 / 80%);
  font-size: clamp(14px, 1.12vw, 16px);
  line-height: 1.88;
  text-shadow: 0 1px 12px rgb(0 0 0 / 42%);
}

.detail-section {
  margin-top: clamp(40px, 4.8vw, 66px);
}

.detail-section__header {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 20px;
  margin-bottom: 16px;
}

.detail-section__title {
  margin: 6px 0 0;
  color: #fff;
  font-family: var(--font-display), var(--font-sans);
  font-size: clamp(23px, 2.3vw, 32px);
  font-variation-settings: "wght" 720;
  font-weight: 720;
  line-height: 1.1;
  letter-spacing: -0.035em;
  text-shadow: 0 3px 20px rgb(0 0 0 / 42%);
}

.detail-section__meta {
  flex: none;
  margin-bottom: 4px;
  color: rgb(232 239 248 / 46%);
  font-size: 11px;
  font-weight: 500;
  letter-spacing: 0.05em;
  white-space: nowrap;
}

.archive-panel {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 1px;
  overflow: hidden;
  border: 1px solid rgb(255 255 255 / 10%);
  border-radius: 22px;
  background: rgb(255 255 255 / 9%);
  box-shadow:
    0 24px 80px rgb(0 0 0 / 30%),
    inset 0 1px 0 rgb(255 255 255 / 6%);
  backdrop-filter: blur(26px) saturate(1.08);
}

.archive-item {
  display: grid;
  grid-template-columns: 88px minmax(0, 1fr);
  gap: 14px;
  align-items: start;
  padding: 16px 20px;
  background: rgb(9 11 15 / 72%);
}

.archive-item--wide {
  grid-column: 1 / -1;
}

.archive-item__label {
  color: rgb(226 236 248 / 46%);
  font-size: 12px;
  line-height: 1.7;
  letter-spacing: 0.02em;
}

.archive-item__value {
  color: rgb(247 250 255 / 90%);
  font-size: 13px;
  line-height: 1.7;
  overflow-wrap: anywhere;
}

.rating-grid,
.source-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
  gap: 12px;
}

.rating-card,
.source-card {
  border: 1px solid rgb(255 255 255 / 11%);
  border-radius: 18px;
  background:
    linear-gradient(145deg, rgb(255 255 255 / 7%), rgb(9 11 15 / 62%) 62%),
    #090b0f;
  box-shadow:
    0 18px 50px rgb(0 0 0 / 24%),
    inset 0 1px 0 rgb(255 255 255 / 7%);
  backdrop-filter: blur(22px) saturate(1.06);
}

.rating-card {
  padding: 16px 18px;
}

.rating-card__head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 14px;
}

.rating-card__source {
  color: rgb(247 250 255 / 88%);
  font-size: 13px;
  font-weight: 620;
  line-height: 1.4;
}

.rating-card__scale {
  color: rgb(232 239 248 / 42%);
  font-size: 10px;
  line-height: 1.4;
  white-space: nowrap;
}

.rating-card__score {
  margin: 14px 0 0;
  color: #fff;
  font-family: var(--font-display), var(--font-sans);
  font-size: clamp(32px, 3vw, 42px);
  font-weight: 720;
  line-height: 1;
  letter-spacing: -0.045em;
}

.rating-card__score span {
  margin-left: 4px;
  color: rgb(232 239 248 / 38%);
  font-family: var(--font-sans);
  font-size: 11px;
  font-weight: 500;
  letter-spacing: 0;
}

.rating-card__count {
  margin: 8px 0 0;
  color: rgb(232 239 248 / 48%);
  font-size: 11px;
}

.source-card {
  display: flex;
  align-items: center;
  gap: 12px;
  min-width: 0;
  padding: 14px 15px;
  outline: none;
  color: inherit;
  text-decoration: none;
  transition:
    border-color 180ms ease,
    background-color 180ms ease,
    transform 180ms ease;
}

.source-card:hover {
  border-color: rgb(255 255 255 / 25%);
  background:
    linear-gradient(145deg, rgb(255 255 255 / 11%), rgb(9 11 15 / 62%) 62%),
    #090b0f;
  transform: translateY(-2px);
}

.source-card:focus-visible {
  outline: 2px solid rgb(215 235 255 / 86%);
  outline-offset: 3px;
}

.source-card__icon {
  display: grid;
  flex: none;
  width: 36px;
  height: 36px;
  place-items: center;
  border: 1px solid rgb(255 255 255 / 12%);
  border-radius: 999px;
  background: rgb(255 255 255 / 8%);
  color: rgb(255 255 255 / 86%);
  font-size: 20px;
}

.source-card__body {
  display: flex;
  flex: 1;
  flex-direction: column;
  gap: 4px;
  min-width: 0;
}

.source-card__platform {
  overflow: hidden;
  color: rgb(247 250 255 / 92%);
  font-size: 13px;
  font-weight: 610;
  line-height: 1.4;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.source-card__meta {
  overflow: hidden;
  color: rgb(232 239 248 / 48%);
  font-size: 11px;
  line-height: 1.4;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.source-card__arrow {
  flex: none;
  color: rgb(255 255 255 / 42%);
  font-size: 16px;
  transition: color 180ms ease;
}

.source-card:hover .source-card__arrow {
  color: #fff;
}

.detail-rail {
  display: flex;
  gap: clamp(12px, 1.25vw, 18px);
  margin-inline: -2px;
  padding: 4px 2px 14px;
  overflow-x: auto;
  overflow-y: hidden;
  overscroll-behavior-inline: contain;
  scroll-padding-inline: 2px;
  scroll-snap-type: x proximity;
  scrollbar-width: none;
  -webkit-overflow-scrolling: touch;
}

.detail-rail::-webkit-scrollbar {
  display: none;
}

@media (max-width: 820px) {
  .movie-hero {
    grid-template-columns: 1fr;
    gap: 30px;
  }

  .movie-poster {
    width: min(66vw, 270px);
    justify-self: center;
    border-radius: 20px;
  }

  .archive-panel {
    grid-template-columns: 1fr;
  }

  .detail-eyebrow {
    justify-content: flex-start;
  }
}

@media (max-width: 640px) {
  .detail-main {
    padding-top: 104px;
    padding-bottom: 72px;
  }

  .detail-breadcrumb {
    margin-bottom: 24px;
    font-size: 11px;
  }

  .detail-breadcrumb__current {
    max-width: 34vw;
  }

  .detail-title {
    font-size: clamp(36px, 11vw, 52px);
  }

  .detail-original {
    font-size: 16px;
  }

  .movie-poster {
    width: min(68vw, 250px);
  }

  .movie-hero__synopsis {
    line-height: 1.82;
  }

  .archive-item {
    grid-template-columns: 78px minmax(0, 1fr);
    gap: 10px;
    padding: 14px 16px;
  }

  .detail-section__meta {
    font-size: 10px;
  }

  .rating-grid,
  .source-grid {
    grid-template-columns: 1fr;
  }

  .rating-card,
  .source-card {
    border-radius: 16px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .detail-breadcrumb__back {
    transition: none;
  }

  .movie-poster__image {
    transition: none;
  }

  .movie-poster__blur {
    transition: none;
  }

  .source-card,
  .source-card__arrow {
    transition: none;
  }

  .source-card:hover {
    transform: none;
  }
}
</style>
