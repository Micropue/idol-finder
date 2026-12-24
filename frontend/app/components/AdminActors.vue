<script setup lang="ts">
import type {
  AdminActorSummary,
  AdminFilterChip,
  AdminPage,
} from '~/types/admin'
import { adminErrorMessage, useAdminAuth } from '~/composables/useAdminAuth'
import { useAdminFilterOptions } from '~/composables/useAdminFilterOptions'
import { useAdminMeta } from '~/composables/useAdminMeta'
import {
  adminActorPreviewPath,
  formatAdminDateTime,
  ADMIN_GENDER_LABELS,
} from '~/utils/admin'
import { displayInitial, safeImageUrl } from '~/utils/media'

interface PendingAction {
  kind: 'delete' | 'restore'
  item: AdminActorSummary
}

type StatusFilter = 'active' | 'deleted' | 'all'
type GenderFilter = 'ALL' | 'MALE' | 'FEMALE' | 'NON_BINARY' | 'OTHER' | 'UNSPECIFIED'
type PhotoFilter = 'ALL' | 'true' | 'false'
type ActorSort =
  | 'updated_desc'
  | 'updated_asc'
  | 'name_asc'
  | 'name_desc'
  | 'work_count_desc'
  | 'work_count_asc'

interface ActorFilterState {
  q: string
  status: StatusFilter
  occupation: string
  countryRegion: string
  gender: GenderFilter
  hasPhoto: PhotoFilter
  sort: ActorSort
}

interface AppliedActorFilters extends ActorFilterState {
  page: number
}

function createDefaultFilters(): ActorFilterState {
  return {
    q: '',
    status: 'active',
    occupation: 'ALL',
    countryRegion: 'ALL',
    gender: 'ALL',
    hasPhoto: 'ALL',
    sort: 'updated_desc',
  }
}

const emit = defineEmits<{
  changed: []
}>()

const toast = useToast()
const { adminRequest } = useAdminAuth()
const { meta, loadMeta } = useAdminMeta()
const { filterOptions, loadFilterOptions } = useAdminFilterOptions()

const filters = reactive<ActorFilterState>(createDefaultFilters())
const applied = reactive<AppliedActorFilters>({
  ...createDefaultFilters(),
  page: 1,
})
const result = ref<AdminPage<AdminActorSummary>>({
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
let filterTimer: ReturnType<typeof setTimeout> | undefined
let requestToken = 0

const statusOptions: { value: StatusFilter; label: string }[] = [
  { value: 'active', label: '正常' },
  { value: 'deleted', label: '已删除' },
  { value: 'all', label: '全部状态' },
]

const occupationOptions = computed(() => [
  { value: 'ALL', label: '全部职业' },
  ...(filterOptions.value?.actorOccupations ?? []).map(value => ({
    value,
    label: `职业：${value}`,
  })),
])

const countryOptions = computed(() => [
  { value: 'ALL', label: '全部国家或地区' },
  ...(filterOptions.value?.actorCountries ?? []).map(value => ({
    value,
    label: `地区：${value}`,
  })),
])

const genderOptions: { value: GenderFilter; label: string }[] = [
  { value: 'ALL', label: '全部性别' },
  ...(['MALE', 'FEMALE', 'NON_BINARY', 'OTHER'] as const).map(value => ({
    value,
    label: ADMIN_GENDER_LABELS[value] ?? value,
  })),
  { value: 'UNSPECIFIED', label: '性别：未填写' },
]

const photoOptions: { value: PhotoFilter; label: string }[] = [
  { value: 'ALL', label: '全部照片状态' },
  { value: 'true', label: '照片：已上传' },
  { value: 'false', label: '照片：未上传' },
]

const sortOptions: { value: ActorSort; label: string }[] = [
  { value: 'updated_desc', label: '排序：最近更新' },
  { value: 'updated_asc', label: '排序：最早更新' },
  { value: 'name_asc', label: '排序：姓名 A→Z' },
  { value: 'name_desc', label: '排序：姓名 Z→A' },
  { value: 'work_count_desc', label: '排序：作品最多' },
  { value: 'work_count_asc', label: '排序：作品最少' },
]

const GENDER_FILTER_LABELS: Record<GenderFilter, string> = {
  ALL: '全部性别',
  MALE: '男',
  FEMALE: '女',
  NON_BINARY: '非二元性别',
  OTHER: '其他',
  UNSPECIFIED: '未填写',
}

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
  if (applied.occupation !== 'ALL') {
    chips.push({ key: 'occupation', label: `职业：${applied.occupation}` })
  }
  if (applied.countryRegion !== 'ALL') {
    chips.push({ key: 'countryRegion', label: `地区：${applied.countryRegion}` })
  }
  if (applied.gender !== 'ALL') {
    chips.push({
      key: 'gender',
      label: `性别：${GENDER_FILTER_LABELS[applied.gender]}`,
    })
  }
  if (applied.hasPhoto !== 'ALL') {
    chips.push({
      key: 'hasPhoto',
      label: applied.hasPhoto === 'true' ? '照片：已上传' : '照片：未上传',
    })
  }
  return chips
})

