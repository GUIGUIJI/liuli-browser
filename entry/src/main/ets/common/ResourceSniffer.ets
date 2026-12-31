// 资源嗅探：按 URL 扩展名识别视频、音频、流媒体与常见文档，并做去重与数量限制

export interface SniffedResource {
  url: string;
  name: string;
  host: string;
  kind: string;
  kindLabel: string;
  ext: string;
}

export const SNIFF_MAX_RESOURCES = 120;

export interface SniffPageItem {
  url: string;
  hint: string;
}

interface SniffHintInfo {
  kind: string;
  ext: string;
}

function stripQueryAndHash(url: string): string {
  let clean: string = url;
  const hash: number = clean.indexOf('#');
  if (hash >= 0) {
    clean = clean.substring(0, hash);
  }
  const q: number = clean.indexOf('?');
  if (q >= 0) {
    clean = clean.substring(0, q);
  }
  return clean;
}

export function sniffExtension(url: string): string {
  const clean: string = stripQueryAndHash(url);
  const slash: number = clean.lastIndexOf('/');
  const file: string = slash >= 0 ? clean.substring(slash + 1) : clean;
  const dot: number = file.lastIndexOf('.');
  if (dot < 0 || dot === file.length - 1) {
    return '';
  }
  const ext: string = file.substring(dot + 1).toLowerCase();
  if (ext.length > 8) {
    return '';
  }
  return ext;
}

export function sniffHintInfo(hint: string): SniffHintInfo | null {
  if (hint.length === 0) {
    return null;
  }
  const parts: string[] = hint.split(':');
  const rawKind: string = parts[0].trim().toLowerCase();
  let kind: string = '';
  if (rawKind === 'video' || rawKind === 'audio' || rawKind === 'stream') {
    kind = rawKind;
  } else {
    return null;
  }
  let ext: string = parts.length > 1 ? parts[1].trim().toLowerCase() : '';
  if (ext.indexOf(';') >= 0) {
    ext = ext.substring(0, ext.indexOf(';')).trim();
  }
  if (ext.indexOf('/') >= 0) {
    ext = ext.substring(ext.lastIndexOf('/') + 1);
  }
  if (ext.indexOf('x-') === 0) {
    ext = ext.substring(2);
  }
  if (ext === 'mpegurl' || ext === 'vnd.apple.mpegurl') {
    ext = 'm3u8';
  } else if (ext === 'mp2t' || ext === 'm2ts') {
    kind = 'stream';
    ext = 'ts';
  } else if (ext === 'dash+xml' || ext === 'mpd') {
    ext = 'mpd';
  } else if (ext === 'quicktime') {
    ext = 'mov';
  } else if (ext === 'x-matroska' || ext === 'matroska') {
    ext = 'mkv';
  } else if (ext === 'x-msvideo') {
    ext = 'avi';
  } else if (ext === 'mpeg' || ext === 'mp3') {
    ext = kind === 'audio' ? 'mp3' : 'mpg';
  } else if (ext === 'm4a' || ext === 'x-m4a' || ext === 'mp4') {
    if (kind === 'audio' && ext !== 'm4a') {
      ext = 'm4a';
    } else if (ext === 'x-m4a') {
      ext = 'm4a';
    } else if (ext !== 'mp4' && ext !== 'm4a') {
      ext = 'mp4';
    }
  } else if (ext === 'ogg') {
    ext = 'ogg';
  }
  if (ext.length > 10 || ext.indexOf('.') >= 0 || ext.indexOf(' ') >= 0) {
    ext = '';
  }
  const info: SniffHintInfo = { kind: kind, ext: ext };
  return info;
}

export function sniffHintOfHeaders(secFetchDest: string, accept: string, contentType: string): string {
  const ct: string = contentType.toLowerCase();
  if (ct.length > 0) {
    const fromMime: string = sniffHintFromMime(ct);
    if (fromMime.length > 0) {
      return fromMime;
    }
  }
  const dest: string = secFetchDest.trim().toLowerCase();
  if (dest === 'video') {
    return 'video:';
  }
  if (dest === 'audio' || dest === 'track') {
    return 'audio:';
  }
  const ac: string = accept.toLowerCase().trim();
  if (ac.length > 0) {
    const fromAccept: string = sniffHintFromMime(ac);
    if (fromAccept.length > 0) {
      return fromAccept;
    }
  }
  if (ac.indexOf('video/') === 0) {
    return 'video:';
  }
  if (ac.indexOf('audio/') === 0) {
    return 'audio:';
  }
  return '';
}

