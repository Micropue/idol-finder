<script setup lang="ts">
import type {
  FeaturedMoviesResponse,
  HomeDiscoveryResponse,
} from '~/types/catalog'
import { normalizeSearchQuery } from '~/composables/useHomeSearch'
import { logoImageUrl, safeImageUrl } from '~/utils/media'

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

const apiBase = useApiBase()
const { data: featuredMovies } = await useFetch<FeaturedMoviesResponse>('/api/movies/featured', {
  baseURL: apiBase,
  key: 'home-featured-movies',
  default: () => ({ items: [] }),
})

const { data: homeDiscovery } = await useFetch<HomeDiscoveryResponse>('/api/home/discovery', {
  baseURL: apiBase,
  key: 'home-discovery',
  default: () => ({
    popularActors: [],
    popularSongs: [],
    popularMovies: [],
    popularTvSeries: [],
    popularVarietyShows: [],
    starCategories: [],
    categories: [],
  }),
})

const backgroundMovies = computed(() =>
  (featuredMovies.value?.items ?? []).filter(movie => Boolean(safeImageUrl(movie.backdropUrl))),
)

const popularActors = computed(() => homeDiscovery.value?.popularActors ?? [])
const popularSongs = computed(() => homeDiscovery.value?.popularSongs ?? [])
const popularMovies = computed(() => homeDiscovery.value?.popularMovies ?? [])
const popularTvSeries = computed(() => homeDiscovery.value?.popularTvSeries ?? [])
const popularVarietyShows = computed(() => homeDiscovery.value?.popularVarietyShows ?? [])
const starCategories = computed(() =>
  (homeDiscovery.value?.starCategories ?? []).filter(category => category.items.length > 0),
)
const discoveryCategories = computed(() =>
  (homeDiscovery.value?.categories ?? []).filter(category => category.items.length > 0),
)
const hasDiscoveryContent = computed(() =>
  popularActors.value.length > 0
  || popularSongs.value.length > 0
  || popularMovies.value.length > 0
  || popularTvSeries.value.length > 0
  || popularVarietyShows.value.length > 0
  || starCategories.value.length > 0
  || discoveryCategories.value.length > 0,
)

const BACKGROUND_ROTATION_MS = 8_000
const BACKGROUND_FADE_MS = 1_500
const activeBackground = ref(0)
const leavingBackground = ref<number | null>(null)
const searchQuery = useHomeSearchQuery()
const isSearchComposing = ref(false)
const isNavbarBrandHidden = useNavbarBrandHidden()
const isSearchActive = computed(() => normalizeSearchQuery(searchQuery.value).length > 0)
const searchSlotRef = ref<HTMLDivElement | null>(null)
const searchSurfaceRef = ref<HTMLDivElement | null>(null)
const isSearchDocked = ref(isSearchActive.value)
const isSearchFixed = ref(false)
const dockGeometry = ref<SearchGeometry | null>(null)
const searchFixedStyle = ref<Record<string, string>>({})
let backgroundTimer: number | undefined
let fadeTimer: number | undefined
let searchAnimation: Animation | null = null
let navbarResizeObserver: ResizeObserver | null = null
let searchTransitionId = 0
let isMounted = false
const preloadedLogoUrls = new Set<string>()
const preloadedLogos: HTMLImageElement[] = []

const currentBackgroundIndex = computed(() =>
  backgroundMovies.value.length > 0 ? activeBackground.value % backgroundMovies.value.length : 0,
)
const activeBackgroundMovie = computed(() =>
  backgroundMovies.value[currentBackgroundIndex.value] ?? null,
)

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

  const count = backgroundMovies.value.length
  activeBackground.value = count > 0 ? currentBackgroundIndex.value : 0
  leavingBackground.value = null

  if (!isMounted || count < 2) return
  backgroundTimer = window.setInterval(() => {
    if (document.visibilityState !== 'visible') return
    showNextBackground()
  }, BACKGROUND_ROTATION_MS)
}

