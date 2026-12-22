<script setup lang="ts">
import type { ActorDetail } from '~/types/catalog'
import {
  actorPathBySlug,
  displayInitial,
  formatFullDate,
  formatGender,
  imagePlaceholderUrl,
  safeDecodeRouteParam,
  truncateText,
} from '~/utils/media'

definePageMeta({
  key: route => route.fullPath,
})

const route = useRoute()
const runtimeConfig = useRuntimeConfig()

const requestedSlug = computed(() => {
  const raw = route.params.slug
  const value = Array.isArray(raw) ? raw[0] : raw
  return safeDecodeRouteParam(value ?? '')
})

const { data, error } = await useFetch<ActorDetail>(
  () => `/api/actors/${encodeURIComponent(requestedSlug.value)}`,
  {
    baseURL: runtimeConfig.public.apiBase as string,
    key: `actor-detail-${requestedSlug.value}`,
  },
)

if (error.value || !data.value) {
  const responseStatus = error.value?.statusCode
  const statusCode = responseStatus === 400 || responseStatus === 404 ? 404 : 500
  throw createError({
    statusCode,
    statusMessage: statusCode === 404 ? '未找到这位演员' : '演员资料加载失败',
    fatal: true,
  })
}

const actor = data.value

if (requestedSlug.value !== actor.slug) {
  await navigateTo(actorPathBySlug(actor.slug), { redirectCode: 301, replace: true })
}

const photoFailed = ref(false)
const photoLoaded = ref(false)
const photoPlaceholderFailed = ref(false)
const photoImage = ref<HTMLImageElement | null>(null)
const photoPlaceholderUrl = computed(() => imagePlaceholderUrl(actor.photoUrl))
watch(
  () => actor.photoUrl,
  () => {
    photoFailed.value = false
    photoLoaded.value = false
    photoPlaceholderFailed.value = false
  },
)

onMounted(() => {
  const image = photoImage.value
  if (!image?.complete) return
  if (image.naturalWidth > 0) photoLoaded.value = true
  else photoFailed.value = true
})

const occupations = (actor.occupations ?? []).filter(Boolean)
const movies = (actor.movies ?? []).filter(movie => movie.slug)
const coActors = (actor.coActors ?? []).filter(person => person.slug)

const profileFacts = [
  actor.movieCount > 0 ? `已收录 ${actor.movieCount} 部作品` : '',
  actor.knownFor ? `代表作《${actor.knownFor}》` : '',
  actor.birthDate ? `出生于 ${formatFullDate(actor.birthDate)}` : '',
  actor.countryRegion ?? '',
  formatGender(actor.gender),
].filter(Boolean)

const biography = actor.biography?.trim() ?? ''

const metaTitle = actor.originalName ? `${actor.name} ${actor.originalName}` : actor.name
const metaDescription = truncateText(actor.biography, 150)
  || `${actor.name}的演员资料、参演作品与合作演员。`

useSeoMeta({
  title: `${actor.name} · 演员资料 · Idol Finder`,
  description: metaDescription,
  ogTitle: `${metaTitle} · Idol Finder`,
  ogDescription: metaDescription,
  ogType: 'profile',
  ogImage: actor.photoUrl || '',
})
</script>

