<script setup lang="ts">
import type { SearchItem } from '~/types/catalog'
import {
  actorPathBySlug,
  displayInitial,
  formatMediaType,
  imagePlaceholderUrl,
  moviePathBySlug,
  safeImageUrl,
  songPathBySlug,
} from '~/utils/media'
import { computed, onMounted, ref, useId, watch } from 'vue'

const props = defineProps<{
  item: SearchItem
}>()

const titleId = `search-result-title-${useId()}`
const metaId = `search-result-meta-${useId()}`

const itemType = computed(() => props.item.type?.trim().toUpperCase() ?? '')
const isActor = computed(() => itemType.value === 'ACTOR')
const isCharacter = computed(() => itemType.value === 'CHARACTER')
const isMusic = computed(() => itemType.value === 'MUSIC')
const isMedia = computed(() => (
  ['MOVIE', 'TV_SERIES', 'VARIETY', 'OTHER'].includes(itemType.value)
  || (!isActor.value && !isCharacter.value && !isMusic.value)
))

const displayTitle = computed(() => {
  if (isCharacter.value) {
    return props.item.characterName?.trim() || props.item.title
  }
  return props.item.title
})

const typeLabel = computed(() => {
  if (isActor.value) return '明星'
  if (isCharacter.value) return '角色'
  if (isMusic.value) return '歌曲'
  return formatMediaType(itemType.value)
})

const originalTitle = computed(() => {
  const value = props.item.originalTitle?.trim()
  return value && value !== displayTitle.value ? value : ''
})

const subtitle = computed(() => (
  (isMedia.value || isActor.value) ? props.item.subtitle?.trim() ?? '' : ''
))

const artists = computed(() => (
  Array.isArray(props.item.artists)
    ? props.item.artists.filter(artist => artist && artist.name?.trim())
    : []
))

const directHref = computed(() => {
  if (isMusic.value && props.item.slug) {
    return songPathBySlug(props.item.slug)
  }
  if (isMedia.value && props.item.slug) {
    return moviePathBySlug(props.item.slug)
  }
  if (isActor.value && props.item.slug) {
    return actorPathBySlug(props.item.slug)
  }
  return ''
})

const characterMovieHref = computed(() => (
  props.item.movieSlug ? moviePathBySlug(props.item.movieSlug) : ''
))
const characterActorHref = computed(() => (
  props.item.actorSlug ? actorPathBySlug(props.item.actorSlug) : ''
))

const imageSrc = computed(() => safeImageUrl(props.item.imageUrl))
const placeholderSrc = computed(() => imagePlaceholderUrl(imageSrc.value))
const imageFailed = ref(false)
const imageLoaded = ref(false)
const placeholderFailed = ref(false)
const imageElement = ref<HTMLImageElement | null>(null)

watch(
  imageSrc,
  () => {
    imageFailed.value = false
    imageLoaded.value = false
    placeholderFailed.value = false
  },
)

onMounted(() => {
  const image = imageElement.value
  if (!image?.complete) return
  if (image.naturalWidth > 0) imageLoaded.value = true
  else imageFailed.value = true
})
</script>

