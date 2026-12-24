import type {
  AdminAuthSession,
  AdminUser,
} from '~/types/admin'

export class AdminRequestError extends Error {
  readonly status: number

  constructor(message: string, status: number) {
    super(message)
    this.name = 'AdminRequestError'
    this.status = status
  }
}

interface AdminRequestOptions {
  method?: 'GET' | 'POST' | 'PUT' | 'DELETE'
  query?: Record<string, unknown>
  body?: unknown
  timeout?: number
}

interface FetchFailure {
  status?: number
  statusCode?: number
  data?: {
    message?: string
  }
}

export function useAdminAuth() {
  const user = useState<AdminUser | null>('admin-auth-user', () => null)
  const csrfToken = useState<string>('admin-auth-csrf', () => '')
  const initialized = useState<boolean>('admin-auth-initialized', () => false)
  const checking = useState<boolean>('admin-auth-checking', () => false)

  function clearAuth() {
    user.value = null
    csrfToken.value = ''
  }

  function applySession(session: AdminAuthSession) {
    user.value = session.user
    csrfToken.value = session.csrfToken
    initialized.value = true
  }

  async function adminRequest<T>(
    url: string,
    options: AdminRequestOptions = {},
  ): Promise<T> {
    const method = options.method ?? 'GET'
    const isLogin = url === '/api/admin/auth/login'
    const headers: Record<string, string> = {}
    if (method !== 'GET' && !isLogin && csrfToken.value) {
      headers['X-CSRF-Token'] = csrfToken.value
    }

    try {
      return await $fetch<T>(url, {
        method,
        query: options.query,
        body: options.body as Record<string, unknown> | undefined,
        headers,
        credentials: 'include',
        timeout: options.timeout,
      })
    } catch (error) {
      const failure = error as FetchFailure
      const status = Number(failure.statusCode ?? failure.status ?? 500)
      if (status === 401 && !isLogin) {
        clearAuth()
      }
      const message = failure.data?.message?.trim()
        || (status === 401 ? '登录状态已失效，请重新登录' : '请求失败，请稍后再试')
      throw new AdminRequestError(message, status)
    }
  }

  async function refreshSession() {
    if (checking.value) return
    checking.value = true
    try {
      const session = await adminRequest<AdminAuthSession>('/api/admin/auth/session')
      applySession(session)
    } catch {
      clearAuth()
    } finally {
      initialized.value = true
      checking.value = false
    }
  }

  async function login(username: string, password: string) {
    try {
      const session = await adminRequest<AdminAuthSession>('/api/admin/auth/login', {
        method: 'POST',
        body: { username, password },
        timeout: 20_000,
      })
      applySession(session)
    } catch (error) {
      const status = error instanceof AdminRequestError ? error.status : 500
      const isDefinitiveClientFailure = status >= 400 && status < 500 && status !== 408
      if (isDefinitiveClientFailure) throw error

      try {
        const session = await adminRequest<AdminAuthSession>('/api/admin/auth/session', {
          timeout: 8_000,
        })
        applySession(session)
      } catch {
        throw error
      }
    }
  }

  async function logout() {
    try {
      await adminRequest<void>('/api/admin/auth/logout', { method: 'POST' })
    } finally {
      clearAuth()
    }
  }

  async function changePassword(currentPassword: string, newPassword: string) {
    await adminRequest<void>('/api/admin/auth/password', {
      method: 'PUT',
      body: { currentPassword, newPassword },
    })
    clearAuth()
  }

  return {
    user,
    csrfToken,
    initialized,
    checking,
    adminRequest,
    refreshSession,
    login,
    logout,
    changePassword,
    clearAuth,
  }
}

export function adminErrorMessage(error: unknown): string {
  if (error instanceof AdminRequestError) return error.message
  if (error instanceof Error && error.message) return error.message
  return '操作失败，请稍后再试'
}
