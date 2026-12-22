<script setup lang="ts">
import type { FeaturedMovieSummary } from '~/types/catalog'
import { logoImageUrl, moviePathBySlug } from '~/utils/media'
import { hasSafePlatformLink } from '~/utils/platforms'

const props = defineProps<{
  movie: FeaturedMovieSummary
}>()

const safeLogoUrl = computed(() => logoImageUrl(props.movie.logoUrl))
const logoFailed = ref(false)
const logoLoaded = ref(false)
const logoImage = ref<HTMLImageElement | null>(null)
const viewingSources = computed(() =>
  (props.movie.viewingSources ?? []).filter(hasSafePlatformLink),
)
const titleId = computed(() => `backdrop-showcase-title-${props.movie.id}`)

function syncLogoState() {
  const image = logoImage.value
  if (!image?.complete) return
  if (image.naturalWidth > 0) logoLoaded.value = true
  else logoFailed.value = true
}

onMounted(() => {
  syncLogoState()
})

watch(
  () => [props.movie.id, safeLogoUrl.value] as const,
  () => {
    logoFailed.value = false
    logoLoaded.value = false
  },
)
</script>

<template>
  <section
    class="backdrop-showcase"
    :aria-labelledby="titleId"
  >
    <div class="backdrop-showcase__stage">
      <Transition name="showcase-swap">
        <div :key="movie.id" class="backdrop-showcase__panel">
          <NuxtLink
            :to="moviePathBySlug(movie.slug)"
            class="backdrop-showcase__film"
            :aria-label="`查看《${movie.title}》详情`"
          >
            <div
              class="backdrop-showcase__logo"
              :class="{ 'has-logo': safeLogoUrl && !logoFailed }"
            >
              <span
                class="backdrop-showcase__title-fallback"
                :class="{ 'is-covered': safeLogoUrl && !logoFailed && logoLoaded }"
              >
                <span class="backdrop-showcase__title-fallback-text">
                  {{ movie.title }}
                </span>
              </span>
              <img
                v-if="safeLogoUrl && !logoFailed"
                ref="logoImage"
                :src="safeLogoUrl"
                alt=""
                aria-hidden="true"
                class="backdrop-showcase__logo-image"
                :class="{ 'is-loaded': logoLoaded }"
                width="360"
                height="96"
                decoding="async"
                @load="logoLoaded = true"
                @error="logoFailed = true"
              >
            </div>

            <div class="backdrop-showcase__caption">
              <h2 :id="titleId" class="backdrop-showcase__title">
                {{ movie.title }}
              </h2>
              <p class="backdrop-showcase__meta">
                <span>当前背景影片</span>
                <template v-if="movie.releaseYear">
                  <span aria-hidden="true">·</span>
                  <span>{{ movie.releaseYear }}</span>
                </template>
              </p>
            </div>
          </NuxtLink>

          <div
            v-if="viewingSources.length"
            class="backdrop-showcase__channels"
          >
            <p class="backdrop-showcase__channels-label">
              观看渠道
            </p>
            <div class="backdrop-showcase__channel-grid">
              <div
                v-for="(source, index) in viewingSources"
                :key="`${source.platformKey}-${source.resourceType}-${source.region}`"
                class="backdrop-showcase__channel-item"
                :style="{ '--channel-index': index }"
              >
                <PlatformButton
                  :source="source"
                  :media-title="movie.title"
                  compact
                />
              </div>
            </div>
          </div>
        </div>
      </Transition>
    </div>
  </section>
</template>

<style scoped>
.backdrop-showcase {
  position: relative;
  width: 100%;
  max-width: 1500px;
  margin: 0 auto;
  padding:
    clamp(112px, 13vh, 148px)
    clamp(20px, 4vw, 56px)
    clamp(42px, 6vh, 68px);
}

.backdrop-showcase__stage {
  display: grid;
  width: 100%;
}

.backdrop-showcase__panel {
  display: grid;
  grid-area: 1 / 1;
  grid-template-columns: minmax(0, 1fr) minmax(280px, 410px);
  gap: clamp(20px, 3vw, 42px);
  align-items: center;
  min-width: 0;
}

.backdrop-showcase__film {
  display: flex;
  align-items: center;
  gap: clamp(16px, 2.2vw, 30px);
  min-width: 0;
  border-radius: 16px;
  outline: none;
  color: inherit;
  text-decoration: none;
}

.backdrop-showcase__film:focus-visible {
  outline: 2px solid rgb(215 235 255 / 86%);
  outline-offset: 8px;
}

.backdrop-showcase__logo {
  position: relative;
  display: flex;
  align-items: center;
  justify-content: flex-start;
  flex: 0 1 clamp(260px, 24vw, 340px);
  min-width: 0;
  max-width: 350px;
  height: clamp(68px, 6.8vw, 98px);
}

.backdrop-showcase__logo-image {
  display: block;
  width: auto;
  height: auto;
  max-width: 100%;
  max-height: 100%;
  object-fit: contain;
  object-position: left center;
  opacity: 0;
  filter: blur(14px) drop-shadow(0 12px 26px rgb(0 0 0 / 62%));
  transform: translateY(8px) scale(0.98);
  transition:
    opacity 480ms ease,
    filter 720ms cubic-bezier(0.22, 1, 0.36, 1),
    transform 720ms cubic-bezier(0.22, 1, 0.36, 1);
}

