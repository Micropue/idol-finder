<script setup lang="ts">
import type { MovieDetail } from '~/types/catalog'
import {
  actorPathBySlug,
  formatDurationSeconds,
  formatFullDate,
  imagePlaceholderUrl,
  safeImageUrl,
  songPathBySlug,
  truncateText,
} from '~/utils/media'
import { hasSafePlatformLink } from '~/utils/platforms'

definePageMeta({
  key: route => route.fullPath,
})

const route = useRoute()
const apiBase = useApiBase()

const requestedSlug = computed(() => {
  const raw = route.params.slug
  return Array.isArray(raw) ? (raw[0] ?? '') : (raw ?? '')
})

const { data, error } = await useFetch<MovieDetail>(
  () => `/api/movies/${encodeURIComponent(requestedSlug.value)}`,
  {
    baseURL: apiBase,
    key: `song-detail-${requestedSlug.value}`,
  },
)

if (error.value || !data.value) {
  const responseStatus = error.value?.statusCode
  const statusCode = responseStatus === 400 || responseStatus === 404 ? 404 : 500
  throw createError({
    statusCode,
    statusMessage: statusCode === 404 ? '未找到这首歌曲' : '歌曲资料加载失败',
    fatal: true,
  })
}

const song = data.value

if (song.mediaType !== 'MUSIC') {
  throw createError({
    statusCode: 404,
    statusMessage: '未找到这首歌曲',
    fatal: true,
  })
}

if (requestedSlug.value !== song.slug) {
  await navigateTo(songPathBySlug(song.slug), { redirectCode: 301, replace: true })
}

const coverFailed = ref(false)
const coverLoaded = ref(false)
const coverPlaceholderFailed = ref(false)
const coverImage = ref<HTMLImageElement | null>(null)
const safeCoverUrl = computed(() => safeImageUrl(song.posterUrl))
const safeBackdropUrl = computed(() => safeImageUrl(song.backdropUrl) || safeCoverUrl.value)
const safeOgImage = computed(() => safeCoverUrl.value || safeBackdropUrl.value)
const coverPlaceholderUrl = computed(() => imagePlaceholderUrl(safeCoverUrl.value))

watch(
  safeCoverUrl,
  () => {
    coverFailed.value = false
    coverLoaded.value = false
    coverPlaceholderFailed.value = false
  },
)

onMounted(() => {
  const image = coverImage.value
  if (!image?.complete) return
  if (image.naturalWidth > 0) coverLoaded.value = true
  else coverFailed.value = true
})

const artists = computed(() => (
  (song.cast ?? []).filter(person => person.name?.trim())
))
const artistCards = computed(() => (
  artists.value.filter(person => Boolean(person.slug))
))
const heroArtists = computed(() => {
  if (artists.value.length) {
    return artists.value.map(person => ({
      key: `cast-${person.id}`,
      name: person.name,
      slug: person.slug,
    }))
  }
  return (song.directors ?? [])
    .map(name => name.trim())
    .filter(Boolean)
    .map((name, index) => ({
      key: `director-${index}-${name}`,
      name,
      slug: '',
    }))
})

const genres = computed(() => (song.genres ?? []).filter(genre => genre.name))
const relatedSongs = computed(() => (
  (song.relatedMovies ?? []).filter(item => item.slug)
))
const viewingSources = computed(() => (
  (song.viewingSources ?? []).filter(hasSafePlatformLink)
))

const durationLabel = formatDurationSeconds(song.durationSeconds)
const releaseDateLabel = formatFullDate(song.releaseDate)

const heroFacts = [
  song.releaseYear ? `${song.releaseYear}` : '',
  durationLabel,
  song.countryRegion ?? '',
  song.language ?? '',
].filter(Boolean)

