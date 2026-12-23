<script setup lang="ts">
const props = defineProps<{
  railId: string
  title: string
  meta?: string
  itemCount: number
}>()

const trackRef = ref<HTMLElement | null>(null)
const canScrollLeft = ref(false)
const canScrollRight = ref(false)
const {
  isDragging,
  isScrollable,
  updateScrollable,
} = useHorizontalDragScroll(trackRef)
let resizeObserver: ResizeObserver | null = null

const headingId = computed(() => `${props.railId}-title`)
const trackLabel = computed(() => `${props.title}列表，可横向滚动`)

function updateScrollState() {
  const track = trackRef.value
  if (!track) return

  updateScrollable()
  const maxScrollLeft = Math.max(0, track.scrollWidth - track.clientWidth)
  canScrollLeft.value = track.scrollLeft > 2
  canScrollRight.value = track.scrollLeft < maxScrollLeft - 2
}

function scrollByPage(direction: -1 | 1) {
  const track = trackRef.value
  if (!track) return

  const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches
  const distance = Math.max(track.clientWidth * 0.78, 280)
  track.scrollBy({
    left: direction * distance,
    behavior: reducedMotion ? 'auto' : 'smooth',
  })
}

watch(
  () => [props.itemCount, props.title],
  () => {
    void nextTick(updateScrollState)
  },
  { flush: 'post' },
)

onMounted(() => {
  updateScrollState()
  if (trackRef.value && typeof ResizeObserver !== 'undefined') {
    resizeObserver = new ResizeObserver(updateScrollState)
    resizeObserver.observe(trackRef.value)
  }
  window.addEventListener('resize', updateScrollState)
})

onBeforeUnmount(() => {
  resizeObserver?.disconnect()
  resizeObserver = null
  window.removeEventListener('resize', updateScrollState)
})
</script>

<template>
  <section
    class="discovery-rail"
    :aria-labelledby="headingId"
  >
    <header class="discovery-rail__header">
      <div class="discovery-rail__heading">
        <h2 :id="headingId" class="discovery-rail__title">
          {{ title }}
        </h2>
      </div>

      <div class="discovery-rail__tools">
        <span v-if="meta" class="discovery-rail__meta">{{ meta }}</span>
        <div class="discovery-rail__buttons">
          <button
            type="button"
            class="discovery-rail__button"
            :disabled="!canScrollLeft"
            :aria-label="`向左滚动${title}`"
            @click="scrollByPage(-1)"
          >
            <UIcon name="i-mdi-chevron-left" aria-hidden="true" />
          </button>
          <button
            type="button"
            class="discovery-rail__button"
            :disabled="!canScrollRight"
            :aria-label="`向右滚动${title}`"
            @click="scrollByPage(1)"
          >
            <UIcon name="i-mdi-chevron-right" aria-hidden="true" />
          </button>
        </div>
      </div>
    </header>

    <div
      ref="trackRef"
      class="discovery-rail__track"
      :class="{
        'is-draggable': isScrollable,
        'is-dragging': isDragging,
      }"
      role="region"
      :aria-label="trackLabel"
      tabindex="0"
      @scroll.passive="updateScrollState"
    >
      <slot />
    </div>
  </section>
</template>

<style scoped>
.discovery-rail {
  position: relative;
  min-width: 0;
}

.discovery-rail__header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 20px;
  margin-bottom: 14px;
}

.discovery-rail__heading {
  display: flex;
  align-items: center;
  min-width: 0;
}

.discovery-rail__title {
  margin: 0;
  color: #fff;
  font-family: var(--font-display), var(--font-sans);
  font-size: clamp(20px, 2.1vw, 27px);
  font-variation-settings: "wght" 700;
  font-weight: 700;
  line-height: 1.12;
  letter-spacing: -0.035em;
}

.discovery-rail__tools {
  display: flex;
  align-items: center;
  gap: 14px;
  flex: none;
}

.discovery-rail__meta {
  color: rgb(235 241 248 / 42%);
  font-size: 11px;
  font-weight: 500;
  letter-spacing: 0.04em;
  white-space: nowrap;
}

.discovery-rail__buttons {
  display: flex;
  gap: 7px;
}

.discovery-rail__button {
  display: grid;
  width: 34px;
  height: 34px;
  padding: 0;
  place-items: center;
  border: 1px solid rgb(255 255 255 / 13%);
  border-radius: 50%;
  outline: none;
  background: rgb(255 255 255 / 5%);
  color: #fff;
  font-size: 20px;
  cursor: pointer;
  transition:
    opacity 180ms ease,
    background-color 180ms ease,
    border-color 180ms ease,
    transform 180ms ease;
}

.discovery-rail__button:hover:not(:disabled) {
  border-color: rgb(255 255 255 / 28%);
  background: rgb(255 255 255 / 12%);
  transform: translateY(-1px);
}

.discovery-rail__button:active:not(:disabled) {
  transform: scale(0.94);
}

.discovery-rail__button:focus-visible {
  outline: 2px solid rgb(215 235 255 / 86%);
  outline-offset: 2px;
}

.discovery-rail__button:disabled {
  opacity: 0.22;
  cursor: default;
}

.discovery-rail__track {
  display: flex;
  gap: clamp(12px, 1.25vw, 18px);
  margin-inline: -2px;
  padding: 4px 2px 10px;
  overflow-x: auto;
  overflow-y: hidden;
  border-radius: 18px;
  outline: none;
  overscroll-behavior-inline: contain;
  scroll-padding-inline: 2px;
  scroll-snap-type: x proximity;
  scrollbar-width: none;
  -webkit-overflow-scrolling: touch;
}

.discovery-rail__track::-webkit-scrollbar {
  display: none;
}

.discovery-rail__track:focus-visible {
  outline: 2px solid rgb(215 235 255 / 62%);
  outline-offset: 4px;
}

.discovery-rail__track.is-draggable,
.discovery-rail__track.is-draggable :deep(a) {
  cursor: grab;
}

.discovery-rail__track.is-dragging {
  scroll-snap-type: none;
  cursor: grabbing;
  user-select: none;
}

.discovery-rail__track.is-dragging :deep(*) {
  cursor: grabbing;
  user-select: none;
}

@media (max-width: 640px) {
  .discovery-rail__header {
    align-items: flex-end;
    gap: 12px;
    margin-bottom: 11px;
  }

  .discovery-rail__meta {
    display: none;
  }

  .discovery-rail__button {
    width: 31px;
    height: 31px;
    font-size: 18px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .discovery-rail__button {
    transition: none;
  }

  .discovery-rail__button:hover:not(:disabled),
  .discovery-rail__button:active:not(:disabled) {
    transform: none;
  }
}
</style>
