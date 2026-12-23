<script setup lang="ts">
import type {
  AdminActorSummary,
  AdminCharacterSummary,
  AdminGenre,
  AdminMediaType,
  AdminPage,
  AdminRemoteOption,
  AdminWorkSummary,
} from '~/types/admin'
import { adminErrorMessage, useAdminAuth } from '~/composables/useAdminAuth'
import { ADMIN_MEDIA_LABELS } from '~/utils/admin'

type LookupKind = 'actor' | 'character' | 'work' | 'movie' | 'genre'

interface LookupPage {
  items: AdminRemoteOption[]
  page: number
  totalPages: number
}

const props = withDefaults(defineProps<{
  modelValue: number | number[] | null | undefined
  kind: LookupKind
  placeholder?: string
  searchPlaceholder?: string
  modelLabel?: string
  modelDescription?: string
  selectedOptions?: AdminRemoteOption[]
  multiple?: boolean
  noneLabel?: string
  pageSize?: number
  disabled?: boolean
  inputLabel?: string
}>(), {
  placeholder: undefined,
  searchPlaceholder: undefined,
  modelLabel: undefined,
  modelDescription: undefined,
  selectedOptions: () => [],
  multiple: false,
  noneLabel: undefined,
  pageSize: 30,
  disabled: false,
  inputLabel: undefined,
})

const emit = defineEmits<{
  'update:modelValue': [value: number | number[] | null]
  'select-option': [option: AdminRemoteOption | null]
}>()

const { adminRequest } = useAdminAuth()

const open = ref(false)
const searchTerm = ref('')
const loading = ref(false)
const loadingMore = ref(false)
const errorMessage = ref('')
const pageItems = ref<AdminRemoteOption[]>([])
const currentPage = ref(1)
const totalPages = ref(0)
const knownById = ref<Record<number, AdminRemoteOption>>({})

let searchTimer: ReturnType<typeof setTimeout> | undefined
let requestToken = 0

const resolvedPageSize = computed(() =>
  Math.min(50, Math.max(1, Number(props.pageSize) || 30)),
)

const placeholderText = computed(() => {
  if (props.placeholder) return props.placeholder
  switch (props.kind) {
    case 'actor':
      return '搜索并选择演员'
    case 'character':
      return '搜索并选择角色'
    case 'work':
      return '搜索并选择作品'
    case 'movie':
      return '搜索并选择电影'
    case 'genre':
      return '搜索并选择类型'
  }
})

const searchPlaceholderText = computed(() => {
  if (props.searchPlaceholder) return props.searchPlaceholder
  switch (props.kind) {
    case 'actor':
      return '搜索演员姓名'
    case 'character':
      return '搜索角色名称'
    case 'work':
      return '搜索作品名称'
    case 'movie':
      return '搜索电影名称'
    case 'genre':
      return '搜索类型名称'
  }
})

const searchInput = computed(() => ({
  placeholder: searchPlaceholderText.value,
}))

const selectedValues = computed(() => {
  const raw = props.modelValue
  if (Array.isArray(raw)) {
    return raw
      .map(value => Number(value))
      .filter(value => Number.isFinite(value) && value >= 0)
  }
  if (typeof raw === 'number' && Number.isFinite(raw) && raw >= 0) {
    return [raw]
  }
  return []
})

const optionItems = computed(() => {
  const options = new Map<number, AdminRemoteOption>()
  const term = searchTerm.value.trim().toLowerCase()

  if (
    props.noneLabel
    && (
      !term
      || selectedValues.value.includes(0)
      || props.noneLabel.toLowerCase().includes(term)
    )
  ) {
    options.set(0, { value: 0, label: props.noneLabel })
  }

  for (const value of selectedValues.value) {
    if (value === 0 && props.noneLabel) continue
    const known = knownById.value[value]
    if (known) {
      options.set(value, known)
      continue
    }
    if (!props.multiple) {
      options.set(value, {
        value,
        label: props.modelLabel?.trim() || `ID ${value}`,
        description: props.modelDescription?.trim() || undefined,
      })
    }
  }

  for (const item of pageItems.value) {
    if (!options.has(item.value)) {
      options.set(item.value, item)
    }
  }

  return [...options.values()]
})

const hasMore = computed(() => currentPage.value < totalPages.value)

function rememberOptions(options: AdminRemoteOption[]) {
  if (!options.length) return
  const next = { ...knownById.value }
  let changed = false
  for (const option of options) {
    if (!Number.isFinite(option.value) || option.value <= 0) continue
    const previous = next[option.value]
    if (
      !previous
      || previous.label !== option.label
      || previous.description !== option.description
      || previous.posterUrl !== option.posterUrl
      || previous.backdropUrl !== option.backdropUrl
      || previous.hasBackdrop !== option.hasBackdrop
    ) {
      next[option.value] = option
      changed = true
    }
  }
  if (changed) knownById.value = next
}

