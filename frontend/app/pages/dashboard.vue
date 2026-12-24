<script setup lang="ts">
import type {
  AdminOverview,
  AdminSectionKey,
} from '~/types/admin'
import {
  adminErrorMessage,
  useAdminAuth,
} from '~/composables/useAdminAuth'
import { useAdminMeta } from '~/composables/useAdminMeta'
import {
  adminRoleLabel,
  adminSectionKey,
} from '~/utils/admin'
import { displayInitial } from '~/utils/media'

definePageMeta({
  layout: false,
  pageTransition: false,
})

useHead({
  title: '管理后台 · Idol Finder',
  meta: [
    { name: 'robots', content: 'noindex, nofollow' },
    { name: 'referrer', content: 'no-referrer' },
  ],
})

interface AdminNavItem {
  key: AdminSectionKey
  label: string
  icon: string
}

const navItems: AdminNavItem[] = [
  { key: 'overview', label: '概览', icon: 'i-mdi-view-dashboard-outline' },
  { key: 'works', label: '作品管理', icon: 'i-mdi-movie-open-outline' },
  { key: 'actors', label: '演员与明星', icon: 'i-mdi-account-star-outline' },
  { key: 'characters', label: '角色管理', icon: 'i-mdi-drama-masks' },
  { key: 'genres', label: '类型管理', icon: 'i-mdi-tag-multiple-outline' },
  { key: 'featured', label: '首页轮播', icon: 'i-mdi-image-multiple-outline' },
  { key: 'logs', label: '操作日志', icon: 'i-mdi-clipboard-text-clock-outline' },
  { key: 'account', label: '账号安全', icon: 'i-mdi-shield-account-outline' },
]

const route = useRoute()
const router = useRouter()
const toast = useToast()

const {
  user,
  initialized,
  refreshSession,
  login,
  logout,
  clearAuth,
  adminRequest,
} = useAdminAuth()
const { loadMeta } = useAdminMeta()

const loginLoading = ref(false)
const loginError = ref('')
const loggingOut = ref(false)
const overview = ref<AdminOverview | null>(null)
const overviewLoading = ref(false)
const overviewError = ref('')

const section = computed<AdminSectionKey>(() => adminSectionKey(route.query.section))
const currentNav = computed(() =>
  navItems.find(item => item.key === section.value) ?? navItems[0]!,
)

async function loadOverview() {
  if (overviewLoading.value) return
  overviewLoading.value = true
  overviewError.value = ''
  try {
    overview.value = await adminRequest<AdminOverview>('/api/admin/overview')
  } catch (cause) {
    if (user.value) overviewError.value = adminErrorMessage(cause)
  } finally {
    overviewLoading.value = false
  }
}

async function handleLogin(credentials: { username: string; password: string }) {
  if (loginLoading.value) return
  loginError.value = ''
  overviewError.value = ''
  loginLoading.value = true

  try {
    await login(credentials.username, credentials.password)
  } catch (cause) {
    loginError.value = adminErrorMessage(cause)
    loginLoading.value = false
    return
  }

  loginLoading.value = false
  const requestedSection = adminSectionKey(route.query.section)

  try {
    await router.replace({
      query: route.query.section ? { section: requestedSection } : { section: 'overview' },
    })
  } catch (cause) {
    toast.add({
      title: '已登录，但页面跳转失败',
      description: adminErrorMessage(cause),
      color: 'warning',
    })
    return
  }

  try {
    await Promise.all([
      loadMeta(true),
      requestedSection === 'overview' ? loadOverview() : Promise.resolve(),
    ])
  } catch (cause) {
    const message = adminErrorMessage(cause)
    if (requestedSection === 'overview') overviewError.value = message
    toast.add({
      title: '已登录，部分数据加载失败',
      description: message,
      color: 'warning',
    })
  }
}

async function handleLogout() {
  if (loggingOut.value) return
  loggingOut.value = true
  try {
    await logout()
    overview.value = null
    overviewError.value = ''
    loginError.value = ''
    await router.replace({ path: '/dashboard' })
  } catch (cause) {
    toast.add({
      title: '退出登录失败',
      description: adminErrorMessage(cause),
      color: 'error',
    })
  } finally {
    loggingOut.value = false
  }
}

function navigate(next: AdminSectionKey) {
  if (next === section.value) return
  void router.replace({
    query: {
      ...route.query,
      section: next,
    },
  })
}

function handlePasswordChanged() {
  clearAuth()
  overview.value = null
  overviewError.value = ''
  loginError.value = ''
  void router.replace({ path: '/dashboard' })
}

function handleDataChanged() {
  overview.value = null
}

watch(
  [section, () => user.value?.id],
  ([nextSection, userId]) => {
    if (userId && nextSection === 'overview') {
      void loadOverview()
    }
  },
  { immediate: true },
)

onMounted(async () => {
  await refreshSession()
  if (user.value) {
    await loadMeta()
    if (section.value === 'overview') await loadOverview()
  }
})
</script>

