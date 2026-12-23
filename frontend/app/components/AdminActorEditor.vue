<script setup lang="ts">
import type {
  AdminActor,
  AdminActorInput,
  AdminAliasType,
  AdminMeta,
  AdminRemoteOption,
} from '~/types/admin'
import { adminErrorMessage, useAdminAuth } from '~/composables/useAdminAuth'
import {
  ADMIN_ALIAS_LABELS,
  ADMIN_GENDER_LABELS,
  nullableText,
} from '~/utils/admin'
import { safeImageUrl } from '~/utils/media'

interface AliasDraft {
  alias: string
  aliasType: AdminAliasType
}

interface WorkLinkDraft {
  movieId: number | null
  movieTitle?: string
  characterId: number | null
  characterName?: string | null
  billingOrder: number
  isRepresentative: boolean
}

interface ActorDraft {
  name: string
  originalName: string
  photoUrl: string
  gender: string
  birthDate: string
  countryRegion: string
  occupations: string[]
  biography: string
  aliases: AliasDraft[]
  works: WorkLinkDraft[]
}

const props = defineProps<{
  actorId: number | null
  meta: AdminMeta
}>()

const open = defineModel<boolean>('open', { required: true })
const emit = defineEmits<{
  saved: [actor: AdminActor]
}>()

const toast = useToast()
const { adminRequest } = useAdminAuth()

function emptyDraft(): ActorDraft {
  return {
    name: '',
    originalName: '',
    photoUrl: '',
    gender: '',
    birthDate: '',
    countryRegion: '',
    occupations: [],
    biography: '',
    aliases: [],
    works: [],
  }
}

const form = ref<ActorDraft>(emptyDraft())
const loadingDetail = ref(false)
const saving = ref(false)
let loadToken = 0

const genderItems = computed(() => [
  { value: 'UNSET', label: '未填写' },
  ...props.meta.genders.map(value => ({
    value,
    label: ADMIN_GENDER_LABELS[value] ?? value,
  })),
])

const genderSelect = computed({
  get: () => form.value.gender || 'UNSET',
  set: (value: string) => {
    form.value.gender = value === 'UNSET' ? '' : value
  },
})

const aliasTypeItems = computed(() =>
  props.meta.aliasTypes.map(value => ({
    value,
    label: ADMIN_ALIAS_LABELS[value] ?? value,
  })),
)

const previewUrl = computed(() => safeImageUrl(form.value.photoUrl))

function toDraft(actor: AdminActor): ActorDraft {
  return {
    name: actor.name,
    originalName: actor.originalName ?? '',
    photoUrl: actor.photoUrl ?? '',
    gender: actor.gender ?? '',
    birthDate: actor.birthDate ?? '',
    countryRegion: actor.countryRegion ?? '',
    occupations: [...actor.occupations],
    biography: actor.biography ?? '',
    aliases: actor.aliases.map(alias => ({ ...alias })),
    works: actor.works.map(work => ({
      movieId: work.movieId,
      movieTitle: work.movieTitle,
      characterId: work.characterId,
      characterName: work.characterName ?? null,
      billingOrder: work.billingOrder,
      isRepresentative: work.isRepresentative,
    })),
  }
}

function addAlias() {
  form.value.aliases.push({ alias: '', aliasType: 'ALIAS' })
}

