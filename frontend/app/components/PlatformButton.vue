<script setup lang="ts">
import type { CSSProperties } from 'vue'
import type { ViewingSource } from '~/types/catalog'
import { formatResourceType } from '~/utils/media'
import { platformTheme, safePlatformUrl } from '~/utils/platforms'

const props = defineProps<{
  source: ViewingSource
  mediaTitle?: string
  compact?: boolean
}>()

const href = computed(() => safePlatformUrl(props.source))
const theme = computed(() => platformTheme(props.source.platformKey))
const themeStyle = computed<CSSProperties>(() => ({
  '--platform-color': theme.value.color,
  '--platform-contrast': theme.value.contrast,
} as CSSProperties))
const accessibleLabel = computed(() => {
  const target = props.mediaTitle ? `《${props.mediaTitle}》` : ''
  const action = formatResourceType(props.source.resourceType)
  return `${theme.value.name}${action}${target}（新窗口打开）`
})
</script>

<template>
  <a
    v-if="href"
    :href="href"
    class="platform-button"
    :class="{ 'platform-button--compact': compact }"
    :style="themeStyle"
    :aria-label="accessibleLabel"
    :title="accessibleLabel"
    target="_blank"
    rel="noopener noreferrer"
  >
    <span class="platform-button__icon" aria-hidden="true">
      <PlatformIcon :platform-key="theme.key" />
    </span>
  </a>
  <div
    v-else
    class="platform-button platform-button--disabled"
    :class="{ 'platform-button--compact': compact }"
    :style="themeStyle"
    :aria-label="accessibleLabel"
    :title="accessibleLabel"
    role="img"
    aria-disabled="true"
  >
    <span class="platform-button__icon" aria-hidden="true">
      <PlatformIcon :platform-key="theme.key" />
    </span>
  </div>
</template>

<style scoped>
.platform-button {
  --platform-color: #a1a1aa;
  --platform-contrast: #09090b;
  display: inline-grid;
  place-items: center;
  flex: none;
  width: 42px;
  height: 42px;
  min-width: 0;
  padding: 0;
  border: 0;
  border-radius: 12px;
  outline: none;
  background: transparent;
  color: #fff;
  text-decoration: none;
  transition:
    transform 220ms cubic-bezier(0.22, 1, 0.36, 1),
    filter 200ms ease;
}

.platform-button:hover {
  filter: brightness(1.09);
  transform: translateY(-2px) scale(1.06);
}

.platform-button:focus-visible {
  outline: 2px solid color-mix(in srgb, var(--platform-color) 66%, #fff);
  outline-offset: 4px;
}

.platform-button:active {
  transform: translateY(0) scale(0.94);
}

.platform-button--disabled {
  opacity: 0.48;
  cursor: not-allowed;
  filter: grayscale(0.25);
}

.platform-button--disabled:hover {
  filter: grayscale(0.25);
  transform: none;
}

.platform-button__icon {
  display: block;
  width: 100%;
  height: 100%;
  overflow: hidden;
  border-radius: 12px;
  filter: drop-shadow(0 5px 12px color-mix(in srgb, var(--platform-color) 22%, rgb(0 0 0 / 38%)));
  transition: filter 200ms ease;
}

.platform-button--compact {
  width: 38px;
  height: 38px;
  border-radius: 11px;
}

.platform-button--compact .platform-button__icon {
  border-radius: 11px;
}

@media (prefers-reduced-motion: reduce) {
  .platform-button,
  .platform-button__icon {
    transition: none;
  }

  .platform-button:hover,
  .platform-button:active {
    transform: none;
  }
}
</style>