export function sniffHintFromMime(contentType: string): string {
  const t: string = contentType.toLowerCase();
  if (t.length === 0) {
    return '';
  }
  if (t.indexOf('mpegurl') >= 0 || t.indexOf('m3u8') >= 0) {
    return 'stream:m3u8';
  }
  if (t.indexOf('dash+xml') >= 0) {
    return 'stream:mpd';
  }
  if (t.indexOf('video/') >= 0) {
    return 'video:' + t.substring(t.indexOf('video/') + 6);
  }
  if (t.indexOf('audio/') >= 0) {
    return 'audio:' + t.substring(t.indexOf('audio/') + 6);
  }
  return '';
}

export function sniffKindOfUrl(url: string): string {
  const lower: string = url.toLowerCase();
  if (!(lower.indexOf('http://') === 0 || lower.indexOf('https://') === 0)) {
    return '';
  }
  const ext: string = sniffExtension(url);
  if (ext === 'mp4' || ext === 'm4v' || ext === 'webm' || ext === 'mov' || ext === 'flv' ||
    ext === 'mkv' || ext === '3gp' || ext === '3g2' || ext === 'avi' || ext === 'ogv' ||
    ext === 'mpg' || ext === 'mpeg' || ext === 'f4v') {
    return 'video';
  }
  if (ext === 'mp3' || ext === 'm4a' || ext === 'aac' || ext === 'flac' || ext === 'wav' ||
    ext === 'ogg' || ext === 'opus' || ext === 'wma' || ext === 'amr' || ext === 'aiff' ||
    ext === 'aif' || ext === 'ape' || ext === 'mid' || ext === 'midi' || ext === 'caf' || ext === 'mka') {
    return 'audio';
  }
  if (ext === 'm3u8' || ext === 'mpd') {
    // 流媒体清单在华为浏览器中按“视频”展示，这里同步归到视频分类，便于在“视频”页直接看到并合并下载
    return 'video';
  }
  if (ext === 'm4s' || ext === 'm2ts') {
    return 'stream';
  }
  if (ext === 'pdf' || ext === 'doc' || ext === 'docx' || ext === 'xls' || ext === 'xlsx' ||
    ext === 'ppt' || ext === 'pptx' || ext === 'epub' || ext === 'zip' || ext === 'rar' ||
    ext === '7z' || ext === 'apk' || ext === 'txt' || ext === 'csv' || ext === 'rtf' ||
    ext === 'mobi' || ext === 'tar' || ext === 'gz' || ext === 'bz2' || ext === 'apks' || ext === 'xapk') {
    return 'doc';
  }
  if (ext === 'm3u8' || lower.indexOf('.m3u8') >= 0 || lower.indexOf('mpegurl') >= 0 || lower.indexOf('format=m3u8') >= 0 ||
    lower.indexOf('type=m3u8') >= 0) {
    return 'video';
  }
  if (lower.indexOf('.mpd') >= 0 || lower.indexOf('dash+xml') >= 0) {
    return 'video';
  }
  if (lower.indexOf('.m4s') >= 0) {
    return 'stream';
  }
  // 无扩展名资源：按常见 MIME 查询参数与播放路径识别
  if (lower.indexOf('mime=video') >= 0 || lower.indexOf('mime_type=video') >= 0 || lower.indexOf('mimetype=video') >= 0 ||
    lower.indexOf('mime%3dvideo') >= 0 || lower.indexOf('video%2f') >= 0 || lower.indexOf('mime=video%2f') >= 0 ||
    lower.indexOf('videoplayback') >= 0 || lower.indexOf('/video/mp4') >= 0) {
    return 'video';
  }
  if (lower.indexOf('mime=audio') >= 0 || lower.indexOf('mime_type=audio') >= 0 || lower.indexOf('mimetype=audio') >= 0 ||
    lower.indexOf('mime%3daudio') >= 0 || lower.indexOf('audio%2f') >= 0 || lower.indexOf('audio/mpeg') >= 0) {
    return 'audio';
  }
  if (lower.indexOf('.mp4') >= 0 || lower.indexOf('.webm') >= 0 || lower.indexOf('.m4v') >= 0 ||
    lower.indexOf('.flv') >= 0 || lower.indexOf('.mkv') >= 0) {
    return 'video';
  }
  if (lower.indexOf('.mp3') >= 0 || lower.indexOf('.m4a') >= 0 || lower.indexOf('.aac') >= 0 ||
    lower.indexOf('.flac') >= 0 || lower.indexOf('.wav') >= 0) {
    return 'audio';
  }
  return '';
}