<template>
  <article
    class="result-card"
    :class="{
      'result-card--linked': Boolean(directHref),
      'result-card--music': isMusic,
    }"
    :aria-labelledby="titleId"
  >
    <div class="result-card__art">
      <img
        v-if="placeholderSrc && !imageFailed && !placeholderFailed"
        :src="placeholderSrc"
        alt=""
        aria-hidden="true"
        class="result-card__placeholder"
        :class="{ 'is-hidden': imageLoaded }"
        loading="lazy"
        decoding="async"
        @error="placeholderFailed = true"
      >
      <img
        v-if="imageSrc && !imageFailed"
        ref="imageElement"
        :src="imageSrc"
        alt=""
        aria-hidden="true"
        class="result-card__image"
        :class="{ 'is-loaded': imageLoaded }"
        width="240"
        height="360"
        loading="lazy"
        decoding="async"
        @load="imageLoaded = true"
        @error="imageFailed = true"
      >
      <span v-else class="result-card__fallback" aria-hidden="true">
        {{ displayInitial(displayTitle) }}
      </span>
      <span class="result-card__sheen" aria-hidden="true" />
    </div>

    <div class="result-card__body">
      <p :id="metaId" class="result-card__meta">
        <span class="result-card__type">{{ typeLabel }}</span>
        <template v-if="item.releaseYear">
          <span class="result-card__dot" aria-hidden="true">·</span>
          <span>{{ item.releaseYear }}</span>
        </template>
      </p>

      <h3 :id="titleId" class="result-card__title">
        {{ displayTitle }}
      </h3>
      <p v-if="originalTitle" class="result-card__original">
        {{ originalTitle }}
      </p>
      <p v-if="subtitle" class="result-card__subtitle">
        {{ subtitle }}
      </p>

      <template v-if="isMusic">
        <p v-if="artists.length" class="result-card__detail">
          <span class="result-card__detail-label">歌手</span>
          <span class="result-card__detail-value">
            <template v-for="(artist, index) in artists" :key="artist.id">
              <span v-if="index > 0" class="result-card__detail-sep">、</span>
              <NuxtLink
                v-if="artist.slug"
                :to="actorPathBySlug(artist.slug)"
                class="result-card__inline-link"
              >
                {{ artist.name }}
              </NuxtLink>
              <span v-else>{{ artist.name }}</span>
            </template>
          </span>
        </p>
        <p v-if="item.albumName" class="result-card__detail">
          <span class="result-card__detail-label">专辑</span>
          <span class="result-card__detail-value">{{ item.albumName }}</span>
        </p>
      </template>

      <template v-if="isCharacter">
        <p v-if="item.actorName" class="result-card__detail">
          <span class="result-card__detail-label">演员</span>
          <span class="result-card__detail-value">
            <NuxtLink
              v-if="characterActorHref"
              :to="characterActorHref"
              class="result-card__inline-link"
            >
              {{ item.actorName }}
            </NuxtLink>
            <span v-else>{{ item.actorName }}</span>
          </span>
        </p>
        <p v-if="item.movieTitle" class="result-card__detail">
          <span class="result-card__detail-label">作品</span>
          <span class="result-card__detail-value">
            <NuxtLink
              v-if="characterMovieHref"
              :to="characterMovieHref"
              class="result-card__inline-link"
            >
              《{{ item.movieTitle }}》
            </NuxtLink>
            <span v-else>《{{ item.movieTitle }}》</span>
          </span>
        </p>
        <div
          v-if="characterMovieHref || characterActorHref"
          class="result-card__actions"
        >
          <NuxtLink
            v-if="characterMovieHref"
            :to="characterMovieHref"
            class="result-card__action"
            :aria-label="item.movieTitle ? `查看作品《${item.movieTitle}》` : '查看所属作品'"
          >
            查看作品
          </NuxtLink>
          <NuxtLink
            v-if="characterActorHref"
            :to="characterActorHref"
            class="result-card__action"
            :aria-label="item.actorName ? `查看演员${item.actorName}的资料` : '查看演员资料'"
          >
            查看演员
          </NuxtLink>
        </div>
      </template>
    </div>

    <NuxtLink
      v-if="directHref"
      :to="directHref"
      class="result-card__cover-link"
      :aria-labelledby="`${titleId} ${metaId}`"
    />
  </article>
</template>

<style scoped>
.result-card {
  position: relative;
  display: flex;
  align-items: stretch;
  gap: 14px;
  min-width: 0;
  min-height: 146px;
  padding: 12px;
  overflow: hidden;
  border: 1px solid rgb(255 255 255 / 10%);
  border-radius: 18px;
  background:
    linear-gradient(135deg, rgb(255 255 255 / 7%) 0%, rgb(255 255 255 / 2%) 58%, rgb(255 255 255 / 4%) 100%),
    rgb(6 7 9 / 72%);
  box-shadow:
    0 16px 42px rgb(0 0 0 / 24%),
    inset 0 1px 0 rgb(255 255 255 / 7%);
  backdrop-filter: blur(20px) saturate(1.05);
  transition:
    border-color 220ms ease,
    box-shadow 260ms ease,
    transform 300ms cubic-bezier(0.22, 1, 0.36, 1);
}

