<script setup lang="ts">
import type { AdminFilterChip } from '~/types/admin'

withDefaults(defineProps<{
  total: number
  chips: AdminFilterChip[]
  loading?: boolean
}>(), {
  loading: false,
})

const emit = defineEmits<{
  remove: [key: string]
  clear: []
}>()
</script>

<template>
  <div class="admin-filter-summary">
    <span class="admin-filter-summary__meta">
      <template v-if="loading">
        正在筛选…
      </template>
      <template v-else>
        共 <strong>{{ total }}</strong> 条结果
      </template>
    </span>

    <div v-if="chips.length" class="admin-filter-summary__chips">
      <button
        v-for="chip in chips"
        :key="chip.key"
        type="button"
        class="admin-filter-chip"
        :aria-label="`移除筛选：${chip.label}`"
        @click="emit('remove', chip.key)"
      >
        <span>{{ chip.label }}</span>
        <UIcon name="i-mdi-close" class="admin-filter-chip__icon" />
      </button>
      <button
        type="button"
        class="admin-filter-summary__clear"
        @click="emit('clear')"
      >
        清空筛选
      </button>
    </div>
  </div>
</template>
