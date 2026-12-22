<script setup lang="ts">
import type {
  FeaturedMoviesResponse,
  HomeDiscoveryResponse,
} from '~/types/catalog'

interface SearchGeometry {
  top: number
  left: number
  width: number
  height: number
}

const NAVBAR_SEARCH_GAP = 12
const SEARCH_DOCK_WIDTH = 380
const SEARCH_DOCK_DURATION_MS = 620
const SEARCH_DOCK_EASING = 'cubic-bezier(0.22, 1, 0.36, 1)'
const NARROW_SEARCH_QUERY = '(max-width: 640px)'

const runtimeConfig = useRuntimeConfig()
const { data: featuredMovies } = await useFetch<FeaturedMoviesResponse>('/api/movies/featured', {
  baseURL: runtimeConfig.public.apiBase as string,
  default: () => ({ items: [] }),
})

const { data: homeDiscovery } = await useFetch<HomeDiscoveryResponse>('/api/home/discovery', {
  baseURL: runtimeConfig.public.apiBase as string,
  default: () => ({
    popularActors: [],
    popularMovies: [],
    popularTvSeries: [],
    categories: [],
  }),
})

const backgroundMovies = computed(() =>
  (featuredMovies.value?.items ?? []).filter(movie => Boolean(movie.backdropUrl)),
)

const popularActors = computed(() => homeDiscovery.value?.popularActors ?? [])
const popularMovies = computed(() => homeDiscovery.value?.popularMovies ?? [])
const popularTvSeries = computed(() => homeDiscovery.value?.popularTvSeries ?? [])
const discoveryCategories = computed(() =>
  (homeDiscovery.value?.categories ?? []).filter(category => category.items.length > 0),
)
const hasDiscoveryContent = computed(() =>
  popularActors.value.length > 0
  || popularMovies.value.length > 0
  || popularTvSeries.value.length > 0
  || discoveryCategories.value.length > 0,
)

const BACKGROUND_ROTATION_MS = 8_000
const BACKGROUND_FADE_MS = 1_500
const activeBackground = ref(0)
const leavingBackground = ref<number | null>(null)
const searchQuery = ref('')
const isNavbarBrandHidden = useNavbarBrandHidden()
const searchSlotRef = ref<HTMLDivElement | null>(null)
const searchSurfaceRef = ref<HTMLDivElement | null>(null)
const isSearchDocked = ref(false)
const isSearchFixed = ref(false)
const dockGeometry = ref<SearchGeometry | null>(null)
const searchFixedStyle = ref<Record<string, string>>({})
let backgroundTimer: number | undefined
let fadeTimer: number | undefined
let searchAnimation: Animation | null = null
let navbarResizeObserver: ResizeObserver | null = null
let searchTransitionId = 0
let isMounted = false

function clearBackgroundTimers() {
  if (backgroundTimer) window.clearInterval(backgroundTimer)
  if (fadeTimer) window.clearTimeout(fadeTimer)
  backgroundTimer = undefined
  fadeTimer = undefined
}

function showNextBackground() {
  const count = backgroundMovies.value.length
  if (count < 2) return

  const previous = activeBackground.value % count
  leavingBackground.value = previous
  activeBackground.value = (previous + 1) % count

  if (fadeTimer) window.clearTimeout(fadeTimer)
  fadeTimer = window.setTimeout(() => {
    if (leavingBackground.value === previous) leavingBackground.value = null
  }, BACKGROUND_FADE_MS + 100)
}

function startBackgroundRotation() {
  clearBackgroundTimers()
  activeBackground.value = 0
  leavingBackground.value = null

  if (!isMounted || backgroundMovies.value.length < 2) return
  backgroundTimer = window.setInterval(() => {
    if (document.visibilityState !== 'visible') return
    showNextBackground()
  }, BACKGROUND_ROTATION_MS)
}

function rectToGeometry(rect: DOMRect): SearchGeometry {
  return {
    top: rect.top,
    left: rect.left,
    width: rect.width,
    height: rect.height,
  }
}

