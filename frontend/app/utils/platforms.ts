import type { ViewingSource } from '~/types/catalog'

export type PlatformKey =
  | 'IQIYI'
  | 'TENCENT_VIDEO'
  | 'YOUKU'
  | 'MGTV'
  | 'ATLANTIC'
  | 'BILIBILI'
  | 'QQ_MUSIC'
  | 'NETEASE_MUSIC'

export interface PlatformTheme {
  key: PlatformKey | 'UNKNOWN'
  name: string
  color: string
  contrast: string
  hosts: string[]
  icon: string
}

const PLATFORM_LIST: PlatformTheme[] = [
  {
    key: 'IQIYI',
    name: '爱奇艺',
    color: '#00be06',
    contrast: '#021403',
    hosts: ['iqiyi.com'],
    icon: '/platforms/iqiyi.png',
  },
  {
    key: 'TENCENT_VIDEO',
    name: '腾讯视频',
    color: '#13a8ff',
    contrast: '#00121f',
    hosts: ['v.qq.com'],
    icon: '/platforms/tencent-video.png',
  },
  {
    key: 'YOUKU',
    name: '优酷',
    color: '#ff3b5c',
    contrast: '#1b0307',
    hosts: ['youku.com'],
    icon: '/platforms/youku.png',
  },
  {
    key: 'MGTV',
    name: '芒果TV',
    color: '#ff7a00',
    contrast: '#190900',
    hosts: ['mgtv.com'],
    icon: '/platforms/mgtv.png',
  },
  {
    key: 'ATLANTIC',
    name: 'Atlantic',
    color: '#4fe0fb',
    contrast: '#04141a',
    hosts: ['atlantic.bz'],
    icon: '/platforms/atlantic.svg',
  },
  {
    key: 'BILIBILI',
    name: '哔哩哔哩',
    color: '#fb7299',
    contrast: '#1c040b',
    hosts: ['bilibili.com'],
    icon: '/platforms/bilibili.svg',
  },
  {
    key: 'QQ_MUSIC',
    name: 'QQ音乐',
    color: '#31c27c',
    contrast: '#02140a',
    hosts: ['y.qq.com'],
    icon: '/platforms/qq-music.png',
  },
  {
    key: 'NETEASE_MUSIC',
    name: '网易云音乐',
    color: '#e60026',
    contrast: '#ffffff',
    hosts: ['music.163.com'],
    icon: '/platforms/netease-music.svg',
  },
]

const UNKNOWN_THEME: PlatformTheme = {
  key: 'UNKNOWN',
  name: '正版平台',
  color: '#a1a1aa',
  contrast: '#09090b',
  hosts: [],
  icon: '',
}

const PLATFORM_MAP = new Map(
  PLATFORM_LIST.map(platform => [platform.key, platform] as const),
)

export function platformTheme(key?: string | null): PlatformTheme {
  const normalized = key?.trim().toUpperCase() ?? ''
  return PLATFORM_MAP.get(normalized as PlatformKey) ?? UNKNOWN_THEME
}

export function platformIconSrc(key?: string | null): string {
  const icon = platformTheme(key).icon
  return /^\/platforms\/[a-z0-9-]+\.(?:png|svg)$/.test(icon) ? icon : ''
}

function hostMatches(host: string, allowedHost: string): boolean {
  return host === allowedHost || host.endsWith(`.${allowedHost}`)
}

export function safePlatformUrl(source: Pick<ViewingSource, 'platformKey' | 'watchUrl'>): string {
  const theme = platformTheme(source.platformKey)
  if (theme.key === 'UNKNOWN' || theme.hosts.length === 0) return ''
  const value = source.watchUrl?.trim()
  if (!value || value.length > 2048 || /[\u0000-\u0020\u007f]/.test(value)) return ''

  try {
    const url = new URL(value)
    if (url.protocol !== 'https:' || url.username || url.password) return ''
    if (url.port && url.port !== '443') return ''
    const host = url.hostname.toLowerCase()
    if (!theme.hosts.some(allowedHost => hostMatches(host, allowedHost))) return ''
    return url.href
  } catch {
    return ''
  }
}

export function hasSafePlatformLink(source: ViewingSource): boolean {
  return safePlatformUrl(source) !== ''
}
