// 轻量版油猴脚本（UserScript）：元数据解析、URL 匹配、注入包装

export interface UserScript {
  id: string;
  name: string;
  namespace: string;
  description: string;
  version: string;
  matches: string[];
  includes: string[];
  excludes: string[];
  runAt: string;
  enabled: boolean;
  code: string;
}

export interface ParsedUserScript {
  name: string;
  namespace: string;
  description: string;
  version: string;
  matches: string[];
  includes: string[];
  excludes: string[];
  runAt: string;
  code: string;
}

interface UserScriptMeta {
  id: string;
  name: string;
  namespace: string;
  matches: string[];
  includes: string[];
  excludes: string[];
}

interface WrapperInfoScript {
  name: string;
  namespace: string;
  version: string;
  description: string;
}

interface WrapperInfoPayload {
  scriptHandler: string;
  version: string;
  script: WrapperInfoScript;
}

export const USER_SCRIPT_RUN_START: string = 'document-start';
export const USER_SCRIPT_RUN_END: string = 'document-end';

export function newUserScriptId(): string {
  return 'us' + Date.now().toString() + Math.floor(Math.random() * 1000000).toString();
}

export function createEmptyUserScript(): UserScript {
  return {
    id: '',
    name: '',
    namespace: '',
    description: '',
    version: '1.0.0',
    matches: [],
    includes: [],
    excludes: [],
    runAt: USER_SCRIPT_RUN_END,
    enabled: true,
    code: ''
  };
}

export function normalizeScriptLines(text: string): string[] {
  const out: string[] = [];
  const lines: string[] = text.split('\n');
  for (let i = 0; i < lines.length; i++) {
    const line: string = lines[i].trim();
    if (line.length === 0) {
      continue;
    }
    if (line.indexOf('//') === 0) {
      continue;
    }
    for (let j = 0; j < line.split(',').length; j++) {
      const piece: string = line.split(',')[j].trim();
      if (piece.length > 0 && out.indexOf(piece) < 0) {
        out.push(piece);
      }
    }
  }
  return out;
}

export function scriptRulesText(lines: string[]): string {
  return lines.join('\n');
}

function normalizeRunAt(v: string): string {
  const s: string = v.trim().toLowerCase();
  if (s === 'document-start' || s === 'start') {
    return USER_SCRIPT_RUN_START;
  }
  return USER_SCRIPT_RUN_END;
}

function normalizeStringArray(raw: string[] | undefined): string[] {
  const out: string[] = [];
  if (raw === undefined || !Array.isArray(raw)) {
    return out;
  }
  for (let i = 0; i < raw.length; i++) {
    const v: string = typeof raw[i] === 'string' ? raw[i].trim() : '';
    if (v.length > 0 && out.indexOf(v) < 0) {
      out.push(v);
    }
  }
  return out;
}

export function normalizeUserScripts(raw: UserScript[]): UserScript[] {
  const out: UserScript[] = [];
  if (raw === undefined || raw === null || !Array.isArray(raw)) {
    return out;
  }
  const ids: string[] = [];
  for (let i = 0; i < raw.length; i++) {
    const item: UserScript = raw[i];
    if (item === null || item === undefined) {
      continue;
    }
    let id: string = typeof item.id === 'string' && item.id.length > 0 ? item.id : newUserScriptId();
    while (ids.indexOf(id) >= 0) {
      id = newUserScriptId();
    }
    ids.push(id);
    const name: string = typeof item.name === 'string' && item.name.trim().length > 0 ? item.name.trim() : '未命名脚本';
    const matches: string[] = normalizeStringArray(item.matches);
    if (matches.length === 0) {
      const includes: string[] = normalizeStringArray(item.includes);
      for (let j = 0; j < includes.length; j++) {
        matches.push(includes[j]);
      }
    }
    out.push({
      id: id,
      name: name,
      namespace: typeof item.namespace === 'string' ? item.namespace.trim() : '',
      description: typeof item.description === 'string' ? item.description : '',
      version: typeof item.version === 'string' && item.version.trim().length > 0 ? item.version.trim() : '1.0.0',
      matches: matches,
      includes: [],
      excludes: normalizeStringArray(item.excludes),
      runAt: normalizeRunAt(typeof item.runAt === 'string' ? item.runAt : USER_SCRIPT_RUN_END),
      enabled: item.enabled !== false,
      code: typeof item.code === 'string' ? item.code : ''
    });
  }
  return out;
}