function rectToStyle(geometry: SearchGeometry): Record<string, string> {
  return {
    top: `${geometry.top}px`,
    left: `${geometry.left}px`,
    width: `${geometry.width}px`,
    height: `${geometry.height}px`,
  }
}

function measureDockGeometry(): SearchGeometry | null {
  const navbar = document.querySelector<HTMLElement>('[data-navbar-pill]')
  if (!navbar) return null

  const navbarRect = navbar.getBoundingClientRect()
  if (isNarrowViewport()) {
    const horizontalInset = Math.max(navbarRect.left, 0)
    const width = window.innerWidth - horizontalInset * 2
    if (width < 72) return null

    return {
      top: navbarRect.top,
      left: horizontalInset,
      width,
      height: navbarRect.height,
    }
  }

  const left = navbarRect.right + NAVBAR_SEARCH_GAP
  const availableWidth = window.innerWidth - left - navbarRect.left
  const width = Math.min(SEARCH_DOCK_WIDTH, availableWidth)
  if (width < 72) return null

  return {
    top: navbarRect.top,
    left,
    width,
    height: navbarRect.height,
  }
}

function isNarrowViewport() {
  return window.matchMedia(NARROW_SEARCH_QUERY).matches
}

function syncNavbarBrandVisibility() {
  isNavbarBrandHidden.value = isSearchDocked.value && isNarrowViewport()
}

function animateSearchSurface(from: SearchGeometry, to: SearchGeometry): Animation | null {
  const element = searchSurfaceRef.value
  if (!element) return null

  searchAnimation?.cancel()
  searchAnimation = null

  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return null
  const animation = element.animate(
    [rectToStyle(from), rectToStyle(to)],
    {
      duration: SEARCH_DOCK_DURATION_MS,
      easing: SEARCH_DOCK_EASING,
    },
  )
  searchAnimation = animation
  return animation
}

async function dockSearch() {
  const element = searchSurfaceRef.value
  const geometry = measureDockGeometry()
  if (!element || !geometry) return

  const transitionId = ++searchTransitionId
  const from = rectToGeometry(element.getBoundingClientRect())
  searchAnimation?.cancel()
  searchAnimation = null

  isSearchDocked.value = true
  syncNavbarBrandVisibility()
  dockGeometry.value = geometry
  isSearchFixed.value = true
  searchFixedStyle.value = rectToStyle(geometry)
  await nextTick()
  if (transitionId !== searchTransitionId) return

  const animation = animateSearchSurface(from, geometry)
  if (animation) {
    animation.onfinish = () => {
      searchAnimation = null
      updateDockPosition()
    }
  }
}

async function undockSearch() {
  const element = searchSurfaceRef.value
  const slot = searchSlotRef.value
  if (!element || !slot) return

  const transitionId = ++searchTransitionId
  const from = rectToGeometry(element.getBoundingClientRect())
  const target = rectToGeometry(slot.getBoundingClientRect())
  searchAnimation?.cancel()
  searchAnimation = null

  isSearchDocked.value = false
  isNavbarBrandHidden.value = false
  dockGeometry.value = null
  searchFixedStyle.value = rectToStyle(from)
  await nextTick()
  if (transitionId !== searchTransitionId) return

  const animation = animateSearchSurface(from, target)
  if (!animation) {
    isSearchFixed.value = false
    searchFixedStyle.value = {}
    return
  }

  animation.onfinish = () => {
    searchAnimation = null
    if (transitionId !== searchTransitionId || isSearchDocked.value) return
    isSearchFixed.value = false
    searchFixedStyle.value = {}
  }
}

function updateDockPosition() {
  if (!isSearchDocked.value || searchAnimation) return
  const geometry = measureDockGeometry()
  if (!geometry) return

  dockGeometry.value = geometry
  syncNavbarBrandVisibility()
  if (isSearchFixed.value) searchFixedStyle.value = rectToStyle(geometry)
}

function observeNavbar() {
  const navbar = document.querySelector<HTMLElement>('[data-navbar-pill]')
  if (!navbar || typeof ResizeObserver === 'undefined') return

  navbarResizeObserver = new ResizeObserver(updateDockPosition)
  navbarResizeObserver.observe(navbar)
}

