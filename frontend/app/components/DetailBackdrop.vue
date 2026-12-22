<script setup lang="ts">
import { safeImageUrl } from '~/utils/media'

const props = defineProps<{
  src?: string | null
  variant: 'movie' | 'actor'
}>()

const imageFailed = ref(false)
const safeSrc = computed(() => safeImageUrl(props.src))

watch(
  safeSrc,
  () => {
    imageFailed.value = false
  },
)
</script>

<template>
  <div
    class="detail-backdrop"
    :class="`detail-backdrop--${variant}`"
    aria-hidden="true"
  >
    <img
      v-if="safeSrc && !imageFailed"
      :key="safeSrc"
      :src="safeSrc"
      alt=""
      class="detail-backdrop__image"
      decoding="async"
      fetchpriority="high"
      @error="imageFailed = true"
    >
    <div class="detail-backdrop__tone" />
    <div class="detail-backdrop__vignette" />
  </div>
</template>

<style scoped>
.detail-backdrop {
  position: fixed;
  inset: 0;
  z-index: 0;
  overflow: hidden;
  background:
    radial-gradient(circle at 24% 20%, rgb(97 122 153 / 24%), transparent 45%),
    radial-gradient(circle at 82% 8%, rgb(255 255 255 / 9%), transparent 36%),
    #000;
  pointer-events: none;
}

.detail-backdrop__image {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.detail-backdrop__tone,
.detail-backdrop__vignette {
  position: absolute;
  inset: 0;
  pointer-events: none;
}

.detail-backdrop--movie .detail-backdrop__image {
  object-position: center 26%;
  filter: saturate(0.95) brightness(0.72) contrast(1.03);
  transform: scale(1.035);
}

.detail-backdrop--movie .detail-backdrop__tone {
  background:
    linear-gradient(90deg, rgb(0 0 0 / 42%) 0%, rgb(0 0 0 / 10%) 46%, rgb(0 0 0 / 42%) 100%);
}

.detail-backdrop--movie .detail-backdrop__vignette {
  background:
    linear-gradient(180deg, rgb(0 0 0 / 18%) 0%, rgb(0 0 0 / 6%) 24%, rgb(0 0 0 / 58%) 68%, rgb(0 0 0 / 96%) 100%),
    radial-gradient(ellipse at center, transparent 38%, rgb(0 0 0 / 62%) 100%);
}

.detail-backdrop--actor .detail-backdrop__image {
  object-position: center 22%;
  filter: blur(46px) saturate(0.82) brightness(0.55);
  transform: scale(1.24);
}

.detail-backdrop--actor .detail-backdrop__tone {
  background:
    linear-gradient(115deg, rgb(0 0 0 / 78%) 0%, rgb(0 0 0 / 32%) 46%, rgb(0 0 0 / 62%) 100%),
    radial-gradient(circle at 72% 18%, rgb(173 201 232 / 16%), transparent 44%);
}

.detail-backdrop--actor .detail-backdrop__vignette {
  background:
    linear-gradient(180deg, rgb(0 0 0 / 22%) 0%, rgb(0 0 0 / 2%) 24%, rgb(0 0 0 / 58%) 68%, rgb(0 0 0 / 98%) 100%),
    radial-gradient(ellipse at center, transparent 34%, rgb(0 0 0 / 68%) 100%);
}

@media (max-width: 720px) {
  .detail-backdrop--actor .detail-backdrop__image {
    filter: blur(34px) saturate(0.82) brightness(0.58);
  }

  .detail-backdrop--movie .detail-backdrop__image {
    filter: saturate(0.92) brightness(0.62) contrast(1.03);
  }
}

@media (prefers-reduced-motion: reduce) {
  .detail-backdrop__image {
    transition: none;
  }
}
</style>
