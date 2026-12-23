<script setup lang="ts">
import type {
  AdminAliasType,
  AdminCastMember,
  AdminMediaType,
  AdminMeta,
  AdminRating,
  AdminRemoteOption,
  AdminViewingSource,
  AdminWork,
  AdminWorkInput,
} from '~/types/admin'
import { adminErrorMessage, useAdminAuth } from '~/composables/useAdminAuth'
import {
  ADMIN_ALIAS_LABELS,
  ADMIN_MEDIA_LABELS,
  ADMIN_RESOURCE_LABELS,
  nullableText,
} from '~/utils/admin'
import { safeImageUrl } from '~/utils/media'

interface AliasDraft {
  alias: string
  aliasType: AdminAliasType
}

interface CastDraft {
  actorId: number | null
  actorName?: string
  characterId: number | null
  characterName?: string | null
  billingOrder: number
  isRepresentative: boolean
}

interface RatingDraft {
  sourceName: string
  score: number | null
  maxScore: number | null
  ratingCount: number | null
  sourceUrl: string
  authorizationNote: string
}

interface WorkDraft {
  title: string
  originalTitle: string
  mediaType: AdminMediaType
  posterUrl: string
  backdropUrl: string
  logoUrl: string
  synopsis: string
  releaseDate: string
  countryRegion: string
  language: string
  runtimeMinutes: number | null
  durationSeconds: number | null
  albumName: string
  directors: string[]
  writers: string[]
  productionCompanies: string[]
  genreIds: number[]
  aliases: AliasDraft[]
  viewingSources: AdminViewingSource[]
  ratings: RatingDraft[]
  cast: CastDraft[]
}

const props = defineProps<{
  workId: number | null
  meta: AdminMeta
}>()

const open = defineModel<boolean>('open', { required: true })
const emit = defineEmits<{
  saved: [work: AdminWork]
}>()

const toast = useToast()
const { adminRequest } = useAdminAuth()

function createEmptyDraft(): WorkDraft {
  return {
    title: '',
    originalTitle: '',
    mediaType: 'MOVIE',
    posterUrl: '',
    backdropUrl: '',
    logoUrl: '',
    synopsis: '',
    releaseDate: '',
    countryRegion: '',
    language: '',
    runtimeMinutes: null,
    durationSeconds: null,
    albumName: '',
    directors: [],
    writers: [],
    productionCompanies: [],
    genreIds: [],
    aliases: [],
    viewingSources: [],
    ratings: [],
    cast: [],
  }
}

function toDraft(work: AdminWork): WorkDraft {
  return {
    title: work.title,
    originalTitle: work.originalTitle ?? '',
    mediaType: work.mediaType,
    posterUrl: work.posterUrl ?? '',
    backdropUrl: work.backdropUrl ?? '',
    logoUrl: work.logoUrl ?? '',
    synopsis: work.synopsis ?? '',
    releaseDate: work.releaseDate ?? '',
    countryRegion: work.countryRegion ?? '',
    language: work.language ?? '',
    runtimeMinutes: work.runtimeMinutes,
    durationSeconds: work.durationSeconds,
    albumName: work.albumName ?? '',
    directors: [...work.directors],
    writers: [...work.writers],
    productionCompanies: [...work.productionCompanies],
    genreIds: [...work.genreIds],
    aliases: work.aliases.map(alias => ({ ...alias })),
    viewingSources: work.viewingSources.map(source => ({ ...source })),
    ratings: work.ratings.map(rating => ({
      sourceName: rating.sourceName,
      score: rating.score,
      maxScore: rating.maxScore,
      ratingCount: rating.ratingCount,
      sourceUrl: rating.sourceUrl ?? '',
      authorizationNote: rating.authorizationNote ?? '',
    })),
    cast: work.cast.map(member => ({
      actorId: member.actorId,
      actorName: member.actorName,
      characterId: member.characterId,
      characterName: member.characterName ?? null,
      billingOrder: member.billingOrder,
      isRepresentative: member.isRepresentative,
    })),
  }
}

const form = ref<WorkDraft>(createEmptyDraft())
const loadingDetail = ref(false)
const saving = ref(false)
let loadToken = 0