function clearSearch() {
  searchQuery.value = ''
}

const searchGlassRadius = computed(() => {
  if (!isSearchDocked.value) return 34
  return (dockGeometry.value?.height ?? 58) / 2
})

watch(
  () => searchQuery.value.trim().length > 0,
  (hasQuery) => {
    if (!isMounted) return
    if (hasQuery) {
      void dockSearch()
    } else {
      void undockSearch()
    }
  },
  { flush: 'post' },
)

onMounted(() => {
  isMounted = true
  startBackgroundRotation()
  window.addEventListener('resize', updateDockPosition)
  void nextTick(observeNavbar)
})

watch(
  () => backgroundMovies.value.map(movie => movie.id).join(','),
  () => {
    if (isMounted) startBackgroundRotation()
  },
)

onBeforeUnmount(() => {
  isMounted = false
  clearBackgroundTimers()
  window.removeEventListener('resize', updateDockPosition)
  navbarResizeObserver?.disconnect()
  navbarResizeObserver = null
  searchAnimation?.cancel()
  searchAnimation = null
  isNavbarBrandHidden.value = false
})

useSeoMeta({
  title: 'Idol Finder',
  description: '搜索影视剧、角色与演员，快速找到你关心的偶像资料。',
})
</script>

<template>
  <div class="relative min-h-screen">
    <div
      class="pointer-events-none fixed inset-0 z-0 overflow-hidden bg-black"
      aria-hidden="true"
    >
      <img
        v-for="(movie, index) in backgroundMovies"
        :key="movie.id"
        :src="movie.backdropUrl"
        alt=""
        class="background-slide"
        :class="{
          'is-active': index === activeBackground,
          'is-leaving': index === leavingBackground,
        }"
        loading="eager"
        :fetchpriority="index === 0 ? 'high' : 'low'"
        decoding="async"
      >
      <div
        class="absolute inset-0 bg-gradient-to-b from-black/25 via-black/45 to-black/90"
      />
    </div>

    <main class="relative z-10 min-h-screen text-default">
      <section class="hero-stage px-5 sm:px-8">
        <div class="hero-content">
          <p class="hero-content__eyebrow">
            <UIcon
              name="i-mdi-movie-open-outline"
              class="hero-content__eyebrow-icon"
              aria-hidden="true"
            />
            <span>FILM · TV · IDOLS</span>
          </p>

          <h1 class="hero-content__title">
            Idol Finder
          </h1>
          <p class="hero-content__description">
            搜索影视剧、角色与演员，快速找到你关心的偶像资料。
          </p>

          <div ref="searchSlotRef" class="hero-search">
            <div
              ref="searchSurfaceRef"
              class="hero-search__surface"
              :class="{
                'is-docked': isSearchDocked,
                'is-fixed': isSearchFixed,
              }"
              :style="searchFixedStyle"
            >
              <GlassSurface
                width="100%"
                height="100%"
                :border-radius="searchGlassRadius"
                :distortion-scale="isSearchDocked ? -150 : -160"
                :displace="isSearchDocked ? 0.55 : 0.65"
                :background-opacity="0.1"
                :saturation="isSearchDocked ? 1.2 : 1.15"
                class-name="hero-search__glass"
              >
                <form
                  class="search-form"
                  role="search"
                  @submit.prevent
                >
                  <UIcon
                    name="i-mdi-movie-search-outline"
                    class="search-form__icon"
                    aria-hidden="true"
                  />
                  <label class="search-form__label" for="hero-search-input">
                    搜索影视剧信息
                  </label>
                  <input
                    id="hero-search-input"
                    v-model="searchQuery"
                    type="search"
                    name="q"
                    class="search-form__input"
                    placeholder="输入影视剧名称、演员或角色，例如：复仇者联盟"
                    autocomplete="off"
                    enterkeyhint="search"
                    @keydown.esc="clearSearch"
                  >
                  <button
                    type="submit"
                    class="search-form__submit"
                    aria-label="搜索影视剧信息"
                  >
                    <UIcon
                      name="i-mdi-magnify"
                      class="search-form__submit-icon"
                      aria-hidden="true"
                    />
                  </button>
                </form>
              </GlassSurface>
            </div>
          </div>
        </div>
      </section>

      <section
        v-if="hasDiscoveryContent"
        class="discovery"
        aria-labelledby="discovery-heading"
      >
        <div class="discovery__inner">
          <header class="discovery__lead">
            <div>
              <p class="discovery__kicker">
                <UIcon name="i-mdi-compass-outline" aria-hidden="true" />
                <span>EXPLORE</span>
              </p>
              <h2 id="discovery-heading" class="discovery__title">
                发现更多
              </h2>
            </div>
            <p class="discovery__note">
              从人气演员到多元类型，横向探索更多银幕作品。
            </p>
          </header>

          <div class="discovery__rails">
            <DiscoveryRail
              v-if="popularActors.length > 0"
              rail-id="popular-actors"
              title="热门演员"
              :meta="`${popularActors.length} 位`"
              :item-count="popularActors.length"
            >
              <ActorDiscoveryCard
                v-for="(actor, index) in popularActors"
                :key="actor.id"
                :actor="actor"
                :rank="index + 1"
              />
            </DiscoveryRail>

            <DiscoveryRail
              v-if="popularMovies.length > 0"
              rail-id="popular-movies"
              title="热门电影"
              :meta="`${popularMovies.length} 部`"
              :item-count="popularMovies.length"
            >
              <MovieDiscoveryCard
                v-for="movie in popularMovies"
                :key="movie.id"
                :movie="movie"
              />
            </DiscoveryRail>

            <DiscoveryRail
              v-if="popularTvSeries.length > 0"
              rail-id="popular-tv-series"
              title="热门剧集"
              :meta="`${popularTvSeries.length} 部`"
              :item-count="popularTvSeries.length"
            >
              <MovieDiscoveryCard
                v-for="movie in popularTvSeries"
                :key="movie.id"
                :movie="movie"
              />
            </DiscoveryRail>

            <DiscoveryRail
              v-for="category in discoveryCategories"
              :key="category.key"
              :rail-id="category.key"
              :title="category.title"
              :meta="`${category.items.length} 部`"
              :item-count="category.items.length"
            >
              <MovieDiscoveryCard
                v-for="movie in category.items"
                :key="movie.id"
                :movie="movie"
              />
            </DiscoveryRail>
          </div>
        </div>
      </section>
    </main>
  </div>