function preloadFeaturedLogos() {
  for (const movie of backgroundMovies.value) {
    const url = logoImageUrl(movie.logoUrl)
    if (!url || preloadedLogoUrls.has(url)) continue
    preloadedLogoUrls.add(url)
    const image = new Image()
    image.decoding = 'async'
    image.src = url
    preloadedLogos.push(image)
  }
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

function snapSearchToDock() {
  const geometry = measureDockGeometry()
  if (!geometry) {
    isSearchDocked.value = false
    isSearchFixed.value = false
    dockGeometry.value = null
    searchFixedStyle.value = {}
    syncNavbarBrandVisibility()
    return
  }

  searchAnimation?.cancel()
  searchAnimation = null
  isSearchDocked.value = true
  syncNavbarBrandVisibility()
  dockGeometry.value = geometry
  isSearchFixed.value = true
  searchFixedStyle.value = rectToStyle(geometry)
}

async function undockSearch() {
  const element = searchSurfaceRef.value
  const slot = searchSlotRef.value
  if (!element || !slot) return

  const transitionId = ++searchTransitionId
  const from = rectToGeometry(element.getBoundingClientRect())
  searchAnimation?.cancel()
  searchAnimation = null

  isSearchDocked.value = false
  isNavbarBrandHidden.value = false
  dockGeometry.value = null
  searchFixedStyle.value = rectToStyle(from)
  await nextTick()
  if (transitionId !== searchTransitionId) return

  const target = rectToGeometry(slot.getBoundingClientRect())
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
  isSearchComposing.value = false
}

function handleCompositionStart() {
  isSearchComposing.value = true
}

function handleCompositionEnd() {
  isSearchComposing.value = false
}

function handleSearchSubmit() {
  if (!isSearchActive.value) return
  if (!isSearchDocked.value) void dockSearch()
  void nextTick(() => {
    const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches
    document.getElementById('search-results-region')?.scrollIntoView({
      block: 'start',
      behavior: reducedMotion ? 'auto' : 'smooth',
    })
  })
}

const searchGlassRadius = computed(() => {
  if (!isSearchDocked.value) return 34
  return (dockGeometry.value?.height ?? 58) / 2
})

watch(
  isSearchActive,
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

watch(
  isSearchActive,
  (hasQuery) => {
    if (!isMounted) return
    if (hasQuery) {
      clearBackgroundTimers()
      leavingBackground.value = null
    } else {
      startBackgroundRotation()
    }
  },
  { flush: 'post' },
)

onMounted(() => {
  isMounted = true
  startBackgroundRotation()
  preloadFeaturedLogos()
  window.addEventListener('resize', updateDockPosition)
  if (isSearchActive.value) snapSearchToDock()
  void nextTick(() => {
    observeNavbar()
  })
})

watch(
  () => backgroundMovies.value.map(movie => movie.id).join(','),
  () => {
    if (isMounted && !isSearchActive.value) startBackgroundRotation()
    if (isMounted) preloadFeaturedLogos()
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
  preloadedLogoUrls.clear()
  preloadedLogos.length = 0
})

useSeoMeta({
  title: 'Idol Finder',
  description: '搜索影视剧、角色与演员，快速找到你关心的偶像资料。',
})
</script>

<template>
  <div
    class="home-page relative min-h-screen"
    :class="{ 'is-search-active': isSearchActive }"
  >
    <div
      class="home-backdrop pointer-events-none fixed inset-0 z-0 overflow-hidden bg-black"
      aria-hidden="true"
    >
      <img
        v-for="(movie, index) in backgroundMovies"
        :key="movie.id"
        :src="safeImageUrl(movie.backdropUrl)"
        alt=""
        class="background-slide"
        :class="{
          'is-active': index === currentBackgroundIndex,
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
      <section
        class="hero-stage px-5 sm:px-8"
        :class="{ 'is-searching': isSearchDocked }"
      >
        <div class="hero-content">
          <template v-if="!isSearchDocked">
            <h1 class="hero-content__title">
              Idol Finder
            </h1>
            <p class="hero-content__description">
              搜索影视剧、角色与演员，快速找到你关心的偶像资料。
            </p>
          </template>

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
                  @submit.prevent="handleSearchSubmit"
                >
                  <UIcon
                    name="i-mdi-movie-search-outline"
                    class="search-form__icon"
                    aria-hidden="true"
                  />
                  <label class="search-form__label" for="hero-search-input">
                    搜索影视、歌曲、演员或角色
                  </label>
                  <input
                    id="hero-search-input"
                    v-model="searchQuery"
                    type="search"
                    name="q"
                    class="search-form__input"
                    placeholder="搜索影视剧、歌曲、演员或角色，例如：灭霸"
                    autocomplete="off"
                    enterkeyhint="search"
                    @compositionstart="handleCompositionStart"
                    @compositionend="handleCompositionEnd"
                    @keydown.esc.prevent="clearSearch"
                  >
                  <button
                    type="submit"
                    class="search-form__submit"
                    aria-label="搜索"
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

      <BackdropShowcase
        v-if="!isSearchActive && activeBackgroundMovie"
        :movie="activeBackgroundMovie"
      />

      <div
        v-if="isSearchActive"
        id="search-results-region"
        class="search-results-stage"
      >
        <SearchResults
          :query="searchQuery"
          :composing="isSearchComposing"
        />
      </div>

      <section
        v-if="!isSearchActive && hasDiscoveryContent"
        class="discovery"
        aria-label="内容发现"
      >
        <div class="discovery__inner">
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
              v-for="category in starCategories"
              :key="category.key"
              :rail-id="category.key"
              :title="category.title"
              :meta="`${category.items.length} 位`"
              :item-count="category.items.length"
            >
              <ActorDiscoveryCard
                v-for="actor in category.items"
                :key="actor.id"
                :actor="actor"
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
              v-if="popularVarietyShows.length > 0"
              rail-id="popular-variety-shows"
              title="热门综艺"
              :meta="`${popularVarietyShows.length} 部`"
              :item-count="popularVarietyShows.length"
            >
              <MovieDiscoveryCard
                v-for="movie in popularVarietyShows"
                :key="movie.id"
                :movie="movie"
              />
            </DiscoveryRail>

            <DiscoveryRail
              v-if="popularSongs.length > 0"
              rail-id="popular-songs"
              title="热门歌曲"
              :meta="`${popularSongs.length} 首`"
              :item-count="popularSongs.length"
            >
              <SongDiscoveryCard
                v-for="song in popularSongs"
                :key="song.id"
                :song="song"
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
.home-page {
  background: #000;
}

.home-page.is-search-active.page-enter-from main,
.home-page.is-search-active.page-leave-to main {
  transform: none;
}

.home-backdrop {
  transition:
    opacity 420ms ease,
    filter 420ms ease;
}

.home-page.is-search-active .home-backdrop {
  opacity: 0.14;
  filter: saturate(0.72);
}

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

.hero-stage.is-searching {
  min-height: 0;
  padding-top: 0;
  padding-bottom: 0;
}

.hero-stage.is-searching .hero-search {
  height: 0;
  margin-top: 0;
}

.hero-content {
  width: 100%;
  max-width: 720px;
  text-align: center;
}

.hero-content__title {
  margin: 0;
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
  text-wrap: balance;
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

.search-results-stage {
  position: relative;
  width: 100%;
  min-height: 100vh;
  background: linear-gradient(
    180deg,
    rgb(0 0 0 / 34%) 0%,
    rgb(0 0 0 / 78%) 180px,
    rgb(0 0 0 / 96%) 360px,
    #000 580px
  );
}

.discovery {
  position: relative;
  padding: clamp(8px, 1.6vw, 24px) 0 clamp(76px, 8vw, 112px);
  background: linear-gradient(
    180deg,
    rgb(0 0 0 / 0%) 0%,
    rgb(0 0 0 / 58%) 48px,
    rgb(0 0 0 / 90%) 168px,
    #000 320px
  );
}

.discovery__inner {
  width: 100%;
  max-width: 1500px;
  margin: 0 auto;
  padding: 0 clamp(20px, 4vw, 56px);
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

  .hero-stage.is-searching {
    padding-top: 0;
    padding-bottom: 0;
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
    padding-top: 8px;
    padding-bottom: 72px;
    background: linear-gradient(
      180deg,
      rgb(0 0 0 / 0%) 0%,
      rgb(0 0 0 / 62%) 42px,
      rgb(0 0 0 / 90%) 148px,
      #000 260px
    );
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

  .home-backdrop {
    transition: none;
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