// 解析标准 .user.js 文件的元数据块；格式不完整时返回 null
export function parseUserScriptSource(source: string): ParsedUserScript | null {
  const text: string = source.split('\r').join('');
  const start: number = text.indexOf('==UserScript==');
  if (start < 0) {
    return null;
  }
  const end: number = text.indexOf('==/UserScript==', start);
  if (end < 0) {
    return null;
  }
  let headerStart: number = text.lastIndexOf('\n', start);
  if (headerStart < 0) {
    headerStart = 0;
  }
  const header: string = text.substring(headerStart, end);
  const lines: string[] = header.split('\n');
  let name: string = '';
  let nameZh: string = '';
  let namespace: string = '';
  let description: string = '';
  let version: string = '1.0.0';
  let runAt: string = USER_SCRIPT_RUN_END;
  const matches: string[] = [];
  const includes: string[] = [];
  const excludes: string[] = [];
  for (let i = 0; i < lines.length; i++) {
    const line: string = lines[i].trim();
    if (line.indexOf('//') !== 0) {
      continue;
    }
    let body: string = line.substring(2).trim();
    if (body.indexOf('@') !== 0) {
      continue;
    }
    const parts: string[] = body.split(' ');
    const key: string = parts[0].trim();
    const values: string[] = [];
    for (let j = 1; j < parts.length; j++) {
      if (parts[j].length > 0) {
        values.push(parts[j]);
      }
    }
    const value: string = values.join(' ').trim();
    if (value.length === 0) {
      continue;
    }
    if (key === '@name') {
      if (name.length === 0) {
        name = value;
      }
    } else if (key === '@name:zh-CN' || key === '@name:zh') {
      nameZh = value;
    } else if (key === '@namespace') {
      namespace = value;
    } else if (key === '@description') {
      description = value;
    } else if (key === '@version') {
      version = value;
    } else if (key === '@match') {
      if (matches.indexOf(value) < 0) {
        matches.push(value);
      }
    } else if (key === '@include') {
      if (includes.indexOf(value) < 0) {
        includes.push(value);
      }
    } else if (key === '@exclude') {
      if (excludes.indexOf(value) < 0) {
        excludes.push(value);
      }
    } else if (key === '@run-at') {
      runAt = normalizeRunAt(value);
    }
  }
  if (name.length === 0) {
    name = nameZh;
  }
  const tailStart: number = text.indexOf('\n', end);
  const code: string = tailStart >= 0 ? text.substring(tailStart + 1).trim() : '';
  if (name.length === 0 || (matches.length === 0 && includes.length === 0) || code.length === 0) {
    return null;
  }
  return {
    name: name,
    namespace: namespace,
    description: description,
    version: version,
    matches: matches,
    includes: includes,
    excludes: excludes,
    runAt: runAt,
    code: code
  };
}

// * 通配符匹配，大小写不敏感，足够覆盖常见 @match / @include 规则
export function wildcardMatch(url: string, pattern: string): boolean {
  const u: string = url.toLowerCase();
  const p: string = pattern.toLowerCase();
  let i: number = 0;
  let j: number = 0;
  let star: number = -1;
  let mark: number = 0;
  while (i < u.length) {
    if (j < p.length && p.charAt(j) === u.charAt(i)) {
      i++;
      j++;
    } else if (j < p.length && p.charAt(j) === '*') {
      star = j;
      mark = i;
      j++;
    } else if (star !== -1) {
      j = star + 1;
      mark++;
      i = mark;
    } else {
      return false;
    }
  }
  while (j < p.length && p.charAt(j) === '*') {
    j++;
  }
  return j === p.length;
}

export function userScriptMatchesUrl(script: UserScript, url: string): boolean {
  let included: boolean = false;
  for (let i = 0; i < script.matches.length; i++) {
    if (wildcardMatch(url, script.matches[i])) {
      included = true;
      break;
    }
  }
  if (!included) {
    for (let i = 0; i < script.includes.length; i++) {
      if (wildcardMatch(url, script.includes[i])) {
        included = true;
        break;
      }
    }
  }
  if (!included) {
    return false;
  }
  for (let i = 0; i < script.excludes.length; i++) {
    if (wildcardMatch(url, script.excludes[i])) {
      return false;
    }
  }
  return true;
}

export function userScriptMatchSummary(script: UserScript): string {
  const all: string[] = [];
  for (let i = 0; i < script.matches.length; i++) {
    all.push(script.matches[i]);
  }
  for (let i = 0; i < script.includes.length; i++) {
    if (all.indexOf(script.includes[i]) < 0) {
      all.push(script.includes[i]);
    }
  }
  if (all.length === 0) {
    return '未设置匹配规则';
  }
  if (all.length === 1) {
    return all[0];
  }
  return all[0] + ' 等 ' + all.length.toString() + ' 条';
}

// 生成注入到 Web 的包装脚本：URL 命中检查 + 基础 GM API + 沙箱隔离
export function buildUserScriptWrapper(script: UserScript): string {
  const wrapperInfo: WrapperInfoPayload = {
    scriptHandler: 'LiuliBrowser',
    version: '1.1.0',
    script: {
      name: script.name,
      namespace: script.namespace,
      version: script.version,
      description: script.description
    }
  };
  const info: string = JSON.stringify(wrapperInfo);
  const allIncludes: string[] = [];
  for (let i = 0; i < script.matches.length; i++) {
    allIncludes.push(script.matches[i]);
  }
  for (let i = 0; i < script.includes.length; i++) {
    if (allIncludes.indexOf(script.includes[i]) < 0) {
      allIncludes.push(script.includes[i]);
    }
  }
  const metaWithAll: UserScriptMeta = {
    id: script.id,
    name: script.name,
    namespace: script.namespace,
    matches: allIncludes,
    includes: [],
    excludes: script.excludes
  };
  let js: string = '(function(){';
  js += 'var M=' + JSON.stringify(metaWithAll) + ';';
  js += "function W(u,p){var i=0,j=0,st=-1,sp=0;while(i<u.length){if(j<p.length&&p.charAt(j)===u.charAt(i)){i++;j++;}else if(j<p.length&&p.charAt(j)==='*'){st=j++;sp=i;}else if(st!==-1){j=st+1;i=++sp;}else{return false;}}while(j<p.length&&p.charAt(j)==='*'){j++;}return j===p.length;}";
  js += "function PM(u,ps){var x=String(u).toLowerCase();for(var i=0;i<ps.length;i++){if(W(x,String(ps[i]).toLowerCase())){return true;}}return false;}";
  js += 'var U=String(location.href);';
  js += 'if(!PM(U,M.matches)){return;}';
  js += 'if(PM(U,M.excludes)){return;}';
  js += "var K='__liuli_gm_'+encodeURIComponent(String(M.namespace||''))+'|'+String(M.id)+'|';";
  js += "function G(k,d){try{var r=localStorage.getItem(K+String(k));if(r===null){return d;}var o=JSON.parse(r);return o&&Object.prototype.hasOwnProperty.call(o,'v')?o.v:d;}catch(e){return d;}}";
  js += "function S(k,v){try{localStorage.setItem(K+String(k),JSON.stringify({v:v}));}catch(e){}}";
  js += "function D(k){try{localStorage.removeItem(K+String(k));}catch(e){}}";
  js += "function L(){var a=[];try{for(var i=0;i<localStorage.length;i++){var k=localStorage.key(i);if(k&&k.indexOf(K)===0){a.push(k.substring(K.length));}}}catch(e){}return a;}";
  js += "function A(css){try{var s=document.createElement('style');s.textContent=String(css);var h=document.head||document.documentElement;if(h){h.appendChild(s);}else{document.addEventListener('DOMContentLoaded',function(){try{(document.head||document.documentElement).appendChild(s);}catch(e){}});}return s;}catch(e){return null;}}";
  js += "function LG(){try{var a=['[流璃脚本] '+M.name];for(var i=0;i<arguments.length;i++){a.push(arguments[i]);}console.log.apply(console,a);}catch(e){}}";
  js += "function OP(u){try{window.open(String(u),'_blank');}catch(e){}}";
  js += "function NT(o){try{var t=typeof o==='string'?o:(o&&o.text?o.text:'');console.log('[流璃脚本通知] '+M.name+': '+t);}catch(e){}}";
  js += 'var I=' + info + ';';
  js += 'try{(function(GM_getValue,GM_setValue,GM_deleteValue,GM_listValues,GM_addStyle,GM_log,GM_openInTab,GM_notification,GM_info,unsafeWindow){';
  js += script.code;
  js += "\n}).call(window,G,S,D,L,A,LG,OP,NT,I,window);}catch(e){try{console.error('[流璃脚本错误] '+M.name,e);}catch(x){}}";
  js += '})();';
  return js;
}

