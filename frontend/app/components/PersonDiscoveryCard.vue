<script setup lang="ts">
import type { ActorCollaborator, MovieCastMember } from '~/types/catalog'
import { actorPathBySlug, displayInitial, imagePlaceholderUrl } from '~/utils/media'

const props = defineProps<{
  person: MovieCastMember | ActorCollaborator
  badge?: string
  subtitle?: string
}>()

const imageFailed = ref(false)
const imageLoaded = ref(false)
const imagePlaceholderFailed = ref(false)
const personImage = ref<HTMLImageElement | null>(null)
const imagePlaceholderUrlValue = computed(() => imagePlaceholderUrl(props.person.photoUrl))

watch(
  () => props.person.photoUrl,
  () => {
    imageFailed.value = false
    imageLoaded.value = false
    imagePlaceholderFailed.value = false
  },
)

onMounted(() => {
  const image = personImage.value
  if (!image?.complete) return
  if (image.naturalWidth > 0) imageLoaded.value = true
  else imageFailed.value = true
})

const secondaryText = computed(() => {
  if (props.subtitle) return props.subtitle
  return props.person.originalName || '演员'
})
</script>

<template>
  <NuxtLink
    :to="actorPathBySlug(person.slug)"
    class="person-card"
    :aria-label="`查看${person.name}的演员资料`"
  >
    <div class="person-card__portrait">
      <img
        v-if="imagePlaceholderUrlValue && !imageFailed && !imagePlaceholderFailed"
        :src="imagePlaceholderUrlValue"
        alt=""
        aria-hidden="true"
        class="person-card__placeholder"
        :class="{ 'is-hidden': imageLoaded }"
        loading="lazy"
        decoding="async"
        @error="imagePlaceholderFailed = true"
      >
      <img
        v-if="person.photoUrl && !imageFailed"
        ref="personImage"
        :src="person.photoUrl"
        :alt="`${person.name}照片`"
        class="person-card__image"
        :class="{ 'is-loaded': imageLoaded }"
        width="330"
        height="495"
        loading="lazy"
        decoding="async"
        @load="imageLoaded = true"
        @error="imageFailed = true"
      >
      <span v-else class="person-card__initial" aria-hidden="true">
        {{ displayInitial(person.name) }}
      </span>
      <span class="person-card__shade" aria-hidden="true" />
      <span v-if="badge" class="person-card__badge">{{ badge }}</span>
      <span class="person-card__caption">
        <span class="person-card__name">{{ person.name }}</span>
        <span v-if="secondaryText" class="person-card__sub">{{ secondaryText }}</span>
      </span>
    </div>
  </NuxtLink>
</template>

<style scoped>
.person-card {
  display: block;
  flex: 0 0 clamp(140px, 11.6vw, 168px);
  min-width: 0;
  border-radius: 16px;
  color: inherit;
  text-decoration: none;
  outline: none;
  scroll-snap-align: start;
  -webkit-tap-highlight-color: transparent;
}

.person-card__portrait {
  position: relative;
  aspect-ratio: 2 / 3;
  overflow: hidden;
  border: 1px solid rgb(255 255 255 / 12%);
  border-radius: 16px;
  background:
    radial-gradient(circle at 50% 22%, rgb(255 255 255 / 13%), transparent 58%),
    linear-gradient(155deg, #191b20, #08090b);
  box-shadow:
    0 16px 38px rgb(0 0 0 / 32%),
    inset 0 1px 0 rgb(255 255 255 / 7%);
  isolation: isolate;
  transition:
    border-color 220ms ease,
    transform 320ms cubic-bezier(0.22, 1, 0.36, 1);
}

.person-card__image {
  display: block;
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

.person-card__image.is-loaded {
  opacity: 1;
  filter: blur(0) saturate(0.94) contrast(1.02);
  transform: scale(1);
}

.person-card__placeholder {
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

.person-card__placeholder.is-hidden {
  opacity: 0;
}

.person-card__initial {
  position: absolute;
  inset: 0;
  display: grid;
  place-items: center;
  color: rgb(255 255 255 / 58%);
  font-family: var(--font-display), var(--font-sans);
  font-size: clamp(38px, 4vw, 50px);
  font-weight: 700;
  line-height: 1;
}

.person-card__shade {
  position: absolute;
  inset: 0;
  background:
    linear-gradient(180deg, rgb(0 0 0 / 16%) 0%, transparent 30%, transparent 48%, rgb(0 0 0 / 94%) 100%),
    linear-gradient(90deg, rgb(0 0 0 / 16%), transparent 42%);
  pointer-events: none;
}

.person-card__badge {
  position: absolute;
  top: 9px;
  right: 9px;
  padding: 5px 8px;
  border: 1px solid rgb(255 255 255 / 14%);
  border-radius: 999px;
  background: rgb(5 6 8 / 58%);
  color: rgb(255 255 255 / 84%);
  font-size: 9.5px;
  font-weight: 560;
  line-height: 1;
  white-space: nowrap;
  backdrop-filter: blur(10px);
}

.person-card__caption {
  position: absolute;
  right: 12px;
  bottom: 11px;
  left: 12px;
  z-index: 1;
  display: flex;
  flex-direction: column;
  gap: 3px;
}

.person-card__name {
  overflow: hidden;
  color: #fff;
  font-family: var(--font-sans);
  font-size: 14px;
  font-weight: 650;
  line-height: 1.28;
  letter-spacing: -0.02em;
  text-shadow: 0 2px 12px rgb(0 0 0 / 65%);
  overflow-wrap: anywhere;
  display: -webkit-box;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
}

.person-card__sub {
  overflow: hidden;
  color: rgb(235 241 248 / 58%);
  font-size: 10px;
  font-weight: 450;
  line-height: 1.35;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.person-card:hover .person-card__portrait,
.person-card:focus-visible .person-card__portrait {
  border-color: rgb(255 255 255 / 28%);
  transform: translateY(-3px);
}

.person-card:hover .person-card__image.is-loaded,
.person-card:focus-visible .person-card__image.is-loaded {
  transform: scale(1.045);
  filter: saturate(1.04) contrast(1.03);
}

.person-card:focus-visible .person-card__portrait {
  outline: 2px solid rgb(215 235 255 / 86%);
  outline-offset: 3px;
}

@media (max-width: 640px) {
  .person-card {
    flex-basis: 136px;
  }

  .person-card__portrait {
    border-radius: 14px;
  }

  .person-card__caption {
    right: 10px;
    bottom: 10px;
    left: 10px;
  }

  .person-card__name {
    font-size: 13px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .person-card__portrait,
  .person-card__image,
  .person-card__placeholder {
    transition: none;
  }

  .person-card:hover .person-card__portrait,
  .person-card:focus-visible .person-card__portrait,
  .person-card:hover .person-card__image.is-loaded,
  .person-card:focus-visible .person-card__image.is-loaded {
    transform: none;
  }
}
</style>
