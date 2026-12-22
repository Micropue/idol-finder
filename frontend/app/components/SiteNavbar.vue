<script setup lang="ts">
import { normalizeSearchQuery } from '~/composables/useHomeSearch'

const route = useRoute()
const searchQuery = useHomeSearchQuery()
const isBrandHidden = useNavbarBrandHidden()
const isHome = computed(() => route.path === '/')
const hideBrand = computed(() => isHome.value && isBrandHidden.value)

function clearSearch() {
  searchQuery.value = ''
}

function handleBrandClick() {
  clearSearch()
}

async function handleSearchSubmit() {
  if (!normalizeSearchQuery(searchQuery.value)) return

  if (!isHome.value) {
    await navigateTo('/')
  }

  void nextTick(() => {
    const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches
    document.getElementById('search-results-region')?.scrollIntoView({
      block: 'start',
      behavior: reducedMotion ? 'auto' : 'smooth',
    })
  })
}
</script>

<template>
  <header
    class="site-navbar"
    :class="{ 'is-brand-hidden': hideBrand }"
  >
    <nav
      class="site-navbar__nav"
      aria-label="主导航"
      :aria-hidden="hideBrand || undefined"
    >
      <GlassSurface
        data-navbar-pill
        width="fit-content"
        :height="58"
        :border-radius="29"
        :distortion-scale="-150"
        :displace="0.55"
        :background-opacity="0.1"
        :saturation="1.2"
        class-name="site-navbar__glass"
      >
        <NuxtLink
          to="/"
          class="site-navbar__brand"
          aria-label="IDOL Finder 首页"
          :tabindex="hideBrand ? -1 : undefined"
          @click="handleBrandClick"
        >
          <img
            src="/logo.webp"
            alt=""
            width="64"
            height="36"
            class="site-navbar__logo"
            decoding="async"
            aria-hidden="true"
          >
          <span class="site-navbar__wordmark" aria-hidden="true">
            <span class="site-navbar__wordmark-heavy">IDOL</span>
            <span class="site-navbar__wordmark-light">Finder</span>
          </span>
        </NuxtLink>
      </GlassSurface>

      <div
        v-if="!isHome"
        class="site-search"
      >
        <GlassSurface
          width="100%"
          height="100%"
          :border-radius="29"
          :distortion-scale="-150"
          :displace="0.55"
          :background-opacity="0.1"
          :saturation="1.2"
          class-name="site-search__glass"
        >
          <form
            class="site-search__form"
            role="search"
            @submit.prevent="handleSearchSubmit"
          >
            <UIcon
              name="i-mdi-movie-search-outline"
              class="site-search__icon"
              aria-hidden="true"
            />
            <label class="site-search__label" for="site-search-input">
              搜索影视、歌曲、演员或角色
            </label>
            <input
              id="site-search-input"
              v-model="searchQuery"
              type="search"
              name="q"
              class="site-search__input"
              placeholder="搜索影视、歌曲、演员或角色，例如：灭霸"
              autocomplete="off"
              enterkeyhint="search"
              maxlength="80"
              @keydown.esc.prevent="clearSearch"
            >
            <button
              type="submit"
              class="site-search__submit"
              aria-label="搜索"
            >
              <UIcon
                name="i-mdi-magnify"
                class="site-search__submit-icon"
                aria-hidden="true"
              />
            </button>
          </form>
        </GlassSurface>
      </div>
    </nav>
  </header>
</template>

<style scoped>
.site-navbar {
  position: fixed;
  top: clamp(14px, 2.4vw, 28px);
  left: clamp(14px, 2.4vw, 28px);
  z-index: 50;
  max-width: calc(100vw - 2 * clamp(14px, 2.4vw, 28px));
  pointer-events: none;
  transition: opacity 240ms ease;
}

.site-navbar.is-brand-hidden {
  opacity: 0;
}

.site-navbar.is-brand-hidden .site-navbar__nav {
  pointer-events: none;
}

.site-navbar__nav {
  display: flex;
  align-items: center;
  gap: 12px;
  pointer-events: auto;
}

.site-navbar :deep(.site-navbar__glass .glass-surface__content),
.site-navbar :deep(.site-search__glass .glass-surface__content) {
  width: 100%;
  height: 100%;
  padding: 0;
}

