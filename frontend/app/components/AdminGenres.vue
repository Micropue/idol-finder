<script setup lang="ts">
import type {
  AdminFilterChip,
  AdminGenre,
  AdminPage,
} from '~/types/admin'
import { adminErrorMessage, useAdminAuth } from '~/composables/useAdminAuth'
import { useAdminMeta } from '~/composables/useAdminMeta'
import { formatAdminDateTime } from '~/utils/admin'

interface PendingAction {
  kind: 'delete' | 'restore'
  item: AdminGenre
}

type StatusFilter = 'active' | 'deleted' | 'all'
type MoviesFilter = 'ALL' | 'true' | 'false'
type GenreSort =
  | 'name_asc'
  | 'name_desc'
  | 'movie_count_desc'
  | 'movie_count_asc'
  | 'updated_desc'

interface GenreFilterState {
  q: string
  status: StatusFilter
  hasMovies: MoviesFilter
  sort: GenreSort
}

interface AppliedGenreFilters extends GenreFilterState {
  page: number
}

function createDefaultFilters(): GenreFilterState {
  return {
    q: '',
    status: 'active',
    hasMovies: 'ALL',
    sort: 'name_asc',
  }
}

const emit = defineEmits<{
  changed: []
}>()

const toast = useToast()
const { adminRequest } = useAdminAuth()
const { loadMeta } = useAdminMeta()

const filters = reactive<GenreFilterState>(createDefaultFilters())
const applied = reactive<AppliedGenreFilters>({
  ...createDefaultFilters(),
  page: 1,
})
const result = ref<AdminPage<AdminGenre>>({
  items: [],
  page: 1,
  pageSize: 50,
  total: 0,
  totalPages: 0,
})
const loading = ref(true)
const error = ref('')

const editorOpen = ref(false)
const editingId = ref<number | null>(null)
const nameInput = ref('')
const saving = ref(false)

const pending = ref<PendingAction | null>(null)
const actionLoading = ref(false)
let filterTimer: ReturnType<typeof setTimeout> | undefined
let requestToken = 0

const statusOptions: { value: StatusFilter; label: string }[] = [
  { value: 'active', label: '正常' },
  { value: 'deleted', label: '已删除' },
  { value: 'all', label: '全部状态' },
]

const moviesOptions: { value: MoviesFilter; label: string }[] = [
  { value: 'ALL', label: '全部关联作品' },
  { value: 'true', label: '已有作品关联' },
  { value: 'false', label: '暂无作品关联' },
]

const sortOptions: { value: GenreSort; label: string }[] = [
  { value: 'name_asc', label: '排序：名称 A→Z' },
  { value: 'name_desc', label: '排序：名称 Z→A' },
  { value: 'movie_count_desc', label: '排序：作品最多' },
  { value: 'movie_count_asc', label: '排序：作品最少' },
  { value: 'updated_desc', label: '排序：最近更新' },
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
  if (applied.hasMovies !== 'ALL') {
    chips.push({
      key: 'hasMovies',
      label: applied.hasMovies === 'true' ? '已有作品关联' : '暂无作品关联',
    })
  }
  return chips
})

