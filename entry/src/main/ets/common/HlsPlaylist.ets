// HLS(m3u8) 清单解析：支持主清单选清晰度、媒体清单分片、EXT-X-MAP 初始化段、AES-128 密钥信息与字节范围

export interface HlsSegment {
  url: string;
  duration: number;
  seq: number;
  rangeStart: number;
  rangeEnd: number;
  keyMethod: string;
  keyUri: string;
  keyIv: string;
}

export interface HlsPlaylist {
  isMaster: boolean;
  variantUrl: string;
  variants: string[];
  isFmp4: boolean;
  initUrl: string;
  segments: HlsSegment[];
  encrypted: boolean;
  keyMethod: string;
  endList: boolean;
  hasSeparateAudio: boolean;
  audioUrl: string;
}

export function hlsResolveUrl(base: string, uri: string): string {
  let u: string = uri.trim();
  if (u.length === 0) {
    return '';
  }
  const lower: string = u.toLowerCase();
  if (lower.indexOf('http://') === 0 || lower.indexOf('https://') === 0) {
    return u;
  }
  let origin: string = '';
  let rest: string = '';
  const scheme: number = base.indexOf('://');
  if (scheme >= 0) {
    const slash: number = base.indexOf('/', scheme + 3);
    if (slash >= 0) {
      origin = base.substring(0, slash);
      rest = base.substring(slash);
    } else {
      origin = base;
      rest = '/';
    }
  }
  if (u.indexOf('//') === 0) {
    return (scheme >= 0 ? base.substring(0, scheme + 1) : 'https:') + u;
  }
  if (u.indexOf('/') === 0) {
    return origin + u;
  }
  const q: number = rest.indexOf('?');
  let pathPart: string = q >= 0 ? rest.substring(0, q) : rest;
  const hash: number = pathPart.indexOf('#');
  if (hash >= 0) {
    pathPart = pathPart.substring(0, hash);
  }
  const lastSlash: number = pathPart.lastIndexOf('/');
  const dir: string = lastSlash >= 0 ? pathPart.substring(0, lastSlash + 1) : '/';
  return origin + dir + u;
}

function stripQuotes(v: string): string {
  let s: string = v.trim();
  if (s.length >= 2 && s.charAt(0) === '"' && s.charAt(s.length - 1) === '"') {
    s = s.substring(1, s.length - 1);
  }
  return s;
}

function parseAttrList(text: string): Map<string, string> {
  const map: Map<string, string> = new Map<string, string>();
  let i: number = 0;
  while (i < text.length) {
    let eq: number = text.indexOf('=', i);
    if (eq < 0) {
      break;
    }
    const key: string = text.substring(i, eq).trim().toUpperCase();
    i = eq + 1;
    let val: string = '';
    if (i < text.length && text.charAt(i) === '"') {
      let j: number = i + 1;
      while (j < text.length && text.charAt(j) !== '"') {
        j++;
      }
      val = text.substring(i + 1, j);
      i = j + 1;
    } else {
      let j: number = text.indexOf(',', i);
      if (j < 0) {
        j = text.length;
      }
      val = text.substring(i, j).trim();
      i = j;
    }
    map.set(key, val);
    while (i < text.length && (text.charAt(i) === ',' || text.charAt(i) === ' ')) {
      i++;
    }
  }
  return map;
}

function parseBandwidth(v: string): number {
  const n: number = Number(v);
  return Number.isFinite(n) && n > 0 ? n : 0;
}

