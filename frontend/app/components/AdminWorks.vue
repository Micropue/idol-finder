<script setup lang="ts">
import type {
  AdminFilterChip,
  AdminMediaType,
  AdminPage,
  AdminRemoteOption,
  AdminWorkSummary,
} from '~/types/admin'
import { adminErrorMessage, useAdminAuth } from '~/composables/useAdminAuth'
import { useAdminMeta } from '~/composables/useAdminMeta'
import {
  ADMIN_MEDIA_LABELS,
  adminWorkPreviewPath,
  formatAdminDateTime,
} from '~/utils/admin'
import { displayInitial, safeImageUrl } from '~/utils/media'

interface PendingAction {
  kind: 'delete' | 'restore'
  item: AdminWorkSummary
}

type StatusFilter = 'active' | 'deleted' | 'all'
type AssetFilter =
  | 'ALL'
  | 'HAS_POSTER'
  | 'MISSING_POSTER'
  | 'HAS_BACKDROP'
  | 'MISSING_BACKDROP'
type FeaturedFilter = 'ALL' | 'true' | 'false'
type WorkSort =
  | 'updated_desc'
  | 'updated_asc'
  | 'release_desc'
  | 'release_asc'
  | 'title_asc'
  | 'title_desc'
  | 'cast_desc'
  | 'source_desc'

interface WorkFilterState {
  q: string
  mediaType: 'ALL' | AdminMediaType
  status: StatusFilter
  genreId: number
  actorId: number | null
  provider: string
  yearFrom: string
  yearTo: string
  asset: AssetFilter
  featured: FeaturedFilter
  sort: WorkSort
}

interface WorkSnapshot {
  q: string
  mediaType: 'ALL' | AdminMediaType
  status: StatusFilter
  genreId: number
  actorId: number | null
  provider: string
  yearFrom: number | null
  yearTo: number | null
  asset: AssetFilter
  featured: FeaturedFilter
  sort: WorkSort
}

interface AppliedWorkFilters extends WorkSnapshot {
  page: number
}

function createDefaultFilters(): WorkFilterState {
  return {
    q: '',
    mediaType: 'ALL',
    status: 'active',
    genreId: 0,
    actorId: null,
    provider: 'ALL',
    yearFrom: '',
    yearTo: '',
    asset: 'ALL',
    featured: 'ALL',
    sort: 'updated_desc',
  }
}

function parseYear(value: string): number | null {
  const text = value.trim()
  if (!/^\d{4}$/.test(text)) return null
  const year = Number(text)
  return year >= 1800 && year <= 2200 ? year : null
}

const emit = defineEmits<{
  changed: []
}>()

const toast = useToast()
const { adminRequest } = useAdminAuth()
const { meta, loadMeta } = useAdminMeta()

const filters = reactive<WorkFilterState>(createDefaultFilters())
const applied = reactive<AppliedWorkFilters>({
  q: '',
  mediaType: 'ALL',
  status: 'active',
  genreId: 0,
  actorId: null,
  provider: 'ALL',
  yearFrom: null,
  yearTo: null,
  asset: 'ALL',
  featured: 'ALL',
  sort: 'updated_desc',
  page: 1,
})
const result = ref<AdminPage<AdminWorkSummary>>({
  items: [],
  page: 1,
  pageSize: 20,
  total: 0,
  totalPages: 0,
})
const loading = ref(true)
const error = ref('')
const editorOpen = ref(false)
const editingId = ref<number | null>(null)
const pending = ref<PendingAction | null>(null)
const actionLoading = ref(false)
const actorFilterLabel = ref('')
let filterTimer: ReturnType<typeof setTimeout> | undefined
let requestToken = 0

const mediaTypeOptions = computed(() => [
  { value: 'ALL', label: '全部类型' },
  ...(meta.value?.mediaTypes ?? ['MOVIE', 'TV_SERIES', 'VARIETY', 'MUSIC', 'OTHER'])
    .map(value => ({
      value,
      label: ADMIN_MEDIA_LABELS[value as AdminMediaType] ?? value,
    })),
])

const genreOptions = computed(() => [
  { value: 0, label: '全部题材' },
  ...(meta.value?.genres ?? []).map(genre => ({
    value: genre.id,
    label: genre.name,
  })),
])