const mediaTypeItems = computed(() =>
  props.meta.mediaTypes.map(value => ({
    value,
    label: ADMIN_MEDIA_LABELS[value] ?? value,
  })),
)

const aliasTypeItems = computed(() =>
  props.meta.aliasTypes.map(value => ({
    value,
    label: ADMIN_ALIAS_LABELS[value] ?? value,
  })),
)

const resourceTypeItems = computed(() =>
  props.meta.resourceTypes.map(value => ({
    value,
    label: ADMIN_RESOURCE_LABELS[value] ?? value,
  })),
)

const selectedGenreOptions = computed<AdminRemoteOption[]>(() => {
  const byId = new Map(props.meta.genres.map(genre => [genre.id, genre.name]))
  return form.value.genreIds
    .map(id => {
      const name = byId.get(id)
      return name ? { value: id, label: name } : null
    })
    .filter((option): option is AdminRemoteOption => option !== null)
})

const providerItems = computed(() =>
  props.meta.providers.map(provider => ({
    value: provider.key,
    label: provider.name,
  })),
)

const previews = computed(() => [
  { label: '竖版海报', url: safeImageUrl(form.value.posterUrl) },
  { label: '横版背景', url: safeImageUrl(form.value.backdropUrl) },
  { label: '作品 Logo', url: safeImageUrl(form.value.logoUrl) },
])

function providerForKey(key: string) {
  return props.meta.providers.find(provider => provider.key === key)
}

function addAlias() {
  form.value.aliases.push({ alias: '', aliasType: 'ALIAS' })
}

function addCast() {
  form.value.cast.push({
    actorId: null,
    characterId: null,
    billingOrder: form.value.cast.length,
    isRepresentative: false,
  })
}

function optionId(value: unknown, allowZero = false): number | null {
  const raw = Array.isArray(value) ? value[0] : value
  const numeric = Number(raw)
  if (!Number.isFinite(numeric)) return null
  if (numeric === 0 && allowZero) return 0
  return numeric > 0 ? numeric : null
}

function updateGenres(value: number | number[] | null) {
  form.value.genreIds = Array.isArray(value)
    ? value.map(Number).filter(id => Number.isFinite(id) && id > 0)
    : []
}

function updateCastActor(member: CastDraft, value: number | number[] | null) {
  member.actorId = optionId(value)
  if (member.actorId === null) member.actorName = undefined
}

function handleCastActorOption(member: CastDraft, option: AdminRemoteOption | null) {
  member.actorName = option?.label
}

function updateCastCharacter(member: CastDraft, value: number | number[] | null) {
  const id = optionId(value, true)
  member.characterId = id && id > 0 ? id : null
  if (member.characterId === null) member.characterName = null
}

function handleCastCharacterOption(member: CastDraft, option: AdminRemoteOption | null) {
  member.characterName = option?.value === 0 ? null : option?.label ?? null
}

function addSource() {
  const first = props.meta.providers[0]
  const isMusic = form.value.mediaType === 'MUSIC'
  form.value.viewingSources.push({
    platformCode: first?.key ?? 'IQIYI',
    watchUrl: '',
    resourceType: isMusic ? 'LISTEN' : 'SEARCH',
    region: isMusic ? '中国大陆' : '中国大陆',
  })
}

function addRating() {
  form.value.ratings.push({
    sourceName: '',
    score: null,
    maxScore: 10,
    ratingCount: null,
    sourceUrl: '',
    authorizationNote: '',
  })
}

function handleProviderChange(source: AdminViewingSource, rawValue: unknown) {
  const key = String(rawValue ?? '')
  const provider = providerForKey(key)
  if (!provider) return
  if (!source.region) {
    source.region = provider.key === 'ATLANTIC' ? '全球' : '中国大陆'
  }
  if (!source.resourceType) {
    source.resourceType = provider.key === 'QQ_MUSIC' || provider.key === 'NETEASE_MUSIC'
      ? 'LISTEN'
      : 'SEARCH'
  }
}