// 内置常用脚本库：一键添加到已安装脚本，可继续编辑或删除
export interface BuiltinUserScript {
  key: string;
  name: string;
  description: string;
  version: string;
  runAt: string;
  matches: string[];
  code: string;
}

export function builtinUserScriptId(key: string): string {
  return 'builtin-' + key;
}

export function findBuiltinUserScript(key: string): BuiltinUserScript | null {
  for (let i = 0; i < BUILTIN_USER_SCRIPTS.length; i++) {
    if (BUILTIN_USER_SCRIPTS[i].key === key) {
      return BUILTIN_USER_SCRIPTS[i];
    }
  }
  return null;
}

export function createUserScriptFromBuiltin(b: BuiltinUserScript): UserScript {
  return {
    id: builtinUserScriptId(b.key),
    name: b.name,
    namespace: 'liuli.builtin',
    description: b.description,
    version: b.version,
    matches: b.matches.slice(),
    includes: [],
    excludes: [],
    runAt: b.runAt,
    enabled: true,
    code: b.code
  };
}

function joinScript(lines: string[]): string {
  return lines.join('\n');
}

export function syncInstalledBuiltinScripts(scripts: UserScript[]): UserScript[] {
  const out: UserScript[] = [];
  for (let i = 0; i < scripts.length; i++) {
    const item: UserScript = scripts[i];
    if (item.namespace === 'liuli.builtin' && item.id.indexOf('builtin-') === 0) {
      const key: string = item.id.substring(8);
      const builtin: BuiltinUserScript | null = findBuiltinUserScript(key);
      if (builtin !== null) {
        if (item.version !== builtin.version || item.code !== builtin.code || item.name !== builtin.name) {
          const fresh: UserScript = createUserScriptFromBuiltin(builtin);
          fresh.enabled = item.enabled;
          out.push(fresh);
        } else {
          out.push(item);
        }
        continue;
      }
    }
    out.push(item);
  }
  return out;
}