<template>
  <div class="detail-page">
    <DetailBackdrop :src="actor.photoUrl" variant="actor" />

    <main class="detail-main">
      <div class="detail-shell">
        <nav class="detail-breadcrumb" aria-label="面包屑导航">
          <NuxtLink to="/" class="detail-breadcrumb__back">
            <UIcon name="i-mdi-arrow-left" aria-hidden="true" />
            <span>首页</span>
          </NuxtLink>
          <span class="detail-breadcrumb__sep" aria-hidden="true">/</span>
          <span>演员</span>
          <span class="detail-breadcrumb__sep" aria-hidden="true">/</span>
          <span class="detail-breadcrumb__current" aria-current="page">{{ actor.name }}</span>
        </nav>

        <header class="actor-hero">
          <div class="actor-portrait">
            <img
              v-if="photoPlaceholderUrl && !photoFailed && !photoPlaceholderFailed"
              :src="photoPlaceholderUrl"
              alt=""
              aria-hidden="true"
              class="actor-portrait__blur"
              :class="{ 'is-hidden': photoLoaded }"
              loading="eager"
              decoding="async"
              @error="photoPlaceholderFailed = true"
            >
            <img
              v-if="actor.photoUrl && !photoFailed"
              ref="photoImage"
              :src="actor.photoUrl"
              :alt="`${actor.name}的照片`"
              class="actor-portrait__image"
              :class="{ 'is-loaded': photoLoaded }"
              width="600"
              height="900"
              loading="eager"
              decoding="async"
              fetchpriority="high"
              @load="photoLoaded = true"
              @error="photoFailed = true"
            >
            <div v-else class="actor-portrait__placeholder" aria-hidden="true">
              <span>{{ displayInitial(actor.name) }}</span>
            </div>
            <div class="actor-portrait__glow" aria-hidden="true" />
          </div>

          <div class="actor-hero__content">
            <p class="detail-eyebrow">
              <UIcon name="i-mdi-account-star-outline" aria-hidden="true" />
              <span>People · Actor Preview</span>
            </p>

            <h1 class="detail-title">
              {{ actor.name }}
            </h1>
            <p v-if="actor.originalName" class="detail-original">
              {{ actor.originalName }}
            </p>

            <ul v-if="occupations.length" class="occupation-tags" aria-label="职业">
              <li v-for="occupation in occupations" :key="occupation">
                {{ occupation }}
              </li>
            </ul>

            <p v-if="profileFacts.length" class="actor-hero__facts">
              <template v-for="(fact, index) in profileFacts" :key="`${index}-${fact}`">
                <span v-if="index > 0" class="actor-hero__dot" aria-hidden="true">·</span>
                <span>{{ fact }}</span>
              </template>
            </p>

            <p v-if="biography" class="actor-hero__bio">
              {{ biography }}
            </p>
          </div>
        </header>

        <section
          v-if="movies.length"
          id="actor-works"
          class="detail-section"
          aria-labelledby="actor-works-title"
        >
          <header class="detail-section__header">
            <div>
              <p class="detail-eyebrow">
                <span>Filmography</span>
              </p>
              <h2 id="actor-works-title" class="detail-section__title">
                参演作品
              </h2>
            </div>
            <span class="detail-section__meta">{{ movies.length }} 部作品</span>
          </header>

          <div class="works-grid">
            <MovieDiscoveryCard
              v-for="movie in movies"
              :key="movie.id"
              :movie="movie"
            />
          </div>
        </section>

        <section
          v-if="coActors.length"
          class="detail-section"
          aria-labelledby="actor-coactors-title"
        >
          <header class="detail-section__header">
            <div>
              <p class="detail-eyebrow">
                <span>Collaborations</span>
              </p>
              <h2 id="actor-coactors-title" class="detail-section__title">
                合作演员
              </h2>
            </div>
            <span class="detail-section__meta">{{ coActors.length }} 位</span>
          </header>

          <div class="detail-rail">
            <PersonDiscoveryCard
              v-for="person in coActors"
              :key="person.id"
              :person="person"
              :badge="`合作 ${person.sharedMovieCount} 部`"
            />
          </div>
        </section>
      </div>
    </main>
  </div>
</template>

<style scoped>
.detail-page {
  position: relative;
  min-height: 100vh;
  background: #000;
  color: #fff;
}

.detail-main {
  position: relative;
  z-index: 10;
  min-height: 100vh;
  padding: clamp(108px, 13vh, 148px) 0 clamp(72px, 8vw, 112px);
}

.detail-shell {
  width: 100%;
  max-width: 1400px;
  margin: 0 auto;
  padding: 0 clamp(20px, 5vw, 72px);
}

.detail-breadcrumb {
  display: flex;
  align-items: center;
  gap: 9px;
  min-width: 0;
  margin-bottom: clamp(28px, 3.6vw, 48px);
  color: rgb(232 239 248 / 48%);
  font-size: 12px;
  font-weight: 500;
  line-height: 1.4;
  letter-spacing: 0.02em;
}