const providerOptions = computed(() => [
  { value: 'ALL', label: '全部观看渠道' },
  ...(meta.value?.providers ?? []).map(provider => ({
    value: provider.key,
    label: provider.name,
  })),
])

const statusOptions: { value: StatusFilter; label: string }[] = [
  { value: 'active', label: '正常' },
  { value: 'deleted', label: '已删除' },
  { value: 'all', label: '全部状态' },
]

const ASSET_LABELS: Record<AssetFilter, string> = {
  ALL: '全部素材',
  HAS_POSTER: '有竖版海报',
  MISSING_POSTER: '缺少竖版海报',
  HAS_BACKDROP: '有横版背景',
  MISSING_BACKDROP: '缺少横版背景',
}

const assetOptions: { value: AssetFilter; label: string }[] = (
  Object.keys(ASSET_LABELS) as AssetFilter[]
).map(value => ({
  value,
  label: value === 'ALL'
    ? ASSET_LABELS[value]
    : `素材：${ASSET_LABELS[value]}`,
}))

const featuredOptions: { value: FeaturedFilter; label: string }[] = [
  { value: 'ALL', label: '全部轮播状态' },
  { value: 'true', label: '轮播：仅首页' },
  { value: 'false', label: '轮播：未入选' },
]

const sortOptions: { value: WorkSort; label: string }[] = [
  { value: 'updated_desc', label: '排序：最近更新' },
  { value: 'updated_asc', label: '排序：最早更新' },
  { value: 'release_desc', label: '排序：上映年份↓' },
  { value: 'release_asc', label: '排序：上映年份↑' },
  { value: 'title_asc', label: '排序：名称 A→Z' },
  { value: 'title_desc', label: '排序：名称 Z→A' },
  { value: 'cast_desc', label: '排序：演职员最多' },
  { value: 'source_desc', label: '排序：渠道最多' },
]

const actionOpen = computed({
  get: () => pending.value !== null,
  set: (value: boolean) => {
    if (!value && !actionLoading.value) pending.value = null
  },
})

const actionTitle = computed(() =>
  pending.value?.kind === 'delete' ? '删除作品' : '恢复作品',
)
const actionMessage = computed(() => {
  if (!pending.value) return ''
  const title = pending.value.item.title
  return pending.value.kind === 'delete'
    ? `确认删除《${title}》吗？删除后前台将不再展示，您仍可在“已删除”中恢复。`
    : `确认恢复《${title}》吗？恢复后作品将重新出现在前台。`
})

const activeChips = computed<AdminFilterChip[]>(() => {
  const chips: AdminFilterChip[] = []
  if (applied.q) {
    chips.push({ key: 'q', label: `关键词：${applied.q}` })
  }
  if (applied.status !== 'active') {
    chips.push({
      key: 'status',
      label: applied.status === 'deleted' ? '状态：已删除' : '状态：全部',
    })
  }
  if (applied.mediaType !== 'ALL') {
    chips.push({
      key: 'mediaType',
      label: `类型：${ADMIN_MEDIA_LABELS[applied.mediaType] ?? applied.mediaType}`,
    })
  }
  if (applied.genreId) {
    const genreName = meta.value?.genres
      .find(genre => genre.id === applied.genreId)?.name
    chips.push({
      key: 'genreId',
      label: `题材：${genreName ?? `#${applied.genreId}`}`,
    })
  }
  if (applied.actorId) {
    chips.push({
      key: 'actorId',
      label: `演员：${actorFilterLabel.value || `#${applied.actorId}`}`,
    })
  }
  if (applied.provider !== 'ALL') {
    const providerName = meta.value?.providers
      .find(provider => provider.key === applied.provider)?.name
    chips.push({
      key: 'provider',
      label: `渠道：${providerName ?? applied.provider}`,
    })
  }
  if (applied.yearFrom !== null || applied.yearTo !== null) {
    const yearLabel = applied.yearFrom !== null && applied.yearTo !== null
      ? `${applied.yearFrom}–${applied.yearTo}`
      : applied.yearFrom !== null
        ? `${applied.yearFrom} 年起`
        : `${applied.yearTo} 年及以前`
    chips.push({ key: 'year', label: `年份：${yearLabel}` })
  }
  if (applied.asset !== 'ALL') {
    chips.push({
      key: 'asset',
      label: `素材：${ASSET_LABELS[applied.asset]}`,
    })
  }
  if (applied.featured !== 'ALL') {
    chips.push({
      key: 'featured',
      label: applied.featured === 'true' ? '仅首页轮播' : '非首页轮播',
    })
  }
  return chips
})

