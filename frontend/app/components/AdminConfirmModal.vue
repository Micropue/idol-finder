<script setup lang="ts">
const props = withDefaults(defineProps<{
  title: string
  message: string
  confirmLabel?: string
  loading?: boolean
  danger?: boolean
}>(), {
  confirmLabel: '确认',
  loading: false,
  danger: false,
})

const emit = defineEmits<{
  confirm: []
}>()

const open = defineModel<boolean>('open', { required: true })

function confirm() {
  if (!props.loading) emit('confirm')
}
</script>

<template>
  <UModal
    v-model:open="open"
    :title="title"
    :dismissible="!loading"
    :ui="{
      overlay: 'bg-black/80',
      content: 'w-[calc(100%-2rem)] max-w-md rounded-xl border border-[#272727] bg-[#070707]',
      header: 'border-b border-[#1b1b1b]',
      body: 'py-5',
      footer: 'border-t border-[#1b1b1b]',
    }"
  >
    <template #body>
      <p class="confirm-message">
        {{ message }}
      </p>
    </template>
    <template #footer>
      <div class="confirm-footer">
        <UButton
          label="取消"
          color="neutral"
          variant="ghost"
          size="lg"
          :disabled="loading"
          @click="open = false"
        />
        <UButton
          :label="confirmLabel"
          :color="danger ? 'error' : 'primary'"
          variant="solid"
          size="lg"
          :loading="loading"
          @click="confirm"
        />
      </div>
    </template>
  </UModal>
</template>

<style scoped>
.confirm-message {
  margin: 0;
  color: #b7b7b7;
  font-size: 13px;
  line-height: 1.75;
  overflow-wrap: anywhere;
}

.confirm-footer {
  display: flex;
  width: 100%;
  justify-content: flex-end;
  gap: 8px;
}
</style>
