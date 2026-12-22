export function moviePathBySlug(slug: string): string {
  return `/movies/${encodeURIComponent(slug)}`;
}

export function actorPathBySlug(slug: string): string {
  return `/actors/${encodeURIComponent(slug)}`;
}

export function formatMediaType(mediaType?: string | null): string {
  switch (mediaType) {
    case 'MOVIE':
      return '电影';
    case 'TV_SERIES':
      return '剧集';
    default:
      return '影视作品';
  }
}

export function formatMediaEyebrow(mediaType?: string | null): string {
  switch (mediaType) {
    case 'TV_SERIES':
      return 'Series · TV Preview';
    case 'OTHER':
      return 'Archive · Screen Preview';
    default:
      return 'Movie · Film Preview';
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
    default:
      return '观看';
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
  if (!trimmed) return '';
  try {
    const url = new URL(trimmed);
    return url.protocol === 'https:' || url.protocol === 'http:' ? url.href : '';
  } catch {
    return '';
  }
}

export function imagePlaceholderUrl(value?: string | null): string {
  const match = value?.trim().match(
    /^https?:\/\/image\.tmdb\.org\/t\/p\/(?:original|w\d+|h\d+)\/(.+)$/,
  );
  return match ? `https://image.tmdb.org/t/p/w92/${match[1]}` : '';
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

export function safeDecodeRouteParam(value: string): string {
  try {
    return decodeURIComponent(value);
  } catch {
    return value;
  }
}
