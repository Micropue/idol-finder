import type { AdminFilterOptions } from '~/types/admin'

export function useAdminFilterOptions() {
  const filterOptions = useState<AdminFilterOptions | null>(
    'admin-filter-options',
    () => null,
  )
  const loading = useState<boolean>('admin-filter-options-loading', () => false)
  const { adminRequest } = useAdminAuth()

  async function loadFilterOptions(force = false) {
    if (filterOptions.value && !force) return filterOptions.value
    if (loading.value) return filterOptions.value
    loading.value = true
    try {
      filterOptions.value = await adminRequest<AdminFilterOptions>('/api/admin/filter-options')
      return filterOptions.value
    } catch {
      return filterOptions.value
    } finally {
      loading.value = false
    }
  }

  return { filterOptions, loading, loadFilterOptions }
}
