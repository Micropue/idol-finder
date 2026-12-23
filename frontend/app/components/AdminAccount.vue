<script setup lang="ts">
import type { AdminUser } from '~/types/admin'
import { adminErrorMessage } from '~/composables/useAdminAuth'
import { adminRoleLabel } from '~/utils/admin'

defineProps<{
  user: AdminUser
}>()

const emit = defineEmits<{
  'password-changed': []
}>()

const toast = useToast()
const { changePassword } = useAdminAuth()
const currentPassword = ref('')
const newPassword = ref('')
const confirmPassword = ref('')
const saving = ref(false)
const error = ref('')

async function submit() {
  if (saving.value) return
  error.value = ''
  if (!currentPassword.value) {
    error.value = '请输入当前密码'
    return
  }
  if (newPassword.value.length < 8) {
    error.value = '新密码至少需要 8 个字符'
    return
  }
  if (newPassword.value !== confirmPassword.value) {
    error.value = '两次输入的新密码不一致'
    return
  }

  saving.value = true
  try {
    await changePassword(currentPassword.value, newPassword.value)
    currentPassword.value = ''
    newPassword.value = ''
    confirmPassword.value = ''
    toast.add({
      title: '密码已修改',
      description: '请使用新密码重新登录。',
      color: 'success',
    })
    emit('password-changed')
  } catch (cause) {
    error.value = adminErrorMessage(cause)
  } finally {
    saving.value = false
  }
}
</script>

<template>
  <div class="admin-account">
    <section class="account-card">
      <h2>当前账号</h2>
      <dl class="account-details">
        <div>
          <dt>用户名</dt>
          <dd>{{ user.username }}</dd>
        </div>
        <div>
          <dt>显示名称</dt>
          <dd>{{ user.displayName }}</dd>
        </div>
        <div>
          <dt>角色</dt>
          <dd>{{ adminRoleLabel(user) }}</dd>
        </div>
      </dl>
    </section>

    <section class="account-card">
      <h2>修改密码</h2>
      <p class="account-card__hint">
        修改后所有已登录会话将立即失效。
      </p>

      <form class="account-form" @submit.prevent="submit">
        <UFormField label="当前密码" name="current-password" required>
          <UInput
            v-model="currentPassword"
            type="password"
            name="current-password"
            autocomplete="current-password"
            class="w-full"
          />
        </UFormField>
        <UFormField
          label="新密码"
          name="new-password"
          help="至少 8 个字符"
          required
        >
          <UInput
            v-model="newPassword"
            type="password"
            name="new-password"
            autocomplete="new-password"
            class="w-full"
          />
        </UFormField>
        <UFormField label="确认新密码" name="confirm-password" required>
          <UInput
            v-model="confirmPassword"
            type="password"
            name="confirm-password"
            autocomplete="new-password"
            class="w-full"
          />
        </UFormField>

        <p v-if="error" class="account-form__error" role="alert">
          {{ error }}
        </p>

        <div class="account-form__actions">
          <UButton
            type="submit"
            label="更新密码"
            color="primary"
            variant="solid"
            size="lg"
            :loading="saving"
            :disabled="!currentPassword || !newPassword || !confirmPassword"
          />
        </div>
      </form>
    </section>
  </div>
</template>

<style scoped>
.admin-account {
  display: grid;
  max-width: 660px;
  gap: 18px;
}

.account-card {
  padding: 20px;
  border: 1px solid #202020;
  border-radius: 12px;
  background: #080808;
}

.account-card h2 {
  margin: 0 0 16px;
  color: #f4f4f4;
  font-size: 15px;
  font-weight: 600;
}

.account-details {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 12px;
  margin: 0;
}

.account-details div {
  padding: 12px;
  border: 1px solid #1b1b1b;
  border-radius: 8px;
  background: #050505;
}

.account-details dt {
  margin-bottom: 6px;
  color: #808080;
  font-size: 12px;
}

.account-details dd {
  margin: 0;
  color: #efefef;
  font-size: 14px;
}

.account-card__hint {
  margin: -8px 0 18px;
  color: #888;
  font-size: 13px;
}

.account-form {
  display: grid;
  gap: 16px;
}

.account-form__error {
  margin: 0;
  padding: 9px 11px;
  border: 1px solid rgb(248 113 113 / 28%);
  border-radius: 8px;
  background: rgb(127 29 29 / 16%);
  color: #fca5a5;
  font-size: 13px;
}

.account-form__actions {
  display: flex;
  padding-top: 4px;
}

@media (max-width: 600px) {
  .account-details {
    grid-template-columns: 1fr;
  }
}
</style>