export function sniffKindLabel(kind: string): string {
  if (kind === 'video') {
    return '视频';
  }
  if (kind === 'audio') {
    return '音频';
  }
  if (kind === 'stream') {
    return '流媒体';
  }
  if (kind === 'doc') {
    return '文档';
  }
  return '资源';
}

export function sniffHostOf(url: string): string {
  let s: string = url;
  const scheme: number = s.indexOf('://');
  if (scheme >= 0) {
    s = s.substring(scheme + 3);
  }
  const slash: number = s.indexOf('/');
  if (slash >= 0) {
    s = s.substring(0, slash);
  }
  if (s.indexOf('www.') === 0) {
    s = s.substring(4);
  }
  return s;
}

export function sniffNameOfUrl(url: string): string {
  const clean: string = stripQueryAndHash(url);
  const slash: number = clean.lastIndexOf('/');
  let name: string = slash >= 0 ? clean.substring(slash + 1) : clean;
  try {
    name = decodeURIComponent(name.replace(/\+/g, ' '));
  } catch (e) {
    // 编码异常时保留原始文件名
  }
  if (name.length === 0) {
    name = sniffHostOf(url) + ' 资源';
  }
  if (name.length > 72) {
    const dot: number = name.lastIndexOf('.');
    if (dot > 12 && name.length - dot <= 10) {
      name = name.substring(0, 64) + name.substring(dot);
    } else {
      name = name.substring(0, 72);
    }
  }
  return name;
}

export function createSniffedResource(url: string, hint: string = ''): SniffedResource | undefined {
  let kind: string = sniffKindOfUrl(url);
  const urlExt: string = sniffExtension(url);
  const hintInfo: SniffHintInfo | null = sniffHintInfo(hint);
  if (kind.length === 0 && hintInfo !== null) {
    kind = hintInfo.kind;
  }
  if (kind.length === 0) {
    return undefined;
  }
  let ext: string = urlExt;
  if (ext.length === 0 && hintInfo !== null && hintInfo.ext.length > 0) {
    ext = hintInfo.ext;
  }
  if (ext === 'm3u8' || ext === 'mpd') {
    kind = 'video';
  }
  let name: string = sniffNameOfUrl(url);
  if (urlExt.length === 0 && ext.length > 0) {
    const lowerName: string = name.toLowerCase();
    if (lowerName.lastIndexOf('.' + ext) !== name.length - ext.length - 1) {
      name = name + '.' + ext;
    }
  }
  return {
    url: url,
    name: name,
    host: sniffHostOf(url),
    kind: kind,
    kindLabel: sniffKindLabel(kind),
    ext: ext
  };
}

export function mergeSniffedResource(list: SniffedResource[], url: string, max: number, hint: string = ''): boolean {
  const item: SniffedResource | undefined = createSniffedResource(url, hint);
  if (item === undefined) {
    return false;
  }
  for (let i = 0; i < list.length; i++) {
    if (list[i].url === item.url) {
      if (list[i].ext.length === 0 && item.ext.length > 0) {
        list[i] = item;
        return true;
      }
      if (list[i].kind === 'stream' && item.kind !== 'stream') {
        list[i] = item;
        return true;
      }
      return false;
    }
  }
  list.unshift(item);
  if (list.length > max) {
    list.splice(max, list.length - max);
  }
  return true;
}

