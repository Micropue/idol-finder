<template>
  <header class="site-navbar">
    <nav class="site-navbar__pill" aria-label="主导航">
      <NuxtLink
        to="/"
        class="site-navbar__brand"
        aria-label="IDOL Finder 首页"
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
}

.site-navbar__pill {
  position: relative;
  display: inline-flex;
  overflow: hidden;
  border: 1px solid rgb(255 255 255 / 17%);
  border-radius: 999px;
  background:
    linear-gradient(
      135deg,
      rgb(255 255 255 / 15%) 0%,
      rgb(255 255 255 / 4%) 48%,
      rgb(255 255 255 / 9%) 100%
    ),
    rgb(8 11 17 / 56%);
  box-shadow:
    inset 0 1px 0 rgb(255 255 255 / 22%),
    inset 0 -1px 0 rgb(255 255 255 / 4%),
    0 18px 48px rgb(0 0 0 / 38%);
  -webkit-backdrop-filter: blur(24px) saturate(165%);
  backdrop-filter: blur(24px) saturate(165%);
  pointer-events: auto;
  transition:
    border-color 240ms ease,
    box-shadow 240ms ease;
}

.site-navbar__pill:hover {
  border-color: rgb(255 255 255 / 26%);
  box-shadow:
    inset 0 1px 0 rgb(255 255 255 / 26%),
    inset 0 -1px 0 rgb(255 255 255 / 6%),
    0 20px 52px rgb(0 0 0 / 42%);
}

.site-navbar__brand {
  display: inline-flex;
  align-items: center;
  gap: 12px;
  min-width: 0;
  padding: 10px 22px 10px 12px;
  border-radius: inherit;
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
    padding: 8px 16px 8px 9px;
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
  .site-navbar__pill,
  .site-navbar__logo,
  .site-navbar__wordmark-light {
    transition: none;
  }

  .site-navbar__brand:hover .site-navbar__logo {
    filter: none;
  }
}
</style>
