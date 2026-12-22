<script setup lang="ts">
import type { PopularActorSummary } from '~/types/catalog'
import {
  actorPathBySlug,
  displayInitial,
  imagePlaceholderUrl,
  safeImageUrl,
} from '~/utils/media'

const props = defineProps<{
  actor: PopularActorSummary
  rank?: number
}>()

const imageFailed = ref(false)
const imageLoaded = ref(false)
const imagePlaceholderFailed = ref(false)
const actorImage = ref<HTMLImageElement | null>(null)
const safePhotoUrl = computed(() => safeImageUrl(props.actor.photoUrl))
const imagePlaceholderUrlValue = computed(() => imagePlaceholderUrl(safePhotoUrl.value))

watch(
  safePhotoUrl,
  () => {
    imageFailed.value = false
    imageLoaded.value = false
    imagePlaceholderFailed.value = false
  },
)

onMounted(() => {
  const image = actorImage.value
  if (!image?.complete) return
  if (image.naturalWidth > 0) imageLoaded.value = true
  else imageFailed.value = true
})
</script>

<template>
  <NuxtLink
    :to="actorPathBySlug(actor.slug)"
    class="actor-card"
  >
    <div class="actor-card__portrait">
      <img
        v-if="imagePlaceholderUrlValue && !imageFailed && !imagePlaceholderFailed"
        :src="imagePlaceholderUrlValue"
        alt=""
        aria-hidden="true"
        class="actor-card__placeholder"
        :class="{ 'is-hidden': imageLoaded }"
        loading="lazy"
        decoding="async"
        @error="imagePlaceholderFailed = true"
      >
      <img
        v-if="safePhotoUrl && !imageFailed"
        ref="actorImage"
        :src="safePhotoUrl"
        :alt="`${actor.name}头像`"
        class="actor-card__image"
        :class="{ 'is-loaded': imageLoaded }"
        width="370"
        height="555"
        loading="lazy"
        decoding="async"
        @load="imageLoaded = true"
        @error="imageFailed = true"
      >
      <span v-else class="actor-card__initial" aria-hidden="true">
        {{ displayInitial(actor.name) }}
      </span>
      <div class="actor-card__shade" aria-hidden="true" />
      <span v-if="rank" class="actor-card__rank" aria-hidden="true">
        {{ String(rank).padStart(2, '0') }}
      </span>
      <span v-if="actor.movieCount > 0" class="actor-card__count">
        {{ actor.movieCount }} 项作品
      </span>
      <div class="actor-card__caption">
        <h3 class="actor-card__name" :title="actor.name">
          {{ actor.name }}
        </h3>
        <p v-if="actor.knownFor" class="actor-card__known" :title="actor.knownFor">
          代表作 · {{ actor.knownFor }}
        </p>
      </div>
    </div>
  </NuxtLink>
</template>

<style scoped>
.actor-card {
  display: block;
  flex: 0 0 clamp(152px, 13.6vw, 190px);
  border-radius: 18px;
  color: inherit;
  text-decoration: none;
  outline: none;
  scroll-snap-align: start;
  -webkit-tap-highlight-color: transparent;
}