function snapshotFilters(): WorkSnapshot {
  const from = parseYear(filters.yearFrom)
  const to = parseYear(filters.yearTo)
  const [yearFrom, yearTo] = from !== null && to !== null && from > to
    ? [to, from]
    : [from, to]
  return {
    q: filters.q.trim(),
    mediaType: filters.mediaType,
    status: filters.status,
    genreId: filters.genreId,
    actorId: filters.actorId,
    provider: filters.provider,
    yearFrom,
    yearTo,
    asset: filters.asset,
    featured: filters.featured,
    sort: filters.sort,
  }
}

async function loadWorks() {
  const token = ++requestToken
  loading.value = true
  error.value = ''
  try {
    const data = await adminRequest<AdminPage<AdminWorkSummary>>('/api/admin/works', {
      query: {
        q: applied.q || undefined,
        mediaType: applied.mediaType === 'ALL' ? undefined : applied.mediaType,
        status: applied.status,
        genreId: applied.genreId || undefined,
        actorId: applied.actorId ?? undefined,
        provider: applied.provider === 'ALL' ? undefined : applied.provider,
        yearFrom: applied.yearFrom ?? undefined,
        yearTo: applied.yearTo ?? undefined,
        asset: applied.asset === 'ALL' ? undefined : applied.asset,
        featured: applied.featured === 'ALL' ? undefined : applied.featured,
        sort: applied.sort,
        page: applied.page,
        pageSize: 20,
      },
    })
    if (token !== requestToken) return
    const lastPage = Math.max(1, data.totalPages)
    if (applied.page > lastPage) {
      applied.page = lastPage
      await loadWorks()
      return
    }
    result.value = data
  } catch (cause) {
    if (token !== requestToken) return
    error.value = adminErrorMessage(cause)
  } finally {
    if (token === requestToken) loading.value = false
  }
}

function applyFiltersNow() {
  if (filterTimer) {
    clearTimeout(filterTimer)
    filterTimer = undefined
  }
  Object.assign(applied, snapshotFilters(), { page: 1 })
  void loadWorks()
}

function scheduleFilters() {
  if (filterTimer) clearTimeout(filterTimer)
  filterTimer = setTimeout(applyFiltersNow, 240)
}

function changePage(page: number) {
  if (page === applied.page) return
  applied.page = page
  void loadWorks()
}

function normalizeYearOrder() {
  const from = parseYear(filters.yearFrom)
  const to = parseYear(filters.yearTo)
  if (from !== null && to !== null && from > to) {
    filters.yearFrom = String(to)
    filters.yearTo = String(from)
  }
}

function handleActorOption(option: AdminRemoteOption | null) {
  actorFilterLabel.value = option && option.value > 0 ? option.label : ''
}

function handleActorFilter(value: number | number[] | null) {
  const raw = Array.isArray(value) ? value[0] : value
  const id = Number(raw)
  filters.actorId = Number.isFinite(id) && id > 0 ? id : null
  if (!filters.actorId) actorFilterLabel.value = ''
}

function removeFilter(key: string) {
  switch (key) {
    case 'q':
      filters.q = ''
      break
    case 'status':
      filters.status = 'active'
      break
    case 'mediaType':
      filters.mediaType = 'ALL'
      break
    case 'genreId':
      filters.genreId = 0
      break
    case 'actorId':
      filters.actorId = null
      actorFilterLabel.value = ''
      break
    case 'provider':
      filters.provider = 'ALL'
      break
    case 'year':
      filters.yearFrom = ''
      filters.yearTo = ''
      break
    case 'asset':
      filters.asset = 'ALL'
      break
    case 'featured':
      filters.featured = 'ALL'
      break
    default:
      return
  }
  applyFiltersNow()
}

function resetFilters() {
  Object.assign(filters, createDefaultFilters())
  actorFilterLabel.value = ''
  applyFiltersNow()
}

function openCreate() {
  if (!meta.value) {
    toast.add({ title: '基础数据尚未加载完成', color: 'warning' })
    return
  }
  editingId.value = null
  editorOpen.value = true
}

function openEdit(item: AdminWorkSummary) {
  if (!meta.value) {
    toast.add({ title: '基础数据尚未加载完成', color: 'warning' })
    return
  }
  editingId.value = item.id
  editorOpen.value = true
}

