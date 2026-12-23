<script setup lang="ts">
import type {
  AdminAliasType,
  AdminCharacter,
  AdminCharacterAppearance,
  AdminCharacterInput,
  AdminMeta,
} from '~/types/admin'
import { adminErrorMessage, useAdminAuth } from '~/composables/useAdminAuth'
import { ADMIN_ALIAS_LABELS, nullableText } from '~/utils/admin'
import { safeImageUrl } from '~/utils/media'

interface AliasDraft {
  alias: string
  aliasType: AdminAliasType
}

interface CharacterDraft {
  name: string
  imageUrl: string
  description: string
  aliases: AliasDraft[]
}

const props = defineProps<{
  characterId: number | null
  meta: AdminMeta
}>()

const open = defineModel<boolean>('open', { required: true })
const emit = defineEmits<{
  saved: [character: AdminCharacter]
}>()

const toast = useToast()
const { adminRequest } = useAdminAuth()

function emptyDraft(): CharacterDraft {
  return {
    name: '',
    imageUrl: '',
    description: '',
    aliases: [],
  }
}

const form = ref<CharacterDraft>(emptyDraft())
const appearances = ref<AdminCharacterAppearance[]>([])
const loadingDetail = ref(false)
const saving = ref(false)
let loadToken = 0

const aliasTypeItems = computed(() =>
  props.meta.aliasTypes.map(value => ({
    value,
    label: ADMIN_ALIAS_LABELS[value] ?? value,
  })),
)

const previewUrl = computed(() => safeImageUrl(form.value.imageUrl))

function toDraft(character: AdminCharacter): CharacterDraft {
  return {
    name: character.name,
    imageUrl: character.imageUrl ?? '',
    description: character.description ?? '',
    aliases: character.aliases.map(alias => ({ ...alias })),
  }
}

function addAlias() {
  form.value.aliases.push({ alias: '', aliasType: 'ALIAS' })
}

function toPayload(): AdminCharacterInput {
  return {
    name: form.value.name.trim(),
    imageUrl: nullableText(form.value.imageUrl),
    description: nullableText(form.value.description),
    aliases: form.value.aliases
      .map(alias => ({ alias: alias.alias.trim(), aliasType: alias.aliasType }))
      .filter(alias => alias.alias),
  }
}

function validationError(payload: AdminCharacterInput): string | null {
  if (!payload.name) return '请输入角色名称'
  if (payload.name.length > 150) return '角色名称不能超过 150 个字符'
  if (payload.aliases.some(alias => !alias.alias)) return '别名内容不能为空'
  return null
}

async function loadDetail() {
  const id = props.characterId
  appearances.value = []
  if (!id) {
    form.value = emptyDraft()
    loadingDetail.value = false
    return
  }

  const token = ++loadToken
  loadingDetail.value = true
  try {
    const detail = await adminRequest<AdminCharacter>(`/api/admin/characters/${id}`)
    if (token !== loadToken) return
    form.value = toDraft(detail)
    appearances.value = detail.appearances
  } catch (error) {
    if (token !== loadToken) return
    toast.add({
      title: '加载角色资料失败',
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
    const saved = props.characterId
      ? await adminRequest<AdminCharacter>(`/api/admin/characters/${props.characterId}`, {
          method: 'PUT',
          body: payload,
        })
      : await adminRequest<AdminCharacter>('/api/admin/characters', {
          method: 'POST',
          body: payload,
        })
    toast.add({
      title: props.characterId ? '角色已更新' : '角色已创建',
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
  [open, () => props.characterId],
  ([isOpen]) => {
    if (isOpen) void loadDetail()
  },
)
</script>

<template>
  <USlideover
    v-model:open="open"
    :title="characterId ? '编辑角色' : '新建角色'"
    :ui="{
      overlay: 'bg-black/80',
      content: 'w-full sm:max-w-[720px] bg-[#070707]',
    }"
  >
    <template #body>
      <div v-if="loadingDetail" class="admin-editor-loading">
        正在加载角色资料…
      </div>

      <form v-else class="admin-form" @submit.prevent="save">
        <section class="admin-form__section">
          <h3>角色资料</h3>
          <UFormField label="角色名称" name="name" required>
            <UInput
              v-model="form.name"
              name="name"
              maxlength="150"
              placeholder="输入角色名称"
              class="w-full"
            />
          </UFormField>
          <UFormField label="角色图片地址" name="imageUrl">
            <UInput
              v-model="form.imageUrl"
              name="imageUrl"
              type="url"
              maxlength="2048"
              placeholder="https://…"
              class="w-full"
            />
          </UFormField>

          <div class="admin-form__preview admin-character-preview">
            <img
              v-if="previewUrl"
              :src="previewUrl"
              :alt="form.name || '角色图片预览'"
            >
            <span v-else class="admin-form__preview-empty">角色图片预览</span>
          </div>

          <UFormField label="角色简介" name="description">
            <UTextarea
              v-model="form.description"
              name="description"
              :rows="5"
              maxlength="10000"
              placeholder="输入角色简介"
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

        <section v-if="characterId" class="admin-form__section">
          <h3>登场记录</h3>
          <p class="admin-form__hint">
            登场记录由作品与演员编辑页中的角色关联自动生成。
          </p>
          <ul v-if="appearances.length" class="admin-appearance-list">
            <li v-for="item in appearances" :key="item.movieId">
              <strong>{{ item.movieTitle }}</strong>
              <span>
                {{ item.actors.length ? item.actors.map(actor => actor.name).join('、') : '暂无演员' }}
              </span>
            </li>
          </ul>
          <p v-else class="admin-form__empty">
            尚未在任何作品或演员中关联此角色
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
          :label="characterId ? '保存修改' : '创建角色'"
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
.admin-character-preview {
  max-width: 280px;
}
</style>