const archiveRows = [
  { label: '发行日期', value: releaseDateLabel },
  { label: '歌曲时长', value: durationLabel },
  { label: '所属专辑', value: song.albumName ?? '', wide: true },
  { label: '国家 / 地区', value: song.countryRegion ?? '' },
  { label: '语言', value: song.language ?? '' },
  { label: '词曲作者', value: song.writers.join('、') },
  { label: '制作公司', value: song.productionCompanies.join('、'), wide: true },
].filter(row => row.value)

const artistRailRef = ref<HTMLElement | null>(null)
const relatedRailRef = ref<HTMLElement | null>(null)
const {
  isDragging: isArtistRailDragging,
  isScrollable: isArtistRailScrollable,
} = useHorizontalDragScroll(artistRailRef)
const {
  isDragging: isRelatedRailDragging,
  isScrollable: isRelatedRailScrollable,
} = useHorizontalDragScroll(relatedRailRef)

const metaTitle = song.releaseYear
  ? `${song.title} (${song.releaseYear})`
  : song.title
const metaDescription = truncateText(song.synopsis, 150)
  || `${song.title}的歌曲资料、歌手信息与收听入口。`

useSeoMeta({
  title: `${metaTitle} · 歌曲 · Idol Finder`,
  description: metaDescription,
  ogTitle: `${metaTitle} · Idol Finder`,
  ogDescription: metaDescription,
  ogType: 'music.song',
  ogImage: safeOgImage.value || undefined,
})
</script>