async function onSaved() {
  await Promise.all([loadWorks(), loadMeta(true)])
  emit('changed')
}

function askAction(kind: PendingAction['kind'], item: AdminWorkSummary) {
  pending.value = { kind, item }
}

async function confirmAction() {
  const current = pending.value
  if (!current || actionLoading.value) return
  actionLoading.value = true
  try {
    if (current.kind === 'delete') {
      await adminRequest(`/api/admin/works/${current.item.id}`, { method: 'DELETE' })
      toast.add({ title: '作品已删除', color: 'success' })
    } else {
      await adminRequest(`/api/admin/works/${current.item.id}/restore`, { method: 'POST' })
      toast.add({ title: '作品已恢复', color: 'success' })
    }
    pending.value = null
    await Promise.all([loadWorks(), loadMeta(true)])
    emit('changed')
  } catch (cause) {
    toast.add({
      title: current.kind === 'delete' ? '删除失败' : '恢复失败',
      description: adminErrorMessage(cause),
      color: 'error',
    })
  } finally {
    actionLoading.value = false
  }
}

watch(filters, scheduleFilters, { deep: true, flush: 'sync' })

onMounted(() => {
  void loadMeta(true)
})

void applyFiltersNow()

onBeforeUnmount(() => {
  if (filterTimer) clearTimeout(filterTimer)
  requestToken++
})
</script>