.site-navbar__brand {
  display: inline-flex;
  align-items: center;
  gap: 12px;
  min-width: 0;
  padding: 10px 22px 10px 12px;
  border-radius: 999px;
  color: #fff;
  text-decoration: none;
  outline: none;
  -webkit-tap-highlight-color: transparent;
}

.site-navbar__brand:focus-visible {
  outline: 2px solid rgb(191 227 255 / 94%);
  outline-offset: -3px;
}

.site-navbar__logo {
  display: block;
  width: 64px;
  height: 36px;
  flex: none;
  object-fit: contain;
  transition: filter 450ms ease;
}

.site-navbar__brand:hover .site-navbar__logo {
  filter: saturate(1.1) brightness(1.06);
}

.site-navbar__wordmark {
  display: inline-flex;
  align-items: baseline;
  gap: 0.3em;
  font-family: var(--font-display), var(--font-sans);
  font-size: 20px;
  font-weight: 700;
  font-variation-settings: "wght" 720;
  line-height: 1;
  letter-spacing: -0.045em;
  text-shadow: 0 2px 16px rgb(0 0 0 / 38%);
  white-space: nowrap;
}

.site-navbar__wordmark-heavy {
  color: #fff;
  font-weight: 800;
  font-variation-settings: "wght" 800;
}

.site-navbar__wordmark-light {
  color: rgb(236 242 251 / 76%);
  font-weight: 560;
  font-variation-settings: "wght" 560;
  transition: color 240ms ease;
}

.site-navbar__brand:hover .site-navbar__wordmark-light {
  color: rgb(255 255 255 / 94%);
}

.site-search {
  width: clamp(320px, 34vw, 480px);
  height: 58px;
  border-radius: 29px;
  transition: box-shadow 240ms ease;
}

.site-search:focus-within {
  box-shadow:
    0 0 0 2px rgb(207 232 255 / 54%),
    0 14px 40px rgb(0 0 0 / 28%);
}

.site-search__form {
  display: flex;
  align-items: center;
  gap: 10px;
  width: 100%;
  height: 100%;
  padding: 0 9px 0 18px;
}

.site-search__label {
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

.site-search__icon {
  flex: none;
  color: rgb(255 255 255 / 74%);
  font-size: 20px;
}

.site-search__input {
  flex: 1;
  min-width: 0;
  height: 100%;
  padding: 0;
  border: 0;
  outline: none;
  appearance: none;
  background: transparent;
  color: #fff;
  font: 500 14px/1 var(--font-sans);
  caret-color: #fff;
}

.site-search__input::placeholder {
  color: rgb(242 247 255 / 62%);
  opacity: 1;
}

.site-search__input::-webkit-search-cancel-button {
  display: none;
}

.site-search__submit {
  display: grid;
  flex: none;
  width: 40px;
  height: 40px;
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
    transform 200ms ease;
}

.site-search__submit:hover {
  background: #fff;
  transform: scale(1.04);
}

.site-search__submit:active {
  transform: scale(0.96);
}

.site-search__submit:focus-visible {
  outline: 2px solid #fff;
  outline-offset: 2px;
}

.site-search__submit-icon {
  font-size: 20px;
}

@media (max-width: 640px) {
  .site-navbar {
    top: 12px;
    right: 12px;
    left: 12px;
    max-width: none;
  }

  .site-navbar__nav {
    width: 100%;
    gap: 8px;
  }

  .site-navbar__brand {
    gap: 8px;
    padding: 13px 18px 13px 10px;
  }

  .site-navbar__logo {
    width: 54px;
    height: 30px;
  }

  .site-navbar__wordmark {
    font-size: 17px;
  }

  .site-search {
    flex: 1;
    width: auto;
    min-width: 0;
  }

  .site-search__form {
    gap: 8px;
    padding: 0 8px 0 14px;
  }

  .site-search__icon {
    font-size: 18px;
  }

  .site-search__input {
    font-size: 13.5px;
  }

  .site-search__submit {
    width: 38px;
    height: 38px;
  }
}

@media (max-width: 560px) {
  .site-navbar__brand {
    padding: 10px;
  }

  .site-navbar__wordmark {
    display: none;
  }
}

@media (prefers-reduced-motion: reduce) {
  .site-navbar,
  .site-navbar__logo,
  .site-navbar__wordmark-light,
  .site-search,
  .site-search__submit {
    transition: none;
  }

  .site-navbar__brand:hover .site-navbar__logo {
    filter: none;
  }

  .site-search__submit:hover,
  .site-search__submit:active {
    transform: none;
  }
}
</style>