.actor-card__portrait {
  position: relative;
  aspect-ratio: 2 / 3;
  overflow: hidden;
  border: 1px solid rgb(255 255 255 / 12%);
  border-radius: 18px;
  background:
    radial-gradient(circle at 50% 22%, rgb(255 255 255 / 13%), transparent 58%),
    linear-gradient(155deg, #191b20, #08090b);
  box-shadow:
    0 16px 40px rgb(0 0 0 / 30%),
    inset 0 1px 0 rgb(255 255 255 / 6%);
  isolation: isolate;
  transition:
    border-color 220ms ease,
    transform 320ms cubic-bezier(0.22, 1, 0.36, 1);
}

.actor-card__image {
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center 22%;
  opacity: 0.38;
  filter: blur(18px) saturate(0.8) contrast(0.98);
  transform: scale(1.08);
  transition:
    opacity 420ms ease,
    filter 680ms cubic-bezier(0.22, 1, 0.36, 1),
    transform 680ms cubic-bezier(0.22, 1, 0.36, 1);
}

.actor-card__image.is-loaded {
  opacity: 1;
  filter: blur(0) saturate(0.94) contrast(1.02);
  transform: scale(1);
}

.actor-card__placeholder {
  position: absolute;
  inset: 0;
  z-index: -1;
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center 22%;
  opacity: 0.72;
  filter: blur(24px) saturate(0.82) brightness(0.78);
  transform: scale(1.15);
  transition:
    opacity 460ms ease,
    filter 680ms cubic-bezier(0.22, 1, 0.36, 1),
    transform 680ms cubic-bezier(0.22, 1, 0.36, 1);
  pointer-events: none;
}

.actor-card__placeholder.is-hidden {
  opacity: 0;
}

.actor-card__initial {
  position: absolute;
  inset: 0;
  display: grid;
  place-items: center;
  color: rgb(255 255 255 / 56%);
  font-family: var(--font-display), var(--font-sans);
  font-size: clamp(44px, 5vw, 60px);
  font-weight: 700;
  line-height: 1;
}

.actor-card:hover .actor-card__portrait,
.actor-card:focus-visible .actor-card__portrait {
  border-color: rgb(255 255 255 / 28%);
  transform: translateY(-3px);
}

.actor-card:hover .actor-card__image.is-loaded,
.actor-card:focus-visible .actor-card__image.is-loaded {
  transform: scale(1.045);
  filter: saturate(1.05) contrast(1.03);
}

.actor-card:focus-visible .actor-card__portrait {
  outline: 2px solid rgb(215 235 255 / 86%);
  outline-offset: 3px;
}

.actor-card__shade {
  position: absolute;
  inset: 0;
  background:
    linear-gradient(180deg, rgb(0 0 0 / 26%) 0%, transparent 27%, transparent 50%, rgb(0 0 0 / 94%) 100%),
    linear-gradient(90deg, rgb(0 0 0 / 22%), transparent 38%);
  pointer-events: none;
}

.actor-card__rank {
  position: absolute;
  top: 12px;
  left: 13px;
  color: rgb(255 255 255 / 84%);
  font-family: var(--font-display), var(--font-sans);
  font-size: 12px;
  font-weight: 700;
  letter-spacing: 0.04em;
  line-height: 1;
  text-shadow: 0 2px 10px rgb(0 0 0 / 70%);
}

.actor-card__count {
  position: absolute;
  top: 10px;
  right: 10px;
  padding: 5px 8px;
  border: 1px solid rgb(255 255 255 / 13%);
  border-radius: 999px;
  background: rgb(5 6 8 / 48%);
  color: rgb(255 255 255 / 78%);
  font-size: 9.5px;
  font-weight: 550;
  line-height: 1;
  white-space: nowrap;
  backdrop-filter: blur(10px);
}

.actor-card__caption {
  position: absolute;
  right: 13px;
  bottom: 13px;
  left: 13px;
  z-index: 1;
}

.actor-card__name {
  display: -webkit-box;
  margin: 0;
  overflow: hidden;
  color: #fff;
  font-family: var(--font-sans);
  font-size: clamp(14px, 1.25vw, 16.5px);
  font-weight: 650;
  line-height: 1.28;
  letter-spacing: -0.025em;
  text-shadow: 0 2px 12px rgb(0 0 0 / 60%);
  overflow-wrap: anywhere;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
}

.actor-card__known {
  margin: 5px 0 0;
  overflow: hidden;
  color: rgb(235 241 248 / 62%);
  font-size: 10.5px;
  font-weight: 450;
  line-height: 1.35;
  text-overflow: ellipsis;
  white-space: nowrap;
}

@media (max-width: 640px) {
  .actor-card {
    flex-basis: 148px;
  }

  .actor-card__portrait {
    border-radius: 15px;
  }

  .actor-card__rank {
    top: 10px;
    left: 11px;
  }

  .actor-card__count {
    top: 9px;
    right: 9px;
    font-size: 9px;
  }

  .actor-card__caption {
    right: 11px;
    bottom: 11px;
    left: 11px;
  }

  .actor-card__name {
    font-size: 14px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .actor-card__portrait,
  .actor-card__image,
  .actor-card__placeholder {
    transition: none;
  }

  .actor-card:hover .actor-card__portrait,
  .actor-card:focus-visible .actor-card__portrait,
  .actor-card:hover .actor-card__image.is-loaded,
  .actor-card:focus-visible .actor-card__image.is-loaded {
    transform: none;
  }
}
</style>