export function sniffIsStaticAsset(url: string): boolean {
  const ext: string = sniffExtension(url);
  return ext === 'js' || ext === 'css' || ext === 'png' || ext === 'jpg' || ext === 'jpeg' ||
    ext === 'gif' || ext === 'webp' || ext === 'svg' || ext === 'ico' || ext === 'woff' ||
    ext === 'woff2' || ext === 'ttf' || ext === 'otf' || ext === 'map';
}

export function sniffUrlFlags(url: string): string {
  const lower: string = url.toLowerCase();
  const flags: string[] = [];
  if (lower.indexOf('.m3u8') >= 0 || lower.indexOf('mpegurl') >= 0) {
    flags.push('m3u8');
  }
  if (lower.indexOf('.mpd') >= 0) {
    flags.push('mpd');
  }
  if (lower.indexOf('.m4s') >= 0) {
    flags.push('m4s');
  }
  if (lower.indexOf('videoplayback') >= 0) {
    flags.push('videoplayback');
  }
  if (lower.indexOf('mime=video') >= 0 || lower.indexOf('mime%3dvideo') >= 0 || lower.indexOf('video%2f') >= 0) {
    flags.push('q-video');
  }
  if (lower.indexOf('mime=audio') >= 0 || lower.indexOf('audio%2f') >= 0) {
    flags.push('q-audio');
  }
  if (lower.indexOf('format=m3u8') >= 0 || lower.indexOf('type=m3u8') >= 0) {
    flags.push('q-m3u8');
  }
  return flags.length > 0 ? flags.join(',') : '无';
}

export function sniffRequestDiagLine(url: string, dest: string, accept: string, contentType: string,
  hasRange: boolean, hint: string): string {
  const ext: string = sniffExtension(url);
  const flags: string = sniffUrlFlags(url);
  const ac: string = accept.toLowerCase();
  let acceptKind: string = '无';
  if (ac.indexOf('video/') >= 0) {
    acceptKind = 'video';
  } else if (ac.indexOf('audio/') >= 0) {
    acceptKind = 'audio';
  } else if (ac.indexOf('mpegurl') >= 0) {
    acceptKind = 'mpegurl';
  } else if (ac.indexOf('*/*') >= 0) {
    acceptKind = '*/*';
  } else if (ac.length > 0) {
    acceptKind = 'other';
  }
  let ct: string = contentType.toLowerCase();
  if (ct.indexOf(';') >= 0) {
    ct = ct.substring(0, ct.indexOf(';')).trim();
  }
  if (ct.length > 40) {
    ct = 'other';
  }
  const item: SniffedResource | undefined = createSniffedResource(url, hint);
  const result: string = item === undefined ? '未识别' : (item.kind + '/' + (item.ext.length > 0 ? item.ext : '无后缀'));
  return 'ext=' + (ext.length > 0 ? ext : '无') + ' dest=' + (dest.length > 0 ? dest : '-') +
    ' accept=' + acceptKind + ' range=' + (hasRange ? '是' : '否') + ' ct=' + (ct.length > 0 ? ct : '无') +
    ' flags=' + flags + ' hint=' + (hint.length > 0 ? hint : '无') + ' => ' + result;
}

