<script setup lang="ts">
defineProps<{
  page: number
  pageSize: number
  total: number
}>()

const emit = defineEmits<{
  change: [page: number]
}>()
</script>

<template>
  <div v-if="total > pageSize" class="admin-pagination">
    <span class="admin-pagination__summary">
      共 {{ total }} 条
    </span>
    <UPagination
      :page="page"
      :total="total"
      :items-per-page="pageSize"
      :sibling-count="1"
      color="neutral"
      active-color="primary"
      variant="ghost"
      active-variant="solid"
      size="md"
      @update:page="emit('change', $event)"
    />
  </div>
</template>

<style scoped>
.admin-pagination {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  padding-top: 16px;
}

.admin-pagination__summary {
  color: #777;
  font-size: 12px;
  font-variant-numeric: tabular-nums;
}

@media (max-width: 560px) {
  .admin-pagination {
    align-items: flex-start;
    flex-direction: column;
  }
}
</style>
