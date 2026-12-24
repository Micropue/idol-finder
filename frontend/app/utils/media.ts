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

export function safeExternalUrl(value?: string | null): string {
  const trimmed = value?.trim();
  if (!trimmed || trimmed.length > 2048) return '';
  try {
    const url = new URL(trimmed);
    if (
      url.protocol !== 'https:'
      || url.username
      || url.password
      || (url.port && url.port !== '443')
    ) return '';
    return url.href;
  } catch {
    return '';
  }
}

export function safeImageUrl(value?: string | null): string {
  const trimmed = value?.trim();
  if (!trimmed || trimmed.length > 2048) return '';
  try {
    const url = new URL(trimmed);
    if (
      url.protocol !== 'https:'
      || url.username
      || url.password
      || (url.port && url.port !== '443')
    ) return '';
    const host = url.hostname.toLowerCase();
    const isTmdbImage = host === 'image.tmdb.org' || host === 'media.themoviedb.org';
    const isAppleImage = host === 'mzstatic.com' || host.endsWith('.mzstatic.com');
    const isWikimediaImage = host === 'upload.wikimedia.org';
    const isBaiduImage = host === 'bkimg.cdn.bcebos.com';
    return isTmdbImage || isAppleImage || isWikimediaImage || isBaiduImage ? url.href : '';
  } catch {
    return '';
  }
}

export function imagePlaceholderUrl(value?: string | null): string {
  const safeUrl = safeImageUrl(value);
  if (!safeUrl) return '';
  const match = safeUrl.match(
    /^https:\/\/(?:image|media)\.themoviedb\.org\/t\/p\/[^/]+\/(.+)$/,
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