export function parseHlsPlaylist(text: string, baseUrl: string): HlsPlaylist {
  const result: HlsPlaylist = {
    isMaster: false,
    variantUrl: '',
    variants: [],
    isFmp4: false,
    initUrl: '',
    segments: [],
    encrypted: false,
    keyMethod: '',
    endList: false,
    hasSeparateAudio: false,
    audioUrl: ''
  };
  const lines: string[] = text.split(/\r?\n/);
  let pendingBandwidth: number = -1;
  let bestBandwidth: number = -1;
  let pendingVariant: boolean = false;
  let pendingDuration: number = 0;
  let pendingRangeStart: number = -1;
  let pendingRangeEnd: number = -1;
  let seq: number = 0;
  let keyMethod: string = '';
  let keyUri: string = '';
  let keyIv: string = '';
  for (let i = 0; i < lines.length; i++) {
    const raw: string = lines[i].trim();
    if (raw.length === 0) {
      continue;
    }
    if (raw.indexOf('#EXT-X-STREAM-INF:') === 0) {
      result.isMaster = true;
      const attrs: Map<string, string> = parseAttrList(raw.substring('#EXT-X-STREAM-INF:'.length));
      pendingBandwidth = parseBandwidth(attrs.get('BANDWIDTH') || attrs.get('AVERAGE-BANDWIDTH') || '0');
      pendingVariant = true;
      continue;
    }
    if (raw.indexOf('#EXT-X-MEDIA:') === 0) {
      const attrs: Map<string, string> = parseAttrList(raw.substring('#EXT-X-MEDIA:'.length));
      if ((attrs.get('TYPE') || '').toUpperCase() === 'AUDIO' && attrs.get('URI')) {
        result.hasSeparateAudio = true;
        if (result.audioUrl.length === 0) {
          result.audioUrl = hlsResolveUrl(baseUrl, attrs.get('URI') || '');
        }
      }
      continue;
    }
    if (raw.charAt(0) === '#') {
      if (raw.indexOf('#EXT-X-KEY:') === 0) {
        const attrs: Map<string, string> = parseAttrList(raw.substring('#EXT-X-KEY:'.length));
        keyMethod = (attrs.get('METHOD') || 'NONE').toUpperCase();
        keyUri = hlsResolveUrl(baseUrl, attrs.get('URI') || '');
        keyIv = attrs.get('IV') || '';
      } else if (raw.indexOf('#EXT-X-MAP:') === 0) {
        const attrs: Map<string, string> = parseAttrList(raw.substring('#EXT-X-MAP:'.length));
        const mapUri: string = attrs.get('URI') || '';
        if (mapUri.length > 0) {
          result.initUrl = hlsResolveUrl(baseUrl, mapUri);
          result.isFmp4 = true;
        }
      } else if (raw.indexOf('#EXT-X-BYTERANGE:') === 0) {
        const spec: string = raw.substring('#EXT-X-BYTERANGE:'.length).trim();
        const at: number = spec.indexOf('@');
        const len: number = Number(at >= 0 ? spec.substring(0, at) : spec);
        if (Number.isFinite(len) && len > 0) {
          const off: number = at >= 0 ? Number(spec.substring(at + 1)) : 0;
          if (Number.isFinite(off) && off >= 0) {
            pendingRangeStart = off;
            pendingRangeEnd = off + len - 1;
          }
        }
      } else if (raw.indexOf('#EXTINF:') === 0) {
        const body: string = raw.substring('#EXTINF:'.length);
        const comma: number = body.indexOf(',');
        const durText: string = comma >= 0 ? body.substring(0, comma) : body;
        const dur: number = Number(durText);
        pendingDuration = Number.isFinite(dur) && dur > 0 ? dur : 0;
      } else if (raw.indexOf('#EXT-X-ENDLIST') === 0) {
        result.endList = true;
      }
      continue;
    }
    if (pendingVariant) {
      const variant: string = hlsResolveUrl(baseUrl, raw);
      if (variant.length > 0) {
        result.variants.push(variant);
        if (pendingBandwidth > bestBandwidth) {
          bestBandwidth = pendingBandwidth;
          result.variantUrl = variant;
        }
      }
      pendingVariant = false;
      pendingBandwidth = -1;
      continue;
    }
    // 普通 URI：媒体分片
    const segUrl: string = hlsResolveUrl(baseUrl, raw);
    if (segUrl.length > 0) {
      const seg: HlsSegment = {
        url: segUrl,
        duration: pendingDuration,
        seq: seq,
        rangeStart: pendingRangeStart,
        rangeEnd: pendingRangeEnd,
        keyMethod: keyMethod,
        keyUri: keyUri,
        keyIv: keyIv
      };
      result.segments.push(seg);
      if (keyMethod.length > 0 && keyMethod !== 'NONE') {
        result.encrypted = true;
        result.keyMethod = keyMethod;
      }
      seq++;
    }
    pendingDuration = 0;
    pendingRangeStart = -1;
    pendingRangeEnd = -1;
  }
  if (result.isMaster && result.variantUrl.length === 0 && result.variants.length > 0) {
    result.variantUrl = result.variants[0];
  }
  return result;
}

export function hlsOutputExtension(playlist: HlsPlaylist): string {
  return playlist.isFmp4 || playlist.initUrl.length > 0 ? 'mp4' : 'ts';
}
