import type {
  SearchResponse,
  SearchScope,
} from '~/types/catalog'
import {
  computed,
  onBeforeUnmount,
  onMounted,
  ref,
  toValue,
  watch,
  type MaybeRefOrGetter,
  type Ref,
} from 'vue'

const DEFAULT_PAGE_SIZE = 12
const MAX_PAGE_SIZE = 24
const MAX_QUERY_CODE_POINTS = 80
const MAX_PAGE = 100
const DEFAULT_DEBOUNCE_MS = 300

const SEARCH_SCOPES: SearchScope[] = [
  'ALL',
  'MOVIE',
  'TV_SERIES',
  'VARIETY',
  'MUSIC',
  'ACTOR',
  'CHARACTER',
]

export interface UseHomeSearchOptions {
  pageSize?: number
  type?: SearchScope
  debounceMs?: number
  baseUrl?: string
  composing?: MaybeRefOrGetter<boolean>
  minLength?: number
}

export function normalizeSearchQuery(value: string): string {
  const normalized = typeof value === 'string'
    ? value.normalize('NFKC')
    : ''

  return normalized
    .replace(/[\u0000-\u001F\u007F-\u009F]+/g, ' ')
    .replace(/\s+/g, ' ')
    .trim()
}

function clampInteger(
  value: unknown,
  fallback: number,
  minimum: number,
  maximum: number,
): number {
  const numeric = typeof value === 'number' ? value : Number(value)
  if (!Number.isFinite(numeric)) return fallback
  return Math.min(maximum, Math.max(minimum, Math.trunc(numeric)))
}

function normalizeScope(value?: string | null): SearchScope {
  const normalized = value?.trim().toUpperCase() as SearchScope | undefined
  return normalized && SEARCH_SCOPES.includes(normalized) ? normalized : 'ALL'
}

function countCodePoints(value: string): number {
  return Array.from(value).length
}

function isAbortError(error: unknown): boolean {
  if (!error || typeof error !== 'object' || !('name' in error)) return false
  return (error as { name?: unknown }).name === 'AbortError'
}

function readErrorStatus(error: unknown): number | null {
  if (!error || typeof error !== 'object') return null
  const failure = error as {
    statusCode?: unknown
    status?: unknown
    response?: { status?: unknown }
  }
  const status = failure.statusCode ?? failure.status ?? failure.response?.status
  return typeof status === 'number' && Number.isFinite(status) ? status : null
}

function resolveErrorMessage(error: unknown): string {
  const errorName = error && typeof error === 'object' && 'name' in error
    ? String((error as { name?: unknown }).name ?? '')
    : ''
  if (isAbortError(error) || errorName === 'TimeoutError') {
    return '搜索超时，请稍后重试。'
  }

  const status = readErrorStatus(error)
  if (status === 400) {
    return '搜索参数无效，请调整关键词后重试。'
  }
  if (status === 429) {
    return '搜索过于频繁，请稍后再试。'
  }
  if (status != null && status >= 400) {
    return '搜索服务暂时不可用，请稍后重试。'
  }
  return '网络连接较慢，请稍后重试。'
}

function sanitizeSearchResponse(
  response: SearchResponse,
  fallbackQuery: string,
  fallbackPage: number,
  expectedPageSize: number,
): SearchResponse {
  const source = response && typeof response === 'object'
    ? response
    : ({} as Partial<SearchResponse>)
  const items = Array.isArray(source.items)
    ? source.items.filter((item) => (
        Boolean(item)
        && typeof item === 'object'
        && typeof item.title === 'string'
        && Number.isFinite(Number(item.id))
      ))
    : []
  const pageSize = clampInteger(
    source.pageSize,
    expectedPageSize,
    1,
    MAX_PAGE_SIZE,
  )
  const total = clampInteger(
    source.total,
    items.length,
    0,
    Number.MAX_SAFE_INTEGER,
  )
  const inferredTotalPages = total === 0 ? 0 : Math.ceil(total / pageSize)
  const totalPages = clampInteger(
    source.totalPages,
    inferredTotalPages,
    0,
    MAX_PAGE,
  )
  const page = clampInteger(source.page, fallbackPage, 1, MAX_PAGE)

  return {
    query: typeof source.query === 'string' && source.query.trim()
      ? source.query
      : fallbackQuery,
    page,
    pageSize,
    total,
    totalPages,
    items,
  }
}

