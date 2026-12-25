export function moviePathBySlug(slug: string): string {
  return `/movies/${encodeURIComponent(slug)}`;
}

export function actorPathBySlug(slug: string): string {
  return `/actors/${encodeURIComponent(slug)}`;
}

export function songPathBySlug(slug: string): string {
  return `/songs/${encodeURIComponent(slug)}`;
}

export function formatMediaType(mediaType?: string | null): string {
  switch (mediaType) {
    case 'MOVIE':
      return '电影';
    case 'TV_SERIES':
      return '剧集';
    case 'VARIETY':
      return '综艺';
    case 'MUSIC':
      return '歌曲';
    case 'OTHER':
      return '其他作品';
    default:
      return '作品';
  }
}

export function formatRuntime(minutes?: number | null): string {
  if (!minutes || minutes <= 0) return '';
  const hours = Math.floor(minutes / 60);
  const remainder = minutes % 60;
  if (hours === 0) return `${minutes} 分钟`;
  if (remainder === 0) return `${hours} 小时`;
  return `${hours} 小时 ${remainder} 分钟`;
}

export function formatFullDate(value?: string | null): string {
  const match = value?.match(/^(\d{4})-(\d{2})-(\d{2})$/);
  if (!match) return value ?? '';
  return `${match[1]} 年 ${Number(match[2])} 月 ${Number(match[3])} 日`;
}

function parseCatalogDate(value?: string | null): Date | null {
  const match = value?.match(/^(\d{4})-(\d{2})-(\d{2})$/);
  if (!match) return null;
  const year = Number(match[1]);
  const month = Number(match[2]);
  const day = Number(match[3]);
  const date = new Date(Date.UTC(year, month - 1, day));
  if (
    Number.isNaN(date.getTime())
    || date.getUTCFullYear() !== year
    || date.getUTCMonth() !== month - 1
    || date.getUTCDate() !== day
  ) return null;
  return date;
}

export function formatAge(
  birthValue?: string | null,
  deathValue?: string | null,
  referenceDate = new Date(),
): string {
  const birthDate = parseCatalogDate(birthValue);
  const endDate = deathValue ? parseCatalogDate(deathValue) : referenceDate;
  if (!birthDate || !endDate || birthDate > endDate) return '';
  let age = endDate.getUTCFullYear() - birthDate.getUTCFullYear();
  const beforeBirthday = endDate.getUTCMonth() < birthDate.getUTCMonth()
    || (
      endDate.getUTCMonth() === birthDate.getUTCMonth()
      && endDate.getUTCDate() < birthDate.getUTCDate()
    );
  if (beforeBirthday) age -= 1;
  if (age < 0 || age > 150) return '';
  return deathValue ? `享年 ${age} 岁` : `${age} 岁`;
}

export function formatDurationSeconds(seconds?: number | null): string {
  if (!seconds || seconds <= 0) return '';
  const minutes = Math.floor(seconds / 60);
  const remainder = seconds % 60;
  return `${minutes}:${String(remainder).padStart(2, '0')}`;
}

export function formatScore(score: number, maxScore: number): string {
  if (!Number.isFinite(score) || !Number.isFinite(maxScore) || maxScore <= 0) return '';
  const scaled = (score / maxScore) * 10;
  return scaled.toFixed(1);
}

export function formatResourceType(resourceType?: string | null): string {
  switch (resourceType) {
    case 'STREAM':
      return '在线播放';
    case 'RENT':
      return '租赁';
    case 'BUY':
      return '购买';
    case 'SEARCH':
      return '官方站内搜索';
    case 'LISTEN':
      return '官方音乐搜索';
    case 'SOURCE_SEARCH':
      return '片源搜索';
    default:
      return '官方入口';
  }
}

export function formatGender(gender?: string | null): string {
  switch (gender) {
    case 'MALE':
      return '男';
    case 'FEMALE':
      return '女';
    case 'NON_BINARY':
      return '非二元性别';
    case 'OTHER':
      return '其他';
    default:
      return '';
  }
}

const UNSAFE_URL_CHARACTERS = /[\u0000-\u0020\u007f-\u009f\\\u00a0\u1680\u2000-\u200a\u2028\u2029\u202f\u205f\u3000\ufeff]/;