<template>
  <div class="detail-page">
    <DetailBackdrop :src="safeBackdropUrl" variant="actor" />

    <main class="detail-main">
      <div class="detail-shell">
        <nav class="detail-breadcrumb" aria-label="面包屑导航">
          <NuxtLink to="/" class="detail-breadcrumb__back">
            <UIcon name="i-mdi-arrow-left" aria-hidden="true" />
            <span>首页</span>
          </NuxtLink>
          <span class="detail-breadcrumb__sep" aria-hidden="true">/</span>
          <span>歌曲</span>
          <span class="detail-breadcrumb__sep" aria-hidden="true">/</span>
          <span class="detail-breadcrumb__current" aria-current="page">{{ song.title }}</span>
        </nav>

        <header class="song-hero">
          <div class="song-cover">
            <img
              v-if="coverPlaceholderUrl && !coverFailed && !coverPlaceholderFailed"
              :src="coverPlaceholderUrl"
              alt=""
              aria-hidden="true"
              class="song-cover__blur"
              :class="{ 'is-hidden': coverLoaded }"
              loading="eager"
              decoding="async"
              @error="coverPlaceholderFailed = true"
            >
            <img
              v-if="safeCoverUrl && !coverFailed"
              ref="coverImage"
              :src="safeCoverUrl"
              :alt="`《${song.title}》歌曲封面`"
              class="song-cover__image"
              :class="{ 'is-loaded': coverLoaded }"
              width="600"
              height="600"
              loading="eager"
              decoding="async"
              fetchpriority="high"
              @load="coverLoaded = true"
              @error="coverFailed = true"
            >
            <div v-else class="song-cover__placeholder" aria-hidden="true">
              <UIcon name="i-mdi-music-note" />
            </div>
            <div class="song-cover__glow" aria-hidden="true" />
          </div>

          <div class="song-hero__content">
            <h1 class="detail-title">
              {{ song.title }}
            </h1>
            <p v-if="song.originalTitle" class="detail-original">
              {{ song.originalTitle }}
            </p>

            <p v-if="heroArtists.length" class="song-hero__artists" aria-label="歌手">
              <span class="song-hero__artists-label">演唱</span>
              <span class="song-hero__artists-list">
                <template v-for="(artist, index) in heroArtists" :key="artist.key">
                  <span v-if="index > 0" class="song-hero__artist-sep" aria-hidden="true">、</span>
                  <NuxtLink
                    v-if="artist.slug"
                    :to="actorPathBySlug(artist.slug)"
                    class="song-hero__artist-link"
                  >
                    {{ artist.name }}
                  </NuxtLink>
                  <span v-else>{{ artist.name }}</span>
                </template>
              </span>
            </p>

            <ul v-if="genres.length" class="genre-tags" aria-label="歌曲类型">
              <li v-for="genre in genres" :key="genre.id">
                {{ genre.name }}
              </li>
            </ul>

            <p v-if="heroFacts.length" class="song-hero__facts">
              <template v-for="(fact, index) in heroFacts" :key="`${index}-${fact}`">
                <span v-if="index > 0" class="song-hero__dot" aria-hidden="true">·</span>
                <span>{{ fact }}</span>
              </template>
            </p>

            <p v-if="song.synopsis" class="song-hero__synopsis">
              {{ song.synopsis }}
            </p>
          </div>
        </header>

        <section
          v-if="archiveRows.length"
          class="detail-section"
          aria-labelledby="song-archive-title"
        >
          <header class="detail-section__header">
            <div>
              <h2 id="song-archive-title" class="detail-section__title">
                歌曲档案
              </h2>
            </div>
            <span class="detail-section__meta">歌曲资料</span>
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
          v-if="viewingSources.length"
          class="detail-section"
          aria-labelledby="song-sources-title"
        >
          <header class="detail-section__header">
            <div>
              <h2 id="song-sources-title" class="detail-section__title">
                收听渠道
              </h2>
            </div>
            <span class="detail-section__meta">{{ viewingSources.length }} 个入口</span>
          </header>

          <div class="source-row">
            <PlatformButton
              v-for="source in viewingSources"
              :key="`${source.platformKey}-${source.resourceType}-${source.region}`"
              :source="source"
              :media-title="song.title"
            />
          </div>
        </section>

        <section
          v-if="artistCards.length"
          class="detail-section"
          aria-labelledby="song-artists-title"
        >
          <header class="detail-section__header">
            <div>
              <h2 id="song-artists-title" class="detail-section__title">
                歌手
              </h2>
            </div>
            <span class="detail-section__meta">{{ artistCards.length }} 位歌手</span>
          </header>

          <div
            ref="artistRailRef"
            class="detail-rail"
            :class="{
              'is-draggable': isArtistRailScrollable,
              'is-dragging': isArtistRailDragging,
            }"
          >
            <PersonDiscoveryCard
              v-for="artist in artistCards"
              :key="artist.id"
              :person="artist"
              :subtitle="artist.originalName || '歌手'"
            />
          </div>
        </section>

        <section
          v-if="relatedSongs.length"
          class="detail-section"
          aria-labelledby="song-related-title"
        >
          <header class="detail-section__header">
            <div>
              <h2 id="song-related-title" class="detail-section__title">
                同类型推荐
              </h2>
            </div>
            <span class="detail-section__meta">{{ relatedSongs.length }} 首</span>
          </header>

          <div
            ref="relatedRailRef"
            class="detail-rail detail-rail--songs"
            :class="{
              'is-draggable': isRelatedRailScrollable,
              'is-dragging': isRelatedRailDragging,
            }"
          >
            <MovieDiscoveryCard
              v-for="item in relatedSongs"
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

.song-hero {
  display: grid;
  grid-template-columns: clamp(240px, 28vw, 360px) minmax(0, 1fr);
  gap: clamp(32px, 4.8vw, 72px);
  align-items: start;
}