function isSearchInputTarget(event: Event): boolean {
  const target = event.target
  if (!(target instanceof Element)) return false
  return target.matches(
    'input[type="search"], input[role="searchbox"], input[data-home-search], textarea, [contenteditable="true"], [contenteditable=""]',
  )
}

export function useHomeSearch(
  query: Ref<string>,
  options: UseHomeSearchOptions = {},
) {
  const apiBase = options.baseUrl ?? useApiBase()
  const pageSize = clampInteger(
    options.pageSize,
    DEFAULT_PAGE_SIZE,
    1,
    MAX_PAGE_SIZE,
  )
  const scope = normalizeScope(options.type)
  const debounceMs = clampInteger(
    options.debounceMs,
    DEFAULT_DEBOUNCE_MS,
    0,
    2_000,
  )
  const minLength = clampInteger(options.minLength, 1, 1, MAX_QUERY_CODE_POINTS)
  const normalizedQuery = computed(() => normalizeSearchQuery(query.value))
  const queryLength = computed(() => countCodePoints(normalizedQuery.value))
  const queryTooLong = computed(() => queryLength.value > MAX_QUERY_CODE_POINTS)

  const page = ref(1)
  const result = ref<SearchResponse | null>(null)
  const pending = ref(false)
  const error = ref<string | null>(null)
  const activeQuery = ref('')
  const internalComposing = ref(false)
  const composing = computed(() => (
    internalComposing.value || Boolean(toValue(options.composing))
  ))

  let debounceTimer: number | undefined
  let activeController: AbortController | null = null
  let requestSequence = 0
  let scheduledSignature = ''
  let disposed = false

  const items = computed(() => result.value?.items ?? [])
  const total = computed(() => result.value?.total ?? 0)
  const totalPages = computed(() => result.value?.totalPages ?? 0)
  const canRetry = computed(() => (
    normalizedQuery.value.length > 0
    && !queryTooLong.value
    && !composing.value
  ))

  function clearDebounceTimer() {
    if (debounceTimer !== undefined) {
      window.clearTimeout(debounceTimer)
      debounceTimer = undefined
    }
  }

  function invalidateRequest() {
    requestSequence += 1
    if (activeController) {
      activeController.abort()
      activeController = null
    }
  }

  function resetSearchState() {
    clearDebounceTimer()
    invalidateRequest()
    scheduledSignature = ''
    page.value = 1
    result.value = null
    pending.value = false
    error.value = null
    activeQuery.value = ''
  }

  function pauseForComposition() {
    clearDebounceTimer()
    invalidateRequest()
    scheduledSignature = ''
    page.value = 1
    result.value = null
    pending.value = false
    error.value = null
    activeQuery.value = normalizedQuery.value
  }

  async function executeSearch(
    normalized: string,
    targetPage: number,
    preserveExistingResult: boolean,
  ) {
    clearDebounceTimer()
    invalidateRequest()
    const sequence = requestSequence
    const controller = new AbortController()
    activeController = controller
    scheduledSignature = ''
    page.value = targetPage
    activeQuery.value = normalized
    pending.value = true
    error.value = null
    if (!preserveExistingResult) {
      result.value = null
    }

    try {
      const response = await $fetch<SearchResponse>('/api/search', {
        baseURL: apiBase,
        query: {
          q: normalized,
          page: targetPage,
          pageSize,
          type: scope,
        },
        headers: {
          Accept: 'application/json',
        },
        signal: controller.signal,
        cache: 'no-store',
        retry: 0,
        timeout: 12_000,
      })

      if (disposed || sequence !== requestSequence) return

      const safeResult = sanitizeSearchResponse(
        response,
        normalized,
        targetPage,
        pageSize,
      )
      result.value = safeResult
      page.value = safeResult.page
      activeQuery.value = safeResult.query
    } catch (caughtError) {
      if (disposed || sequence !== requestSequence) return

      if (preserveExistingResult) {
        result.value = null
      }
      error.value = resolveErrorMessage(caughtError)
    } finally {
      if (!disposed && sequence === requestSequence) {
        pending.value = false
        if (activeController === controller) {
          activeController = null
        }
      }
    }
  }

  function scheduleSearch(
    normalized: string,
    targetPage: number,
    scheduleOptions: {
      immediate?: boolean
      preserveExistingResult?: boolean
    } = {},
  ) {
    const preserveExistingResult = scheduleOptions.preserveExistingResult ?? true
    const signature = `${normalized}\u0000${targetPage}\u0000${pageSize}\u0000${scope}`

    if (scheduledSignature === signature && pending.value) {
      return
    }

    clearDebounceTimer()
    invalidateRequest()
    scheduledSignature = signature
    page.value = targetPage
    activeQuery.value = normalized
    error.value = null
    pending.value = true
    if (!preserveExistingResult) {
      result.value = null
    }

    if (scheduleOptions.immediate) {
      void executeSearch(normalized, targetPage, preserveExistingResult)
      return
    }

    debounceTimer = window.setTimeout(() => {
      debounceTimer = undefined
      if (
        disposed
        || composing.value
        || signature !== scheduledSignature
        || normalized !== normalizedQuery.value
      ) {
        return
      }
      void executeSearch(normalized, targetPage, preserveExistingResult)
    }, debounceMs)
  }

  function handleQueryChange(normalized: string) {
    page.value = 1

    if (composing.value) {
      pauseForComposition()
      return
    }

    if (queryTooLong.value) {
      clearDebounceTimer()
      invalidateRequest()
      scheduledSignature = ''
      result.value = null
      pending.value = false
      error.value = '关键词不能超过 80 个字符，请精简后重试。'
      activeQuery.value = normalized
      return
    }

    if (countCodePoints(normalized) < minLength) {
      resetSearchState()
      return
    }

    scheduleSearch(normalized, 1, { preserveExistingResult: false })
  }

  function goToPage(nextPage: number) {
    const normalized = normalizedQuery.value
    if (
      !normalized
      || queryTooLong.value
      || composing.value
      || countCodePoints(normalized) < minLength
    ) {
      return
    }

    const maxPage = Math.max(1, Math.min(MAX_PAGE, totalPages.value || 1))
    const boundedPage = clampInteger(nextPage, page.value, 1, maxPage)
    if (boundedPage === page.value && result.value && !pending.value) {
      return
    }

    scheduleSearch(normalized, boundedPage, {
      immediate: true,
      preserveExistingResult: true,
    })
  }

  function retry() {
    const normalized = normalizedQuery.value
    if (queryTooLong.value) {
      error.value = '关键词不能超过 80 个字符，请精简后重试。'
      return
    }
    if (!normalized || composing.value) return

    scheduleSearch(normalized, page.value, {
      immediate: true,
      preserveExistingResult: Boolean(result.value),
    })
  }

  function refresh() {
    retry()
  }

  function clear() {
    resetSearchState()
  }

  function cancelPendingRequest() {
    clearDebounceTimer()
    invalidateRequest()
    scheduledSignature = ''
    pending.value = false
  }

  function handleCompositionStart(event: Event) {
    if (!isSearchInputTarget(event)) return
    internalComposing.value = true
  }

  function handleCompositionEnd(event: Event) {
    if (!isSearchInputTarget(event)) return
    internalComposing.value = false
  }

  watch(
    normalizedQuery,
    (normalized) => {
      if (!import.meta.client) return
      handleQueryChange(normalized)
    },
    { immediate: true, flush: 'post' },
  )

  watch(
    composing,
    (isComposing) => {
      if (!import.meta.client) return
      if (isComposing) {
        pauseForComposition()
      } else {
        handleQueryChange(normalizedQuery.value)
      }
    },
    { flush: 'post' },
  )

  onMounted(() => {
    window.addEventListener('compositionstart', handleCompositionStart, true)
    window.addEventListener('compositionend', handleCompositionEnd, true)
  })

  onBeforeUnmount(() => {
    disposed = true
    cancelPendingRequest()
    internalComposing.value = false
    window.removeEventListener('compositionstart', handleCompositionStart, true)
    window.removeEventListener('compositionend', handleCompositionEnd, true)
  })

  return {
    result,
    items,
    pending,
    error,
    page,
    pageSize,
    total,
    totalPages,
    activeQuery,
    normalizedQuery,
    isComposing: composing,
    canRetry,
    goToPage,
    retry,
    refresh,
    clear,
    cancelPendingRequest,
  }
}
