<script setup lang="ts">
import type { AdminLogItem, AdminPage } from '~/types/admin'
import { adminErrorMessage, useAdminAuth } from '~/composables/useAdminAuth'
import {
  ADMIN_ACTION_LABELS,
  formatAdminDateTime,
} from '~/utils/admin'

const { adminRequest } = useAdminAuth()

const query = ref('')
const action = ref('ALL')
const resultFilter = ref('ALL')
const applied = reactive({
  q: '',
  action: '',
  result: '',
  page: 1,
})
const result = ref<AdminPage<AdminLogItem>>({
  items: [],
  page: 1,
  pageSize: 20,
  total: 0,
  totalPages: 0,
})
const loading = ref(true)
const error = ref('')
let searchTimer: ReturnType<typeof setTimeout> | undefined

const actionOptions = computed(() => [
  { value: 'ALL', label: '全部操作' },
  ...Object.entries(ADMIN_ACTION_LABELS).map(([value, label]) => ({ value, label })),
])

const resultOptions = [
  { value: 'ALL', label: '全部结果' },
  { value: 'SUCCESS', label: '成功' },
  { value: 'FAILURE', label: '失败' },
]

async function loadLogs() {
  loading.value = true
  error.value = ''
  try {
    const data = await adminRequest<AdminPage<AdminLogItem>>('/api/admin/logs', {
      query: {
        q: applied.q || undefined,
        action: applied.action || undefined,
        result: applied.result || undefined,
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

watch(query, (value) => {
  if (searchTimer) clearTimeout(searchTimer)
  searchTimer = setTimeout(() => {
    applied.q = value.trim()
    applied.page = 1
  }, 280)
})

watch([action, resultFilter], ([nextAction, nextResult]) => {
  applied.action = nextAction === 'ALL' ? '' : nextAction
  applied.result = nextResult === 'ALL' ? '' : nextResult
  applied.page = 1
})

watch(
  () => [applied.q, applied.action, applied.result, applied.page],
  () => void loadLogs(),
  { immediate: true },
)

onBeforeUnmount(() => {
  if (searchTimer) clearTimeout(searchTimer)
})
</script>

<template>
  <section class="admin-page">
    <header class="admin-page__head">
      <div class="admin-page__title-block">
        <h1 class="admin-page__title">
          操作日志
        </h1>
        <p class="admin-page__hint">
          查看后台登录、内容维护和账号操作记录，不记录密码、会话令牌等敏感内容。
        </p>
      </div>
    </header>

    <div class="admin-toolbar">
      <UInput
        v-model="query"
        icon="i-mdi-magnify"
        placeholder="搜索操作人、摘要或对象"
        size="lg"
        class="admin-toolbar__search"
        aria-label="搜索操作日志"
      />
      <div class="admin-toolbar__filters">
        <USelect
          v-model="action"
          :items="actionOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="min-w-36"
          aria-label="操作类型筛选"
        />
        <USelect
          v-model="resultFilter"
          :items="resultOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="min-w-32"
          aria-label="操作结果筛选"
        />
      </div>
    </div>

    <p v-if="error" class="admin-feedback" role="alert">
      {{ error }}
    </p>

    <div class="admin-table-card">
      <div v-if="loading" class="admin-skeleton">
        正在加载操作日志…
      </div>
      <div v-else-if="!result.items.length" class="admin-empty-state">
        没有找到符合条件的日志
      </div>
      <div v-else class="admin-table-scroll">
        <table class="admin-table">
          <thead>
            <tr>
              <th>时间</th>
              <th class="admin-col-secondary">操作人</th>
              <th>操作</th>
              <th>结果</th>
              <th>摘要</th>
              <th class="admin-col-secondary">来源 IP</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="item in result.items" :key="item.id">
              <td class="admin-table__meta">
                {{ formatAdminDateTime(item.createdAt) }}
              </td>
              <td class="admin-col-secondary">
                <span class="admin-entity__name">{{ item.operatorUsername }}</span>
              </td>
              <td>
                <span class="admin-chip">
                  {{ ADMIN_ACTION_LABELS[item.action] ?? item.action }}
                </span>
              </td>
              <td>
                <span
                  class="admin-chip"
                  :class="item.result === 'SUCCESS'
                    ? 'admin-chip--ok'
                    : 'admin-chip--danger'"
                >
                  {{ item.result === 'SUCCESS' ? '成功' : '失败' }}
                </span>
              </td>
              <td>
                <span class="admin-table__summary">
                  {{ item.summary || `${item.entityType} ${item.entityId ?? ''}` }}
                </span>
                <span class="admin-entity__sub">
                  {{ item.entityType }}{{ item.entityId ? ` #${item.entityId}` : '' }}
                </span>
              </td>
              <td class="admin-table__meta admin-col-secondary">
                {{ item.ipAddress || '—' }}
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
  </section>
</template>