.song-cover {
  position: relative;
  width: 100%;
  aspect-ratio: 1;
  overflow: hidden;
  border: 1px solid rgb(255 255 255 / 15%);
  border-radius: 26px;
  background:
    radial-gradient(circle at 50% 22%, rgb(255 255 255 / 14%), transparent 58%),
    linear-gradient(155deg, #20242b, #07080a);
  box-shadow:
    0 38px 100px rgb(0 0 0 / 58%),
    0 10px 28px rgb(0 0 0 / 36%),
    inset 0 1px 0 rgb(255 255 255 / 12%);
  isolation: isolate;
}

.song-cover__image {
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

.song-cover__image.is-loaded {
  opacity: 1;
  filter: blur(0) saturate(1) contrast(1);
  transform: scale(1);
}

.song-cover__blur {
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

.song-cover__blur.is-hidden {
  opacity: 0;
}

.song-cover__placeholder {
  position: absolute;
  inset: 0;
  display: grid;
  place-items: center;
  color: rgb(255 255 255 / 28%);
  font-size: 84px;
}

.song-cover__glow {
  position: absolute;
  inset: 0;
  background:
    linear-gradient(180deg, rgb(255 255 255 / 6%) 0%, transparent 22%, transparent 78%, rgb(0 0 0 / 22%) 100%);
  pointer-events: none;
}

.song-hero__content {
  min-width: 0;
  padding-top: clamp(2px, 0.8vw, 12px);
}

.detail-title {
  margin: 0;
  color: #fff;
  font-family: var(--font-display), var(--font-sans);
  font-size: clamp(40px, 5.4vw, 70px);
  font-variation-settings: "wght" 760;
  font-weight: 760;
  line-height: 1.04;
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

.song-hero__artists {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 9px 12px;
  margin: 20px 0 0;
  color: rgb(244 248 255 / 92%);
  font-size: clamp(17px, 1.55vw, 21px);
  font-weight: 600;
  line-height: 1.45;
}

.song-hero__artists-label {
  flex: none;
  color: rgb(232 239 248 / 46%);
  font-size: 11px;
  font-weight: 540;
  letter-spacing: 0.08em;
}

.song-hero__artists-list {
  min-width: 0;
  overflow-wrap: anywhere;
}

.song-hero__artist-link {
  border-radius: 4px;
  outline: none;
  color: inherit;
  text-decoration: underline;
  text-decoration-color: rgb(255 255 255 / 20%);
  text-underline-offset: 4px;
  transition:
    color 180ms ease,
    text-decoration-color 180ms ease;
}

.song-hero__artist-link:hover {
  color: #fff;
  text-decoration-color: rgb(255 255 255 / 76%);
}

.song-hero__artist-link:focus-visible {
  outline: 2px solid rgb(215 235 255 / 86%);
  outline-offset: 2px;
}

.song-hero__artist-sep {
  color: rgb(255 255 255 / 32%);
}

.genre-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  padding: 0;
  margin: 18px 0 0;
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

.song-hero__facts {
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

.song-hero__dot {
  color: rgb(255 255 255 / 28%);
}

.song-hero__synopsis {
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
  margin: 0;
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

.source-row {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 14px;
  min-height: 48px;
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

.detail-rail--songs :deep(.movie-card) {
  flex-basis: clamp(148px, 13.5vw, 188px);
}

.detail-rail.is-draggable,
.detail-rail.is-draggable :deep(a) {
  cursor: grab;
}

.detail-rail.is-dragging {
  scroll-snap-type: none;
  cursor: grabbing;
  user-select: none;
}

.detail-rail.is-dragging :deep(*) {
  cursor: grabbing;
  user-select: none;
}

@media (max-width: 820px) {
  .song-hero {
    grid-template-columns: 1fr;
    gap: 30px;
  }

  .song-cover {
    width: min(72vw, 320px);
    justify-self: center;
    border-radius: 24px;
  }

  .archive-panel {
    grid-template-columns: 1fr;
  }

  .archive-item--wide {
    grid-column: auto;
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

  .song-cover {
    width: min(76vw, 280px);
  }

  .song-hero__artists {
    font-size: 17px;
  }

  .song-hero__synopsis {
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

  .detail-rail--songs :deep(.movie-card) {
    flex-basis: 148px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .detail-breadcrumb__back,
  .song-hero__artist-link,
  .song-cover__image,
  .song-cover__blur {
    transition: none;
  }
}
</style>
