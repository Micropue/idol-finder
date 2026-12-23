<script setup lang="ts">
import type { SongCardSummary } from '~/types/catalog'
import {
  actorPathBySlug,
  imagePlaceholderUrl,
  safeImageUrl,
  songPathBySlug,
} from '~/utils/media'

const props = defineProps<{
  song: SongCardSummary
}>()

const coverFailed = ref(false)
const coverLoaded = ref(false)
const coverPlaceholderFailed = ref(false)
const coverImage = ref<HTMLImageElement | null>(null)
const safeCoverUrl = computed(() => safeImageUrl(props.song.posterUrl))
const coverPlaceholderUrl = computed(() => imagePlaceholderUrl(safeCoverUrl.value))
const songHref = computed(() => songPathBySlug(props.song.slug))
const artists = computed(() =>
  (props.song.artists ?? []).filter(artist => artist.name?.trim()),
)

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
</script>

<template>
  <article class="song-card">
    <NuxtLink
      :to="songHref"
      class="song-card__main-link"
      :aria-label="`查看歌曲《${song.title}》详情`"
    />
    <div class="song-card__cover">
      <img
        v-if="coverPlaceholderUrl && !coverFailed && !coverPlaceholderFailed"
        :src="coverPlaceholderUrl"
        alt=""
        aria-hidden="true"
        class="song-card__placeholder"
        :class="{ 'is-hidden': coverLoaded }"
        loading="lazy"
        decoding="async"
        @error="coverPlaceholderFailed = true"
      >
      <img
        v-if="safeCoverUrl && !coverFailed"
        ref="coverImage"
        :src="safeCoverUrl"
        :alt="`${song.title}封面`"
        class="song-card__image"
        :class="{ 'is-loaded': coverLoaded }"
        width="320"
        height="320"
        loading="lazy"
        decoding="async"
        @load="coverLoaded = true"
        @error="coverFailed = true"
      >
      <span v-else class="song-card__fallback" aria-hidden="true">
        <UIcon name="i-mdi-music-note" />
      </span>
      <span class="song-card__veil" aria-hidden="true" />
    </div>

    <div class="song-card__meta">
      <h3 class="song-card__title" :title="song.title">
        {{ song.title }}
      </h3>
      <p v-if="artists.length" class="song-card__artists">
        <template v-for="(artist, index) in artists" :key="artist.id">
          <span v-if="index > 0" class="song-card__separator" aria-hidden="true">、</span>
          <NuxtLink
            v-if="artist.slug"
            :to="actorPathBySlug(artist.slug)"
            class="song-card__artist"
          >
            {{ artist.name }}
          </NuxtLink>
          <span v-else>{{ artist.name }}</span>
        </template>
      </p>
      <p
        v-if="song.albumName || song.releaseYear"
        class="song-card__release"
        :title="song.albumName ?? undefined"
      >
        <span v-if="song.albumName" class="song-card__album">{{ song.albumName }}</span>
        <span v-if="song.albumName && song.releaseYear" aria-hidden="true"> · </span>
        <span v-if="song.releaseYear">{{ song.releaseYear }}</span>
      </p>
    </div>
  </article>
</template>

<style scoped>
.song-card {
  position: relative;
  display: block;
  flex: 0 0 clamp(176px, 17vw, 220px);
  min-width: 0;
  scroll-snap-align: start;
}

.song-card__main-link {
  position: absolute;
  inset: 0;
  z-index: 1;
  border-radius: 20px;
  outline: none;
  -webkit-tap-highlight-color: transparent;
}

.song-card__main-link:focus-visible {
  outline: 2px solid rgb(215 235 255 / 86%);
  outline-offset: 3px;
}