<template>
  <section class="admin-page">
    <header class="admin-page__head">
      <div class="admin-page__title-block">
        <h1 class="admin-page__title">
          作品管理
        </h1>
        <p class="admin-page__hint">
          统一管理电影、剧集、综艺、歌曲及其他作品，含演职员、角色、渠道和评分。
        </p>
      </div>
      <div class="admin-page__actions">
        <UButton
          icon="i-mdi-plus"
          label="新建作品"
          color="primary"
          variant="solid"
          size="lg"
          @click="openCreate"
        />
      </div>
    </header>

    <div class="admin-filters">
      <div class="admin-filters__row">
        <UInput
          v-model="filters.q"
          icon="i-mdi-magnify"
          placeholder="搜索作品名称、原名或别名"
          size="lg"
          class="admin-filters__search"
          aria-label="搜索作品"
        />
        <USelect
          v-model="filters.status"
          :items="statusOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__compact"
          aria-label="作品状态筛选"
        />
        <USelect
          v-model="filters.sort"
          :items="sortOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__sort"
          aria-label="作品排序"
        />
      </div>

      <div class="admin-filters__grid">
        <USelect
          v-model="filters.mediaType"
          :items="mediaTypeOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__control"
          aria-label="作品类型筛选"
        />
        <USelect
          v-model="filters.genreId"
          :items="genreOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__control"
          aria-label="作品题材筛选"
        />
        <AdminRemoteSelect
          :model-value="filters.actorId ?? 0"
          kind="actor"
          none-label="全部演员"
          placeholder="全部演员"
          search-placeholder="搜索演员姓名"
          input-label="演员筛选"
          :model-label="actorFilterLabel || undefined"
          class="admin-filters__control"
          @select-option="handleActorOption"
          @update:model-value="handleActorFilter"
        />
        <USelect
          v-model="filters.provider"
          :items="providerOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__control"
          aria-label="观看渠道筛选"
        />
        <div class="admin-filters__years">
          <UInput
            v-model="filters.yearFrom"
            inputmode="numeric"
            maxlength="4"
            placeholder="年份起"
            size="lg"
            aria-label="起始上映年份"
            @blur="normalizeYearOrder"
          />
          <span>至</span>
          <UInput
            v-model="filters.yearTo"
            inputmode="numeric"
            maxlength="4"
            placeholder="年份止"
            size="lg"
            aria-label="结束上映年份"
            @blur="normalizeYearOrder"
          />
        </div>
        <USelect
          v-model="filters.asset"
          :items="assetOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__control"
          aria-label="素材状态筛选"
        />
        <USelect
          v-model="filters.featured"
          :items="featuredOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__control"
          aria-label="首页轮播筛选"
        />
      </div>
    </div>

    <AdminFilterSummary
      :total="result.total"
      :chips="activeChips"
      :loading="loading"
      @remove="removeFilter"
      @clear="resetFilters"
    />

    <p v-if="error" class="admin-feedback" role="alert">
      {{ error }}
    </p>

    <div class="admin-table-card" :aria-busy="loading">
      <div v-if="loading && !result.items.length" class="admin-skeleton">
        正在加载作品数据…
      </div>
      <div v-else-if="!result.items.length" class="admin-empty-state">
        {{ error ? '加载失败，请稍后重试' : '没有找到符合条件的作品' }}
      </div>
      <div
        v-else
        class="admin-table-scroll"
        :class="{ 'is-reloading': loading }"
      >
        <table class="admin-table">
          <thead>
            <tr>
              <th>作品</th>
              <th>类型</th>
              <th class="admin-col-secondary">年份</th>
              <th class="admin-col-secondary">演职员</th>
              <th class="admin-col-secondary">渠道</th>
              <th>状态</th>
              <th class="admin-col-secondary">更新时间</th>
              <th>操作</th>
            </tr>
          </thead>
          <tbody>
            <tr
              v-for="item in result.items"
              :key="item.id"
              :class="{ 'is-deleted': item.deleted }"
            >
              <td>
                <div class="admin-entity">
                  <span class="admin-entity__thumb">
                    <img
                      v-if="safeImageUrl(item.posterUrl)"
                      :src="safeImageUrl(item.posterUrl)"
                      :alt="item.title"
                      loading="lazy"
                    >
                    <template v-else>
                      {{ displayInitial(item.title) }}
                    </template>
                  </span>
                  <span>
                    <span class="admin-entity__name">{{ item.title }}</span>
                    <span class="admin-entity__sub">
                      {{ item.originalTitle || `ID ${item.id}` }}
                    </span>
                  </span>
                </div>
              </td>
              <td>
                <span class="admin-chip">
                  {{ ADMIN_MEDIA_LABELS[item.mediaType] ?? item.mediaType }}
                </span>
              </td>
              <td class="admin-table__meta admin-col-secondary">
                {{ item.releaseYear ?? '—' }}
              </td>
              <td class="admin-table__meta admin-col-secondary">
                {{ item.castCount }}
              </td>
              <td class="admin-table__meta admin-col-secondary">
                {{ item.sourceCount }}
              </td>
              <td>
                <span
                  v-if="item.deleted"
                  class="admin-chip admin-chip--danger"
                >已删除</span>
                <span
                  v-else
                  class="admin-chip admin-chip--ok"
                >正常</span>
                <span
                  v-if="item.featured && !item.deleted"
                  class="admin-chip admin-chip--warn"
                >首页</span>
              </td>
              <td class="admin-table__meta admin-col-secondary">
                {{ formatAdminDateTime(item.updatedAt) }}
              </td>
              <td>
                <div class="admin-actions">
                  <UButton
                    v-if="!item.deleted"
                    icon="i-mdi-pencil"
                    color="neutral"
                    variant="ghost"
                    size="md"
                    aria-label="编辑作品"
                    @click="openEdit(item)"
                  />
                  <UButton
                    v-if="!item.deleted"
                    icon="i-mdi-open-in-new"
                    color="neutral"
                    variant="ghost"
                    size="md"
                    :to="adminWorkPreviewPath(item)"
                    target="_blank"
                    rel="noopener noreferrer"
                    aria-label="预览作品"
                  />
                  <UButton
                    v-if="!item.deleted"
                    icon="i-mdi-delete-outline"
                    color="error"
                    variant="ghost"
                    size="md"
                    aria-label="删除作品"
                    @click="askAction('delete', item)"
                  />
                  <UButton
                    v-else
                    icon="i-mdi-restore"
                    label="恢复"
                    color="neutral"
                    variant="outline"
                    size="md"
                    @click="askAction('restore', item)"
                  />
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <AdminPaginationBar
      :page="result.page"
      :page-size="result.pageSize"
      :total="result.total"
      @change="changePage"
    />

    <AdminWorkEditor
      v-if="meta"
      v-model:open="editorOpen"
      :work-id="editingId"
      :meta="meta"
      @saved="onSaved"
    />

    <AdminConfirmModal
      v-model:open="actionOpen"
      :title="actionTitle"
      :message="actionMessage"
      :confirm-label="pending?.kind === 'delete' ? '确认删除' : '确认恢复'"
      :loading="actionLoading"
      :danger="pending?.kind === 'delete'"
      @confirm="confirmAction"
    />
  </section>
</template>
