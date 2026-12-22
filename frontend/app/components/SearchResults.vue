<script setup lang="ts">
import type { SearchScope } from '~/types/catalog'
import {
  normalizeSearchQuery,
  useHomeSearch,
} from '~/composables/useHomeSearch'
import { nextTick, computed, ref } from 'vue'

const props = withDefaults(defineProps<{
  query: string
  pageSize?: number
  type?: SearchScope
  composing?: boolean
}>(), {
  pageSize: 12,
  type: 'ALL',
  composing: false,
})

const composingRef = computed(() => props.composing)
const {
  result,
  items,
  pending,
  error,
  page,
  total,
  totalPages,
  activeQuery,
  canRetry,
  goToPage,
  retry,
} = useHomeSearch(
  computed(() => props.query),
  {
    pageSize: props.pageSize,
    type: props.type,
    composing: composingRef,
  },
)

const rootRef = ref<HTMLElement | null>(null)
const skeletonItems = Array.from({ length: 6 }, (_, index) => index)

const displayQuery = computed(() => (
  activeQuery.value.trim() || normalizeSearchQuery(props.query)
))

const hasResults = computed(() => Boolean(result.value && items.value.length > 0))
const showSkeleton = computed(() => pending.value && !result.value)
const showEmpty = computed(() => (
  !pending.value
  && !error.value
  && Boolean(result.value)
  && items.value.length === 0
))

const headingSummary = computed(() => {
  if (!displayQuery.value) return ''
  if (error.value) return ''
  if (pending.value) {
    return `正在搜索“${displayQuery.value}”`
  }
  if (result.value) {
    return `“${activeQuery.value || displayQuery.value}”共有 ${total.value} 条结果`
  }
  return ''
})

const pageNumbers = computed(() => {
  const pages = totalPages.value
  if (pages <= 0) return []
  if (pages <= 5) {
    return Array.from({ length: pages }, (_, index) => index + 1)
  }

  const start = Math.max(1, Math.min(page.value - 2, pages - 4))
  return Array.from({ length: 5 }, (_, index) => start + index)
})

const hasLeadingGap = computed(() => (
  pageNumbers.value.length > 0 && pageNumbers.value[0]! > 1
))
const hasTrailingGap = computed(() => (
  pageNumbers.value.length > 0
  && pageNumbers.value[pageNumbers.value.length - 1]! < totalPages.value
))

function scrollToResultsTop() {
  if (!import.meta.client) return
  const element = rootRef.value
  if (!element) return

  const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches
  element.scrollIntoView({
    behavior: reducedMotion ? 'auto' : 'smooth',
    block: 'start',
  })
}

function handlePageChange(targetPage: number) {
  if (pending.value || targetPage === page.value) return
  goToPage(targetPage)
  void nextTick(scrollToResultsTop)
}
</script>

<template>
  <section
    v-if="displayQuery"
    ref="rootRef"
    class="search-results"
    aria-labelledby="search-results-title"
    :aria-busy="pending"
  >
    <header class="search-results__header">
      <div class="search-results__heading">
        <h2 id="search-results-title" class="search-results__title">
          搜索结果
        </h2>
        <p
          v-if="headingSummary"
          class="search-results__summary"
          aria-live="polite"
        >
          {{ headingSummary }}
        </p>
      </div>
    </header>

    <div
      v-if="error"
      class="search-results__state"
      role="alert"
    >
      <p class="search-results__state-title">
        搜索未完成
      </p>
      <p class="search-results__state-copy">
        {{ error }}
      </p>
      <button
        v-if="canRetry"
        type="button"
        class="search-results__retry"
        @click="retry"
      >
        重新搜索
      </button>
    </div>

    <template v-else-if="showSkeleton">
      <p class="search-results__sr-only" role="status">
        正在搜索
      </p>
      <div class="search-results__grid" aria-hidden="true">
        <div
          v-for="index in skeletonItems"
          :key="index"
          class="search-skeleton"
        >
          <span class="search-skeleton__art" />
          <span class="search-skeleton__body">
            <span class="search-skeleton__line search-skeleton__line--short" />
            <span class="search-skeleton__line search-skeleton__line--title" />
            <span class="search-skeleton__line" />
            <span class="search-skeleton__line search-skeleton__line--medium" />
          </span>
        </div>
      </div>
    </template>

    <div
      v-else-if="showEmpty"
      class="search-results__state"
      role="status"
    >
      <p class="search-results__state-title">
        没有找到相关内容
      </p>
      <p class="search-results__state-copy">
        可以试试更短的关键词，或搜索演员、角色、影视剧与歌曲名称。
      </p>
    </div>

    <template v-else-if="hasResults">
      <div
        class="search-results__grid"
        :class="{ 'is-updating': pending }"
        :aria-busy="pending"
      >
        <SearchResultCard
          v-for="(item, index) in items"
          :key="`${item.type}-${item.id}-${item.movieId ?? 0}-${item.actorId ?? 0}-${index}`"
          :item="item"
        />
      </div>

      <nav
        v-if="totalPages > 1"
        class="pagination"
        aria-label="搜索结果分页"
      >
        <div class="pagination__controls">
          <button
            type="button"
            class="pagination__button pagination__button--step"
            :disabled="pending || page <= 1"
            @click="handlePageChange(page - 1)"
          >
            上一页
          </button>

          <span v-if="hasLeadingGap" class="pagination__gap" aria-hidden="true">
            …
          </span>
          <button
            v-for="pageNumber in pageNumbers"
            :key="pageNumber"
            type="button"
            class="pagination__button pagination__button--number"
            :class="{ 'is-current': pageNumber === page }"
            :disabled="pending || pageNumber === page"
            :aria-current="pageNumber === page ? 'page' : undefined"
            :aria-label="`第 ${pageNumber} 页`"
            @click="handlePageChange(pageNumber)"
          >
            {{ pageNumber }}
          </button>
          <span v-if="hasTrailingGap" class="pagination__gap" aria-hidden="true">
            …
          </span>

          <button
            type="button"
            class="pagination__button pagination__button--step"
            :disabled="pending || page >= totalPages"
            @click="handlePageChange(page + 1)"
          >
            下一页
          </button>
        </div>
        <p class="pagination__summary">
          第 {{ page }} / {{ totalPages }} 页 · 共 {{ total }} 条
        </p>
      </nav>
    </template>
  </section>
