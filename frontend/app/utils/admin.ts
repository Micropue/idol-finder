import type {
  AdminAliasType,
  AdminMediaType,
  AdminSectionKey,
  AdminUser,
} from '~/types/admin'

export const ADMIN_SECTION_KEYS: AdminSectionKey[] = [
  'overview',
  'works',
  'actors',
  'characters',
  'genres',
  'featured',
  'logs',
  'account',
]

export const ADMIN_MEDIA_LABELS: Record<AdminMediaType, string> = {
  MOVIE: '电影',
  TV_SERIES: '剧集',
  VARIETY: '综艺',
  MUSIC: '歌曲',
  OTHER: '其他作品',
}

export const ADMIN_ALIAS_LABELS: Record<AdminAliasType, string> = {
  ALIAS: '别名',
  FOREIGN: '外文名',
  STAGE: '艺名',
  FORMER: '曾用名',
  NICKNAME: '昵称',
  ALTERNATIVE: '其他称呼',
  OTHER: '其他',
}

export const ADMIN_RESOURCE_LABELS: Record<string, string> = {
  STREAM: '在线播放',
  RENT: '租赁',
  BUY: '购买',
  SEARCH: '官方站内搜索',
  LISTEN: '官方音乐搜索',
  SOURCE_SEARCH: '片源搜索',
}

export const ADMIN_GENDER_LABELS: Record<string, string> = {
  MALE: '男',
  FEMALE: '女',
  NON_BINARY: '非二元性别',
  OTHER: '其他',
}

export const ADMIN_ACTION_LABELS: Record<string, string> = {
  LOGIN: '登录',
  LOGOUT: '退出',
  CREATE: '新建',
  UPDATE: '修改',
  DELETE: '删除',
  RESTORE: '恢复',
  LINK: '关联',
  UNLINK: '取消关联',
  PASSWORD_CHANGE: '修改密码',
}

export const ADMIN_ENTITY_LABELS: Record<string, string> = {
  WORK: '作品',
  ACTOR: '演员与明星',
  CHARACTER: '角色',
  GENRE: '类型',
  HOME_FEATURED: '首页轮播',
  AUTH: '登录认证',
  USER: '账号',
}

export function adminEntityLabel(value?: string | null): string {
  if (!value) return '其他'
  return ADMIN_ENTITY_LABELS[value] ?? value
}

export function adminSectionKey(value: unknown): AdminSectionKey {
  const raw = Array.isArray(value) ? value[0] : value
  return ADMIN_SECTION_KEYS.includes(raw as AdminSectionKey)
    ? raw as AdminSectionKey
    : 'overview'
}

export function nullableText(value: string | null | undefined): string | null {
  const trimmed = value?.trim()
  return trimmed ? trimmed : null
}

export function formatAdminDateTime(value?: string | null): string {
  if (!value) return '—'
  const normalized = value.replace('T', ' ').replace(/\.\d+Z?$/, '')
  return normalized.slice(0, 16)
}

export function adminWorkPreviewPath(item: {
  id: number
  title: string
  mediaType?: string | null
}): string {
  const slug = `${item.id}-${item.title}`
  return item.mediaType === 'MUSIC'
    ? songPathBySlug(slug)
    : moviePathBySlug(slug)
}

export function adminActorPreviewPath(item: {
  id: number
  name: string
}): string {
  return actorPathBySlug(`${item.id}-${item.name}`)
}

export function adminRoleLabel(user?: Pick<AdminUser, 'role'> | null): string {
  return user?.role === 'ADMIN' ? '管理员' : '编辑'
}

export function adminStatusLabel(deleted: boolean): string {
  return deleted ? '已删除' : '正常'
}

export function debounce(fn: () => void, delay = 280) {
  let timer: ReturnType<typeof setTimeout> | undefined
  return () => {
    if (timer) clearTimeout(timer)
    timer = setTimeout(fn, delay)
  }
}