export const BUILTIN_USER_SCRIPTS: BuiltinUserScript[] = [
  {
    key: 'copy-unlock',
    name: '解除复制限制',
    description: '解除网页禁止选中、复制、剪切和右键菜单的限制',
    version: '1.0.0',
    runAt: USER_SCRIPT_RUN_END,
    matches: ['*://*/*'],
    code: joinScript([
      "(function(){",
      "  GM_addStyle('*{-webkit-user-select:text!important;user-select:text!important;-webkit-touch-callout:default!important}');",
      "  function clear(node){ if(!node){ return; } try{ node.oncopy=null; node.oncut=null; node.oncontextmenu=null; node.onselectstart=null; node.ondragstart=null; }catch(e){} }",
      "  clear(document); clear(document.documentElement); clear(document.body);",
      "  var types=['copy','cut','contextmenu','selectstart'];",
      "  for(var i=0;i<types.length;i++){",
      "    window.addEventListener(types[i],function(e){ try{ e.stopPropagation(); }catch(x){} },true);",
      "  }",
      "  document.addEventListener('DOMContentLoaded',function(){ clear(document.body); });",
      "})();"
    ])
  },
  {
    key: 'image-zoom',
    name: '图片双击放大',
    description: '双击网页图片全屏查看，点击遮罩或按 Esc 关闭',
    version: '1.0.0',
    runAt: USER_SCRIPT_RUN_END,
    matches: ['*://*/*'],
    code: joinScript([
      "(function(){",
      "  var box=null;",
      "  function close(){ if(box&&box.parentNode){ box.parentNode.removeChild(box); } box=null; }",
      "  function open(src){",
      "    close();",
      "    box=document.createElement('div');",
      "    box.id='__liuli_img_lightbox';",
      "    box.style.cssText='position:fixed;inset:0;z-index:2147483647;background:rgba(0,0,0,.88);display:flex;align-items:center;justify-content:center;padding:16px;box-sizing:border-box;cursor:zoom-out;';",
      "    var img=document.createElement('img');",
      "    img.src=src;",
      "    img.style.cssText='max-width:100%;max-height:100%;object-fit:contain;border-radius:8px;box-shadow:0 12px 40px rgba(0,0,0,.5);';",
      "    box.appendChild(img);",
      "    box.addEventListener('click',function(e){ e.preventDefault(); e.stopPropagation(); close(); },true);",
      "    (document.body||document.documentElement).appendChild(box);",
      "  }",
      "  document.addEventListener('dblclick',function(e){",
      "    var t=e.target;",
      "    while(t&&t!==document.body&&(!t.tagName||t.tagName.toLowerCase()!=='img')){ t=t.parentElement; }",
      "    if(!t||!t.tagName||t.tagName.toLowerCase()!=='img'){ return; }",
      "    if((t.naturalWidth||0)<120||(t.naturalHeight||0)<120){ return; }",
      "    var src=t.currentSrc||t.src;",
      "    if(!src){ return; }",
      "    e.preventDefault(); e.stopPropagation(); open(src);",
      "  },true);",
      "  window.addEventListener('keydown',function(e){ if(e.key==='Escape'){ close(); } },true);",
      "})();"
    ])
  },
  {
    key: 'eye-care',
    name: '网页护眼模式',
    description: '在网页上方叠加一层柔和暖色滤镜，不改变页面布局',
    version: '1.0.0',
    runAt: USER_SCRIPT_RUN_END,
    matches: ['*://*/*'],
    code: joinScript([
      "(function(){",
      "  var old=document.getElementById('__liuli_eye_care');",
      "  if(old&&old.parentNode){ old.parentNode.removeChild(old); }",
      "  var d=document.createElement('div');",
      "  d.id='__liuli_eye_care';",
      "  d.style.cssText='position:fixed;inset:0;pointer-events:none;z-index:2147483646;background:#ffd68c;opacity:.12;mix-blend-mode:multiply;';",
      "  function add(){ if(document.getElementById('__liuli_eye_care')){ return; } (document.body||document.documentElement).appendChild(d); }",
      "  if(document.body){ add(); }else{ document.addEventListener('DOMContentLoaded',add); }",
      "})();"
    ])
  },
  {
    key: 'video-speed',
    name: '视频倍速按钮',
    description: '网页有视频时显示圆形毛玻璃倍速按钮，按钮内标当前倍速，点按展开 0.5x / 0.75x / 1.0x / 1.25x / 1.5x / 2.0x / 3.0x；可触摸拖动并吸附左右边缘，支持手动隐藏或跟随工具栏一起显示/隐藏',
    version: '1.4.0',
    runAt: USER_SCRIPT_RUN_END,
    matches: ['*://*/*'],
    code: joinScript([
      "(function(){",
      "  var rates=[0.5,0.75,1.0,1.25,1.5,2.0,3.0];",
      "  var rate=Number(GM_getValue('rate',1));",
      "  if(!(rate>0)){ rate=1; }",
      "  var follow=GM_getValue('followToolbar',false)===true;",
      "  if(typeof window.__liuliToolbarVisible==='undefined'){ window.__liuliToolbarVisible=true; }",
      "  var GLASS='background:linear-gradient(135deg,rgba(255,255,255,.52),rgba(255,255,255,.24) 55%,rgba(255,255,255,.34));-webkit-backdrop-filter:blur(22px) saturate(180%);backdrop-filter:blur(22px) saturate(180%);border:0.8px solid rgba(255,255,255,.62);box-shadow:inset 0 1px 0 rgba(255,255,255,.72),inset 0 -1px 0 rgba(255,255,255,.16),0 8px 22px rgba(18,22,50,.24);';",
      "  var wrap=null,btn=null,panel=null,toast=null,followItem=null;",
      "  var placed=false,posX=0,posY=0,hidden=false;",
      "  var drag=null,justDragged=false,mouseDrag=false,suppressClickUntil=0;",
      "  function label(){ return (rate===1?'1.0':String(rate))+'x'; }",
      "  function toolbarShown(){ try{ return window.__liuliToolbarVisible!==false; }catch(e){ return true; } }",
      "  function apply(){",
      "    var vs=document.querySelectorAll('video');",
      "    for(var i=0;i<vs.length;i++){",
      "      try{ if(Math.abs((vs[i].playbackRate||1)-rate)>0.01){ vs[i].playbackRate=rate; } }catch(e){}",
      "    }",
      "  }",
      "  function paint(){",
      "    if(!btn||!panel){ return; }",
      "    btn.textContent=label();",
      "    btn.setAttribute('aria-label','当前倍速 '+label());",
      "    var items=panel.children;",
      "    for(var i=0;i<items.length;i++){",
      "      var item=items[i];",
      "      var r=parseFloat(item.getAttribute('data-rate'));",
      "      if(isNaN(r)){ continue; }",
      "      var on=Math.abs(r-rate)<0.01;",
      "      item.style.background=on?'rgba(10,132,255,.92)':'transparent';",
      "      item.style.color=on?'#FFFFFF':'#14171F';",
      "      item.style.boxShadow=on?'inset 0 1px 0 rgba(255,255,255,.35)':'none';",
      "    }",
      "    if(followItem){",
      "      followItem.textContent='跟随工具栏 · '+(follow?'开':'关');",
      "      followItem.style.color=follow?'#0A84FF':'#14171F';",
      "      followItem.style.background=follow?'rgba(10,132,255,.12)':'transparent';",
      "    }",
      "  }",
      "  function place(x,y){",
      "    if(!wrap){ return; }",
      "    var w=wrap.offsetWidth||46;",
      "    var h=wrap.offsetHeight||46;",
      "    var maxX=Math.max(8,window.innerWidth-w-8);",
      "    var maxY=Math.max(8,window.innerHeight-h-8);",
      "    posX=Math.max(8,Math.min(maxX,x));",
      "    posY=Math.max(8,Math.min(maxY,y));",
      "    wrap.style.setProperty('left',Math.round(posX)+'px','important');",
      "    wrap.style.setProperty('top',Math.round(posY)+'px','important');",
      "  }",
      "  function savePos(){",
      "    var w=wrap.offsetWidth||46;",
      "    var h=wrap.offsetHeight||46;",
      "    var availX=Math.max(1,window.innerWidth-w-16);",
      "    var availY=Math.max(1,window.innerHeight-h-16);",
      "    GM_setValue('speedPos',{rx:(posX-8)/availX,ry:(posY-8)/availY});",
      "  }",
      "  function restorePos(){",
      "    var saved=GM_getValue('speedPos',null);",
      "    if(saved&&typeof saved==='object'){",
      "      var w=wrap.offsetWidth||46;",
      "      var h=wrap.offsetHeight||46;",
      "      var availX=Math.max(1,window.innerWidth-w-16);",
      "      var availY=Math.max(1,window.innerHeight-h-16);",
      "      place(8+(Number(saved.rx)||0)*availX,8+(Number(saved.ry)||0)*availY);",
      "    }else{",
      "      var w2=wrap.offsetWidth||46;",
      "      var h2=wrap.offsetHeight||46;",
      "      place(window.innerWidth-w2-12,window.innerHeight-h2-96);",
      "    }",
      "  }",
      "  function alignPanel(){",
      "    if(!panel){ return; }",
      "    if(posX<116){ panel.style.left='0'; panel.style.right='auto'; }else{ panel.style.right='0'; panel.style.left='auto'; }",
      "    var need=panel.offsetHeight||280;",
      "    var below=window.innerHeight-posY-54;",
      "    if(posY>=need&&posY>=below){ panel.style.bottom='calc(100% + 8px)'; panel.style.top='auto'; }else{ panel.style.top='calc(100% + 8px)'; panel.style.bottom='auto'; }",
      "  }",
      "  function togglePanel(){",
      "    if(!panel){ return; }",
      "    if(panel.style.display==='block'){ panel.style.display='none'; }",
      "    else{ panel.style.display='block'; alignPanel(); }",
      "  }",
      "  function showToast(msg){",
      "    try{",
      "      if(!toast){",
      "        toast=document.createElement('div');",
      "        toast.style.cssText='position:fixed;left:50%;bottom:120px;transform:translateX(-50%);z-index:2147483647;padding:8px 14px;border-radius:14px;font-size:12px;color:#FFFFFF;background:rgba(20,23,31,.86);white-space:nowrap;pointer-events:none;';",
      "        (document.documentElement||document.body).appendChild(toast);",
      "      }",
      "      toast.textContent=msg;",
      "      toast.style.display='block';",
      "      setTimeout(function(){ if(toast){ toast.style.display='none'; } },1800);",
      "    }catch(e){}",
      "  }",
      "  function hideButton(){",
      "    hidden=true;",
      "    if(panel){ panel.style.display='none'; }",
      "    if(wrap){ wrap.style.display='none'; }",
      "    showToast('倍速按钮已隐藏，刷新页面恢复');",
      "  }",
      "  function point(e){ return (e.touches&&e.touches[0])?e.touches[0]:e; }",
      "  function beginDrag(p){ drag={sx:p.clientX,sy:p.clientY,ox:posX,oy:posY,moved:false}; }",
      "  function moveDrag(e){",
      "    if(!drag){ return; }",
      "    var p=point(e);",
      "    if(!p){ return; }",
      "    var dx=p.clientX-drag.sx;",
      "    var dy=p.clientY-drag.sy;",
      "    if(!drag.moved){",
      "      if(Math.abs(dx)+Math.abs(dy)<=8){ return; }",
      "      drag.moved=true;",
      "      wrap.style.transition='none';",
      "      if(panel){ panel.style.display='none'; }",
      "    }",
      "    if(e.cancelable){ e.preventDefault(); }",
      "    place(drag.ox+dx,drag.oy+dy);",
      "  }",
      "  function endDrag(e,fromTouch){",
      "    if(!drag){ return; }",
      "    var moved=drag.moved;",
      "    drag=null;",
      "    if(!moved){",
      "      if(fromTouch){ togglePanel(); suppressClickUntil=Date.now()+450; }",
      "      return;",
      "    }",
      "    justDragged=true;",
      "    suppressClickUntil=Date.now()+450;",
      "    setTimeout(function(){ justDragged=false; },450);",
      "    var w=wrap.offsetWidth||46;",
      "    var targetX=(posX+w/2<window.innerWidth/2)?10:(window.innerWidth-w-10);",
      "    wrap.style.transition='left .22s cubic-bezier(.2,.8,.3,1),top .22s cubic-bezier(.2,.8,.3,1)';",
      "    place(targetX,posY);",
      "    savePos();",
      "    alignPanel();",
      "    setTimeout(function(){ if(wrap){ wrap.style.transition=''; } },260);",
      "  }",
      "  function build(){",
      "    if(wrap){ return; }",
      "    var root=document.documentElement||document.body;",
      "    if(!root){ return; }",
      "    wrap=document.createElement('div');",
      "    wrap.id='__liuli_speed_wrap';",
      "    wrap.style.cssText='position:fixed !important;left:0 !important;top:0 !important;z-index:2147483647 !important;font-family:sans-serif;user-select:none;-webkit-user-select:none;-webkit-touch-callout:none;display:none;pointer-events:auto;';",
      "    panel=document.createElement('div');",
      "    panel.id='__liuli_speed_panel';",
      "    panel.style.cssText='display:none;position:absolute;bottom:calc(100% + 8px);right:0;min-width:118px;box-sizing:border-box;padding:6px;border-radius:18px;'+GLASS;",
      "    for(var i=0;i<rates.length;i++){",
      "      (function(r){",
      "        var item=document.createElement('div');",
      "        item.textContent=(r===1?'1.0':String(r))+'x';",
      "        item.setAttribute('data-rate',String(r));",
      "        item.style.cssText='margin:2px 0;padding:9px 14px;border-radius:12px;font-size:13px;font-weight:600;text-align:center;white-space:nowrap;cursor:pointer;';",
      "        item.addEventListener('click',function(e){",
      "          e.preventDefault(); e.stopPropagation();",
      "          rate=r; GM_setValue('rate',rate); apply(); paint();",
      "          panel.style.display='none';",
      "        },true);",
      "        panel.appendChild(item);",
      "      })(rates[i]);",
      "    }",
      "    var sep=document.createElement('div');",
      "    sep.style.cssText='height:1px;margin:4px 2px;background:rgba(20,23,31,.12);';",
      "    panel.appendChild(sep);",
      "    followItem=document.createElement('div');",
      "    followItem.id='__liuli_speed_follow';",
      "    followItem.style.cssText='margin:2px 0;padding:8px 12px;border-radius:12px;font-size:12px;font-weight:600;text-align:center;white-space:nowrap;cursor:pointer;';",
      "    followItem.addEventListener('click',function(e){",
      "      e.preventDefault(); e.stopPropagation();",
      "      follow=!follow; GM_setValue('followToolbar',follow); paint(); ensure();",
      "      showToast(follow?'已开启：倍速按钮跟随工具栏显示/隐藏':'已关闭：倍速按钮恢复独立显示');",
      "    },true);",
      "    panel.appendChild(followItem);",
      "    var hideItem=document.createElement('div');",
      "    hideItem.textContent='隐藏按钮';",
      "    hideItem.style.cssText='margin:2px 0;padding:8px 14px;border-radius:12px;font-size:12px;font-weight:600;text-align:center;white-space:nowrap;cursor:pointer;color:#C0392B;';",
      "    hideItem.addEventListener('click',function(e){",
      "      e.preventDefault(); e.stopPropagation();",
      "      hideButton();",
      "    },true);",
      "    panel.appendChild(hideItem);",
      "    btn=document.createElement('div');",
      "    btn.id='__liuli_speed_btn';",
      "    btn.style.cssText='box-sizing:border-box;width:46px;height:46px;line-height:44px;padding:0;border-radius:50%;font-size:12px;font-weight:700;text-align:center;color:#14171F;white-space:nowrap;cursor:pointer;touch-action:none;-webkit-user-select:none;-webkit-touch-callout:none;'+GLASS;",
      "    btn.addEventListener('click',function(e){",
      "      e.preventDefault(); e.stopPropagation();",
      "      if(Date.now()<suppressClickUntil||justDragged){ return; }",
      "      togglePanel();",
      "    },true);",
      "    btn.addEventListener('mousedown',function(e){",
      "      if(e.button!==0){ return; }",
      "      if(Date.now()<suppressClickUntil){ return; }",
      "      mouseDrag=true; beginDrag(e); e.preventDefault(); e.stopPropagation();",
      "    });",
      "    wrap.appendChild(panel);",
      "    wrap.appendChild(btn);",
      "    root.appendChild(wrap);",
      "  }",
      "  function ensure(){",
      "    build();",
      "    if(!wrap){ return; }",
      "    var root=document.documentElement||document.body;",
      "    if(root&&wrap.parentNode!==root){ root.appendChild(wrap); }",
      "    var hasVideo=document.querySelectorAll('video').length>0;",
      "    var show=hasVideo&&!hidden&&(!follow||toolbarShown());",
      "    if(show){",
      "      wrap.style.display='block';",
      "      if(!placed){ restorePos(); placed=true; }",
      "      alignPanel(); paint(); apply();",
      "    }else{",
      "      wrap.style.display='none';",
      "      if(panel){ panel.style.display='none'; }",
      "    }",
      "  }",
      "  function onTouchStart(e){",
      "    if(!wrap||hidden||wrap.style.display==='none'){ return; }",
      "    if(btn&&(e.target===btn||(btn.contains&&btn.contains(e.target)))){",
      "      var p=point(e);",
      "      if(!p){ return; }",
      "      beginDrag(p);",
      "      e.stopPropagation();",
      "    }",
      "  }",
      "  function onTouchMove(e){",
      "    if(!drag){ return; }",
      "    e.stopPropagation();",
      "    moveDrag(e);",
      "  }",
      "  function onTouchEnd(e){",
      "    if(!drag){ return; }",
      "    e.stopPropagation();",
      "    if(e.cancelable){ e.preventDefault(); }",
      "    endDrag(e,true);",
      "  }",
      "  window.addEventListener('touchstart',onTouchStart,{capture:true,passive:true});",
      "  window.addEventListener('touchmove',onTouchMove,{capture:true,passive:false});",
      "  window.addEventListener('touchend',onTouchEnd,{capture:true,passive:false});",
      "  window.addEventListener('touchcancel',onTouchEnd,{capture:true,passive:false});",
      "  window.addEventListener('mousemove',function(e){ if(mouseDrag){ moveDrag(e); } },true);",
      "  window.addEventListener('mouseup',function(e){ if(mouseDrag){ mouseDrag=false; endDrag(e,false); } },true);",
      "  window.addEventListener('resize',function(){ if(wrap&&!hidden&&wrap.style.display!=='none'){ place(posX,posY); alignPanel(); } });",
      "  window.addEventListener('__liuliToolbarVisibility',function(){ ensure(); });",
      "  document.addEventListener('click',function(e){ if(wrap&&panel&&panel.style.display==='block'&&e.target&&!wrap.contains(e.target)){ panel.style.display='none'; } },true);",
      "  setInterval(ensure,800);",
      "  ensure();",
      "})();"
    ])
  },
  {
    key: 'auto-expand',
    name: '文章直接展开/收起',
    description: '直接展开被截断的文章并支持一键收起，不点击网页原有的“展开全文”按钮，避免跳转下载 App',
    version: '2.0.0',
    runAt: USER_SCRIPT_RUN_END,
    matches: ['*://*/*'],
    code: joinScript([
      "(function(){",
      "  var GLASS='background:linear-gradient(135deg,rgba(255,255,255,.52),rgba(255,255,255,.24) 55%,rgba(255,255,255,.34));-webkit-backdrop-filter:blur(22px) saturate(180%);backdrop-filter:blur(22px) saturate(180%);border:0.8px solid rgba(255,255,255,.62);box-shadow:inset 0 1px 0 rgba(255,255,255,.72),inset 0 -1px 0 rgba(255,255,255,.16),0 8px 22px rgba(18,22,50,.24);';",
      "  var btn=null, saved=null, expanded=false;",
      "  function isCollapsed(el){",
      "    if(!el||(el.id&&el.id.indexOf('__liuli_')===0)){ return false; }",
      "    var tag=el.tagName;",
      "    if(tag==='BODY'||tag==='HTML'){ return false; }",
      "    var txt=(el.textContent||'').trim();",
      "    if(txt.length<60){ return false; }",
      "    if(el.querySelector&&el.querySelector('video')){ return false; }",
      "    var st=window.getComputedStyle(el);",
      "    if(st.display==='none'||st.visibility==='hidden'){ return false; }",
      "    var oy=(st.overflowY||st.overflow||'').toLowerCase();",
      "    var hidden=oy.indexOf('hidden')>=0||oy.indexOf('clip')>=0;",
      "    if(!hidden){ return false; }",
      "    var sh=el.scrollHeight, ch=el.clientHeight;",
      "    if(sh<=ch+4){ return false; }",
      "    var clamp=st.webkitLineClamp||st.getPropertyValue('-webkit-line-clamp')||'';",
      "    if(clamp&&clamp!=='none'&&clamp!=='0'){ return true; }",
      "    var maxH=parseFloat(st.maxHeight);",
      "    if(isFinite(maxH)&&maxH>0&&maxH<1200){ return true; }",
      "    if(ch>0&&ch<900&&txt.length>120){ return true; }",
      "    return false;",
      "  }",
      "  function collect(){",
      "    var list=[];",
      "    var nodes=document.querySelectorAll('div,p,section,article,span,dd');",
      "    var lim=Math.min(nodes.length,1800);",
      "    for(var i=0;i<lim;i++){",
      "      var el=nodes[i];",
      "      if(isCollapsed(el)){ list.push(el); }",
      "    }",
      "    return list;",
      "  }",
      "  function ensureBtn(show){",
      "    if(!document.body){ return; }",
      "    if(!btn){",
      "      btn=document.createElement('div');",
      "      btn.id='__liuli_expand_btn';",
      "      btn.textContent='展开全文';",
      "      btn.setAttribute('role','button');",
      "      btn.style.cssText='position:fixed;left:14px;bottom:104px;height:36px;line-height:34px;padding:0 14px;border-radius:18px;text-align:center;font-size:13px;font-weight:600;color:#14171F;white-space:nowrap;z-index:2147483644;cursor:pointer;user-select:none;display:none;box-sizing:border-box;font-family:sans-serif;'+GLASS;",
      "      btn.addEventListener('click',function(e){",
      "        e.preventDefault(); e.stopPropagation();",
      "        try{",
      "          if(expanded){",
      "            if(saved){",
      "              for(var i=0;i<saved.length;i++){",
      "                var el=saved[i].el, attr=saved[i].attr;",
      "                if(attr){ el.setAttribute('style',attr); }else{ el.removeAttribute('style'); }",
      "              }",
      "            }",
      "            saved=null; expanded=false; btn.textContent='展开全文';",
      "          }else{",
      "            var list=collect();",
      "            if(list.length===0){ btn.style.display='none'; return; }",
      "            saved=[];",
      "            for(var j=0;j<list.length;j++){",
      "              var node=list[j];",
      "              saved.push({el:node,attr:node.getAttribute('style')||''});",
      "              node.style.setProperty('-webkit-line-clamp','unset','important');",
      "              node.style.setProperty('line-clamp','unset','important');",
      "              node.style.setProperty('-webkit-box-orient','unset','important');",
      "              node.style.setProperty('max-height','none','important');",
      "              node.style.setProperty('height','auto','important');",
      "              node.style.setProperty('overflow','visible','important');",
      "              node.style.setProperty('overflow-y','visible','important');",
      "            }",
      "            expanded=true; btn.textContent='收起全文';",
      "          }",
      "        }catch(err){}",
      "      });",
      "      document.body.appendChild(btn);",
      "    }",
      "    btn.style.display=show?'block':'none';",
      "  }",
      "  function scan(){",
      "    if(expanded){ return; }",
      "    var list=collect();",
      "    ensureBtn(list.length>0);",
      "  }",
      "  function start(){",
      "    var n=0;",
      "    setTimeout(scan,900);",
      "    var t=setInterval(function(){ scan(); n++; if(n>=7){ clearInterval(t); } },2000);",
      "  }",
      "  if(document.readyState==='loading'){ document.addEventListener('DOMContentLoaded',start); }else{ start(); }",
      "})();"
    ])
  },
  {
    key: 'baidu-ad-clean',
    name: '百度搜索隐藏推广',
    description: '在百度搜索结果中隐藏带“广告”标记的推广条目',
    version: '1.0.0',
    runAt: USER_SCRIPT_RUN_END,
    matches: ['https://*.baidu.com/*'],
    code: joinScript([
      "(function(){",
      "  function clean(){",
      "    var roots=document.querySelectorAll('#content_left > div,#content_left .result,#content_left .c-container,#content_right .result,#content_right .c-container');",
      "    for(var i=0;i<roots.length;i++){",
      "      var el=roots[i];",
      "      var txt=(el.textContent||'');",
      "      var hasAd=txt.indexOf('广告')>=0||!!el.querySelector('.ec_tuiguang_pplink,.ec-tuiguang,[data-tuiguang]');",
      "      if(hasAd){ el.style.display='none'; }",
      "    }",
      "  }",
      "  function start(){ clean(); setTimeout(clean,1200); setTimeout(clean,3000); }",
      "  if(document.readyState==='loading'){ document.addEventListener('DOMContentLoaded',start); } else { start(); }",
      "  try{ var ob=new MutationObserver(function(){ if(window.__liuli_baidu_cleaning){ return; } window.__liuli_baidu_cleaning=true; setTimeout(function(){ clean(); window.__liuli_baidu_cleaning=false; },500); }); ob.observe(document.documentElement,{childList:true,subtree:true}); }catch(e){}",
      "})();"
    ])
  },
  {
    key: 'hide-open-app',
    name: '隐藏“打开App”引导',
    description: '隐藏网页里的“打开App / 下载App / App内打开”按钮和横幅，减少误触跳转',
    version: '1.0.0',
    runAt: USER_SCRIPT_RUN_END,
    matches: ['*://*/*'],
    code: joinScript([
      "(function(){",
      "  var words=['打开app','打开 app','打开客户端','下载app','下载 app','下载客户端','去app','在app内打开','app内打开','打开哔哩哔哩'];",
      "  var sel='a,button,[role=button],[class*=open-app],[class*=openApp],[class*=open_app],[class*=download-app],[class*=app-download],[class*=open-client]';",
      "  function scan(){",
      "    var els=document.querySelectorAll(sel);",
      "    for(var i=0;i<els.length;i++){",
      "      var el=els[i];",
      "      if(el.id&&el.id.indexOf('__liuli_')===0){ continue; }",
      "      var cls=(el.className&&typeof el.className==='string')?el.className.toLowerCase():'';",
      "      var byClass=cls.indexOf('open-app')>=0||cls.indexOf('openapp')>=0||cls.indexOf('open_app')>=0||cls.indexOf('download-app')>=0||cls.indexOf('app-download')>=0||cls.indexOf('open-client')>=0;",
      "      if(!byClass){",
      "        var txt=(el.textContent||'').trim().toLowerCase();",
      "        if(txt.length===0||txt.length>30){ continue; }",
      "        var hit=false;",
      "        for(var j=0;j<words.length;j++){ if(txt.indexOf(words[j])>=0){ hit=true; break; } }",
      "        if(!hit){ continue; }",
      "      }",
      "      var r=el.getBoundingClientRect();",
      "      if(r.width<=0||r.height<=0||r.height>120){ continue; }",
      "      el.style.setProperty('display','none','important');",
      "    }",
      "  }",
      "  setInterval(scan,1200);",
      "  if(document.readyState==='loading'){ document.addEventListener('DOMContentLoaded',scan); }else{ scan(); }",
      "})();"
    ])
  },
  {
    key: 'back-to-top',
    name: '网页返回顶部按钮',
    description: '页面向下滚动后显示毛玻璃“↑”悬浮按钮，点按平滑回到顶部',
    version: '1.0.0',
    runAt: USER_SCRIPT_RUN_END,
    matches: ['*://*/*'],
    code: joinScript([
      "(function(){",
      "  var GLASS='background:linear-gradient(135deg,rgba(255,255,255,.52),rgba(255,255,255,.24) 55%,rgba(255,255,255,.34));-webkit-backdrop-filter:blur(22px) saturate(180%);backdrop-filter:blur(22px) saturate(180%);border:0.8px solid rgba(255,255,255,.62);box-shadow:inset 0 1px 0 rgba(255,255,255,.72),inset 0 -1px 0 rgba(255,255,255,.16),0 8px 22px rgba(18,22,50,.24);';",
      "  var btn=null,shown=false;",
      "  function topY(){ return window.pageYOffset||document.documentElement.scrollTop||(document.body?document.body.scrollTop:0)||0; }",
      "  function update(){",
      "    if(!document.body){ return; }",
      "    if(!btn){",
      "      btn=document.createElement('div');",
      "      btn.id='__liuli_back_top';",
      "      btn.textContent='↑';",
      "      btn.setAttribute('aria-label','返回顶部');",
      "      btn.style.cssText='position:fixed;right:14px;bottom:146px;width:36px;height:36px;line-height:34px;border-radius:50%;text-align:center;font-size:18px;font-weight:600;color:#14171F;z-index:2147483645;cursor:pointer;user-select:none;display:none;box-sizing:border-box;font-family:sans-serif;'+GLASS;",
      "      btn.addEventListener('click',function(e){ e.preventDefault(); e.stopPropagation(); try{ window.scrollTo({top:0,behavior:'smooth'}); }catch(x){ window.scrollTo(0,0); } });",
      "      document.body.appendChild(btn);",
      "    }",
      "    var show=topY()>480;",
      "    if(show!==shown){ shown=show; btn.style.display=show?'block':'none'; }",
      "  }",
      "  window.addEventListener('scroll',update,{passive:true});",
      "  window.addEventListener('resize',update);",
      "  setInterval(update,1200);",
      "  update();",
      "})();"
    ])
  }
];
