import type { AdminMeta } from '~/types/admin'

export function useAdminMeta() {
  const meta = useState<AdminMeta | null>('admin-meta', () => null)
  const loading = useState<boolean>('admin-meta-loading', () => false)
  const { adminRequest } = useAdminAuth()

  async function loadMeta(force = false) {
    if (meta.value && !force) return meta.value
    if (loading.value) return meta.value
    loading.value = true
    try {
      meta.value = await adminRequest<AdminMeta>('/api/admin/meta')
      return meta.value
    } finally {
      loading.value = false
    }
  }

  return { meta, loading, loadMeta }
}