</template>

<style scoped>
.background-slide {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center;
  opacity: 0;
  transform: scale(1.035);
  transition: opacity 1500ms cubic-bezier(0.4, 0, 0.2, 1);
}

.background-slide.is-active,
.background-slide.is-leaving {
  animation: background-drift 10s cubic-bezier(0.25, 0.46, 0.45, 0.94) both;
  will-change: transform, opacity;
}

.background-slide.is-active {
  opacity: 1;
}

.hero-stage {
  display: flex;
  justify-content: center;
  padding-top: clamp(128px, 19vh, 196px);
  padding-bottom: clamp(28px, 4vh, 48px);
}

.hero-content {
  width: 100%;
  max-width: 720px;
  text-align: center;
}

.hero-content__eyebrow {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  margin: 0;
  color: rgb(236 243 255 / 76%);
  font-family: var(--font-display), var(--font-sans);
  font-size: 11px;
  font-weight: 650;
  letter-spacing: 0.2em;
  text-shadow: 0 2px 14px rgb(0 0 0 / 45%);
}

.hero-content__eyebrow-icon {
  color: rgb(255 255 255 / 88%);
  font-size: 18px;
}

.hero-content__title {
  margin: 16px 0 0;
  color: #fff;
  font-family: var(--font-display), var(--font-sans);
  font-size: clamp(44px, 8vw, 76px);
  font-variation-settings: "wght" 780;
  font-weight: 780;
  line-height: 0.98;
  letter-spacing: -0.055em;
  text-shadow: 0 6px 32px rgb(0 0 0 / 42%);
}

.hero-content__description {
  margin: 18px auto 0;
  color: rgb(238 243 250 / 78%);
  font-size: 16px;
  line-height: 1.7;
  text-shadow: 0 2px 18px rgb(0 0 0 / 55%);
}