function addWork() {
  form.value.works.push({
    movieId: null,
    characterId: null,
    billingOrder: form.value.works.length,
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

function updateWork(link: WorkLinkDraft, value: number | number[] | null) {
  link.movieId = optionId(value)
  if (link.movieId === null) link.movieTitle = undefined
}

function handleWorkOption(link: WorkLinkDraft, option: AdminRemoteOption | null) {
  link.movieTitle = option?.label
}

function updateCharacter(link: WorkLinkDraft, value: number | number[] | null) {
  const id = optionId(value, true)
  link.characterId = id && id > 0 ? id : null
  if (link.characterId === null) link.characterName = null
}

function handleCharacterOption(link: WorkLinkDraft, option: AdminRemoteOption | null) {
  link.characterName = option?.value === 0 ? null : option?.label ?? null
}

function toPayload(): AdminActorInput {
  const draft = form.value
  return {
    name: draft.name.trim(),
    originalName: nullableText(draft.originalName),
    photoUrl: nullableText(draft.photoUrl),
    gender: nullableText(draft.gender),
    birthDate: nullableText(draft.birthDate),
    countryRegion: nullableText(draft.countryRegion),
    occupations: draft.occupations.map(item => item.trim()).filter(Boolean),
    biography: nullableText(draft.biography),
    aliases: draft.aliases
      .map(alias => ({ alias: alias.alias.trim(), aliasType: alias.aliasType }))
      .filter(alias => alias.alias),
    works: draft.works.map((work, index) => ({
      movieId: Number(work.movieId ?? 0),
      characterId: work.characterId && work.characterId > 0 ? work.characterId : null,
      billingOrder: Number(work.billingOrder ?? index),
      isRepresentative: work.isRepresentative,
    })),
  }
}

function validationError(payload: AdminActorInput): string | null {
  if (!payload.name) return '请输入姓名'
  if (payload.name.length > 150) return '姓名不能超过 150 个字符'
  if (payload.originalName && payload.originalName.length > 200) return '外文名过长'
  if (payload.birthDate && !/^\d{4}-\d{2}-\d{2}$/.test(payload.birthDate)) {
    return '出生日期格式无效'
  }
  if (payload.occupations.length > 20) return '职业最多填写 20 项'
  if (payload.aliases.length > 100) return '别名数量过多'
  if (payload.works.length > 500) return '关联作品数量过多'
  if (payload.aliases.some(alias => !alias.alias)) return '别名内容不能为空'
  if (payload.works.some(work => !work.movieId || work.movieId <= 0)) {
    return '作品关联必须选择作品'
  }
  const ids = payload.works.map(work => work.movieId)
  if (new Set(ids).size !== ids.length) return '同一作品不能重复关联'
  return null
}

async function loadDetail() {
  const id = props.actorId
  if (!id) {
    form.value = emptyDraft()
    loadingDetail.value = false
    return
  }

  const token = ++loadToken
  loadingDetail.value = true
  try {
    const detail = await adminRequest<AdminActor>(`/api/admin/actors/${id}`)
    if (token !== loadToken) return
    form.value = toDraft(detail)
  } catch (error) {
    if (token !== loadToken) return
    toast.add({
      title: '加载演员资料失败',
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
  const error = validationError(payload)
  if (error) {
    toast.add({ title: '无法保存', description: error, color: 'error' })
    return
  }

  saving.value = true
  try {
    const saved = props.actorId
      ? await adminRequest<AdminActor>(`/api/admin/actors/${props.actorId}`, {
          method: 'PUT',
          body: payload,
        })
      : await adminRequest<AdminActor>('/api/admin/actors', {
          method: 'POST',
          body: payload,
        })
    toast.add({
      title: props.actorId ? '演员资料已更新' : '演员已创建',
      color: 'success',
    })
    emit('saved', saved)
    open.value = false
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

watch(
  [open, () => props.actorId],
  ([isOpen]) => {
    if (isOpen) void loadDetail()
  },
)
</script>

<template>
  <USlideover
    v-model:open="open"
    :title="actorId ? '编辑演员与明星' : '新建演员与明星'"
    :ui="{
      overlay: 'bg-black/80',
      content: 'w-full sm:max-w-[820px] bg-[#070707]',
    }"
  >
    <template #body>
      <div v-if="loadingDetail" class="admin-editor-loading">
        正在加载演员资料…
      </div>

      <form v-else class="admin-form" @submit.prevent="save">
        <section class="admin-form__section">
          <h3>基础资料</h3>
          <div class="admin-form__grid admin-form__grid--2">
            <UFormField label="姓名或艺名" name="name" required>
              <UInput
                v-model="form.name"
                name="name"
                maxlength="150"
                placeholder="输入姓名或艺名"
                class="w-full"
              />
            </UFormField>
            <UFormField label="外文名" name="originalName">
              <UInput
                v-model="form.originalName"
                name="originalName"
                maxlength="200"
                placeholder="输入外文名"
                class="w-full"
              />
            </UFormField>
            <UFormField label="性别" name="gender">
              <USelect
                v-model="genderSelect"
                :items="genderItems"
                value-key="value"
                label-key="label"
                class="w-full"
              />
            </UFormField>
            <UFormField label="出生日期" name="birthDate">
              <UInput
                v-model="form.birthDate"
                name="birthDate"
                type="date"
                class="w-full"
              />
            </UFormField>
            <UFormField label="国家或地区" name="countryRegion">
              <UInput
                v-model="form.countryRegion"
                name="countryRegion"
                maxlength="100"
                placeholder="例如 中国"
                class="w-full"
              />
            </UFormField>
            <UFormField label="职业" name="occupations">
              <UInputTags
                v-model="form.occupations"
                :max="20"
                :max-length="120"
                placeholder="输入后按回车添加"
                class="w-full"
              />
            </UFormField>
            <UFormField
              label="照片地址"
              name="photoUrl"
              class="admin-form__span-2"
            >
              <UInput
                v-model="form.photoUrl"
                name="photoUrl"
                type="url"
                maxlength="2048"
                placeholder="https://…"
                class="w-full"
              />
            </UFormField>
          </div>

          <div class="admin-form__preview">
            <img
              v-if="previewUrl"
              :src="previewUrl"
              :alt="form.name || '演员照片预览'"
            >
            <span v-else class="admin-form__preview-empty">照片预览</span>
          </div>

          <UFormField label="个人简介" name="biography">
            <UTextarea
              v-model="form.biography"
              name="biography"
              :rows="5"
              maxlength="10000"
              placeholder="输入个人简介"
              class="w-full"
            />
          </UFormField>
        </section>

        <section class="admin-form__section">
          <div class="admin-form__section-head">
            <h3>别名</h3>
            <UButton
              label="添加别名"
              icon="i-mdi-plus"
              size="md"
              color="neutral"
              variant="outline"
              @click="addAlias"
            />
          </div>

          <div v-if="form.aliases.length" class="admin-form__rows">
            <div
              v-for="(alias, index) in form.aliases"
              :key="index"
              class="admin-form__row"
            >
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
          <p v-else class="admin-form__empty">
            暂无别名
          </p>
        </section>

        <section class="admin-form__section">
          <div class="admin-form__section-head">
            <h3>参演作品与角色</h3>
            <UButton
              label="添加作品"
              icon="i-mdi-plus"
              size="md"
              color="neutral"
              variant="outline"
              @click="addWork"
            />
          </div>
          <p class="admin-form__hint">
            角色需先在角色管理中创建；同一演员在同一作品仅保留一条关联。
          </p>

          <div v-if="form.works.length" class="admin-form__rows">
            <div
              v-for="(work, index) in form.works"
              :key="index"
              class="admin-form__box"
            >
              <div class="admin-form__row">
                <AdminRemoteSelect
                  :model-value="work.movieId"
                  kind="work"
                  :model-label="work.movieTitle"
                  :selected-options="work.movieId && work.movieTitle
                    ? [{ value: work.movieId, label: work.movieTitle }]
                    : []"
                  placeholder="搜索并选择作品"
                  input-label="作品"
                  class="min-w-0 flex-1"
                  @update:model-value="updateWork(work, $event)"
                  @select-option="handleWorkOption(work, $event)"
                />
                <AdminRemoteSelect
                  :model-value="work.characterId ?? 0"
                  kind="character"
                  none-label="不关联角色"
                  :model-label="work.characterName ?? undefined"
                  :selected-options="work.characterId && work.characterName
                    ? [{ value: work.characterId, label: work.characterName }]
                    : []"
                  placeholder="搜索并选择角色"
                  input-label="角色"
                  class="min-w-0 flex-1"
                  @update:model-value="updateCharacter(work, $event)"
                  @select-option="handleCharacterOption(work, $event)"
                />
                <UButton
                  label="移除"
                  color="error"
                  variant="ghost"
                  size="lg"
                  @click="form.works.splice(index, 1)"
                />
              </div>
              <div class="admin-form__row">
                <UInputNumber
                  v-model="work.billingOrder"
                  :min="0"
                  :max="9999"
                  :step="1"
                  placeholder="排序"
                  class="w-32"
                  aria-label="作品排序"
                />
                <label class="admin-form__switch">
                  <USwitch v-model="work.isRepresentative" />
                  <span>设为代表作</span>
                </label>
              </div>
            </div>
          </div>
          <p v-else class="admin-form__empty">
            暂无关联作品
          </p>
        </section>
      </form>
    </template>

    <template #footer="{ close }">
      <div class="admin-form__footer">
        <UButton
          label="取消"
          color="neutral"
          variant="ghost"
          size="lg"
          :disabled="saving"
          @click="close"
        />
        <UButton
          :label="actorId ? '保存修改' : '创建演员'"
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
