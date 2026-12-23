<script setup lang="ts">
import type { MovieCardSummary } from '~/types/catalog'
import {
  formatMediaType,
  imagePlaceholderUrl,
  moviePathBySlug,
  safeImageUrl,
  songPathBySlug,
} from '~/utils/media'

const props = defineProps<{
  movie: MovieCardSummary
  roleName?: string | null
}>()

const posterFailed = ref(false)
const posterLoaded = ref(false)
const posterPlaceholderFailed = ref(false)
const posterImage = ref<HTMLImageElement | null>(null)
const safePosterUrl = computed(() => safeImageUrl(props.movie.posterUrl))
const posterPlaceholderUrl = computed(() => imagePlaceholderUrl(safePosterUrl.value))
const isMusic = computed(() => (
  String(props.movie.mediaType ?? '').toUpperCase() === 'MUSIC'
))
const targetHref = computed(() => (
  isMusic.value
    ? songPathBySlug(props.movie.slug)
    : moviePathBySlug(props.movie.slug)
))

watch(
  safePosterUrl,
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
</script>

<template>
  <NuxtLink
    :to="targetHref"
    class="movie-card"
    :class="{ 'movie-card--music': isMusic }"
  >
    <div class="movie-card__poster">
      <img
        v-if="posterPlaceholderUrl && !posterFailed && !posterPlaceholderFailed"
        :src="posterPlaceholderUrl"
        alt=""
        aria-hidden="true"
        class="movie-card__placeholder"
        :class="{ 'is-hidden': posterLoaded }"
        loading="lazy"
        decoding="async"
        @error="posterPlaceholderFailed = true"
      >
      <img
        v-if="safePosterUrl && !posterFailed"
        ref="posterImage"
        :src="safePosterUrl"
        :alt="isMusic ? `${movie.title}封面` : `${movie.title}海报`"
        class="movie-card__image"
        :class="{ 'is-loaded': posterLoaded }"
        width="300"
        height="450"
        loading="lazy"
        decoding="async"
        @load="posterLoaded = true"
        @error="posterFailed = true"
      >
      <span v-else class="movie-card__fallback" aria-hidden="true">
        <UIcon :name="isMusic ? 'i-mdi-music-note' : 'i-mdi-movie-open-outline'" />
      </span>
      <div class="movie-card__sheen" aria-hidden="true" />
    </div>
    <div class="movie-card__meta">
      <h3 class="movie-card__title" :title="movie.title">
        {{ movie.title }}
      </h3>
      <p
        v-if="movie.releaseYear || movie.originalTitle"
        class="movie-card__subtitle"
        :title="movie.originalTitle ?? undefined"
      >
        <span v-if="movie.releaseYear">{{ movie.releaseYear }}</span>
        <span v-if="movie.releaseYear && movie.originalTitle" aria-hidden="true"> · </span>
        <span v-if="movie.originalTitle">{{ movie.originalTitle }}</span>
      </p>
      <p v-else class="movie-card__subtitle">
        {{ formatMediaType(movie.mediaType) }}
      </p>
      <p v-if="roleName" class="movie-card__role" :title="roleName">
        {{ isMusic ? '演唱' : '饰' }} {{ roleName }}
      </p>
    </div>
  </NuxtLink>
</template>

<style scoped>
.movie-card {
  display: block;
  flex: 0 0 clamp(132px, 11.2vw, 164px);
  min-width: 0;
  border-radius: 14px;
  color: inherit;
  text-decoration: none;
  outline: none;
  scroll-snap-align: start;
  -webkit-tap-highlight-color: transparent;
}

.movie-card__poster {
  position: relative;
  aspect-ratio: 2 / 3;
  overflow: hidden;
  border: 1px solid rgb(255 255 255 / 10%);
  border-radius: 14px;
  background:
    radial-gradient(circle at 50% 20%, rgb(255 255 255 / 11%), transparent 58%),
    linear-gradient(155deg, #191b20, #07080a);
  box-shadow:
    0 14px 34px rgb(0 0 0 / 30%),
    inset 0 1px 0 rgb(255 255 255 / 5%);
  isolation: isolate;
  transition:
    border-color 220ms ease,
    transform 320ms cubic-bezier(0.22, 1, 0.36, 1);
}

.movie-card--music .movie-card__poster {
  aspect-ratio: 1;
}

.movie-card__image {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  opacity: 0.38;
  filter: blur(18px) saturate(0.8) contrast(0.98);
  transform: scale(1.08);
  transition:
    opacity 420ms ease,
    filter 680ms cubic-bezier(0.22, 1, 0.36, 1),
    transform 680ms cubic-bezier(0.22, 1, 0.36, 1);
}

.movie-card__image.is-loaded {
  opacity: 1;
  filter: blur(0) saturate(0.95) contrast(1.015);
  transform: scale(1);
}

.movie-card__placeholder {
  position: absolute;
  inset: 0;
  z-index: -1;
  width: 100%;
  height: 100%;
  object-fit: cover;
  opacity: 0.72;
  filter: blur(24px) saturate(0.82) brightness(0.78);
  transform: scale(1.15);
  transition:
    opacity 460ms ease,
    filter 680ms cubic-bezier(0.22, 1, 0.36, 1),
    transform 680ms cubic-bezier(0.22, 1, 0.36, 1);
  pointer-events: none;
}

.movie-card__placeholder.is-hidden {
  opacity: 0;
}

.movie-card__fallback {
  position: absolute;
  inset: 0;
  display: grid;
  place-items: center;
  color: rgb(255 255 255 / 32%);
  font-size: 44px;
}

.movie-card:hover .movie-card__poster,
.movie-card:focus-visible .movie-card__poster {
  border-color: rgb(255 255 255 / 24%);
  transform: translateY(-2px);
}

.movie-card:hover .movie-card__image.is-loaded,
.movie-card:focus-visible .movie-card__image.is-loaded {
  transform: scale(1.038);
  filter: saturate(1.04) contrast(1.025);
}

.movie-card:focus-visible .movie-card__poster {
  outline: 2px solid rgb(215 235 255 / 86%);
  outline-offset: 3px;
}

.movie-card__sheen {
  position: absolute;
  inset: 0;
  background:
    linear-gradient(180deg, rgb(255 255 255 / 5%) 0%, transparent 18%, transparent 82%, rgb(0 0 0 / 24%) 100%);
  pointer-events: none;
}

.movie-card__meta {
  padding: 10px 2px 0;
}

.movie-card__title {
  margin: 0;
  overflow: hidden;
  color: rgb(255 255 255 / 94%);
  font-size: 14px;
  font-weight: 610;
  line-height: 1.35;
  letter-spacing: -0.015em;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.movie-card__subtitle {
  margin: 4px 0 0;
  overflow: hidden;
  color: rgb(232 239 248 / 42%);
  font-size: 10.5px;
  font-weight: 450;
  line-height: 1.35;
  letter-spacing: 0.01em;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.movie-card__role {
  margin: 5px 0 0;
  overflow: hidden;
  color: rgb(255 255 255 / 72%);
  font-size: 11px;
  font-weight: 560;
  line-height: 1.35;
  text-overflow: ellipsis;
  white-space: nowrap;
}

@media (max-width: 640px) {
  .movie-card {
    flex-basis: 128px;
  }

  .movie-card__poster {
    border-radius: 12px;
  }

  .movie-card__meta {
    padding-top: 8px;
  }

  .movie-card__title {
    font-size: 13px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .movie-card__poster,
  .movie-card__image,
  .movie-card__placeholder {
    transition: none;
  }

  .movie-card:hover .movie-card__poster,
  .movie-card:focus-visible .movie-card__poster,
  .movie-card:hover .movie-card__image.is-loaded,
  .movie-card:focus-visible .movie-card__image.is-loaded {
    transform: none;
  }
}
</style>