function toPayload(): AdminWorkInput {
  const draft = form.value
  return {
    title: draft.title.trim(),
    originalTitle: nullableText(draft.originalTitle),
    mediaType: draft.mediaType,
    posterUrl: nullableText(draft.posterUrl),
    backdropUrl: nullableText(draft.backdropUrl),
    logoUrl: nullableText(draft.logoUrl),
    synopsis: nullableText(draft.synopsis),
    releaseDate: nullableText(draft.releaseDate),
    countryRegion: nullableText(draft.countryRegion),
    language: nullableText(draft.language),
    runtimeMinutes: draft.runtimeMinutes,
    durationSeconds: draft.durationSeconds,
    albumName: nullableText(draft.albumName),
    directors: draft.directors.map(item => item.trim()).filter(Boolean),
    writers: draft.writers.map(item => item.trim()).filter(Boolean),
    productionCompanies: draft.productionCompanies.map(item => item.trim()).filter(Boolean),
    genreIds: [...new Set(draft.genreIds)],
    aliases: draft.aliases
      .map(alias => ({
        alias: alias.alias.trim(),
        aliasType: alias.aliasType,
      }))
      .filter(alias => alias.alias),
    viewingSources: draft.viewingSources.map(source => ({
      platformCode: source.platformCode,
      watchUrl: source.watchUrl.trim(),
      resourceType: source.resourceType,
      region: source.region.trim(),
    })),
    ratings: draft.ratings.map(rating => ({
      sourceName: rating.sourceName.trim(),
      score: Number(rating.score ?? 0),
      maxScore: Number(rating.maxScore ?? 10),
      ratingCount: rating.ratingCount,
      sourceUrl: nullableText(rating.sourceUrl),
      authorizationNote: nullableText(rating.authorizationNote),
    })),
    cast: draft.cast.map((member, index) => ({
      actorId: Number(member.actorId ?? 0),
      characterId: member.characterId && member.characterId > 0 ? member.characterId : null,
      billingOrder: Number(member.billingOrder ?? index),
      isRepresentative: member.isRepresentative,
    })),
  }
}

function validatePayload(payload: AdminWorkInput): string | null {
  if (!payload.title) return '请输入作品名称'
  if (payload.title.length > 255) return '作品名称不能超过 255 个字符'
  if (payload.originalTitle && payload.originalTitle.length > 255) return '原名不能超过 255 个字符'
  if (payload.releaseDate && !/^\d{4}-\d{2}-\d{2}$/.test(payload.releaseDate)) {
    return '日期格式无效'
  }
  if (payload.mediaType === 'MUSIC') {
    if (payload.durationSeconds != null && payload.durationSeconds <= 0) return '歌曲时长必须大于 0'
  } else if (payload.runtimeMinutes != null && payload.runtimeMinutes <= 0) {
    return '片长必须大于 0'
  }
  if (payload.aliases.some(alias => !alias.alias)) return '别名内容不能为空'
  if (payload.viewingSources.some(source => !source.watchUrl || !source.region)) {
    return '请补全观看渠道的链接和地区'
  }
  if (payload.ratings.some(rating =>
    !rating.sourceName || rating.maxScore <= 0 || rating.score < 0 || rating.score > rating.maxScore,
  )) {
    return '请检查评分来源、分数和满分'
  }
  if (payload.cast.some(member => !member.actorId || member.actorId <= 0)) {
    return '演职员条目必须选择演员'
  }
  const actorIds = payload.cast.map(member => member.actorId)
  if (new Set(actorIds).size !== actorIds.length) return '同一演员不能重复添加到阵容中'
  return null
}

async function loadDetail() {
  const id = props.workId
  if (!id) {
    form.value = createEmptyDraft()
    loadingDetail.value = false
    return
  }

  const token = ++loadToken
  loadingDetail.value = true
  try {
    const detail = await adminRequest<AdminWork>(`/api/admin/works/${id}`)
    if (token !== loadToken) return
    form.value = toDraft(detail)
  } catch (error) {
    if (token !== loadToken) return
    toast.add({
      title: '加载作品失败',
      description: adminErrorMessage(error),
      color: 'error',
    })
    open.value = false
  } finally {
    if (token === loadToken) loadingDetail.value = false
  }
}

