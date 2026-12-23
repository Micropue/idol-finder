<script setup lang="ts">
import type {
  AdminMediaType,
  AdminPage,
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

const emit = defineEmits<{
  changed: []
}>()

const toast = useToast()
const { adminRequest } = useAdminAuth()
const { meta, loadMeta } = useAdminMeta()

const query = ref('')
const mediaType = ref<'ALL' | AdminMediaType>('ALL')
const status = ref<'active' | 'deleted' | 'all'>('active')
const applied = reactive({
  q: '',
  mediaType: 'ALL' as 'ALL' | AdminMediaType,
  status: 'active' as 'active' | 'deleted' | 'all',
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
let searchTimer: ReturnType<typeof setTimeout> | undefined

const mediaTypeOptions = computed(() => [
  { value: 'ALL', label: '全部类型' },
  ...(meta.value?.mediaTypes ?? ['MOVIE', 'TV_SERIES', 'VARIETY', 'MUSIC', 'OTHER'])
    .map(value => ({
      value,
      label: ADMIN_MEDIA_LABELS[value as AdminMediaType] ?? value,
    })),
])

const statusOptions = [
  { value: 'active', label: '正常' },
  { value: 'deleted', label: '已删除' },
  { value: 'all', label: '全部状态' },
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

async function loadWorks() {
  loading.value = true
  error.value = ''
  try {
    const data = await adminRequest<AdminPage<AdminWorkSummary>>('/api/admin/works', {
      query: {
        q: applied.q || undefined,
        mediaType: applied.mediaType === 'ALL' ? undefined : applied.mediaType,
        status: applied.status,
        page: applied.page,
        pageSize: 20,
      },
    })
    result.value = data
    if (data.totalPages > 0 && applied.page > data.totalPages) {
      applied.page = data.totalPages
    }
  } catch (cause) {
    error.value = adminErrorMessage(cause)
  } finally {
    loading.value = false
  }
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

watch(query, (value) => {
  if (searchTimer) clearTimeout(searchTimer)
  searchTimer = setTimeout(() => {
    applied.q = value.trim()
    applied.page = 1
  }, 280)
})

watch([mediaType, status], ([nextType, nextStatus]) => {
  applied.mediaType = nextType
  applied.status = nextStatus
  applied.page = 1
})

watch(
  () => [applied.q, applied.mediaType, applied.status, applied.page],
  () => void loadWorks(),
  { immediate: true },
)

onMounted(() => {
  void loadMeta(true)
})

onBeforeUnmount(() => {
  if (searchTimer) clearTimeout(searchTimer)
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

    <div class="admin-toolbar">
      <UInput
        v-model="query"
        icon="i-mdi-magnify"
        placeholder="搜索作品名称或原名"
        size="lg"
        class="admin-toolbar__search"
        aria-label="搜索作品"
      />
      <div class="admin-toolbar__filters">
        <USelect
          v-model="mediaType"
          :items="mediaTypeOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="min-w-36"
          aria-label="作品类型筛选"
        />
        <USelect
          v-model="status"
          :items="statusOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="min-w-32"
          aria-label="作品状态筛选"
        />
      </div>
    </div>

    <p v-if="error" class="admin-feedback" role="alert">
      {{ error }}
    </p>

    <div class="admin-table-card">
      <div v-if="loading" class="admin-skeleton">
        正在加载作品数据…
      </div>
      <div v-else-if="!result.items.length" class="admin-empty-state">
        没有找到符合条件的作品
      </div>
      <div v-else class="admin-table-scroll">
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
      @change="applied.page = $event"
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
