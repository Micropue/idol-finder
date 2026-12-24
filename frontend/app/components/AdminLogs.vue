<script setup lang="ts">
import type {
  AdminFilterChip,
  AdminLogItem,
  AdminPage,
} from '~/types/admin'
import { adminErrorMessage, useAdminAuth } from '~/composables/useAdminAuth'
import { useAdminFilterOptions } from '~/composables/useAdminFilterOptions'
import {
  ADMIN_ACTION_LABELS,
  ADMIN_ENTITY_LABELS,
  adminEntityLabel,
  formatAdminDateTime,
} from '~/utils/admin'

type ResultFilter = 'ALL' | 'SUCCESS' | 'FAILURE'
type LogSort = 'created_desc' | 'created_asc'

interface LogFilterState {
  q: string
  action: string
  result: ResultFilter
  operator: string
  entityType: string
  dateFrom: string
  dateTo: string
  sort: LogSort
}

interface AppliedLogFilters {
  q: string
  action: string
  result: '' | 'SUCCESS' | 'FAILURE'
  operator: string
  entityType: string
  dateFrom: string
  dateTo: string
  sort: LogSort
  page: number
}

function createDefaultFilters(): LogFilterState {
  return {
    q: '',
    action: 'ALL',
    result: 'ALL',
    operator: 'ALL',
    entityType: 'ALL',
    dateFrom: '',
    dateTo: '',
    sort: 'created_desc',
  }
}

const { adminRequest } = useAdminAuth()
const { filterOptions, loadFilterOptions } = useAdminFilterOptions()