function snapshotFilters(): GenreFilterState {
  return {
    q: filters.q.trim(),
    status: filters.status,
    hasMovies: filters.hasMovies,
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
  pending.value?.kind === 'delete' ? '删除类型' : '恢复类型',
)
const actionMessage = computed(() => {
  if (!pending.value) return ''
  const name = pending.value.item.name
  return pending.value.kind === 'delete'
    ? `确认删除“${name}”吗？删除后前台类型与关联将不再展示，作品本身不受影响。`
    : `确认恢复“${name}”吗？恢复后其原有作品关联将重新生效。`
})

async function loadGenres() {
  const token = ++requestToken
  loading.value = true
  error.value = ''
  try {
    const data = await adminRequest<AdminPage<AdminGenre>>('/api/admin/genres', {
      query: {
        q: applied.q || undefined,
        status: applied.status,
        hasMovies: applied.hasMovies === 'ALL' ? undefined : applied.hasMovies,
        sort: applied.sort,
        page: applied.page,
        pageSize: 50,
      },
    })
    if (token !== requestToken) return
    const lastPage = Math.max(1, data.totalPages)
    if (applied.page > lastPage) {
      applied.page = lastPage
      await loadGenres()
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
  void loadGenres()
}

function scheduleFilters() {
  if (filterTimer) clearTimeout(filterTimer)
  filterTimer = setTimeout(applyFiltersNow, 240)
}

function changePage(page: number) {
  if (page === applied.page) return
  applied.page = page
  void loadGenres()
}

function removeFilter(key: string) {
  switch (key) {
    case 'q':
      filters.q = ''
      break
    case 'status':
      filters.status = 'active'
      break
    case 'hasMovies':
      filters.hasMovies = 'ALL'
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
  editingId.value = null
  nameInput.value = ''
  editorOpen.value = true
}

function openEdit(item: AdminGenre) {
  editingId.value = item.id
  nameInput.value = item.name
  editorOpen.value = true
}

async function saveGenre() {
  if (saving.value) return
  const name = nameInput.value.trim()
  if (!name) {
    toast.add({ title: '请输入类型名称', color: 'warning' })
    return
  }
  if (name.length > 60) {
    toast.add({ title: '类型名称不能超过 60 个字符', color: 'warning' })
    return
  }

  saving.value = true
  try {
    if (editingId.value) {
      await adminRequest(`/api/admin/genres/${editingId.value}`, {
        method: 'PUT',
        body: { name },
      })
      toast.add({ title: '类型已更新', color: 'success' })
    } else {
      await adminRequest('/api/admin/genres', {
        method: 'POST',
        body: { name },
      })
      toast.add({ title: '类型已创建', color: 'success' })
    }
    editorOpen.value = false
    await Promise.all([loadGenres(), loadMeta(true)])
    emit('changed')
  } catch (cause) {
    toast.add({
      title: '保存失败',
      description: adminErrorMessage(cause),
      color: 'error',
    })
  } finally {
    saving.value = false
  }
}

async function confirmAction() {
  const current = pending.value
  if (!current || actionLoading.value) return
  actionLoading.value = true
  try {
    if (current.kind === 'delete') {
      await adminRequest(`/api/admin/genres/${current.item.id}`, { method: 'DELETE' })
      toast.add({ title: '类型已删除', color: 'success' })
    } else {
      await adminRequest(`/api/admin/genres/${current.item.id}/restore`, { method: 'POST' })
      toast.add({ title: '类型已恢复', color: 'success' })
    }
    pending.value = null
    await Promise.all([loadGenres(), loadMeta(true)])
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
          类型管理
        </h1>
        <p class="admin-page__hint">
          维护首页类型片单和作品详情使用的类型标签，删除类型不会删除作品。
        </p>
      </div>
      <div class="admin-page__actions">
        <UButton
          icon="i-mdi-plus"
          label="新建类型"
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
          placeholder="搜索类型名称"
          size="lg"
          class="admin-filters__search"
          aria-label="搜索类型"
        />
        <USelect
          v-model="filters.status"
          :items="statusOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__compact"
          aria-label="类型状态筛选"
        />
        <USelect
          v-model="filters.sort"
          :items="sortOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__sort"
          aria-label="类型排序"
        />
      </div>

      <div class="admin-filters__grid">
        <USelect
          v-model="filters.hasMovies"
          :items="moviesOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__control"
          aria-label="类型作品关联筛选"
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
        正在加载类型数据…
      </div>
      <div v-else-if="!result.items.length" class="admin-empty-state">
        {{ error ? '加载失败，请稍后重试' : '没有找到符合条件的类型' }}
      </div>
      <div
        v-else
        class="admin-table-scroll"
        :class="{ 'is-reloading': loading }"
      >
        <table class="admin-table">
          <thead>
            <tr>
              <th>类型名称</th>
              <th>关联作品</th>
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
                <span class="admin-entity__name">{{ item.name }}</span>
              </td>
              <td class="admin-table__meta">
                {{ item.movieCount }}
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
                    aria-label="编辑类型"
                    @click="openEdit(item)"
                  />
                  <UButton
                    v-if="!item.deleted"
                    icon="i-mdi-delete-outline"
                    color="error"
                    variant="ghost"
                    size="md"
                    aria-label="删除类型"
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

    <UModal
      v-model:open="editorOpen"
      :title="editingId ? '编辑类型' : '新建类型'"
      :dismissible="!saving"
      :ui="{
        overlay: 'bg-black/80',
        content: 'w-[calc(100%-2rem)] max-w-md rounded-xl border border-[#272727] bg-[#070707]',
        header: 'border-b border-[#1b1b1b]',
        footer: 'border-t border-[#1b1b1b]',
      }"
    >
      <template #body>
        <form @submit.prevent="saveGenre">
          <UFormField label="类型名称" name="name" required>
            <UInput
              v-model="nameInput"
              name="name"
              maxlength="60"
              placeholder="例如 科幻"
              autofocus
              class="w-full"
            />
          </UFormField>
        </form>
      </template>
      <template #footer>
        <div class="admin-form__footer">
          <UButton
            label="取消"
            color="neutral"
            variant="ghost"
            size="lg"
            :disabled="saving"
            @click="editorOpen = false"
          />
          <UButton
            :label="editingId ? '保存修改' : '创建类型'"
            color="primary"
            variant="solid"
            size="lg"
            :loading="saving"
            @click="saveGenre"
          />
        </div>
      </template>
    </UModal>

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