.detail-breadcrumb__back {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  flex: none;
  padding: 6px 10px;
  margin-left: -10px;
  border-radius: 999px;
  outline: none;
  color: rgb(255 255 255 / 76%);
  text-decoration: none;
  transition:
    color 180ms ease,
    background-color 180ms ease;
}

.detail-breadcrumb__back:hover {
  background: rgb(255 255 255 / 7%);
  color: #fff;
}

.detail-breadcrumb__back:focus-visible {
  outline: 2px solid rgb(215 235 255 / 86%);
  outline-offset: 2px;
}

.detail-breadcrumb__sep {
  flex: none;
  color: rgb(255 255 255 / 22%);
}

.detail-breadcrumb__current {
  min-width: 0;
  overflow: hidden;
  color: rgb(244 248 255 / 76%);
  text-overflow: ellipsis;
  white-space: nowrap;
}

.actor-hero {
  display: grid;
  grid-template-columns: clamp(230px, 24vw, 340px) minmax(0, 1fr);
  gap: clamp(32px, 4.6vw, 68px);
  align-items: start;
}

.actor-portrait {
  position: relative;
  width: 100%;
  aspect-ratio: 2 / 3;
  overflow: hidden;
  border: 1px solid rgb(255 255 255 / 15%);
  border-radius: 24px;
  background:
    radial-gradient(circle at 50% 20%, rgb(255 255 255 / 15%), transparent 58%),
    linear-gradient(155deg, #20242b, #07080a);
  box-shadow:
    0 36px 96px rgb(0 0 0 / 58%),
    0 8px 24px rgb(0 0 0 / 34%),
    inset 0 1px 0 rgb(255 255 255 / 12%);
  isolation: isolate;
}

.actor-portrait__image {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center 22%;
  opacity: 0.42;
  filter: blur(22px) saturate(0.8) contrast(0.98);
  transform: scale(1.06);
  transition:
    opacity 460ms ease,
    filter 760ms cubic-bezier(0.22, 1, 0.36, 1),
    transform 760ms cubic-bezier(0.22, 1, 0.36, 1);
}

.actor-portrait__image.is-loaded {
  opacity: 1;
  filter: blur(0) saturate(1) contrast(1);
  transform: scale(1);
}

.actor-portrait__blur {
  position: absolute;
  inset: 0;
  z-index: -1;
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center 22%;
  opacity: 0.72;
  filter: blur(28px) saturate(0.82) brightness(0.76);
  transform: scale(1.15);
  transition:
    opacity 460ms ease,
    filter 760ms cubic-bezier(0.22, 1, 0.36, 1),
    transform 760ms cubic-bezier(0.22, 1, 0.36, 1);
  pointer-events: none;
}

.actor-portrait__blur.is-hidden {
  opacity: 0;
}

.actor-portrait__placeholder {
  position: absolute;
  inset: 0;
  display: grid;
  place-items: center;
  color: rgb(255 255 255 / 58%);
  font-family: var(--font-display), var(--font-sans);
  font-size: clamp(76px, 9vw, 120px);
  font-weight: 700;
  line-height: 1;
}

.actor-portrait__glow {
  position: absolute;
  inset: 0;
  background:
    linear-gradient(180deg, rgb(255 255 255 / 6%) 0%, transparent 24%, transparent 76%, rgb(0 0 0 / 22%) 100%);
  pointer-events: none;
}

.actor-hero__content {
  min-width: 0;
  padding-top: clamp(2px, 0.8vw, 12px);
}

.detail-eyebrow {
  display: flex;
  align-items: center;
  gap: 7px;
  margin: 0;
  color: rgb(226 236 248 / 56%);
  font-family: var(--font-display), var(--font-sans);
  font-size: 10px;
  font-weight: 650;
  line-height: 1.2;
  letter-spacing: 0.2em;
  text-transform: uppercase;
}

.detail-title {
  margin: 14px 0 0;
  color: #fff;
  font-family: var(--font-display), var(--font-sans);
  font-size: clamp(40px, 5.4vw, 70px);
  font-variation-settings: "wght" 760;
  font-weight: 760;
  line-height: 1.04;
  letter-spacing: -0.05em;
  text-wrap: balance;
  overflow-wrap: anywhere;
  text-shadow: 0 6px 34px rgb(0 0 0 / 55%);
}

.detail-original {
  max-width: 62ch;
  margin: 12px 0 0;
  color: rgb(232 239 248 / 58%);
  font-family: var(--font-sans);
  font-size: clamp(16px, 1.55vw, 21px);
  font-weight: 450;
  line-height: 1.42;
  letter-spacing: 0.01em;
  overflow-wrap: anywhere;
  text-shadow: 0 2px 16px rgb(0 0 0 / 46%);
}

.occupation-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  padding: 0;
  margin: 20px 0 0;
  list-style: none;
}