export function buildSnifferPageScript(): string {
  return "(function(){var out=[];var seen={};function add(u,h){if(!u||typeof u!=='string'){return;}if(u.indexOf('http://')!==0&&u.indexOf('https://')!==0){return;}h=h||'';var key=u+'|'+h;if(seen[key]){return;}seen[key]=1;out.push({url:u,hint:h});}try{var media=document.querySelectorAll('video,audio');for(var i=0;i<media.length;i++){var m=media[i];var mh=m.tagName==='AUDIO'?'audio:':'video:';add(m.currentSrc,mh);add(m.src,mh);var ss=m.querySelectorAll('source');for(var j=0;j<ss.length;j++){add(ss[j].src,mh);add(ss[j].getAttribute('src'),mh);}}var es=performance.getEntriesByType('resource');for(var k=0;k<es.length;k++){var it=es[k].initiatorType||'';var ph=(it==='video'||it==='audio')?it+':':'';add(es[k].name,ph);}var ls=document.querySelectorAll('a[href]');for(var q=0;q<ls.length&&q<400;q++){add(ls[q].href,'');}var metas=document.querySelectorAll('meta[property=\"og:video\"],meta[property=\"og:video:url\"],meta[property=\"og:audio\"],meta[name=\"twitter:player:stream\"]');for(var t=0;t<metas.length;t++){add(metas[t].getAttribute('content')||'','');}if(typeof window.__liuliSniffDrain==='function'){var raw=window.__liuliSniffDrain();var arr=JSON.parse(raw);for(var x=0;x<arr.length;x++){add(arr[x].url,arr[x].hint);}}}catch(e){}return JSON.stringify(out);})()";
}

