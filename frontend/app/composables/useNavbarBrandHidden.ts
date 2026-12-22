export function useNavbarBrandHidden() {
  return useState<boolean>('idol-finder-navbar-brand-hidden', () => false)
}