.occupation-tags li {
  padding: 7px 11px;
  border: 1px solid rgb(255 255 255 / 15%);
  border-radius: 999px;
  background: rgb(255 255 255 / 6%);
  color: rgb(255 255 255 / 82%);
  font-size: 11px;
  font-weight: 540;
  line-height: 1;
  letter-spacing: 0.04em;
  backdrop-filter: blur(12px);
}

.actor-hero__facts {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 9px;
  margin: 18px 0 0;
  color: rgb(240 245 252 / 72%);
  font-size: 14px;
  font-weight: 500;
  line-height: 1.6;
  letter-spacing: 0.01em;
}

.actor-hero__dot {
  color: rgb(255 255 255 / 28%);
}

.actor-hero__bio {
  max-width: 68ch;
  margin: 22px 0 0;
  color: rgb(235 241 248 / 80%);
  font-size: clamp(14px, 1.12vw, 16px);
  line-height: 1.88;
  text-shadow: 0 1px 12px rgb(0 0 0 / 42%);
}

.detail-section {
  margin-top: clamp(40px, 4.8vw, 66px);
}

.detail-section__header {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 20px;
  margin-bottom: 16px;
}

.detail-section__title {
  margin: 6px 0 0;
  color: #fff;
  font-family: var(--font-display), var(--font-sans);
  font-size: clamp(23px, 2.3vw, 32px);
  font-variation-settings: "wght" 720;
  font-weight: 720;
  line-height: 1.1;
  letter-spacing: -0.035em;
  text-shadow: 0 3px 20px rgb(0 0 0 / 42%);
}

.detail-section__meta {
  flex: none;
  margin-bottom: 4px;
  color: rgb(232 239 248 / 46%);
  font-size: 11px;
  font-weight: 500;
  letter-spacing: 0.05em;
  white-space: nowrap;
}

.works-grid {
  display: flex;
  flex-wrap: wrap;
  gap: clamp(18px, 2vw, 28px) clamp(14px, 1.6vw, 20px);
  padding: 4px 2px 10px;
}

.detail-rail {
  display: flex;
  gap: clamp(12px, 1.25vw, 18px);
  margin-inline: -2px;
  padding: 4px 2px 14px;
  overflow-x: auto;
  overflow-y: hidden;
  overscroll-behavior-inline: contain;
  scroll-padding-inline: 2px;
  scroll-snap-type: x proximity;
  scrollbar-width: none;
  -webkit-overflow-scrolling: touch;
}

.detail-rail::-webkit-scrollbar {
  display: none;
}

@media (max-width: 820px) {
  .actor-hero {
    grid-template-columns: 1fr;
    gap: 30px;
  }

  .actor-portrait {
    width: min(66vw, 270px);
    justify-self: center;
    border-radius: 20px;
  }
}

@media (max-width: 640px) {
  .detail-main {
    padding-top: 104px;
    padding-bottom: 72px;
  }

  .detail-breadcrumb {
    margin-bottom: 24px;
    font-size: 11px;
  }

  .detail-breadcrumb__current {
    max-width: 34vw;
  }

  .detail-title {
    font-size: clamp(36px, 11vw, 52px);
  }

  .detail-original {
    font-size: 16px;
  }

  .actor-portrait {
    width: min(68vw, 250px);
  }

  .actor-hero__bio {
    line-height: 1.82;
  }

  .detail-section__meta {
    font-size: 10px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .detail-breadcrumb__back {
    transition: none;
  }

  .actor-portrait__image {
    transition: none;
  }

  .actor-portrait__blur {
    transition: none;
  }
}
</style>