function snapshotFilters(): ActorFilterState {
  return {
    q: filters.q.trim(),
    status: filters.status,
    occupation: filters.occupation,
    countryRegion: filters.countryRegion,
    gender: filters.gender,
    hasPhoto: filters.hasPhoto,
    sort: filters.sort,
  }
}

const actionOpen = computed({
  get: () => pending.value !== null,
  set: (value: boolean) => {
    if (!value && !actionLoading.value) pending.value = null
  },
})

const actionTitle = computed(() =>
  pending.value?.kind === 'delete' ? '删除演员与明星' : '恢复演员与明星',
)
const actionMessage = computed(() => {
  if (!pending.value) return ''
  const name = pending.value.item.name
  return pending.value.kind === 'delete'
    ? `确认删除“${name}”吗？删除后前台将不再展示，其作品关联和角色信息会保留以便恢复。`
    : `确认恢复“${name}”吗？恢复后演员资料将重新出现在前台。`
})

async function loadActors() {
  const token = ++requestToken
  loading.value = true
  error.value = ''
  try {
    const data = await adminRequest<AdminPage<AdminActorSummary>>('/api/admin/actors', {
      query: {
        q: applied.q || undefined,
        status: applied.status,
        occupation: applied.occupation === 'ALL' ? undefined : applied.occupation,
        countryRegion: applied.countryRegion === 'ALL' ? undefined : applied.countryRegion,
        gender: applied.gender === 'ALL' ? undefined : applied.gender,
        hasPhoto: applied.hasPhoto === 'ALL' ? undefined : applied.hasPhoto,
        sort: applied.sort,
        page: applied.page,
        pageSize: 20,
      },
    })
    if (token !== requestToken) return
    const lastPage = Math.max(1, data.totalPages)
    if (applied.page > lastPage) {
      applied.page = lastPage
      await loadActors()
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
  void loadActors()
}

function scheduleFilters() {
  if (filterTimer) clearTimeout(filterTimer)
  filterTimer = setTimeout(applyFiltersNow, 240)
}

function changePage(page: number) {
  if (page === applied.page) return
  applied.page = page
  void loadActors()
}

function removeFilter(key: string) {
  switch (key) {
    case 'q':
      filters.q = ''
      break
    case 'status':
      filters.status = 'active'
      break
    case 'occupation':
      filters.occupation = 'ALL'
      break
    case 'countryRegion':
      filters.countryRegion = 'ALL'
      break
    case 'gender':
      filters.gender = 'ALL'
      break
    case 'hasPhoto':
      filters.hasPhoto = 'ALL'
      break
    default:
      return
  }
  applyFiltersNow()
}

function resetFilters() {
  Object.assign(filters, createDefaultFilters())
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

function openEdit(item: AdminActorSummary) {
  if (!meta.value) {
    toast.add({ title: '基础数据尚未加载完成', color: 'warning' })
    return
  }
  editingId.value = item.id
  editorOpen.value = true
}

async function onSaved() {
  await Promise.all([loadActors(), loadMeta(true), loadFilterOptions(true)])
  emit('changed')
}

async function confirmAction() {
  const current = pending.value
  if (!current || actionLoading.value) return
  actionLoading.value = true
  try {
    if (current.kind === 'delete') {
      await adminRequest(`/api/admin/actors/${current.item.id}`, { method: 'DELETE' })
      toast.add({ title: '演员已删除', color: 'success' })
    } else {
      await adminRequest(`/api/admin/actors/${current.item.id}/restore`, { method: 'POST' })
      toast.add({ title: '演员已恢复', color: 'success' })
    }
    pending.value = null
    await Promise.all([loadActors(), loadMeta(true), loadFilterOptions(true)])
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
  void loadFilterOptions(true)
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
          演员与明星
        </h1>
        <p class="admin-page__hint">
          管理演员、歌手等公众人物资料、别名，以及作品与角色的关联。
        </p>
      </div>
      <div class="admin-page__actions">
        <UButton
          icon="i-mdi-plus"
          label="新建演员"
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
          placeholder="搜索姓名、外文名、别名或职业"
          size="lg"
          class="admin-filters__search"
          aria-label="搜索演员与明星"
        />
        <USelect
          v-model="filters.status"
          :items="statusOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__compact"
          aria-label="演员状态筛选"
        />
        <USelect
          v-model="filters.sort"
          :items="sortOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__sort"
          aria-label="演员排序"
        />
      </div>

      <div class="admin-filters__grid">
        <USelect
          v-model="filters.occupation"
          :items="occupationOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__control"
          aria-label="演员职业筛选"
        />
        <USelect
          v-model="filters.countryRegion"
          :items="countryOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__control"
          aria-label="演员国家或地区筛选"
        />
        <USelect
          v-model="filters.gender"
          :items="genderOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__control"
          aria-label="演员性别筛选"
        />
        <USelect
          v-model="filters.hasPhoto"
          :items="photoOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__control"
          aria-label="演员照片筛选"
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
        正在加载演员数据…
      </div>
      <div v-else-if="!result.items.length" class="admin-empty-state">
        {{ error ? '加载失败，请稍后重试' : '没有找到符合条件的演员' }}
      </div>
      <div
        v-else
        class="admin-table-scroll"
        :class="{ 'is-reloading': loading }"
      >
        <table class="admin-table">
          <thead>
            <tr>
              <th>姓名</th>
              <th class="admin-col-secondary">职业</th>
              <th class="admin-col-secondary">国家或地区</th>
              <th>作品</th>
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
                  <span class="admin-entity__thumb admin-entity__thumb--round">
                    <img
                      v-if="safeImageUrl(item.photoUrl)"
                      :src="safeImageUrl(item.photoUrl)"
                      :alt="item.name"
                      loading="lazy"
                    >
                    <template v-else>
                      {{ displayInitial(item.name) }}
                    </template>
                  </span>
                  <span>
                    <span class="admin-entity__name">{{ item.name }}</span>
                    <span class="admin-entity__sub">
                      {{ item.originalName || `ID ${item.id}` }}
                    </span>
                  </span>
                </div>
              </td>
              <td class="admin-col-secondary">
                <span v-if="item.occupations.length" class="admin-entity__sub">
                  {{ item.occupations.join('、') }}
                </span>
                <span v-else class="admin-table__meta">—</span>
              </td>
              <td class="admin-table__meta admin-col-secondary">
                {{ item.countryRegion || '—' }}
              </td>
              <td class="admin-table__meta">
                {{ item.workCount }}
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
                    aria-label="编辑演员"
                    @click="openEdit(item)"
                  />
                  <UButton
                    v-if="!item.deleted"
                    icon="i-mdi-open-in-new"
                    color="neutral"
                    variant="ghost"
                    size="md"
                    :to="adminActorPreviewPath(item)"
                    target="_blank"
                    rel="noopener noreferrer"
                    aria-label="预览演员"
                  />
                  <UButton
                    v-if="!item.deleted"
                    icon="i-mdi-delete-outline"
                    color="error"
                    variant="ghost"
                    size="md"
                    aria-label="删除演员"
                    @click="pending = { kind: 'delete', item }"
                  />
                  <UButton
                    v-else
                    icon="i-mdi-restore"
                    label="恢复"
                    color="neutral"
                    variant="outline"
                    size="md"
                    @click="pending = { kind: 'restore', item }"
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

    <AdminActorEditor
      v-if="meta"
      v-model:open="editorOpen"
      :actor-id="editingId"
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
