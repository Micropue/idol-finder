<script setup lang="ts">
import type { NuxtError } from '#app'

const props = defineProps<{
  error: NuxtError
}>()

const statusCode = computed(() => props.error?.statusCode ?? 404)

useSeoMeta({
  title: `${statusCode.value}`,
  robots: 'noindex',
})
</script>

<template>
  <main class="error-page">
    <h1 class="error-page__code">
      {{ statusCode }}
    </h1>
  </main>
</template>

<style scoped>
.error-page {
  display: grid;
  min-height: 100vh;
  place-items: center;
  background: #000;
  color: #fff;
}

.error-page__code {
  margin: 0;
  color: rgb(255 255 255 / 94%);
  font-family: var(--font-display), var(--font-sans);
  font-size: clamp(68px, 12vw, 144px);
  font-variation-settings: "wght" 720;
  font-weight: 720;
  font-variant-numeric: tabular-nums;
  line-height: 0.9;
  letter-spacing: -0.065em;
}
</style>