async function save() {
  if (saving.value || loadingDetail.value) return
  const payload = toPayload()
  const validationError = validatePayload(payload)
  if (validationError) {
    toast.add({ title: '无法保存', description: validationError, color: 'error' })
    return
  }

  saving.value = true
  try {
    const saved = props.workId
      ? await adminRequest<AdminWork>(`/api/admin/works/${props.workId}`, {
          method: 'PUT',
          body: payload,
        })
      : await adminRequest<AdminWork>('/api/admin/works', {
          method: 'POST',
          body: payload,
        })
    toast.add({
      title: props.workId ? '作品已更新' : '作品已创建',
      color: 'success',
    })
    emit('saved', saved)
    open.value = false
  } catch (error) {
    toast.add({
      title: '保存失败',
      description: adminErrorMessage(error),
      color: 'error',
    })
  } finally {
    saving.value = false
  }
}

watch(
  [open, () => props.workId],
  ([isOpen]) => {
    if (isOpen) void loadDetail()
  },
)
</script>

<template>
  <USlideover
    v-model:open="open"
    :title="workId ? '编辑作品' : '新建作品'"
    :ui="{
      overlay: 'bg-black/80',
      content: 'w-full sm:max-w-[920px] bg-[#070707]',
    }"
  >
    <template #body>
      <div v-if="loadingDetail" class="editor-loading">
        正在加载作品资料…
      </div>

      <form v-else class="work-form" @submit.prevent="save">
        <section class="form-section">
          <h3>基础信息</h3>
          <div class="form-grid form-grid--two">
            <UFormField label="作品名称" name="title" required class="span-2">
              <UInput
                v-model="form.title"
                name="title"
                maxlength="255"
                placeholder="输入作品名称"
                class="w-full"
              />
            </UFormField>
            <UFormField label="原名或外文名" name="originalTitle">
              <UInput
                v-model="form.originalTitle"
                name="originalTitle"
                maxlength="255"
                placeholder="输入原名或外文名"
                class="w-full"
              />
            </UFormField>
            <UFormField label="作品类型" name="mediaType" required>
              <USelect
                v-model="form.mediaType"
                :items="mediaTypeItems"
                value-key="value"
                label-key="label"
                class="w-full"
              />
            </UFormField>
            <UFormField label="上映或发行日期" name="releaseDate">
              <UInput
                v-model="form.releaseDate"
                name="releaseDate"
                type="date"
                class="w-full"
              />
            </UFormField>
            <UFormField label="国家或地区" name="countryRegion">
              <UInput
                v-model="form.countryRegion"
                name="countryRegion"
                maxlength="255"
                placeholder="多个值以顿号分隔"
                class="w-full"
              />
            </UFormField>
            <UFormField label="语言" name="language">
              <UInput
                v-model="form.language"
                name="language"
                maxlength="255"
                placeholder="多个值以顿号分隔"
                class="w-full"
              />
            </UFormField>
          </div>

          <div v-if="form.mediaType === 'MUSIC'" class="form-grid form-grid--two">
            <UFormField label="专辑或单曲名称" name="albumName">
              <UInput
                v-model="form.albumName"
                name="albumName"
                maxlength="255"
                placeholder="输入专辑名称"
                class="w-full"
              />
            </UFormField>
            <UFormField label="歌曲时长（秒）" name="durationSeconds">
              <UInputNumber
                v-model="form.durationSeconds"
                :min="1"
                :max="360000"
                :step="1"
                placeholder="例如 235"
                class="w-full"
              />
            </UFormField>
          </div>
          <div v-else class="form-grid form-grid--two">
            <UFormField label="片长或单集时长（分钟）" name="runtimeMinutes">
              <UInputNumber
                v-model="form.runtimeMinutes"
                :min="1"
                :max="10000"
                :step="1"
                placeholder="例如 120"
                class="w-full"
              />
            </UFormField>
          </div>

          <div class="form-grid form-grid--three">
            <UFormField label="导演" name="directors">
              <UInputTags
                v-model="form.directors"
                :max="100"
                :max-length="120"
                placeholder="输入后按回车添加"
                class="w-full"
              />
            </UFormField>
            <UFormField label="编剧" name="writers">
              <UInputTags
                v-model="form.writers"
                :max="100"
                :max-length="120"
                placeholder="输入后按回车添加"
                class="w-full"
              />
            </UFormField>
            <UFormField label="制片公司" name="productionCompanies">
              <UInputTags
                v-model="form.productionCompanies"
                :max="100"
                :max-length="160"
                placeholder="输入后按回车添加"
                class="w-full"
              />
            </UFormField>
          </div>

          <UFormField label="剧情或歌曲简介" name="synopsis">
            <UTextarea
              v-model="form.synopsis"
              name="synopsis"
              :rows="5"
              maxlength="10000"
              placeholder="输入简介"
              class="w-full"
            />
          </UFormField>
        </section>

        <section class="form-section">
          <h3>图片资源</h3>
          <div class="form-grid form-grid--three">
            <UFormField label="竖版海报地址" name="posterUrl">
              <UInput
                v-model="form.posterUrl"
                name="posterUrl"
                type="url"
                maxlength="2048"
                placeholder="https://…"
                class="w-full"
              />
            </UFormField>
            <UFormField label="横版背景地址" name="backdropUrl">
              <UInput
                v-model="form.backdropUrl"
                name="backdropUrl"
                type="url"
                maxlength="2048"
                placeholder="https://…"
                class="w-full"
              />
            </UFormField>
            <UFormField label="作品 Logo 地址" name="logoUrl">
              <UInput
                v-model="form.logoUrl"
                name="logoUrl"
                type="url"
                maxlength="2048"
                placeholder="https://…"
                class="w-full"
              />
            </UFormField>
          </div>
          <div class="image-previews">
            <div v-for="preview in previews" :key="preview.label" class="image-preview">
              <span>{{ preview.label }}</span>
              <img v-if="preview.url" :src="preview.url" :alt="preview.label">
              <div v-else class="image-preview__empty">
                暂无预览
              </div>
            </div>
          </div>
        </section>

        <section class="form-section">
          <div class="form-section__head">
            <h3>类型与别名</h3>
            <UButton
              label="添加别名"
              icon="i-mdi-plus"
              size="md"
              color="neutral"
              variant="outline"
              @click="addAlias"
            />
          </div>

          <UFormField label="作品类型" name="genreIds">
            <AdminRemoteSelect
              :model-value="form.genreIds"
              kind="genre"
              multiple
              placeholder="搜索并选择类型"
              input-label="作品类型"
              :selected-options="selectedGenreOptions"
              @update:model-value="updateGenres"
            />
          </UFormField>

          <div v-if="form.aliases.length" class="row-list">
            <div v-for="(alias, index) in form.aliases" :key="index" class="inline-row">
              <UInput
                v-model="alias.alias"
                maxlength="255"
                placeholder="别名内容"
                class="flex-1"
              />
              <USelect
                v-model="alias.aliasType"
                :items="aliasTypeItems"
                value-key="value"
                label-key="label"
                class="w-36"
              />
              <UButton
                label="移除"
                color="error"
                variant="ghost"
                size="lg"
                @click="form.aliases.splice(index, 1)"
              />
            </div>
          </div>
        </section>

        <section class="form-section">
          <div class="form-section__head">
            <h3>演职员与角色</h3>
            <UButton
              label="添加演职员"
              icon="i-mdi-plus"
              size="md"
              color="neutral"
              variant="outline"
              @click="addCast"
            />
          </div>
          <p class="form-section__hint">
            角色需先在角色管理中创建，再在此处关联。
          </p>

          <div v-if="form.cast.length" class="row-list">
            <div
              v-for="(member, index) in form.cast"
              :key="index"
              class="cast-row"
            >
              <AdminRemoteSelect
                :model-value="member.actorId"
                kind="actor"
                :model-label="member.actorName"
                :selected-options="member.actorId && member.actorName
                  ? [{ value: member.actorId, label: member.actorName }]
                  : []"
                placeholder="搜索并选择演员"
                input-label="演员"
                class="min-w-0 flex-1"
                @update:model-value="updateCastActor(member, $event)"
                @select-option="handleCastActorOption(member, $event)"
              />
              <AdminRemoteSelect
                :model-value="member.characterId ?? 0"
                kind="character"
                none-label="不关联角色"
                :model-label="member.characterName ?? undefined"
                :selected-options="member.characterId && member.characterName
                  ? [{ value: member.characterId, label: member.characterName }]
                  : []"
                placeholder="搜索并选择角色"
                input-label="角色"
                class="min-w-0 flex-1"
                @update:model-value="updateCastCharacter(member, $event)"
                @select-option="handleCastCharacterOption(member, $event)"
              />
              <UInputNumber
                v-model="member.billingOrder"
                :min="0"
                :max="9999"
                :step="1"
                class="w-32"
                aria-label="阵容排序"
              />
              <label class="switch-label">
                <USwitch v-model="member.isRepresentative" />
                <span>代表作</span>
              </label>
              <UButton
                label="移除"
                color="error"
                variant="ghost"
                size="lg"
                @click="form.cast.splice(index, 1)"
              />
            </div>
          </div>
          <p v-else class="form-empty">
            暂无演职员
          </p>
        </section>

        <section class="form-section">
          <div class="form-section__head">
            <h3>观看与收听渠道</h3>
            <UButton
              label="添加渠道"
              icon="i-mdi-plus"
              size="md"
              color="neutral"
              variant="outline"
              @click="addSource"
            />
          </div>

          <div v-if="form.viewingSources.length" class="row-list">
            <div
              v-for="(source, index) in form.viewingSources"
              :key="index"
              class="source-editor"
            >
              <div class="source-editor__top">
                <USelect
                  v-model="source.platformCode"
                  :items="providerItems"
                  value-key="value"
                  label-key="label"
                  class="w-40"
                  @update:model-value="handleProviderChange(source, $event)"
                />
                <span class="provider-name">
                  {{ providerForKey(source.platformCode)?.name ?? '未知平台' }}
                </span>
                <span class="provider-hosts">
                  允许域名：{{ providerForKey(source.platformCode)?.hosts.join('、') }}
                </span>
                <UButton
                  label="移除"
                  color="error"
                  variant="ghost"
                  size="lg"
                  class="ml-auto"
                  @click="form.viewingSources.splice(index, 1)"
                />
              </div>
              <div class="source-editor__bottom">
                <UInput
                  v-model="source.watchUrl"
                  type="url"
                  maxlength="2048"
                  placeholder="输入平台官方 HTTPS 链接"
                  class="min-w-0 flex-1"
                />
                <USelect
                  v-model="source.resourceType"
                  :items="resourceTypeItems"
                  value-key="value"
                  label-key="label"
                  class="w-44"
                />
                <UInput
                  v-model="source.region"
                  maxlength="100"
                  placeholder="适用地区"
                  class="w-36"
                />
              </div>
            </div>
          </div>
          <p v-else class="form-empty">
            暂无观看渠道
          </p>
        </section>

        <section class="form-section">
          <div class="form-section__head">
            <h3>评分</h3>
            <UButton
              label="添加评分"
              icon="i-mdi-plus"
              size="md"
              color="neutral"
              variant="outline"
              @click="addRating"
            />
          </div>

          <div v-if="form.ratings.length" class="row-list">
            <div
              v-for="(rating, index) in form.ratings"
              :key="index"
              class="rating-editor"
            >
              <div class="rating-editor__main">
                <UInput
                  v-model="rating.sourceName"
                  maxlength="64"
                  placeholder="评分来源，如 IMDb"
                  class="min-w-0 flex-1"
                />
                <UInputNumber
                  v-model="rating.score"
                  :min="0"
                  :max="100"
                  :step="0.1"
                  placeholder="分数"
                  class="w-32"
                />
                <UInputNumber
                  v-model="rating.maxScore"
                  :min="1"
                  :max="100"
                  :step="0.01"
                  placeholder="满分"
                  class="w-32"
                />
                <UInputNumber
                  v-model="rating.ratingCount"
                  :min="0"
                  :max="2147483647"
                  :step="1"
                  placeholder="评分人数"
                  class="w-40"
                />
                <UButton
                  label="移除"
                  color="error"
                  variant="ghost"
                  size="lg"
                  @click="form.ratings.splice(index, 1)"
                />
              </div>
              <div class="rating-editor__extra">
                <UInput
                  v-model="rating.sourceUrl"
                  type="url"
                  maxlength="2048"
                  placeholder="评分来源页面链接（可选）"
                  class="min-w-0 flex-1"
                />
                <UInput
                  v-model="rating.authorizationNote"
                  maxlength="500"
                  placeholder="数据授权说明（可选）"
                  class="min-w-0 flex-1"
                />
              </div>
            </div>
          </div>
          <p v-else class="form-empty">
            暂无评分
          </p>
        </section>
      </form>
    </template>

    <template #footer="{ close }">
      <div class="editor-footer">
        <UButton
          label="取消"
          color="neutral"
          variant="ghost"
          size="lg"
          :disabled="saving"
          @click="close"
        />
        <UButton
          :label="workId ? '保存修改' : '创建作品'"
          color="primary"
          variant="solid"
          size="lg"
          :loading="saving"
          :disabled="loadingDetail"
          @click="save"
        />
      </div>
    </template>
  </USlideover>