.result-card::before {
  position: absolute;
  inset: 0;
  background: linear-gradient(115deg, rgb(255 255 255 / 6%), transparent 34%);
  pointer-events: none;
  content: "";
}

.result-card--linked:hover {
  border-color: rgb(255 255 255 / 24%);
  box-shadow:
    0 22px 50px rgb(0 0 0 / 34%),
    inset 0 1px 0 rgb(255 255 255 / 12%);
  transform: translateY(-2px);
}

.result-card__art {
  position: relative;
  flex: 0 0 clamp(84px, 22vw, 100px);
  align-self: center;
  aspect-ratio: 2 / 3;
  overflow: hidden;
  border: 1px solid rgb(255 255 255 / 10%);
  border-radius: 13px;
  background:
    radial-gradient(circle at 50% 20%, rgb(255 255 255 / 13%), transparent 58%),
    linear-gradient(155deg, #1a1c21, #08090b);
  box-shadow:
    0 12px 28px rgb(0 0 0 / 34%),
    inset 0 1px 0 rgb(255 255 255 / 6%);
  isolation: isolate;
}

.result-card--music .result-card__art {
  aspect-ratio: 1 / 1;
}

.result-card__image {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center 22%;
  opacity: 0.38;
  filter: blur(16px) saturate(0.82) contrast(0.98);
  transform: scale(1.08);
  transition:
    opacity 420ms ease,
    filter 680ms cubic-bezier(0.22, 1, 0.36, 1),
    transform 680ms cubic-bezier(0.22, 1, 0.36, 1);
}

.result-card--music .result-card__image {
  object-position: center;
}

.result-card__image.is-loaded {
  opacity: 1;
  filter: blur(0) saturate(0.97) contrast(1.015);
  transform: scale(1);
}

.result-card__placeholder {
  position: absolute;
  inset: 0;
  z-index: -1;
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center 22%;
  opacity: 0.72;
  filter: blur(22px) saturate(0.82) brightness(0.78);
  transform: scale(1.14);
  transition: opacity 440ms ease;
  pointer-events: none;
}

.result-card__placeholder.is-hidden {
  opacity: 0;
}

.result-card__fallback {
  position: absolute;
  inset: 0;
  display: grid;
  place-items: center;
  color: rgb(255 255 255 / 54%);
  font-family: var(--font-display), var(--font-sans);
  font-size: 30px;
  font-weight: 700;
  line-height: 1;
}

.result-card__sheen {
  position: absolute;
  inset: 0;
  background: linear-gradient(180deg, rgb(255 255 255 / 6%) 0%, transparent 24%, transparent 76%, rgb(0 0 0 / 24%) 100%);
  pointer-events: none;
}

.result-card--linked:hover .result-card__image.is-loaded {
  transform: scale(1.04);
  filter: saturate(1.04) contrast(1.025);
}

.result-card__body {
  position: relative;
  display: flex;
  flex: 1;
  flex-direction: column;
  min-width: 0;
  padding: 2px 2px 2px 0;
}

.result-card__meta {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 6px;
  margin: 0;
  color: rgb(235 241 248 / 48%);
  font-size: 10.5px;
  font-weight: 520;
  line-height: 1.35;
  letter-spacing: 0.015em;
}

.result-card__type {
  display: inline-flex;
  align-items: center;
  min-height: 21px;
  padding: 3px 7px;
  border: 1px solid rgb(255 255 255 / 12%);
  border-radius: 999px;
  background: rgb(255 255 255 / 7%);
  color: rgb(255 255 255 / 84%);
  font-size: 9.5px;
  font-weight: 590;
  line-height: 1;
}

.result-card__dot {
  color: rgb(255 255 255 / 28%);
}

.result-card__title {
  display: -webkit-box;
  margin: 8px 0 0;
  overflow: hidden;
  color: #fff;
  font-family: var(--font-sans);
  font-size: 16px;
  font-weight: 650;
  line-height: 1.32;
  letter-spacing: -0.018em;
  overflow-wrap: anywhere;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
}

.result-card__original {
  margin: 4px 0 0;
  overflow: hidden;
  color: rgb(234 240 248 / 58%);
  font-size: 11px;
  line-height: 1.4;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.result-card__subtitle {
  display: -webkit-box;
  margin: 7px 0 0;
  overflow: hidden;
  color: rgb(232 239 248 / 54%);
  font-size: 11px;
  line-height: 1.55;
  overflow-wrap: anywhere;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
}

.result-card__detail {
  display: flex;
  align-items: baseline;
  gap: 6px;
  min-width: 0;
  margin: 7px 0 0;
  color: rgb(233 240 248 / 68%);
  font-size: 11px;
  line-height: 1.5;
}

.result-card__detail-label {
  flex: none;
  color: rgb(233 240 248 / 40%);
  font-size: 10px;
  letter-spacing: 0.04em;
}

.result-card__detail-value {
  min-width: 0;
  overflow-wrap: anywhere;
}

.result-card__detail-sep {
  color: rgb(255 255 255 / 34%);
}

.result-card__inline-link {
  position: relative;
  z-index: 4;
  border-radius: 4px;
  outline: none;
  color: rgb(255 255 255 / 90%);
  text-decoration: underline;
  text-decoration-color: rgb(255 255 255 / 22%);
  text-underline-offset: 3px;
  transition:
    color 180ms ease,
    text-decoration-color 180ms ease;
}

.result-card__inline-link:hover {
  color: #fff;
  text-decoration-color: rgb(255 255 255 / 76%);
}

.result-card__inline-link:focus-visible {
  outline: 2px solid rgb(215 235 255 / 86%);
  outline-offset: 2px;
}

.result-card__actions {
  display: flex;
  flex-wrap: wrap;
  gap: 7px;
  margin-top: auto;
  padding-top: 10px;
}

.result-card__action {
  display: inline-flex;
  align-items: center;
  min-height: 30px;
  padding: 0 10px;
  border: 1px solid rgb(255 255 255 / 14%);
  border-radius: 999px;
  outline: none;
  background: rgb(255 255 255 / 7%);
  color: rgb(255 255 255 / 88%);
  font-size: 10.5px;
  font-weight: 560;
  text-decoration: none;
  transition:
    border-color 180ms ease,
    background-color 180ms ease,
    color 180ms ease;
}

.result-card__action:hover {
  border-color: rgb(255 255 255 / 30%);
  background: rgb(255 255 255 / 13%);
  color: #fff;
}

.result-card__action:focus-visible {
  outline: 2px solid rgb(215 235 255 / 86%);
  outline-offset: 2px;
}

.result-card__cover-link {
  position: absolute;
  inset: 0;
  z-index: 3;
  border-radius: inherit;
  outline: none;
  -webkit-tap-highlight-color: transparent;
}

.result-card__cover-link:focus-visible {
  outline: 2px solid rgb(215 235 255 / 86%);
  outline-offset: 3px;
}

@media (max-width: 520px) {
  .result-card {
    gap: 12px;
    min-height: 132px;
    padding: 10px;
    border-radius: 16px;
  }

  .result-card__art {
    flex-basis: 82px;
    border-radius: 11px;
  }

  .result-card__title {
    margin-top: 7px;
    font-size: 14.5px;
  }

  .result-card__subtitle {
    -webkit-line-clamp: 2;
  }
}

@media (prefers-reduced-motion: reduce) {
  .result-card,
  .result-card__image,
  .result-card__placeholder,
  .result-card__inline-link,
  .result-card__action {
    transition: none;
  }

  .result-card--linked:hover,
  .result-card--linked:hover .result-card__image.is-loaded {
    transform: none;
  }
}
</style>