</template>

<style scoped>
.search-results {
  position: relative;
  z-index: 10;
  width: 100%;
  max-width: 1380px;
  min-height: 100vh;
  margin: 0 auto;
  padding:
    clamp(122px, 16vh, 162px)
    clamp(20px, 4.5vw, 60px)
    clamp(76px, 8vw, 112px);
  color: #fff;
  scroll-margin-top: clamp(86px, 11vh, 116px);
}

.search-results__header {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 24px;
  margin-bottom: clamp(22px, 2.8vw, 34px);
}

.search-results__heading {
  min-width: 0;
}

.search-results__title {
  margin: 0;
  color: #fff;
  font-family: var(--font-display), var(--font-sans);
  font-size: clamp(30px, 3.7vw, 46px);
  font-variation-settings: "wght" 740;
  font-weight: 740;
  line-height: 1.04;
  letter-spacing: -0.045em;
  text-wrap: balance;
  text-shadow: 0 4px 24px rgb(0 0 0 / 46%);
}

.search-results__summary {
  margin: 10px 0 0;
  color: rgb(235 241 248 / 56%);
  font-size: 12.5px;
  line-height: 1.65;
  overflow-wrap: anywhere;
}

.search-results__grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(min(100%, 340px), 1fr));
  gap: clamp(12px, 1.4vw, 18px);
  transition: opacity 180ms ease;
}

.search-results__grid.is-updating {
  opacity: 0.56;
}

.search-results__state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  min-height: clamp(260px, 36vh, 360px);
  padding: clamp(30px, 5vw, 56px) 24px;
  border: 1px solid rgb(255 255 255 / 10%);
  border-radius: 24px;
  background:
    radial-gradient(circle at 50% 0%, rgb(255 255 255 / 7%), transparent 58%),
    rgb(7 8 10 / 66%);
  box-shadow:
    0 24px 64px rgb(0 0 0 / 28%),
    inset 0 1px 0 rgb(255 255 255 / 6%);
  text-align: center;
  backdrop-filter: blur(20px);
}

.search-results__state-title {
  margin: 0;
  color: #fff;
  font-family: var(--font-display), var(--font-sans);
  font-size: clamp(20px, 2.2vw, 28px);
  font-variation-settings: "wght" 700;
  font-weight: 700;
  line-height: 1.18;
  letter-spacing: -0.035em;
}

.search-results__state-copy {
  max-width: 44ch;
  margin: 12px 0 0;
  color: rgb(233 240 248 / 56%);
  font-size: 13px;
  line-height: 1.75;
  text-wrap: balance;
}

.search-results__retry {
  min-height: 40px;
  padding: 0 18px;
  margin-top: 22px;
  border: 1px solid rgb(255 255 255 / 18%);
  border-radius: 999px;
  outline: none;
  background: rgb(255 255 255 / 9%);
  color: #fff;
  font: 560 12px/1 var(--font-sans);
  cursor: pointer;
  transition:
    border-color 180ms ease,
    background-color 180ms ease,
    transform 180ms ease;
}

.search-results__retry:hover {
  border-color: rgb(255 255 255 / 36%);
  background: rgb(255 255 255 / 15%);
  transform: translateY(-1px);
}

