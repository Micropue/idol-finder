export function useApiBase(): string {
  const config = useRuntimeConfig()

  if (import.meta.server) {
    return (config.apiBase as string | undefined)?.trim() || 'http://localhost:7070'
  }

  return (config.public.apiBase as string | undefined)?.trim() || ''
}
