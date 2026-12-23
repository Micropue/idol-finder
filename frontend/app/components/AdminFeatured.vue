<script setup lang="ts">
import type {
  AdminFeaturedItem,
  AdminFeaturedResponse,
  AdminRemoteOption,
} from '~/types/admin'
import { adminErrorMessage, useAdminAuth } from '~/composables/useAdminAuth'
import { safeImageUrl } from '~/utils/media'

const emit = defineEmits<{
  changed: []
}>()

const toast = useToast()
const { adminRequest } = useAdminAuth()

const savedIds = ref<number[]>([])
const slots = ref<(number | null)[]>([null, null, null, null, null])
const movieCache = reactive<Record<number, AdminRemoteOption>>({})
const loading = ref(true)
const saving = ref(false)
const error = ref('')

const savedSignature = computed(() => savedIds.value.join('|'))
const dirty = computed(() =>
  savedSignature.value !== slots.value.map(id => id ?? '').join('|'),
)

function rememberOption(option: AdminRemoteOption | null) {
  if (!option || option.value <= 0) return
  movieCache[option.value] = option
}

function selectedOptionsFor(id: number | null): AdminRemoteOption[] {
  if (!id) return []
  const option = movieCache[id]
  return option ? [option] : []
}

function modelLabelFor(id: number | null): string | undefined {
  if (!id) return undefined
  return movieCache[id]?.label ?? `电影 #${id}`
}

function titleFor(id: number | null): string {
  return id ? movieCache[id]?.label ?? `电影 #${id}` : '尚未选择电影'
}

function posterFor(id: number | null): string {
  return id ? safeImageUrl(movieCache[id]?.posterUrl ?? '') : ''
}

function applyServerItems(items: AdminFeaturedItem[]) {
  const ordered = [...items].sort((a, b) => a.sortOrder - b.sortOrder)
  for (const item of ordered) {
    rememberOption({
      value: item.movieId,
      label: item.title,
      posterUrl: item.posterUrl,
      backdropUrl: item.backdropUrl,
      hasBackdrop: Boolean(item.backdropUrl?.trim()),
      mediaType: 'MOVIE',
    })
  }
  savedIds.value = ordered.map(item => item.movieId)
  slots.value = Array.from({ length: 5 }, (_, index) => ordered[index]?.movieId ?? null)
}

async function loadFeatured() {
  loading.value = true
  error.value = ''
  try {
    const response = await adminRequest<AdminFeaturedResponse>('/api/admin/home/featured')
    applyServerItems(response.items)
  } catch (cause) {
    error.value = adminErrorMessage(cause)
  } finally {
    loading.value = false
  }
}

function setSlot(index: number, rawValue: number | number[] | null) {
  const raw = Array.isArray(rawValue) ? rawValue[0] : rawValue
  const id = Number(raw) || null
  if (id !== null) {
    const existingIndex = slots.value.findIndex((value, currentIndex) =>
      currentIndex !== index && value === id,
    )
    if (existingIndex >= 0) {
      slots.value[existingIndex] = slots.value[index] ?? null
    }
  }
  slots.value[index] = id
}

function clearSlot(index: number) {
  slots.value[index] = null
}

function moveSlot(index: number, offset: number) {
  const target = index + offset
  if (target < 0 || target >= slots.value.length) return
  const next = [...slots.value]
  const current = next[index]
  next[index] = next[target] ?? null
  next[target] = current ?? null
  slots.value = next
}

function resetSlots() {
  slots.value = Array.from(
    { length: 5 },
    (_, index) => savedIds.value[index] ?? null,
  )
}

async function saveFeatured() {
  if (saving.value || loading.value) return
  if (slots.value.some(id => id === null)) {
    toast.add({
      title: '请为 5 个轮播位置全部选择电影',
      color: 'warning',
    })
    return
  }
  const ids = slots.value as number[]
  if (new Set(ids).size !== 5) {
    toast.add({
      title: '同一部电影不能重复出现在轮播中',
      color: 'warning',
    })
    return
  }
  const ineligible = ids.find(id => movieCache[id]?.hasBackdrop !== true)
  if (ineligible) {
    toast.add({
      title: '所选电影缺少横版背景图或已失效',
      description: '请重新选择拥有横版背景图的在线电影。',
      color: 'warning',
    })
    return
  }

  saving.value = true
  try {
    const response = await adminRequest<AdminFeaturedResponse>('/api/admin/home/featured', {
      method: 'PUT',
      body: { movieIds: ids },
    })
    applyServerItems(response.items)
    toast.add({ title: '首页轮播顺序已更新', color: 'success' })
    emit('changed')
  } catch (cause) {
    toast.add({
      title: '保存失败',
      description: adminErrorMessage(cause),
      color: 'error',
    })
  } finally {
    saving.value = false
  }
}

onMounted(() => {
  void loadFeatured()
})
</script>

