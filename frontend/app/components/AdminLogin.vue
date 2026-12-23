<script setup lang="ts">
const props = defineProps<{
  loading: boolean
  error: string
}>()

const emit = defineEmits<{
  submit: [credentials: { username: string; password: string }]
}>()

const username = ref('')
const password = ref('')
const showPassword = ref(false)

function submit() {
  if (props.loading) return
  emit('submit', {
    username: username.value.trim(),
    password: password.value,
  })
}
</script>

<template>
  <main class="admin-login">
    <div class="admin-login__grid" aria-hidden="true" />
    <section class="admin-login__card">
      <div class="admin-login__brand">
        <span class="admin-login__brand-strong">IDOL</span>
        <span class="admin-login__brand-light">Finder</span>
      </div>
      <h1 class="admin-login__title">
        管理后台
      </h1>

      <form class="admin-login__form" @submit.prevent="submit">
        <UFormField label="用户名" name="username" required>
          <UInput
            v-model="username"
            name="username"
            autocomplete="username"
            placeholder="输入用户名"
            size="lg"
            class="w-full"
            autofocus
          />
        </UFormField>

        <UFormField label="密码" name="password" required>
          <UInput
            v-model="password"
            name="password"
            :type="showPassword ? 'text' : 'password'"
            autocomplete="current-password"
            placeholder="输入密码"
            size="lg"
            class="w-full"
          >
            <template #trailing>
              <UButton
                type="button"
                :icon="showPassword ? 'i-mdi-eye-off-outline' : 'i-mdi-eye-outline'"
                color="neutral"
                variant="ghost"
                size="sm"
                square
                :aria-label="showPassword ? '隐藏密码' : '显示密码'"
                @click="showPassword = !showPassword"
              />
            </template>
          </UInput>
        </UFormField>

        <p v-if="error" class="admin-login__error" role="alert">
          {{ error }}
        </p>

        <UButton
          type="submit"
          label="登录"
          color="primary"
          variant="solid"
          size="lg"
          block
          :loading="loading"
          :disabled="!username.trim() || !password"
        />
      </form>
    </section>
  </main>
</template>

<style scoped>
.admin-login {
  position: relative;
  display: grid;
  min-height: 100dvh;
  place-items: center;
  overflow: hidden;
  padding: 24px;
  background: #000;
  color: #fff;
}

.admin-login__grid {
  position: absolute;
  inset: 0;
  background-image:
    linear-gradient(rgb(255 255 255 / 4%) 1px, transparent 1px),
    linear-gradient(90deg, rgb(255 255 255 / 4%) 1px, transparent 1px);
  background-size: 64px 64px;
  mask-image: radial-gradient(circle at center, #000 0%, transparent 72%);
  pointer-events: none;
}

.admin-login__card {
  position: relative;
  width: min(100%, 410px);
  padding: 38px 36px 34px;
  border: 1px solid #242424;
  border-radius: 16px;
  background: #080808;
  box-shadow: 0 28px 80px rgb(0 0 0 / 55%);
}

.admin-login__brand {
  display: flex;
  align-items: baseline;
  gap: 0.32em;
  margin-bottom: 28px;
  font-family: var(--font-display), var(--font-sans);
  font-size: 20px;
  font-weight: 700;
  letter-spacing: -0.045em;
}

.admin-login__brand-strong {
  color: #fff;
  font-weight: 800;
  font-variation-settings: "wght" 800;
}

.admin-login__brand-light {
  color: #a3a3a3;
  font-weight: 560;
  font-variation-settings: "wght" 560;
}

.admin-login__title {
  margin: 0 0 28px;
  color: #fff;
  font-size: 30px;
  font-weight: 700;
  letter-spacing: -0.04em;
  line-height: 1.1;
}

.admin-login__form {
  display: grid;
  gap: 18px;
}

.admin-login__error {
  margin: -4px 0 0;
  padding: 9px 11px;
  border: 1px solid rgb(248 113 113 / 28%);
  border-radius: 8px;
  background: rgb(127 29 29 / 16%);
  color: #fca5a5;
  font-size: 13px;
  line-height: 1.5;
}

@media (max-width: 480px) {
  .admin-login__card {
    padding: 30px 22px 26px;
  }
}
</style>