function isPrivateOrReservedIpv4(host: string): boolean {
  const parts = host.split('.');
  if (parts.length !== 4) return true;
  const octets = parts.map(part => {
    if (!/^\d{1,3}$/.test(part) || (part.length > 1 && part.startsWith('0'))) {
      return -1;
    }
    const value = Number(part);
    return value >= 0 && value <= 255 ? value : -1;
  });
  if (octets.some(value => value < 0)) return true;

  const [first = -1, second = -1, third = -1] = octets;
  if (first === 0 || first === 10 || first === 127) return true;
  if (first === 100 && second >= 64 && second <= 127) return true;
  if (first === 169 && second === 254) return true;
  if (first === 172 && second >= 16 && second <= 31) return true;
  if (first === 192 && second === 168) return true;
  if (first === 192 && second === 0 && (third === 0 || third === 2)) return true;
  if (first === 198 && (second === 18 || second === 19)) return true;
  if (first === 198 && second === 51 && third === 100) return true;
  if (first === 203 && second === 0 && third === 113) return true;
  return first >= 224;
}

function isPublicIpv6(host: string): boolean {
  const literal = host.replace(/^\[|\]$/g, '').toLowerCase();
  if (!literal || literal.includes('.') || !/^[0-9a-f:]+$/.test(literal)) return false;

  const groups = literal.split(':');
  const first = Number.parseInt(groups[0] ?? '', 16);
  if (!Number.isFinite(first) || (first & 0xe000) !== 0x2000) return false;

  const second = Number.parseInt(groups[1] ?? '', 16);
  if (first === 0x2001 && second === 0x0db8) return false;
  return true;
}

function isPublicHostname(hostname: string): boolean {
  if (!hostname || hostname.length > 253) return false;

  if (hostname.startsWith('[') || hostname.endsWith(']')) {
    return hostname.startsWith('[')
      && hostname.endsWith(']')
      && isPublicIpv6(hostname);
  }

  if (/^[0-9.]+$/.test(hostname)) {
    return /^\d{1,3}(?:\.\d{1,3}){3}$/.test(hostname)
      && !isPrivateOrReservedIpv4(hostname);
  }

  if (!hostname.includes('.') || hostname.includes(':') || hostname.includes('%')) {
    return false;
  }
  if (
    hostname === 'localhost'
    || hostname.endsWith('.localhost')
    || hostname.endsWith('.local')
    || hostname.endsWith('.internal')
    || hostname.endsWith('.home.arpa')
  ) return false;

  const labels = hostname.split('.');
  if (labels.some(label => (
    !label
    || label.length > 63
    || !/^[a-z0-9-]+$/.test(label)
    || label.startsWith('-')
    || label.endsWith('-')
  ))) return false;

  return !/^\d+$/.test(labels[labels.length - 1] ?? '');
}

function parsePublicHttpsUrl(value?: string | null): URL | null {
  const trimmed = value?.trim();
  if (!trimmed || trimmed.length > 2048 || UNSAFE_URL_CHARACTERS.test(trimmed)) {
    return null;
  }
  try {
    const url = new URL(trimmed);
    if (
      url.protocol !== 'https:'
      || url.username
      || url.password
      || (url.port && url.port !== '443')
    ) return null;
    const hostname = url.hostname.toLowerCase().replace(/\.+$/, '');
    return isPublicHostname(hostname) ? url : null;
  } catch {
    return null;
  }
}

export function safeExternalUrl(value?: string | null): string {
  return parsePublicHttpsUrl(value)?.href ?? '';
}

export function safeImageUrl(value?: string | null): string {
  return parsePublicHttpsUrl(value)?.href ?? '';
}

export function imagePlaceholderUrl(value?: string | null): string {
  const safeUrl = safeImageUrl(value);
  if (!safeUrl) return '';
  const match = safeUrl.match(
    /^https:\/\/(?:image\.tmdb\.org|media\.themoviedb\.org)\/t\/p\/[^/]+\/(.+)$/,
  );
  return match ? `https://image.tmdb.org/t/p/w92/${match[1]}` : '';
}

export function logoImageUrl(value?: string | null): string {
  const safeUrl = safeImageUrl(value);
  if (!safeUrl) return '';
  const url = new URL(safeUrl);
  if (url.hostname === 'image.tmdb.org' || url.hostname === 'media.themoviedb.org') {
    url.pathname = url.pathname.replace(/^\/t\/p\/[^/]+\//, '/t/p/w780/');
    return url.href;
  }
  return safeUrl;
}

export function displayInitial(name?: string | null): string {
  const trimmed = name?.trim();
  if (!trimmed) return '?';
  return Array.from(trimmed)[0]?.toLocaleUpperCase() ?? '?';
}

export function truncateText(value: string | null | undefined, maxLength: number): string {
  const text = value?.replace(/\s+/g, ' ').trim() ?? '';
  if (!text) return '';
  return text.length > maxLength ? `${text.slice(0, maxLength - 1)}…` : text;
}