.search-results__retry:active {
  transform: scale(0.97);
}

.search-results__retry:focus-visible {
  outline: 2px solid rgb(215 235 255 / 86%);
  outline-offset: 2px;
}

.search-results__sr-only {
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

.search-skeleton {
  display: flex;
  gap: 14px;
  min-height: 146px;
  padding: 12px;
  border: 1px solid rgb(255 255 255 / 8%);
  border-radius: 18px;
  background: rgb(255 255 255 / 3%);
}

.search-skeleton__art {
  flex: 0 0 98px;
  aspect-ratio: 2 / 3;
  border-radius: 13px;
  background: rgb(255 255 255 / 8%);
  animation: search-skeleton-pulse 1.5s ease-in-out infinite;
}

.search-skeleton__body {
  display: flex;
  flex: 1;
  flex-direction: column;
  gap: 10px;
  padding: 5px 2px;
}

.search-skeleton__line {
  display: block;
  width: 92%;
  height: 10px;
  border-radius: 999px;
  background: rgb(255 255 255 / 7%);
  animation: search-skeleton-pulse 1.5s ease-in-out infinite;
}

.search-skeleton__line--short {
  width: 32%;
  height: 18px;
  margin-bottom: 2px;
}

.search-skeleton__line--title {
  width: 74%;
  height: 16px;
}

.search-skeleton__line--medium {
  width: 62%;
}

.pagination {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 18px;
  margin-top: clamp(28px, 3.4vw, 40px);
  padding: 0;
  border: 0;
  background: transparent;
}

.pagination__controls {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 2px;
}

.pagination__button {
  position: relative;
  min-width: 34px;
  height: 38px;
  padding: 0 9px;
  border: 0;
  border-radius: 0;
  outline: none;
  background: transparent;
  color: rgb(255 255 255 / 50%);
  font: 540 12px/1 var(--font-sans);
  letter-spacing: 0.01em;
  cursor: pointer;
  transition:
    color 180ms ease,
    opacity 180ms ease;
}

.pagination__button::after {
  position: absolute;
  right: 9px;
  bottom: 5px;
  left: 9px;
  height: 1px;
  background: currentcolor;
  content: "";
  transform: scaleX(0);
  transform-origin: center;
  transition: transform 220ms cubic-bezier(0.22, 1, 0.36, 1);
}

.pagination__button--number {
  padding: 0;
}

.pagination__button:hover:not(:disabled) {
  color: #fff;
}

.pagination__button:hover:not(:disabled)::after {
  transform: scaleX(1);
}

.pagination__button:focus-visible {
  outline: 2px solid rgb(215 235 255 / 86%);
  outline-offset: 2px;
}

.pagination__button:disabled {
  opacity: 0.28;
  cursor: default;
}

.pagination__button.is-current {
  color: #fff;
  font-weight: 680;
  opacity: 1;
}

.pagination__button.is-current::after {
  background: #fff;
  transform: scaleX(1);
}

.pagination__button--step {
  padding: 0 12px;
}

.pagination__gap {
  padding: 0 2px;
  color: rgb(255 255 255 / 28%);
  font-size: 12px;
  user-select: none;
}

.pagination__summary {
  flex: none;
  margin: 0;
  color: rgb(233 240 248 / 38%);
  font-size: 11px;
  line-height: 1.5;
  text-align: right;
}

@keyframes search-skeleton-pulse {
  0%, 100% {
    opacity: 0.52;
  }

  50% {
    opacity: 1;
  }
}

@media (max-width: 720px) {
  .search-results__grid {
    grid-template-columns: minmax(0, 1fr);
  }

  .pagination {
    align-items: flex-start;
    flex-direction: column;
    gap: 10px;
  }

  .pagination__summary {
    text-align: left;
  }
}

@media (max-width: 520px) {
  .search-results {
    padding-top: clamp(112px, 15vh, 138px);
  }

  .search-results__header {
    margin-bottom: 20px;
  }

  .search-results__state {
    min-height: 240px;
    border-radius: 20px;
  }

  .search-skeleton {
    min-height: 132px;
    padding: 10px;
    border-radius: 16px;
  }

  .search-skeleton__art {
    flex-basis: 82px;
    border-radius: 11px;
  }

  .pagination__button {
    min-width: 34px;
    height: 36px;
    padding: 0 8px;
    font-size: 11px;
  }

  .pagination__button--step {
    padding: 0 10px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .search-results__grid,
  .search-results__retry,
  .pagination__button {
    transition: none;
  }

  .search-skeleton__art,
  .search-skeleton__line {
    animation: none;
    opacity: 0.72;
  }

  .search-results__retry:hover,
  .search-results__retry:active {
    transform: none;
  }
}
</style>