</template>

<style scoped>
.editor-loading {
  display: grid;
  min-height: 280px;
  place-items: center;
  color: #8c8c8c;
  font-size: 13px;
}

.work-form {
  display: grid;
  gap: 18px;
}

.form-section {
  display: grid;
  gap: 14px;
  padding: 18px;
  border: 1px solid #1e1e1e;
  border-radius: 12px;
  background: #070707;
}

.form-section h3 {
  margin: 0;
  color: #f1f1f1;
  font-size: 14px;
  font-weight: 600;
}

.form-section__head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
}

.form-section__hint {
  margin: -6px 0 0;
  color: #7f7f7f;
  font-size: 12px;
}

.form-grid {
  display: grid;
  gap: 13px;
}

.form-grid--two {
  grid-template-columns: repeat(2, minmax(0, 1fr));
}

.form-grid--three {
  grid-template-columns: repeat(3, minmax(0, 1fr));
}

.span-2 {
  grid-column: span 2;
}

.image-previews {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 10px;
}

.image-preview {
  display: grid;
  height: 152px;
  grid-template-rows: auto 1fr;
  gap: 8px;
  overflow: hidden;
  padding: 10px;
  border: 1px solid #1d1d1d;
  border-radius: 9px;
  background: #050505;
}

.image-preview span {
  color: #858585;
  font-size: 11px;
}