const filters = reactive<LogFilterState>(createDefaultFilters())
const applied = reactive<AppliedLogFilters>({
  q: '',
  action: '',
  result: '',
  operator: '',
  entityType: '',
  dateFrom: '',
  dateTo: '',
  sort: 'created_desc',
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
let filterTimer: ReturnType<typeof setTimeout> | undefined
let requestToken = 0

const actionOptions = computed(() => [
  { value: 'ALL', label: '全部操作' },
  ...Object.entries(ADMIN_ACTION_LABELS).map(([value, label]) => ({
    value,
    label: `操作：${label}`,
  })),
])

const resultOptions: { value: ResultFilter; label: string }[] = [
  { value: 'ALL', label: '全部结果' },
  { value: 'SUCCESS', label: '结果：成功' },
  { value: 'FAILURE', label: '结果：失败' },
]

const operatorOptions = computed(() => [
  { value: 'ALL', label: '全部操作人' },
  ...(filterOptions.value?.logOperators ?? []).map(value => ({
    value,
    label: `操作人：${value}`,
  })),
])

const entityTypeOptions = computed(() => {
  const entityTypes = new Set([
    ...(filterOptions.value?.logEntityTypes ?? []),
    ...Object.keys(ADMIN_ENTITY_LABELS),
  ])
  return [
    { value: 'ALL', label: '全部操作对象' },
    ...Array.from(entityTypes).map(value => ({
      value,
      label: `对象：${adminEntityLabel(value)}`,
    })),
  ]
})

const sortOptions: { value: LogSort; label: string }[] = [
  { value: 'created_desc', label: '排序：最新记录' },
  { value: 'created_asc', label: '排序：最早记录' },
]

const activeChips = computed<AdminFilterChip[]>(() => {
  const chips: AdminFilterChip[] = []
  if (applied.q) {
    chips.push({ key: 'q', label: `关键词：${applied.q}` })
  }
  if (applied.action) {
    chips.push({
      key: 'action',
      label: `操作：${ADMIN_ACTION_LABELS[applied.action] ?? applied.action}`,
    })
  }
  if (applied.result) {
    chips.push({
      key: 'result',
      label: `结果：${applied.result === 'SUCCESS' ? '成功' : '失败'}`,
    })
  }
  if (applied.operator) {
    chips.push({ key: 'operator', label: `操作人：${applied.operator}` })
  }
  if (applied.entityType) {
    chips.push({
      key: 'entityType',
      label: `对象：${adminEntityLabel(applied.entityType)}`,
    })
  }
  if (applied.dateFrom || applied.dateTo) {
    const dateLabel = applied.dateFrom && applied.dateTo
      ? `${applied.dateFrom} 至 ${applied.dateTo}`
      : applied.dateFrom
        ? `${applied.dateFrom} 起`
        : `截至 ${applied.dateTo}`
    chips.push({ key: 'date', label: `日期：${dateLabel}` })
  }
  return chips
})

function snapshotFilters(): Omit<AppliedLogFilters, 'page'> {
  const [dateFrom, dateTo] = filters.dateFrom
    && filters.dateTo
    && filters.dateFrom > filters.dateTo
    ? [filters.dateTo, filters.dateFrom]
    : [filters.dateFrom, filters.dateTo]
  return {
    q: filters.q.trim(),
    action: filters.action === 'ALL' ? '' : filters.action,
    result: filters.result === 'ALL' ? '' : filters.result,
    operator: filters.operator === 'ALL' ? '' : filters.operator,
    entityType: filters.entityType === 'ALL' ? '' : filters.entityType,
    dateFrom,
    dateTo,
    sort: filters.sort,
  }
}

function normalizeDateOrder() {
  if (
    filters.dateFrom
    && filters.dateTo
    && filters.dateFrom > filters.dateTo
  ) {
    const previousFrom = filters.dateFrom
    filters.dateFrom = filters.dateTo
    filters.dateTo = previousFrom
  }
}

async function loadLogs() {
  const token = ++requestToken
  loading.value = true
  error.value = ''
  try {
    const data = await adminRequest<AdminPage<AdminLogItem>>('/api/admin/logs', {
      query: {
        q: applied.q || undefined,
        action: applied.action || undefined,
        result: applied.result || undefined,
        operator: applied.operator || undefined,
        entityType: applied.entityType || undefined,
        dateFrom: applied.dateFrom || undefined,
        dateTo: applied.dateTo || undefined,
        sort: applied.sort,
        page: applied.page,
        pageSize: 20,
      },
    })
    if (token !== requestToken) return
    const lastPage = Math.max(1, data.totalPages)
    if (applied.page > lastPage) {
      applied.page = lastPage
      await loadLogs()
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
  void loadLogs()
}

function scheduleFilters() {
  if (filterTimer) clearTimeout(filterTimer)
  filterTimer = setTimeout(applyFiltersNow, 240)
}

function changePage(page: number) {
  if (page === applied.page) return
  applied.page = page
  void loadLogs()
}

function removeFilter(key: string) {
  switch (key) {
    case 'q':
      filters.q = ''
      break
    case 'action':
      filters.action = 'ALL'
      break
    case 'result':
      filters.result = 'ALL'
      break
    case 'operator':
      filters.operator = 'ALL'
      break
    case 'entityType':
      filters.entityType = 'ALL'
      break
    case 'date':
      filters.dateFrom = ''
      filters.dateTo = ''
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

watch(filters, scheduleFilters, { deep: true, flush: 'sync' })

onMounted(() => {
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
          操作日志
        </h1>
        <p class="admin-page__hint">
          查看后台登录、内容维护和账号操作记录，不记录密码、会话令牌等敏感内容。
        </p>
      </div>
    </header>

    <div class="admin-filters">
      <div class="admin-filters__row">
        <UInput
          v-model="filters.q"
          icon="i-mdi-magnify"
          placeholder="搜索操作人、摘要或对象"
          size="lg"
          class="admin-filters__search"
          aria-label="搜索操作日志"
        />
        <USelect
          v-model="filters.action"
          :items="actionOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__compact"
          aria-label="操作类型筛选"
        />
        <USelect
          v-model="filters.sort"
          :items="sortOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__sort"
          aria-label="日志排序"
        />
      </div>

      <div class="admin-filters__grid">
        <USelect
          v-model="filters.result"
          :items="resultOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__control"
          aria-label="操作结果筛选"
        />
        <USelect
          v-model="filters.operator"
          :items="operatorOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__control"
          aria-label="操作人筛选"
        />
        <USelect
          v-model="filters.entityType"
          :items="entityTypeOptions"
          value-key="value"
          label-key="label"
          size="lg"
          class="admin-filters__control"
          aria-label="操作对象筛选"
        />
        <div class="admin-filters__dates">
          <UInput
            v-model="filters.dateFrom"
            type="date"
            size="lg"
            aria-label="开始日期"
            @blur="normalizeDateOrder"
          />
          <span>至</span>
          <UInput
            v-model="filters.dateTo"
            type="date"
            size="lg"
            aria-label="结束日期"
            @blur="normalizeDateOrder"
          />
        </div>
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
        正在加载操作日志…
      </div>
      <div v-else-if="!result.items.length" class="admin-empty-state">
        {{ error ? '加载失败，请稍后重试' : '没有找到符合条件的日志' }}
      </div>
      <div
        v-else
        class="admin-table-scroll"
        :class="{ 'is-reloading': loading }"
      >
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
                  {{ item.summary || `${adminEntityLabel(item.entityType)} ${item.entityId ?? ''}` }}
                </span>
                <span class="admin-entity__sub">
                  {{ adminEntityLabel(item.entityType) }}{{ item.entityId ? ` #${item.entityId}` : '' }}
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
      @change="changePage"
    />
  </section>
</template>
