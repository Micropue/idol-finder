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
const subtitle = computed(() => {
  const resource = formatResourceType(props.source.resourceType)
  const region = props.source.region?.trim()
  return [resource, region].filter(Boolean).join(' · ')
})
const accessibleLabel = computed(() => {
  const target = props.mediaTitle ? `《${props.mediaTitle}》` : ''
  return `${theme.value.name}${props.source.resourceType === 'LISTEN' ? '官方音乐搜索' : '官方站内搜索'}${target}（新窗口打开）`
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
    target="_blank"
    rel="noopener noreferrer"
  >
    <span class="platform-button__icon" aria-hidden="true">
      <PlatformIcon :platform-key="theme.key" />
    </span>
    <span class="platform-button__body">
      <span class="platform-button__name">{{ theme.name }}</span>
      <span v-if="!compact" class="platform-button__meta">{{ subtitle }}</span>
    </span>
  </a>
  <div
    v-else
    class="platform-button platform-button--disabled"
    :class="{ 'platform-button--compact': compact }"
    :style="themeStyle"
    aria-disabled="true"
  >
    <span class="platform-button__icon" aria-hidden="true">
      <PlatformIcon :platform-key="theme.key" />
    </span>
    <span class="platform-button__body">
      <span class="platform-button__name">{{ theme.name }}</span>
      <span v-if="!compact" class="platform-button__meta">官方入口暂不可用</span>
    </span>
  </div>
</template>

<style scoped>
.platform-button {
  --platform-color: #a1a1aa;
  --platform-contrast: #09090b;
  position: relative;
  display: flex;
  align-items: center;
  gap: 12px;
  min-width: 0;
  min-height: 58px;
  padding: 10px 15px 10px 11px;
  overflow: hidden;
  border: 1px solid color-mix(in srgb, var(--platform-color) 46%, rgb(255 255 255 / 14%));
  border-radius: 16px;
  outline: none;
  background:
    linear-gradient(
      120deg,
      color-mix(in srgb, var(--platform-color) 16%, rgb(9 11 15 / 90%)) 0%,
      rgb(8 10 14 / 84%) 58%,
      rgb(5 6 8 / 92%) 100%
    );
  box-shadow:
    0 12px 30px rgb(0 0 0 / 28%),
    inset 0 1px 0 rgb(255 255 255 / 10%);
  color: #fff;
  text-decoration: none;
  backdrop-filter: blur(18px) saturate(1.08);
  transition:
    border-color 200ms ease,
    box-shadow 220ms ease,
    transform 220ms cubic-bezier(0.22, 1, 0.36, 1),
    background-color 200ms ease;
}

.platform-button:hover {
  border-color: color-mix(in srgb, var(--platform-color) 76%, #fff 14%);
  box-shadow:
    0 16px 38px color-mix(in srgb, var(--platform-color) 22%, transparent),
    inset 0 1px 0 rgb(255 255 255 / 16%);
  transform: translateY(-2px);
}

.platform-button:focus-visible {
  outline: 2px solid color-mix(in srgb, var(--platform-color) 70%, #fff);
  outline-offset: 3px;
}

.platform-button:active {
  transform: scale(0.985);
}

.platform-button--disabled {
  opacity: 0.58;
  cursor: not-allowed;
}

.platform-button--disabled:hover {
  transform: none;
}

.platform-button__icon {
  display: block;
  flex: none;
  width: 34px;
  height: 34px;
  padding: 0;
  overflow: hidden;
  border: 1px solid rgb(255 255 255 / 14%);
  border-radius: 10px;
  background: rgb(255 255 255 / 94%);
  box-shadow:
    0 7px 18px color-mix(in srgb, var(--platform-color) 28%, transparent),
    0 1px 0 rgb(255 255 255 / 16%) inset;
  color: var(--platform-contrast);
  transition:
    transform 220ms cubic-bezier(0.22, 1, 0.36, 1),
    box-shadow 220ms ease;
}

.platform-button:hover .platform-button__icon {
  box-shadow:
    0 9px 22px color-mix(in srgb, var(--platform-color) 36%, transparent),
    0 1px 0 rgb(255 255 255 / 20%) inset;
  transform: scale(1.04);
}

.platform-button__body {
  display: flex;
  flex: 1;
  flex-direction: column;
  gap: 3px;
  min-width: 0;
}

.platform-button__name {
  overflow: hidden;
  color: rgb(255 255 255 / 96%);
  font-size: 14px;
  font-weight: 650;
  line-height: 1.2;
  letter-spacing: -0.01em;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.platform-button__meta {
  overflow: hidden;
  color: rgb(236 242 250 / 56%);
  font-size: 10.5px;
  font-weight: 450;
  line-height: 1.35;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.platform-button--compact {
  gap: 9px;
  min-height: 46px;
  padding: 7px 11px 7px 8px;
  border-radius: 14px;
}

.platform-button--compact .platform-button__icon {
  width: 30px;
  height: 30px;
  border-radius: 9px;
}

.platform-button--compact .platform-button__name {
  font-size: 13px;
}

@media (prefers-reduced-motion: reduce) {
  .platform-button {
    transition: none;
  }

  .platform-button:hover,
  .platform-button:active {
    transform: none;
  }

  .platform-button__icon,
  .platform-button:hover .platform-button__icon {
    transition: none;
    transform: none;
  }
}
</style>