<template>
  <div v-if="!initialized" class="admin-boot">
    <span>正在检查登录状态…</span>
  </div>

  <AdminLogin
    v-else-if="!user"
    :loading="loginLoading"
    :error="loginError"
    @submit="handleLogin"
  />

  <UDashboardGroup
    v-else
    storage-key="idol-finder-admin"
    class="admin-shell"
  >
    <UDashboardSidebar
      :default-size="18"
      :min-size="15"
      :max-size="24"
      :menu="{ title: '管理导航' }"
      class="admin-sidebar"
      :ui="{
        root: 'bg-black',
        header: 'border-b border-neutral-900 px-4',
        body: 'gap-1 px-3 py-4',
        footer: 'border-t border-neutral-900 p-3',
        overlay: 'bg-black/80',
        content: 'bg-[#070707] border-e border-[#1b1b1b]',
      }"
    >
      <template #header>
        <div class="admin-brand">
          <span class="admin-brand__strong">IDOL</span>
          <span class="admin-brand__light">Finder</span>
          <span class="admin-brand__tag">管理</span>
        </div>
      </template>

      <nav class="admin-nav" aria-label="后台导航">
        <UButton
          v-for="item in navItems"
          :key="item.key"
          :icon="item.icon"
          :label="item.label"
          color="neutral"
          :variant="section === item.key ? 'soft' : 'ghost'"
          size="lg"
          class="w-full justify-start"
          :aria-current="section === item.key ? 'page' : undefined"
          @click="navigate(item.key)"
        />
      </nav>

      <template #footer>
        <div class="admin-sidebar-user">
          <span class="admin-sidebar-user__avatar">
            {{ displayInitial(user.displayName || user.username) }}
          </span>
          <span class="admin-sidebar-user__info">
            <strong>{{ user.displayName || user.username }}</strong>
            <small>{{ adminRoleLabel(user) }} · {{ user.username }}</small>
          </span>
          <UButton
            icon="i-mdi-logout"
            color="neutral"
            variant="ghost"
            size="md"
            :loading="loggingOut"
            aria-label="退出登录"
            @click="handleLogout"
          />
        </div>
      </template>
    </UDashboardSidebar>

    <UDashboardPanel :ui="{ root: 'min-h-0 bg-black', body: 'gap-0 p-0' }">
      <template #header>
        <UDashboardNavbar
          :title="currentNav.label"
          :ui="{
            root: 'border-b border-neutral-900 bg-black px-4 sm:px-6',
            title: 'text-sm font-medium tracking-normal',
          }"
        >
          <template #right>
            <UButton
              to="/"
              target="_blank"
              rel="noopener noreferrer"
              icon="i-mdi-open-in-new"
              label="前台首页"
              color="neutral"
              variant="ghost"
              size="md"
              class="max-sm:hidden"
            />
            <UButton
              icon="i-mdi-logout"
              color="neutral"
              variant="ghost"
              size="md"
              :loading="loggingOut"
              aria-label="退出登录"
              class="lg:hidden"
              @click="handleLogout"
            />
          </template>
        </UDashboardNavbar>
      </template>

      <template #body>
        <div class="admin-content">
          <template v-if="section === 'overview'">
            <div v-if="overviewLoading && !overview" class="admin-table-card">
              <div class="admin-skeleton">
                正在加载内容概览…
              </div>
            </div>
            <p v-else-if="overviewError" class="admin-feedback" role="alert">
              {{ overviewError }}
            </p>
            <AdminOverview
              v-else-if="overview"
              :overview="overview"
              @navigate="navigate"
            />
          </template>

          <AdminWorks
            v-else-if="section === 'works'"
            @changed="handleDataChanged"
          />
          <AdminActors
            v-else-if="section === 'actors'"
            @changed="handleDataChanged"
          />
          <AdminCharacters
            v-else-if="section === 'characters'"
            @changed="handleDataChanged"
          />
          <AdminGenres
            v-else-if="section === 'genres'"
            @changed="handleDataChanged"
          />
          <AdminFeatured
            v-else-if="section === 'featured'"
            @changed="handleDataChanged"
          />
          <AdminLogs
            v-else-if="section === 'logs'"
          />
          <AdminAccount
            v-else-if="section === 'account'"
            :user="user"
            @password-changed="handlePasswordChanged"
          />
        </div>
      </template>
    </UDashboardPanel>
  </UDashboardGroup>
</template>

<style scoped>
.admin-boot {
  display: grid;
  min-height: 100dvh;
  place-items: center;
  background: #000;
  color: #777;
  font-size: 12px;
}

.admin-brand {
  display: flex;
  min-width: 0;
  align-items: baseline;
  gap: 0.28em;
  font-family: var(--font-display), var(--font-sans);
  font-size: 17px;
  letter-spacing: -0.045em;
}

.admin-brand__strong {
  color: #fff;
  font-weight: 800;
  font-variation-settings: "wght" 800;
}

.admin-brand__light {
  color: #a3a3a3;
  font-weight: 560;
  font-variation-settings: "wght" 560;
}

.admin-brand__tag {
  margin-left: 6px;
  color: #686868;
  font-family: var(--font-sans);
  font-size: 10px;
  font-weight: 500;
  letter-spacing: 0;
}

.admin-nav {
  display: grid;
  gap: 2px;
}

.admin-sidebar-user {
  display: flex;
  min-width: 0;
  align-items: center;
  gap: 9px;
}

.admin-sidebar-user__avatar {
  display: grid;
  width: 30px;
  height: 30px;
  flex: none;
  place-items: center;
  border: 1px solid #2a2a2a;
  border-radius: 8px;
  background: #101010;
  color: #e7e7e7;
  font-size: 11px;
  font-weight: 650;
}

.admin-sidebar-user__info {
  display: grid;
  min-width: 0;
  flex: 1;
  gap: 2px;
}

.admin-sidebar-user__info strong {
  overflow: hidden;
  color: #e8e8e8;
  font-size: 11px;
  font-weight: 550;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.admin-sidebar-user__info small {
  overflow: hidden;
  color: #6f6f6f;
  font-size: 10px;
  text-overflow: ellipsis;
  white-space: nowrap;
}
</style>

<style>
.admin-shell {
  background: #000;
  color: #fff;
}

.admin-shell .admin-sidebar {
  background: #000;
}
</style>