.song-card__cover {
  position: relative;
  aspect-ratio: 1;
  overflow: hidden;
  border: 1px solid rgb(255 255 255 / 11%);
  border-radius: 20px;
  background:
    radial-gradient(circle at 50% 24%, rgb(255 255 255 / 13%), transparent 58%),
    linear-gradient(155deg, #1c1f25, #07080b);
  box-shadow:
    0 18px 44px rgb(0 0 0 / 32%),
    inset 0 1px 0 rgb(255 255 255 / 6%);
  isolation: isolate;
  transition:
    border-color 220ms ease,
    transform 320ms cubic-bezier(0.22, 1, 0.36, 1);
}

.song-card:hover .song-card__cover,
.song-card:focus-within .song-card__cover {
  border-color: rgb(255 255 255 / 24%);
  transform: translateY(-3px);
}

.song-card__image {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  opacity: 0.4;
  filter: blur(20px) saturate(0.84) contrast(0.98);
  transform: scale(1.08);
  transition:
    opacity 420ms ease,
    filter 680ms cubic-bezier(0.22, 1, 0.36, 1),
    transform 680ms cubic-bezier(0.22, 1, 0.36, 1);
}

.song-card__image.is-loaded {
  opacity: 1;
  filter: blur(0) saturate(0.98) contrast(1.02);
  transform: scale(1);
}

.song-card:hover .song-card__image.is-loaded,
.song-card:focus-within .song-card__image.is-loaded {
  transform: scale(1.04);
}

.song-card__placeholder {
  position: absolute;
  inset: 0;
  z-index: -1;
  width: 100%;
  height: 100%;
  object-fit: cover;
  opacity: 0.68;
  filter: blur(24px) saturate(0.84) brightness(0.78);
  transform: scale(1.15);
  transition: opacity 460ms ease;
  pointer-events: none;
}

.song-card__placeholder.is-hidden {
  opacity: 0;
}

.song-card__fallback {
  position: absolute;
  inset: 0;
  display: grid;
  place-items: center;
  color: rgb(255 255 255 / 34%);
  font-size: 46px;
}

.song-card__veil {
  position: absolute;
  inset: 0;
  background:
    linear-gradient(155deg, rgb(255 255 255 / 6%) 0%, transparent 32%, transparent 74%, rgb(0 0 0 / 20%) 100%);
  pointer-events: none;
}

.song-card__meta {
  padding: 11px 2px 0;
}

.song-card__title {
  margin: 0;
  overflow: hidden;
  color: rgb(255 255 255 / 94%);
  font-size: 15px;
  font-weight: 640;
  line-height: 1.35;
  letter-spacing: -0.02em;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.song-card__artists {
  margin: 5px 0 0;
  overflow: hidden;
  color: rgb(235 241 248 / 64%);
  font-size: 11.5px;
  font-weight: 500;
  line-height: 1.4;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.song-card__artist {
  position: relative;
  z-index: 2;
  border-radius: 4px;
  outline: none;
  color: inherit;
  text-decoration: none;
  transition: color 180ms ease;
}

.song-card__artist:hover {
  color: #fff;
}

.song-card__artist:focus-visible {
  outline: 2px solid rgb(215 235 255 / 86%);
  outline-offset: 2px;
}

.song-card__separator {
  color: rgb(255 255 255 / 28%);
}

.song-card__release {
  margin: 4px 0 0;
  overflow: hidden;
  color: rgb(232 239 248 / 42%);
  font-size: 10.5px;
  line-height: 1.4;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.song-card__album {
  color: inherit;
}

@media (max-width: 640px) {
  .song-card {
    flex-basis: 154px;
  }

  .song-card__cover {
    border-radius: 16px;
  }

  .song-card__title {
    font-size: 13.5px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .song-card__cover,
  .song-card__image,
  .song-card__placeholder,
  .song-card__artist {
    transition: none;
  }

  .song-card:hover .song-card__cover,
  .song-card:focus-within .song-card__cover,
  .song-card:hover .song-card__image.is-loaded,
  .song-card:focus-within .song-card__image.is-loaded {
    transform: none;
  }
}
</style>
