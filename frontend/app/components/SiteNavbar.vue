<script setup lang="ts">
const isBrandHidden = useNavbarBrandHidden()
</script>

<template>
  <header
    class="site-navbar"
    :class="{ 'is-brand-hidden': isBrandHidden }"
  >
    <nav
      aria-label="主导航"
      :aria-hidden="isBrandHidden || undefined"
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
          :tabindex="isBrandHidden ? -1 : undefined"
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
    </nav>
  </header>
</template>

<style scoped>
.site-navbar {
  position: fixed;
  top: clamp(14px, 2.4vw, 28px);
  left: clamp(14px, 2.4vw, 28px);
  z-index: 50;
  max-width: calc(100vw - 28px);
  pointer-events: none;
  transition: opacity 240ms ease;
}

.site-navbar nav {
  pointer-events: auto;
}

.site-navbar.is-brand-hidden {
  opacity: 0;
}

.site-navbar.is-brand-hidden nav {
  pointer-events: none;
}

.site-navbar :deep(.site-navbar__glass .glass-surface__content) {
  width: auto;
  height: auto;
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
  transition:
    filter 450ms ease;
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

@media (max-width: 480px) {
  .site-navbar {
    top: 12px;
    left: 12px;
    max-width: calc(100vw - 24px);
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
}

@media (prefers-reduced-motion: reduce) {
  .site-navbar {
    transition: none;
  }

  .site-navbar__logo,
  .site-navbar__wordmark-light {
    transition: none;
  }

  .site-navbar__brand:hover .site-navbar__logo {
    filter: none;
  }
}
</style>
