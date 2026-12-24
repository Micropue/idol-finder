<script setup lang="ts">
import type {
  AdminCharacterSummary,
  AdminFilterChip,
  AdminPage,
  AdminRemoteOption,
} from '~/types/admin'
import { adminErrorMessage, useAdminAuth } from '~/composables/useAdminAuth'
import { useAdminMeta } from '~/composables/useAdminMeta'
import { formatAdminDateTime } from '~/utils/admin'
import { displayInitial, safeImageUrl, truncateText } from '~/utils/media'

interface PendingAction {
  kind: 'delete' | 'restore'
  item: AdminCharacterSummary
}

type StatusFilter = 'active' | 'deleted' | 'all'
type ImageFilter = 'ALL' | 'true' | 'false'
type CharacterSort =
  | 'updated_desc'
  | 'updated_asc'
  | 'name_asc'
  | 'name_desc'
  | 'movie_count_desc'
  | 'actor_count_desc'

interface CharacterFilterState {
  q: string
  status: StatusFilter
  movieId: number | null
  actorId: number | null
  hasImage: ImageFilter
  sort: CharacterSort
}

interface AppliedCharacterFilters extends CharacterFilterState {
  page: number
}

function createDefaultFilters(): CharacterFilterState {
  return {
    q: '',
    status: 'active',
    movieId: null,
    actorId: null,
    hasImage: 'ALL',
    sort: 'updated_desc',
  }
}

const emit = defineEmits<{
  changed: []
}>()

const toast = useToast()
const { adminRequest } = useAdminAuth()
const { meta, loadMeta } = useAdminMeta()

const filters = reactive<CharacterFilterState>(createDefaultFilters())
const applied = reactive<AppliedCharacterFilters>({
  ...createDefaultFilters(),
  page: 1,
})
const result = ref<AdminPage<AdminCharacterSummary>>({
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
const movieFilterLabel = ref('')
const actorFilterLabel = ref('')
let filterTimer: ReturnType<typeof setTimeout> | undefined
let requestToken = 0

const statusOptions: { value: StatusFilter; label: string }[] = [
  { value: 'active', label: '正常' },
  { value: 'deleted', label: '已删除' },
  { value: 'all', label: '全部状态' },
]

const imageOptions: { value: ImageFilter; label: string }[] = [
  { value: 'ALL', label: '全部图片状态' },
  { value: 'true', label: '图片：已上传' },
  { value: 'false', label: '图片：未上传' },
]

const sortOptions: { value: CharacterSort; label: string }[] = [
  { value: 'updated_desc', label: '排序：最近更新' },
  { value: 'updated_asc', label: '排序：最早更新' },
  { value: 'name_asc', label: '排序：名称 A→Z' },
  { value: 'name_desc', label: '排序：名称 Z→A' },
  { value: 'movie_count_desc', label: '排序：登场作品最多' },
  { value: 'actor_count_desc', label: '排序：关联演员最多' },
]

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
  if (applied.movieId) {
    chips.push({
      key: 'movieId',
      label: `登场作品：${movieFilterLabel.value || `#${applied.movieId}`}`,
    })
  }
  if (applied.actorId) {
    chips.push({
      key: 'actorId',
      label: `关联演员：${actorFilterLabel.value || `#${applied.actorId}`}`,
    })
  }
  if (applied.hasImage !== 'ALL') {
    chips.push({
      key: 'hasImage',
      label: applied.hasImage === 'true' ? '图片：已上传' : '图片：未上传',
    })
  }
  return chips
})

