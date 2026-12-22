export function useHomeSearchQuery() {
  return useState<string>('home-search-query', () => '')
}