<template>
  <section class="admin-page">
    <header class="admin-page__head">
      <div class="admin-page__title-block">
        <h1 class="admin-page__title">
          首页轮播
        </h1>
        <p class="admin-page__hint">
          按顺序对应首页背景轮播第 1 至第 5 部，仅可选择拥有横版背景图的在线电影。
        </p>
      </div>
      <div class="admin-page__actions">
        <UButton
          label="恢复已保存顺序"
          color="neutral"
          variant="outline"
          size="lg"
          :disabled="!dirty || saving"
          @click="resetSlots"
        />
        <UButton
          label="保存轮播"
          icon="i-mdi-check"
          color="primary"
          variant="solid"
          size="lg"
          :loading="saving"
          :disabled="loading || !dirty"
          @click="saveFeatured"
        />
      </div>
    </header>

    <p v-if="error" class="admin-feedback" role="alert">
      {{ error }}
    </p>

    <div v-if="loading" class="admin-table-card">
      <div class="admin-skeleton">
        正在加载首页轮播配置…
      </div>
    </div>

    <div v-else class="featured-grid">
      <article
        v-for="(movieId, index) in slots"
        :key="index"
        class="featured-card"
        :class="{ 'is-empty': !movieId }"
      >
        <div class="featured-card__preview">
          <img
            v-if="movieId && posterFor(movieId)"
            :src="posterFor(movieId)"
            :alt="titleFor(movieId)"
            loading="lazy"
          >
          <span v-else class="featured-card__placeholder">
            {{ movieId ? '无竖版海报' : '待选择' }}
          </span>
          <span class="featured-card__order">{{ index + 1 }}</span>
        </div>

        <div class="featured-card__body">
          <span class="featured-card__label">
            第 {{ index + 1 }} 位
          </span>
          <AdminRemoteSelect
            :model-value="movieId"
            kind="movie"
            :model-label="modelLabelFor(movieId)"
            :selected-options="selectedOptionsFor(movieId)"
            placeholder="搜索并选择电影"
            input-label="轮播电影"
            class="w-full"
            @update:model-value="setSlot(index, $event)"
            @select-option="rememberOption"
          />
          <h2 class="featured-card__title">
            {{ titleFor(movieId) }}
          </h2>
          <p class="featured-card__meta">
            {{ movieId ? `电影 · ID ${movieId}` : '尚未选择电影' }}
          </p>

          <div class="featured-card__actions">
            <UButton
              icon="i-mdi-arrow-up"
              color="neutral"
              variant="ghost"
              size="md"
              :disabled="index === 0"
              aria-label="上移一位"
              @click="moveSlot(index, -1)"
            />
            <UButton
              icon="i-mdi-arrow-down"
              color="neutral"
              variant="ghost"
              size="md"
              :disabled="index === 4"
              aria-label="下移一位"
              @click="moveSlot(index, 1)"
            />
            <UButton
              icon="i-mdi-close"
              label="清空"
              color="neutral"
              variant="ghost"
              size="md"
              :disabled="!movieId"
              @click="clearSlot(index)"
            />
          </div>
        </div>
      </article>
    </div>

    <div v-if="!loading" class="featured-note">
      <span>电影选项按关键词分页加载</span>
      <strong>每页 30 部</strong>
      <span>· 每次仅允许 5 部不重复电影</span>
    </div>
  </section>
</template>

<style scoped>
.featured-grid {
  display: grid;
  grid-template-columns: repeat(5, minmax(0, 1fr));
  gap: 12px;
}

.featured-card {
  display: flex;
  min-width: 0;
  flex-direction: column;
  overflow: hidden;
  border: 1px solid #222;
  border-radius: 13px;
  background: #080808;
}

.featured-card.is-empty {
  border-style: dashed;
}

.featured-card__preview {
  position: relative;
  display: grid;
  aspect-ratio: 4 / 3;
  place-items: center;
  overflow: hidden;
  border-bottom: 1px solid #1b1b1b;
  background: #050505;
}

.featured-card__preview img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center 22%;
  opacity: 0.86;
}

.featured-card__placeholder {
  color: #5c5c5c;
  font-size: 11px;
}

.featured-card__order {
  position: absolute;
  top: 10px;
  left: 10px;
  display: grid;
  width: 25px;
  height: 25px;
  place-items: center;
  border: 1px solid rgb(255 255 255 / 22%);
  border-radius: 999px;
  background: rgb(0 0 0 / 72%);
  color: #fff;
  font-size: 11px;
  font-weight: 600;
  font-variant-numeric: tabular-nums;
}

.featured-card__body {
  display: flex;
  flex: 1;
  flex-direction: column;
  gap: 9px;
  padding: 13px;
}

.featured-card__label {
  color: #777;
  font-size: 10px;
}

.featured-card__title {
  margin: 2px 0 0;
  overflow: hidden;
  color: #f4f4f4;
  font-size: 13px;
  font-weight: 600;
  line-height: 1.45;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.featured-card__meta {
  margin: 0;
  color: #747474;
  font-size: 11px;
  font-variant-numeric: tabular-nums;
}

.featured-card__actions {
  display: flex;
  align-items: center;
  gap: 4px;
  margin-top: auto;
  padding-top: 8px;
  border-top: 1px solid #171717;
}

.featured-note {
  display: flex;
  align-items: center;
  gap: 6px;
  color: #747474;
  font-size: 11px;
}

.featured-note strong {
  color: #b6b6b6;
  font-weight: 550;
}

@media (max-width: 1280px) {
  .featured-grid {
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }
}

@media (max-width: 820px) {
  .featured-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}

@media (max-width: 520px) {
  .featured-grid {
    grid-template-columns: 1fr;
  }
}
</style>
