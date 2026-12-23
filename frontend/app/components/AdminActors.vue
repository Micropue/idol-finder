<script setup lang="ts">
import type { AdminActorSummary, AdminPage } from '~/types/admin'
import { adminErrorMessage, useAdminAuth } from '~/composables/useAdminAuth'
import { useAdminMeta } from '~/composables/useAdminMeta'
import {
  adminActorPreviewPath,
  formatAdminDateTime,
} from '~/utils/admin'
import { displayInitial, safeImageUrl } from '~/utils/media'

interface PendingAction {
  kind: 'delete' | 'restore'
  item: AdminActorSummary
}

const emit = defineEmits<{
  changed: []
}>()

const toast = useToast()
const { adminRequest } = useAdminAuth()
const { meta, loadMeta } = useAdminMeta()

const query = ref('')
const status = ref<'active' | 'deleted' | 'all'>('active')
const applied = reactive({
  q: '',
  status: 'active' as 'active' | 'deleted' | 'all',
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
let searchTimer: ReturnType<typeof setTimeout> | undefined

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
  loading.value = true
  error.value = ''
  try {
    const data = await adminRequest<AdminPage<AdminActorSummary>>('/api/admin/actors', {
      query: {
        q: applied.q || undefined,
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

function openEdit(item: AdminActorSummary) {
  if (!meta.value) {
    toast.add({ title: '基础数据尚未加载完成', color: 'warning' })
    return
  }
  editingId.value = item.id
  editorOpen.value = true
}

async function onSaved() {
  await Promise.all([loadActors(), loadMeta(true)])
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
    await Promise.all([loadActors(), loadMeta(true)])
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

watch(status, (value) => {
  applied.status = value
  applied.page = 1
})

watch(
  () => [applied.q, applied.status, applied.page],
  () => void loadActors(),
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

    <div class="admin-toolbar">
      <UInput
        v-model="query"
        icon="i-mdi-magnify"
        placeholder="搜索姓名、外文名或职业"
        size="lg"
        class="admin-toolbar__search"
        aria-label="搜索演员与明星"
      />
      <div class="admin-toolbar__filters">
        <USelect
          v-model="status"
          :items="statusOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="min-w-32"
          aria-label="演员状态筛选"
        />
      </div>
    </div>

    <p v-if="error" class="admin-feedback" role="alert">
      {{ error }}
    </p>

    <div class="admin-table-card">
      <div v-if="loading" class="admin-skeleton">
        正在加载演员数据…
      </div>
      <div v-else-if="!result.items.length" class="admin-empty-state">
        没有找到符合条件的演员
      </div>
      <div v-else class="admin-table-scroll">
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
      @change="applied.page = $event"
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
