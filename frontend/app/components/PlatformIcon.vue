<script setup lang="ts">
import { platformIconSrc } from '~/utils/platforms'

const props = defineProps<{
  platformKey?: string | null
}>()

const src = computed(() => platformIconSrc(props.platformKey))
</script>

<template>
  <span
    class="platform-icon"
    :class="{ 'platform-icon--fallback': !src }"
  >
    <img
      v-if="src"
      :src="src"
      alt=""
      aria-hidden="true"
      class="platform-icon__image"
      width="34"
      height="34"
      decoding="async"
    >
    <UIcon
      v-else
      name="i-mdi-play-circle-outline"
      aria-hidden="true"
    />
  </span>
</template>

<style scoped>
.platform-icon {
  display: block;
  width: 100%;
  height: 100%;
  overflow: hidden;
  border-radius: inherit;
}

.platform-icon__image {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.platform-icon--fallback {
  display: grid;
  place-items: center;
  color: var(--platform-contrast, #09090b);
  font-size: 22px;
}
</style>