.backdrop-showcase__logo-image.is-loaded {
  opacity: 1;
  filter: blur(0) drop-shadow(0 12px 26px rgb(0 0 0 / 62%));
  transform: translateY(0) scale(1);
}

.backdrop-showcase__film:hover .backdrop-showcase__logo-image.is-loaded {
  transform: translateY(-2px) scale(1.012);
}

.backdrop-showcase__title-fallback {
  position: absolute;
  inset: 0;
  display: flex;
  align-items: center;
  color: #fff;
  font-family: var(--font-display), var(--font-sans);
  font-size: clamp(25px, 3.1vw, 44px);
  font-variation-settings: "wght" 760;
  font-weight: 760;
  line-height: 1.02;
  letter-spacing: -0.045em;
  text-shadow: 0 8px 32px rgb(0 0 0 / 68%);
  transition: opacity 280ms ease;
  pointer-events: none;
}

.backdrop-showcase__title-fallback.is-covered {
  opacity: 0;
}

.backdrop-showcase__title-fallback-text {
  display: block;
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.backdrop-showcase__caption {
  min-width: 0;
}

.backdrop-showcase__title {
  margin: 0;
  overflow: hidden;
  color: rgb(255 255 255 / 96%);
  font-family: var(--font-sans);
  font-size: clamp(18px, 1.75vw, 24px);
  font-weight: 650;
  line-height: 1.25;
  letter-spacing: -0.025em;
  text-overflow: ellipsis;
  text-shadow:
    0 3px 22px rgb(0 0 0 / 72%),
    0 1px 2px rgb(0 0 0 / 62%);
  text-wrap: balance;
  white-space: nowrap;
}

.backdrop-showcase__meta {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 7px;
  margin: 7px 0 0;
  color: rgb(241 246 252 / 72%);
  font-size: 12px;
  font-weight: 500;
  line-height: 1.45;
  letter-spacing: 0.02em;
  text-shadow: 0 2px 14px rgb(0 0 0 / 74%);
}

.backdrop-showcase__channels {
  min-width: 0;
  padding-left: clamp(18px, 2.4vw, 30px);
  border-left: 1px solid rgb(255 255 255 / 14%);
}

.backdrop-showcase__channels-label {
  margin: 0 0 10px;
  color: rgb(242 247 252 / 72%);
  font-size: 11.5px;
  font-weight: 550;
  line-height: 1.3;
  letter-spacing: 0.08em;
  text-shadow: 0 2px 12px rgb(0 0 0 / 72%);
}

.backdrop-showcase__channel-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 10px;
}

.backdrop-showcase__channel-item {
  min-width: 0;
}

.showcase-swap-enter-active {
  transition:
    opacity 560ms ease,
    transform 700ms cubic-bezier(0.22, 1, 0.36, 1),
    filter 560ms ease;
}

.showcase-swap-enter-active .backdrop-showcase__channel-item {
  animation: channel-reveal 540ms cubic-bezier(0.22, 1, 0.36, 1) both;
  animation-delay: calc(110ms + var(--channel-index, 0) * 55ms);
}

.showcase-swap-enter-from {
  opacity: 0;
  filter: blur(8px);
  transform: translate3d(0, 18px, 0) scale(0.992);
}

.showcase-swap-leave-active {
  pointer-events: none;
  transition:
    opacity 340ms ease,
    transform 420ms cubic-bezier(0.4, 0, 1, 1),
    filter 340ms ease;
}

.showcase-swap-leave-to {
  opacity: 0;
  filter: blur(4px);
  transform: translate3d(0, -10px, 0) scale(0.996);
}

@keyframes channel-reveal {
  from {
    opacity: 0;
    transform: translate3d(0, 10px, 0);
  }

  to {
    opacity: 1;
    transform: none;
  }
}

@media (max-width: 900px) {
  .backdrop-showcase__panel {
    grid-template-columns: 1fr;
    gap: 22px;
    align-items: stretch;
  }

  .backdrop-showcase__channels {
    padding-top: 18px;
    padding-left: 0;
    border-top: 1px solid rgb(255 255 255 / 14%);
    border-left: 0;
  }

  .backdrop-showcase__channel-grid {
    grid-template-columns: repeat(4, minmax(0, 1fr));
  }
}

@media (max-width: 640px) {
  .backdrop-showcase {
    padding: 98px 16px 34px;
  }

  .backdrop-showcase__panel {
    gap: 16px;
  }

  .backdrop-showcase__film {
    align-items: flex-start;
    flex-direction: column;
    gap: 10px;
  }

  .backdrop-showcase__logo {
    flex-basis: auto;
    width: 100%;
    max-width: 100%;
    height: 64px;
  }

  .backdrop-showcase__title {
    font-size: 17px;
    white-space: normal;
  }

  .backdrop-showcase__channels {
    padding-top: 14px;
  }

  .backdrop-showcase__channel-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 8px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .backdrop-showcase__logo-image,
  .backdrop-showcase__title-fallback {
    transition: none;
  }

  .backdrop-showcase__film:hover .backdrop-showcase__logo-image.is-loaded {
    transform: none;
  }

  .showcase-swap-enter-active,
  .showcase-swap-leave-active {
    transition: opacity 120ms linear;
  }

  .showcase-swap-enter-active .backdrop-showcase__channel-item {
    animation: none;
  }

  .showcase-swap-enter-from,
  .showcase-swap-leave-to {
    filter: none;
    transform: none;
  }
}
</style>