.image-preview img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.image-preview__empty {
  display: grid;
  place-items: center;
  color: #5f5f5f;
  font-size: 12px;
}

.row-list {
  display: grid;
  gap: 9px;
}

.inline-row,
.cast-row,
.source-editor__top,
.source-editor__bottom,
.rating-editor__main,
.rating-editor__extra {
  display: flex;
  align-items: center;
  gap: 10px;
}

.cast-row {
  flex-wrap: wrap;
}

.switch-label {
  display: inline-flex;
  flex: none;
  align-items: center;
  gap: 6px;
  color: #a3a3a3;
  font-size: 12px;
  white-space: nowrap;
}

.source-editor,
.rating-editor {
  display: grid;
  gap: 8px;
  padding: 11px;
  border: 1px solid #1b1b1b;
  border-radius: 9px;
  background: #050505;
}

.provider-name {
  flex: none;
  color: #ececec;
  font-size: 13px;
}

.provider-hosts {
  overflow: hidden;
  color: #727272;
  font-size: 11px;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.form-empty {
  margin: 0;
  padding: 18px;
  border: 1px dashed #222;
  border-radius: 9px;
  color: #6f6f6f;
  font-size: 12px;
  text-align: center;
}

.editor-footer {
  display: flex;
  width: 100%;
  justify-content: flex-end;
  gap: 8px;
}

@media (max-width: 760px) {
  .form-grid--two,
  .form-grid--three,
  .image-previews {
    grid-template-columns: 1fr;
  }

  .span-2 {
    grid-column: auto;
  }

  .inline-row,
  .cast-row,
  .source-editor__top,
  .source-editor__bottom,
  .rating-editor__main,
  .rating-editor__extra {
    align-items: stretch;
    flex-direction: column;
  }

  .inline-row > *,
  .cast-row > *,
  .source-editor__top > *,
  .source-editor__bottom > *,
  .rating-editor__main > *,
  .rating-editor__extra > * {
    width: 100% !important;
  }
}
</style>