export function buildSnifferHookScript(): string {
  return "(function(){\n  if(window.__liuliSniffHookReady){return;}\n  window.__liuliSniffHookReady=true;\n  var q=[];var seen={};\n  var diag=[];var diagSeen={};\n  function abs(u){try{return new URL(String(u),location.href).href;}catch(e){return '';}}\n  function looks(u){var s=String(u||'').toLowerCase();return /\\.(m3u8|mpd|mp4|m4s|webm|mov|flv|mkv|mp3|m4a|aac|flac|wav|ogg|opus|pdf|docx?|xlsx?|pptx?|zip|rar|7z|apk|epub)($|[?#&])/.test(s)||s.indexOf('videoplayback')>=0||s.indexOf('mime=video')>=0||s.indexOf('mime=audio')>=0||s.indexOf('mpegurl')>=0;}\n  function hintFromMime(t){if(!t){return '';}t=String(t).toLowerCase();if(t.indexOf('mpegurl')>=0||t.indexOf('m3u8')>=0){return 'stream:m3u8';}if(t.indexOf('dash+xml')>=0){return 'stream:mpd';}if(t.indexOf('video/')>=0){return 'video:'+t.substring(t.indexOf('video/')+6);}if(t.indexOf('audio/')>=0){return 'audio:'+t.substring(t.indexOf('audio/')+6);}return '';}\n  function hasMedia(){try{return !!(document.querySelector('video,audio'));}catch(e){return false;}}\n  function genericCt(t){t=String(t||'').toLowerCase();return t.indexOf('octet-stream')>=0||t.indexOf('binary')>=0;}\n  function push(u,h){u=abs(u);if(!u){return;}if(u.indexOf('http://')!==0&&u.indexOf('https://')!==0){return;}h=h||'';if(!h&&!looks(u)){return;}var key=u+'|'+h;if(seen[key]){return;}seen[key]=1;q.push({url:u,hint:h});if(q.length>160){q.shift();}}\n  function pathExt(u){try{var p=new URL(String(u),location.href).pathname;var last=p.substring(p.lastIndexOf('/')+1);var d=last.lastIndexOf('.');if(d>=0&&last.length-d<=10){return last.substring(d+1).toLowerCase();}return '';}catch(e){return '';}}\n  function flagsOf(u){var s=String(u||'').toLowerCase();var f=[];if(s.indexOf('.m3u8')>=0||s.indexOf('mpegurl')>=0){f.push('m3u8');}if(s.indexOf('.mpd')>=0){f.push('mpd');}if(s.indexOf('.m4s')>=0){f.push('m4s');}if(s.indexOf('videoplayback')>=0){f.push('videoplayback');}if(s.indexOf('mime=video')>=0||s.indexOf('mime%3dvideo')>=0||s.indexOf('video%2f')>=0){f.push('q-video');}if(s.indexOf('mime=audio')>=0||s.indexOf('audio%2f')>=0){f.push('q-audio');}if(s.indexOf('format=m3u8')>=0||s.indexOf('type=m3u8')>=0){f.push('q-m3u8');}return f.join(',')||'无';}\n  function diagPush(u,ct,status,len,via){try{var e=pathExt(u);var c=String(ct||'').toLowerCase();if(c.indexOf(';')>=0){c=c.substring(0,c.indexOf(';')).trim();}var fl=flagsOf(u);var size=Number(len)||0;if(!e&&fl==='无'&&!c&&!(size>65536)){return;}var bucket='未知';if(size>1048576){bucket='大于1MB';}else if(size>65536){bucket=Math.round(size/1024)+'KB';}else if(size>0){bucket='小于64KB';}var line='via='+via+' ext='+(e||'无')+' ct='+(c||'无')+' status='+(status||'-')+' size='+bucket+' flags='+fl;if(diagSeen[line]){return;}diagSeen[line]=1;diag.push(line);if(diag.length>120){diag.shift();}}catch(e){}}\n  window.__liuliSniffDrain=function(){var r=q;q=[];seen={};return JSON.stringify(r);};\n  window.__liuliSniffDiagDrain=function(){return JSON.stringify(diag);};\n  try{\n    if(window.fetch){\n      var of=window.fetch;\n      window.fetch=function(input,init){\n        var u='';try{u=typeof input==='string'?input:(input&&input.url?input.url:'');}catch(e){}\n        if(u){push(u,'');}\n        var p=of.apply(this,arguments);\n        try{\n          p.then(function(res){\n            try{\n              if(res&&res.headers){\n                var ct=res.headers.get('content-type')||'';\n                var h=hintFromMime(ct);\n                if(!h&&res.status===206&&genericCt(ct)&&hasMedia()){h='video:';}\n                if(h){push(res.url||u,h);}\n                diagPush(res.url||u,ct,res.status,res.headers.get('content-length')||'','fetch');\n              }\n            }catch(e){}\n          });\n        }catch(e){}\n        return p;\n      };\n    }\n  }catch(e){}\n  try{\n    var XO=XMLHttpRequest.prototype.open;\n    XMLHttpRequest.prototype.open=function(m,u){try{this.__liuliU=u;push(u,'');}catch(e){}return XO.apply(this,arguments);};\n    var XS=XMLHttpRequest.prototype.send;\n    XMLHttpRequest.prototype.send=function(){\n      var x=this;\n      try{\n        x.addEventListener('load',function(){\n          try{\n            var ct=x.getResponseHeader('Content-Type')||'';\n            var h=hintFromMime(ct);\n            if(!h&&x.status===206&&genericCt(ct)&&hasMedia()){h='video:';}\n            if(h){push(x.responseURL||x.__liuliU,h);}\n            diagPush(x.responseURL||x.__liuliU,ct,x.status,x.getResponseHeader('Content-Length')||'','xhr');\n          }catch(e){}\n        });\n      }catch(e){}\n      return XS.apply(this,arguments);\n    };\n  }catch(e){}\n  try{\n    var d=Object.getOwnPropertyDescriptor(HTMLMediaElement.prototype,'src');\n    if(d&&d.set&&d.get){\n      Object.defineProperty(HTMLMediaElement.prototype,'src',{configurable:true,enumerable:d.enumerable,get:d.get,set:function(v){try{push(v,this.tagName==='AUDIO'?'audio:':'video:');}catch(e){}return d.set.call(this,v);}});\n    }\n  }catch(e){}\n  try{\n    if(window.PerformanceObserver){\n      var po=new PerformanceObserver(function(list){\n        var es=list.getEntries();\n        for(var i=0;i<es.length;i++){\n          var e=es[i];\n          var it=e.initiatorType||'';\n          if(it==='video'||it==='audio'){push(e.name,it+':');}\n          var sz=e.decodedBodySize||e.transferSize||0;\n          if(sz>65536||pathExt(e.name)){diagPush(e.name,'',0,sz,'perf-'+(it||'other'));}\n        }\n      });\n      po.observe({entryTypes:['resource']});\n    }\n  }catch(e){}\n})();";
}

export function sniffCountByKind(list: SniffedResource[], kind: string): number {
  if (kind === 'all') {
    return list.length;
  }
  let n: number = 0;
  for (let i = 0; i < list.length; i++) {
    if (list[i].kind === kind) {
      n++;
    }
  }
  return n;
}