function snapshotFilters(): CharacterFilterState {
  return {
    q: filters.q.trim(),
    status: filters.status,
    movieId: filters.movieId,
    actorId: filters.actorId,
    hasImage: filters.hasImage,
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
  pending.value?.kind === 'delete' ? '删除角色' : '恢复角色',
)
const actionMessage = computed(() => {
  if (!pending.value) return ''
  const name = pending.value.item.name
  return pending.value.kind === 'delete'
    ? `确认删除“${name}”吗？删除后角色将不再出现在作品与演员资料中，但关联记录会保留以便恢复。`
    : `确认恢复“${name}”吗？恢复后角色将重新展示。`
})

async function loadCharacters() {
  const token = ++requestToken
  loading.value = true
  error.value = ''
  try {
    const data = await adminRequest<AdminPage<AdminCharacterSummary>>('/api/admin/characters', {
      query: {
        q: applied.q || undefined,
        status: applied.status,
        movieId: applied.movieId ?? undefined,
        actorId: applied.actorId ?? undefined,
        hasImage: applied.hasImage === 'ALL' ? undefined : applied.hasImage,
        sort: applied.sort,
        page: applied.page,
        pageSize: 20,
      },
    })
    if (token !== requestToken) return
    const lastPage = Math.max(1, data.totalPages)
    if (applied.page > lastPage) {
      applied.page = lastPage
      await loadCharacters()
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
  void loadCharacters()
}

function scheduleFilters() {
  if (filterTimer) clearTimeout(filterTimer)
  filterTimer = setTimeout(applyFiltersNow, 240)
}

function changePage(page: number) {
  if (page === applied.page) return
  applied.page = page
  void loadCharacters()
}

function handleMovieOption(option: AdminRemoteOption | null) {
  movieFilterLabel.value = option && option.value > 0 ? option.label : ''
}

function handleMovieFilter(value: number | number[] | null) {
  const raw = Array.isArray(value) ? value[0] : value
  const id = Number(raw)
  filters.movieId = Number.isFinite(id) && id > 0 ? id : null
  if (!filters.movieId) movieFilterLabel.value = ''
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
    case 'movieId':
      filters.movieId = null
      movieFilterLabel.value = ''
      break
    case 'actorId':
      filters.actorId = null
      actorFilterLabel.value = ''
      break
    case 'hasImage':
      filters.hasImage = 'ALL'
      break
    default:
      return
  }
  applyFiltersNow()
}

function resetFilters() {
  Object.assign(filters, createDefaultFilters())
  movieFilterLabel.value = ''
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

function openEdit(item: AdminCharacterSummary) {
  if (!meta.value) {
    toast.add({ title: '基础数据尚未加载完成', color: 'warning' })
    return
  }
  editingId.value = item.id
  editorOpen.value = true
}

async function onSaved() {
  await Promise.all([loadCharacters(), loadMeta(true)])
  emit('changed')
}

async function confirmAction() {
  const current = pending.value
  if (!current || actionLoading.value) return
  actionLoading.value = true
  try {
    if (current.kind === 'delete') {
      await adminRequest(`/api/admin/characters/${current.item.id}`, { method: 'DELETE' })
      toast.add({ title: '角色已删除', color: 'success' })
    } else {
      await adminRequest(`/api/admin/characters/${current.item.id}/restore`, { method: 'POST' })
      toast.add({ title: '角色已恢复', color: 'success' })
    }
    pending.value = null
    await Promise.all([loadCharacters(), loadMeta(true)])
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
          角色管理
        </h1>
        <p class="admin-page__hint">
          管理影视与综艺角色资料、别名及登场演员，角色会同步到作品和演员详情。
        </p>
      </div>
      <div class="admin-page__actions">
        <UButton
          icon="i-mdi-plus"
          label="新建角色"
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
          placeholder="搜索角色名称、别名或简介"
          size="lg"
          class="admin-filters__search"
          aria-label="搜索角色"
        />
        <USelect
          v-model="filters.status"
          :items="statusOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__compact"
          aria-label="角色状态筛选"
        />
        <USelect
          v-model="filters.sort"
          :items="sortOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__sort"
          aria-label="角色排序"
        />
      </div>

      <div class="admin-filters__grid">
        <AdminRemoteSelect
          :model-value="filters.movieId ?? 0"
          kind="work"
          none-label="全部登场作品"
          placeholder="全部登场作品"
          search-placeholder="搜索登场作品名称"
          input-label="登场作品筛选"
          :model-label="movieFilterLabel || undefined"
          class="admin-filters__control"
          @select-option="handleMovieOption"
          @update:model-value="handleMovieFilter"
        />
        <AdminRemoteSelect
          :model-value="filters.actorId ?? 0"
          kind="actor"
          none-label="全部关联演员"
          placeholder="全部关联演员"
          search-placeholder="搜索演员姓名"
          input-label="关联演员筛选"
          :model-label="actorFilterLabel || undefined"
          class="admin-filters__control"
          @select-option="handleActorOption"
          @update:model-value="handleActorFilter"
        />
        <USelect
          v-model="filters.hasImage"
          :items="imageOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__control"
          aria-label="角色图片筛选"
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
        正在加载角色数据…
      </div>
      <div v-else-if="!result.items.length" class="admin-empty-state">
        {{ error ? '加载失败，请稍后重试' : '没有找到符合条件的角色' }}
      </div>
      <div
        v-else
        class="admin-table-scroll"
        :class="{ 'is-reloading': loading }"
      >
        <table class="admin-table">
          <thead>
            <tr>
              <th>角色</th>
              <th class="admin-col-secondary">简介</th>
              <th>登场作品</th>
              <th class="admin-col-secondary">关联演员</th>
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
                      v-if="safeImageUrl(item.imageUrl)"
                      :src="safeImageUrl(item.imageUrl)"
                      :alt="item.name"
                      loading="lazy"
                    >
                    <template v-else>
                      {{ displayInitial(item.name) }}
                    </template>
                  </span>
                  <span>
                    <span class="admin-entity__name">{{ item.name }}</span>
                    <span class="admin-entity__sub">ID {{ item.id }}</span>
                  </span>
                </div>
              </td>
              <td class="admin-col-secondary">
                <span class="admin-table__summary">
                  {{ truncateText(item.description, 46) || '—' }}
                </span>
              </td>
              <td class="admin-table__meta">
                {{ item.movieCount }}
              </td>
              <td class="admin-table__meta admin-col-secondary">
                {{ item.actorCount }}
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
                    aria-label="编辑角色"
                    @click="openEdit(item)"
                  />
                  <UButton
                    v-if="!item.deleted"
                    icon="i-mdi-delete-outline"
                    color="error"
                    variant="ghost"
                    size="md"
                    aria-label="删除角色"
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

    <AdminCharacterEditor
      v-if="meta"
      v-model:open="editorOpen"
      :character-id="editingId"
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