async function requestOptions(query: string, page: number): Promise<LookupPage> {
  const baseQuery = {
    q: query || undefined,
    status: 'active',
    page,
    pageSize: resolvedPageSize.value,
  }

  if (props.kind === 'actor') {
    const data = await adminRequest<AdminPage<AdminActorSummary>>('/api/admin/actors', {
      query: baseQuery,
    })
    return {
      page: data.page,
      totalPages: data.totalPages,
      items: data.items.map(item => ({
        value: item.id,
        label: item.name,
        description: [item.originalName, item.countryRegion].filter(Boolean).join(' · ') || undefined,
      })),
    }
  }

  if (props.kind === 'character') {
    const data = await adminRequest<AdminPage<AdminCharacterSummary>>('/api/admin/characters', {
      query: baseQuery,
    })
    return {
      page: data.page,
      totalPages: data.totalPages,
      items: data.items.map(item => ({
        value: item.id,
        label: item.name,
      })),
    }
  }

  if (props.kind === 'genre') {
    const data = await adminRequest<AdminPage<AdminGenre>>('/api/admin/genres', {
      query: baseQuery,
    })
    return {
      page: data.page,
      totalPages: data.totalPages,
      items: data.items.map(item => ({
        value: item.id,
        label: item.name,
      })),
    }
  }

  const data = await adminRequest<AdminPage<AdminWorkSummary>>('/api/admin/works', {
    query: {
      ...baseQuery,
      ...(props.kind === 'movie'
        ? { mediaType: 'MOVIE', hasBackdrop: true }
        : {}),
    },
  })
  const items: AdminRemoteOption[] = []
  for (const item of data.items) {
    const hasBackdrop = Boolean(item.backdropUrl?.trim())
    if (props.kind === 'movie' && !hasBackdrop) continue
    const mediaType = item.mediaType as AdminMediaType
    items.push({
      value: item.id,
      label: item.title,
      description: [
        ADMIN_MEDIA_LABELS[mediaType] ?? mediaType,
        item.originalTitle,
      ].filter(Boolean).join(' · ') || undefined,
      mediaType,
      posterUrl: item.posterUrl,
      backdropUrl: item.backdropUrl,
      hasBackdrop,
    })
  }
  return {
    page: data.page,
    totalPages: data.totalPages,
    items,
  }
}

async function loadPage(page: number, replace: boolean) {
  const token = ++requestToken
  const query = searchTerm.value.trim()
  if (replace) {
    loading.value = true
    errorMessage.value = ''
  } else {
    loadingMore.value = true
  }

  try {
    const result = await requestOptions(query, page)
    if (token !== requestToken) return
    if (query !== searchTerm.value.trim()) return
    rememberOptions(result.items)
    pageItems.value = replace
      ? result.items
      : [
          ...pageItems.value,
          ...result.items.filter(item => !pageItems.value.some(existing => existing.value === item.value)),
        ]
    currentPage.value = result.page
    totalPages.value = result.totalPages
    errorMessage.value = ''
  } catch (error) {
    if (token !== requestToken) return
    if (replace) {
      pageItems.value = []
      currentPage.value = 1
      totalPages.value = 0
    }
    errorMessage.value = adminErrorMessage(error)
  } finally {
    if (token === requestToken) {
      loading.value = false
      loadingMore.value = false
    }
  }
}

function clearSearchTimer() {
  if (searchTimer) {
    clearTimeout(searchTimer)
    searchTimer = undefined
  }
}

function handleOpen(nextOpen: boolean) {
  open.value = nextOpen
  clearSearchTimer()
  if (nextOpen) {
    void loadPage(1, true)
    return
  }
  requestToken++
  loading.value = false
  loadingMore.value = false
}

function handleSearchTerm(value: string) {
  if (value === searchTerm.value) return
  searchTerm.value = value
  if (!open.value) return
  clearSearchTimer()
  requestToken++
  pageItems.value = []
  currentPage.value = 1
  totalPages.value = 0
  errorMessage.value = ''
  loading.value = true
  loadingMore.value = false
  searchTimer = setTimeout(() => {
    searchTimer = undefined
    void loadPage(1, true)
  }, 260)
}

function loadMore() {
  if (!open.value || loading.value || loadingMore.value || !hasMore.value) return
  void loadPage(currentPage.value + 1, false)
}

function handleUpdate(value: unknown) {
  if (props.multiple) {
    const next = Array.isArray(value)
      ? value.map(item => Number(item)).filter(item => Number.isFinite(item) && item >= 0)
      : []
    rememberOptions(optionItems.value.filter(option => next.includes(option.value)))
    emit('update:modelValue', next)
    return
  }

  const raw = Array.isArray(value) ? value[0] : value
  const numeric = Number(raw)
  const next = Number.isFinite(numeric) && numeric >= 0 ? numeric : null
  const selected = next === null
    ? null
    : optionItems.value.find(option => option.value === next) ?? null
  if (selected) rememberOptions([selected])
  emit('select-option', selected)
  emit('update:modelValue', next)
}

watch(
  () => props.selectedOptions,
  (options) => {
    if (options?.length) rememberOptions(options)
  },
  { immediate: true },
)

onBeforeUnmount(() => {
  clearSearchTimer()
  requestToken++
})
</script>

<template>
  <USelectMenu
    :model-value="modelValue ?? undefined"
    :items="optionItems"
    value-key="value"
    label-key="label"
    description-key="description"
    :placeholder="placeholderText"
    :search-input="searchInput"
    :search-term="searchTerm"
    :open="open"
    :multiple="multiple"
    :loading="loading"
    :disabled="disabled"
    :clear="false"
    :ignore-filter="true"
    :virtualize="true"
    :reset-search-term-on-select="!multiple"
    size="lg"
    :aria-label="inputLabel || placeholderText"
    @update:model-value="handleUpdate"
    @update:open="handleOpen"
    @update:search-term="handleSearchTerm"
  >
    <template #empty>
      <span v-if="loading">正在加载选项…</span>
      <span v-else-if="errorMessage">{{ errorMessage }}</span>
      <span v-else>{{ searchTerm.trim() ? '没有找到匹配项' : '暂无可选项' }}</span>
    </template>

    <template #content-bottom>
      <div v-if="hasMore" class="admin-remote-select__more">
        <UButton
          block
          label="加载更多"
          color="neutral"
          variant="ghost"
          size="sm"
          :loading="loadingMore"
          @mousedown.prevent
          @click.stop="loadMore"
        />
      </div>
    </template>
  </USelectMenu>
</template>

<style scoped>
.admin-remote-select__more {
  padding-top: 4px;
}
</style>