.hero-search {
  width: 100%;
  max-width: 680px;
  height: 68px;
  margin: 30px auto 0;
}

.hero-search__surface {
  width: 100%;
  height: 100%;
  border-radius: 34px;
  transition: box-shadow 240ms ease;
}

.hero-search__surface.is-fixed {
  position: fixed;
  z-index: 60;
  margin: 0;
  will-change: top, left, width, height;
}

.hero-search__surface:focus-within {
  box-shadow:
    0 0 0 2px rgb(207 232 255 / 54%),
    0 24px 72px rgb(0 0 0 / 32%);
}

.hero-search__surface.is-docked:focus-within {
  box-shadow:
    0 0 0 2px rgb(207 232 255 / 48%),
    0 12px 36px rgb(0 0 0 / 28%);
}

.hero-search__surface :deep(.hero-search__glass) {
  transition:
    opacity 260ms ease-out,
    border-radius 620ms cubic-bezier(0.22, 1, 0.36, 1);
}

.hero-search__surface :deep(.glass-surface__content) {
  padding: 0.5rem;
  transition: padding 620ms cubic-bezier(0.22, 1, 0.36, 1);
}

.hero-search__surface.is-docked :deep(.glass-surface__content) {
  padding: 0;
}

.search-form {
  display: flex;
  align-items: center;
  gap: 12px;
  width: 100%;
  height: 100%;
  padding: 0 9px 0 20px;
  transition:
    gap 620ms cubic-bezier(0.22, 1, 0.36, 1),
    padding 620ms cubic-bezier(0.22, 1, 0.36, 1);
}

.search-form__label {
  position: absolute;
  width: 1px;
  height: 1px;
  padding: 0;
  margin: -1px;
  overflow: hidden;
  clip: rect(0, 0, 0, 0);
  white-space: nowrap;
  border: 0;
}

.search-form__icon {
  flex: none;
  color: rgb(255 255 255 / 74%);
  font-size: 24px;
  transition: font-size 620ms cubic-bezier(0.22, 1, 0.36, 1);
}

.search-form__input {
  flex: 1;
  min-width: 0;
  height: 100%;
  padding: 0;
  border: 0;
  outline: none;
  appearance: none;
  background: transparent;
  color: #fff;
  font: 500 16px/1 var(--font-sans);
  caret-color: #fff;
  transition: font-size 620ms cubic-bezier(0.22, 1, 0.36, 1);
}

.search-form__input::placeholder {
  color: rgb(242 247 255 / 62%);
  opacity: 1;
}

.search-form__input::-webkit-search-cancel-button {
  display: none;
}

.search-form__submit {
  display: grid;
  flex: none;
  width: 44px;
  height: 44px;
  padding: 0;
  place-items: center;
  border: 0;
  border-radius: 50%;
  outline: none;
  background: rgb(247 250 255 / 92%);
  box-shadow: 0 6px 20px rgb(0 0 0 / 24%);
  color: #0b111a;
  cursor: pointer;
  transition:
    background-color 200ms ease,
    transform 200ms ease,
    width 620ms cubic-bezier(0.22, 1, 0.36, 1),
    height 620ms cubic-bezier(0.22, 1, 0.36, 1);
}

.search-form__submit:hover {
  background: #fff;
  transform: scale(1.04);
}

.search-form__submit:active {
  transform: scale(0.96);
}

.search-form__submit:focus-visible {
  outline: 2px solid #fff;
  outline-offset: 2px;
}

.search-form__submit-icon {
  font-size: 22px;
  transition: font-size 620ms cubic-bezier(0.22, 1, 0.36, 1);
}

.hero-search__surface.is-docked .search-form {
  gap: 10px;
  padding: 0 9px 0 18px;
}

.hero-search__surface.is-docked .search-form__icon {
  font-size: 20px;
}

.hero-search__surface.is-docked .search-form__input {
  font-size: 14px;
}

.hero-search__surface.is-docked .search-form__submit {
  width: 40px;
  height: 40px;
}

.hero-search__surface.is-docked .search-form__submit-icon {
  font-size: 20px;
}

.discovery {
  position: relative;
  padding: clamp(62px, 6vw, 88px) 0 clamp(76px, 8vw, 112px);
  background: linear-gradient(
    180deg,
    rgb(0 0 0 / 0%) 0%,
    rgb(0 0 0 / 52%) 76px,
    rgb(0 0 0 / 86%) 188px,
    #000 320px
  );
}

.discovery__inner {
  width: 100%;
  max-width: 1500px;
  margin: 0 auto;
  padding: 0 clamp(20px, 4vw, 56px);
}

.discovery__lead {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 28px;
  margin-bottom: clamp(26px, 3vw, 40px);
}

.discovery__kicker {
  display: flex;
  align-items: center;
  gap: 7px;
  margin: 0;
  color: rgb(226 236 248 / 52%);
  font-family: var(--font-display), var(--font-sans);
  font-size: 10px;
  font-weight: 650;
  letter-spacing: 0.2em;
  line-height: 1;
}

.discovery__title {
  margin: 9px 0 0;
  color: #fff;
  font-family: var(--font-display), var(--font-sans);
  font-size: clamp(28px, 3.4vw, 44px);
  font-variation-settings: "wght" 740;
  font-weight: 740;
  line-height: 1.02;
  letter-spacing: -0.045em;
  text-shadow: 0 4px 24px rgb(0 0 0 / 46%);
}

.discovery__note {
  max-width: 420px;
  margin: 0 0 3px;
  color: rgb(232 239 248 / 54%);
  font-size: 13px;
  line-height: 1.7;
  text-align: right;
}

.discovery__rails {
  display: flex;
  flex-direction: column;
  gap: clamp(34px, 3.6vw, 52px);
}

@keyframes background-drift {
  from {
    transform: scale(1.035);
  }

  to {
    transform: scale(1.11);
  }
}

@media (max-width: 640px) {
  .hero-stage {
    padding-top: clamp(118px, 17vh, 156px);
    padding-bottom: 24px;
  }

  .hero-content__description {
    font-size: 15px;
  }

  .hero-search {
    margin-top: 24px;
  }

  .search-form {
    gap: 9px;
    padding: 0 8px 0 16px;
  }

  .search-form__icon {
    font-size: 22px;
  }

  .search-form__input {
    font-size: 15px;
  }

  .search-form__submit {
    width: 42px;
    height: 42px;
  }

  .discovery {
    padding-top: 54px;
    padding-bottom: 72px;
    background: linear-gradient(
      180deg,
      rgb(0 0 0 / 0%) 0%,
      rgb(0 0 0 / 62%) 58px,
      rgb(0 0 0 / 90%) 160px,
      #000 260px
    );
  }

  .discovery__lead {
    align-items: flex-start;
    flex-direction: column;
    gap: 10px;
    margin-bottom: 24px;
  }

  .discovery__note {
    max-width: 310px;
    margin: 0;
    font-size: 12px;
    line-height: 1.6;
    text-align: left;
  }

  .discovery__rails {
    gap: 32px;
  }
}

@media (max-width: 480px) {
  .hero-search__surface.is-docked .search-form {
    gap: 10px;
    padding: 0 9px 0 18px;
  }

  .hero-search__surface.is-docked .search-form__icon {
    font-size: 20px;
  }

  .hero-search__surface.is-docked .search-form__input {
    font-size: 15px;
  }

  .hero-search__surface.is-docked .search-form__submit {
    width: 40px;
    height: 40px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .background-slide {
    transform: none;
    transition-duration: 300ms;
  }

  .background-slide.is-active,
  .background-slide.is-leaving {
    animation: none;
    will-change: opacity;
  }

  .hero-search,
  .hero-search__surface,
  .hero-search__surface :deep(.hero-search__glass),
  .hero-search__surface :deep(.glass-surface__content),
  .search-form,
  .search-form__icon,
  .search-form__input,
  .search-form__submit {
    transition: none;
  }

  .search-form__submit:hover,
  .search-form__submit:active {
    transform: none;
  }

  .discovery-rail__track {
    scroll-behavior: auto;
  }
}
</style>
