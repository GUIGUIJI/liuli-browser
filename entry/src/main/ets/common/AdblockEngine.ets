// 广告拦截纯逻辑：内置域名、订阅解析、URL 判断、脚本生成与自动更新周期

import { hostOf } from './BrowserUtils';

export interface AdblockSub {
  name: string;
  url: string;
}

export interface CustomAdRule {
  rule: string;
  enabled: boolean;
}

export const ADBLOCK_SUBS: AdblockSub[] = [
  { name: 'EasyList China', url: 'https://easylist-downloads.adblockplus.org/easylistchina.txt' },
  { name: 'EasyList', url: 'https://easylist-downloads.adblockplus.org/easylist.txt' },
  { name: 'EasyPrivacy', url: 'https://easylist-downloads.adblockplus.org/easyprivacy.txt' },
  { name: 'Anti-Adblock Filters', url: 'https://easylist-downloads.adblockplus.org/antiadblockfilters.txt' },
  { name: 'CJX Annoyance', url: 'https://raw.githubusercontent.com/cjx82630/cjxlist/master/cjx-annoyance.txt' }
];

export const BUILTIN_AD_HOSTS: string[] = ['doubleclick.net', 'googlesyndication.com', 'google-analytics.com', 'googletagmanager.com', 'googleadservices.com', 'amazon-adsystem.com', 'adnxs.com', 'criteo.com', 'taboola.com', 'outbrain.com', 'hotjar.com', 'quantserve.com', 'scorecardresearch.com', 'moatads.com', 'adsafeprotected.com', 'adcolony.com', 'applovin.com', 'unityads.unity3d.com'];

export function adblockHostBlocked(host: string, domainSet: Set<string>): boolean {
  const h: string = host.toLowerCase();
  for (let b = 0; b < BUILTIN_AD_HOSTS.length; b++) {
    const bh: string = BUILTIN_AD_HOSTS[b];
    if (h === bh || h.endsWith('.' + bh)) {
      return true;
    }
  }
  const parts: string[] = h.split('.');
  for (let i = 0; i < parts.length; i++) {
    const suffix: string = parts.slice(i).join('.');
    if (domainSet.has(suffix)) {
      return true;
    }
  }
  return false;
}

export function isAdLikePath(url: string): boolean {
  const lower: string = url.toLowerCase();
  const schemePos: number = lower.indexOf('://');
  const slashPos: number = lower.indexOf('/', schemePos >= 0 ? schemePos + 3 : 0);
  let path: string = slashPos >= 0 ? lower.substring(slashPos) : '';
  const qPos: number = path.indexOf('?');
  if (qPos >= 0) {
    path = path.substring(0, qPos);
  }
  const hPos: number = path.indexOf('#');
  if (hPos >= 0) {
    path = path.substring(0, hPos);
  }
  const keys: string[] = ['/banner/', '/banners/', '/advert/', '/advertisement/', '/ads/', '/adframe', 'ad_banner', 'ad-banner', '/sponsor/', '/pagead/', '/adsbygoogle', '/analytics/', 'gtag/js', '/gtm.js', 'hotjar', '/prebid', '/adservice', '/adserver', '/adclick', '/tracking/', '/pixel/'];
  for (let i = 0; i < keys.length; i++) {
    if (path.indexOf(keys[i]) >= 0) {
      return true;
    }
  }
  return false;
}

function isSafePathTypeOptions(opts: string): boolean {
  if (opts.length === 0) {
    return false;
  }
  const safe: string[] = ['script', 'image', 'stylesheet', 'xmlhttprequest', 'xhr', 'subdocument', 'media',
    'font', 'object', 'websocket', 'ping', 'other'];
  const parts: string[] = opts.toLowerCase().split(',');
  for (let i = 0; i < parts.length; i++) {
    const part: string = parts[i].trim();
    if (part.length === 0 || safe.indexOf(part) < 0) {
      return false;
    }
  }
  return true;
}

function isValidAdDomain(dom: string): boolean {
  if (dom.length < 3 || dom.length > 120 || dom.indexOf('.') < 0 || dom.indexOf(' ') >= 0 ||
    dom.indexOf('?') >= 0 || dom.indexOf('=') >= 0 || dom.indexOf('/') >= 0) {
    return false;
  }
  const parts: string[] = dom.split('.');
  for (let i = 0; i < parts.length; i++) {
    if (parts[i].length === 0) {
      return false;
    }
  }
  return true;
}

function adblockExceptionHit(lowerUrl: string, host: string, pathRules: string[]): boolean {
  for (let i = 0; i < pathRules.length; i++) {
    const entry: string = pathRules[i];
    if (!entry.startsWith('@@')) {
      continue;
    }
    const body: string = entry.substring(2);
    const bar: number = body.indexOf('|');
    if (bar < 0) {
      continue;
    }
    const ruleHost: string = body.substring(0, bar);
    const rulePath: string = body.substring(bar + 1);
    const hostOk: boolean = ruleHost.length === 0 || host === ruleHost || host.endsWith('.' + ruleHost);
    if (hostOk && (rulePath.length === 0 || lowerUrl.indexOf(rulePath) >= 0)) {
      return true;
    }
  }
  return false;
}

export function adblockUrlBlocked(url: string, domainSet: Set<string>, pathRules: string[]): boolean {
  if (url.length === 0) {
    return false;
  }
  const lower: string = url.toLowerCase();
  if (!(lower.indexOf('http://') === 0 || lower.indexOf('https://') === 0)) {
    return false;
  }
  const host: string = hostOf(url).toLowerCase();
  if (adblockExceptionHit(lower, host, pathRules)) {
    return false;
  }
  if (adblockHostBlocked(host, domainSet)) {
    return true;
  }
  if (isAdLikePath(url)) {
    return true;
  }
  for (let i = 0; i < pathRules.length; i++) {
    const entry: string = pathRules[i];
    if (entry.startsWith('@@')) {
      continue;
    }
    const bar: number = entry.indexOf('|');
    if (bar <= 0) {
      continue;
    }
    const ruleHost: string = entry.substring(0, bar);
    const rulePath: string = entry.substring(bar + 1);
    if (ruleHost.length === 0) {
      if (rulePath.length > 0 && lower.indexOf(rulePath) >= 0) {
        return true;
      }
      continue;
    }
    if ((host === ruleHost || host.endsWith('.' + ruleHost)) && lower.indexOf(rulePath) >= 0) {
      return true;
    }
  }
  return false;
}

export function parseAdblockText(text: string, domains: string[], selectors: string[], paths: string[]): void {
  const lines: string[] = text.split('\n');
  const domainSet: Set<string> = new Set<string>(domains);
  const selectorSet: Set<string> = new Set<string>(selectors);
  const pathSet: Set<string> = new Set<string>(paths);
  for (let i = 0; i < lines.length; i++) {
    const raw: string = lines[i].trim();
    if (raw.length === 0 || raw.startsWith('!') || raw.startsWith('[')) {
      continue;
    }
    if (raw.indexOf('#@#') >= 0 || raw.indexOf('#?#') >= 0 || raw.indexOf('#$#') >= 0) {
      continue;
    }
    const cosmeticIdx: number = raw.indexOf('##');
    if (cosmeticIdx > 0 || raw.startsWith('##')) {
      if (selectorSet.size >= 500) {
        continue;
      }
      const sel: string = raw.substring(cosmeticIdx + 2).trim();
      if (sel.length === 0 || sel.length >= 180 || sel.indexOf('{') >= 0 || sel.indexOf('}') >= 0 ||
        sel.indexOf('\n') >= 0 || sel.indexOf('<') >= 0) {
        continue;
      }
      const prefix: string = raw.substring(0, cosmeticIdx).trim();
      if (prefix.length === 0) {
        selectorSet.add(sel);
        continue;
      }
      const tokens: string[] = prefix.split(',');
      const norm: string[] = [];
      let valid: boolean = true;
      for (let ti = 0; ti < tokens.length; ti++) {
        const token: string = tokens[ti].trim().toLowerCase();
        if (token.length === 0) {
          valid = false;
          break;
        }
        const neg: boolean = token.charAt(0) === '~';
        const dom: string = neg ? token.substring(1) : token;
        if (!isValidAdDomain(dom)) {
          valid = false;
          break;
        }
        norm.push((neg ? '~' : '') + dom);
      }
      if (valid && norm.length > 0) {
        selectorSet.add(norm.join(',') + '##' + sel);
      }
      continue;
    }
    if (raw.indexOf('#') === 0) {
      continue;
    }
    let isException: boolean = false;
    let rule: string = raw;
    if (raw.startsWith('@@')) {
      isException = true;
      rule = raw.substring(2);
    }
    if (!rule.startsWith('||')) {
      continue;
    }
    let body: string = rule.substring(2);
    let opts: string = '';
    const dollar: number = body.indexOf('$');
    if (dollar >= 0) {
      opts = body.substring(dollar + 1);
      body = body.substring(0, dollar);
    }
    if (body.length === 0) {
      continue;
    }
    const firstSlash: number = body.indexOf('/');
    const domPart: string = firstSlash >= 0 ? body.substring(0, firstSlash) : body;
    let domCut: number = domPart.length;
    const cutChars: string[] = ['^', '*', '|'];
    for (let j = 0; j < cutChars.length; j++) {
      const p: number = domPart.indexOf(cutChars[j]);
      if (p >= 0 && p < domCut) {
        domCut = p;
      }
    }
    const dom: string = domPart.substring(0, domCut).toLowerCase();
    if (!isValidAdDomain(dom)) {
      continue;
    }
    let pathPart: string = '';
    if (firstSlash >= 0) {
      pathPart = body.substring(firstSlash);
      const caret: number = pathPart.indexOf('^');
      if (caret >= 0) {
        pathPart = pathPart.substring(0, caret);
      }
      pathPart = pathPart.replace('*', '').toLowerCase();
      if (pathPart.indexOf('|') >= 0) {
        pathPart = '';
      }
    }
    if (opts.length > 0) {
      // $ 规则只接受纯资源类型选项，且必须带具体路径；不把域名加入全局黑名单
      if (!isSafePathTypeOptions(opts)) {
        continue;
      }
      if (firstSlash < 0 || pathPart.length <= 2) {
        continue;
      }
    }
    if (isException) {
      if (pathSet.size < 600) {
        const key: string = '@@' + dom + '|' + pathPart;
        if (!pathSet.has(key)) {
          pathSet.add(key);
          paths.push(key);
        }
      }
      continue;
    }
    if (firstSlash >= 0 || pathPart.length > 2) {
      // 带路径的规则只做路径级拦截，绝不把整个域名拉黑
      if (pathPart.length > 2 && pathSet.size < 600) {
        const key: string = dom + '|' + pathPart;
        if (!pathSet.has(key)) {
          pathSet.add(key);
          paths.push(key);
        }
      }
      continue;
    }
    if (opts.length === 0 && domainSet.size < 2200 && !domainSet.has(dom)) {
      domainSet.add(dom);
      domains.push(dom);
    }
  }
  for (let i = 0; i < selectors.length; i++) {
    selectorSet.add(selectors[i]);
  }
  const allSelectors: string[] = Array.from(selectorSet);
  selectors.length = 0;
  for (let i = 0; i < allSelectors.length && i < 500; i++) {
    selectors.push(allSelectors[i]);
  }
  for (let i = 0; i < paths.length; i++) {
    pathSet.add(paths[i]);
  }
  const allPaths: string[] = Array.from(pathSet);
  paths.length = 0;
  for (let i = 0; i < allPaths.length && i < 600; i++) {
    paths.push(allPaths[i]);
  }
}

export function formatCustomRule(raw: string): string {
  const r: string = raw.trim();
  if (r.length === 0) {
    return '';
  }
  if (r.indexOf('##') >= 0 || r.indexOf('||') === 0 || r.indexOf('@@') === 0) {
    return r;
  }
  if (r.startsWith('.') || r.startsWith('#') || r.startsWith('[')) {
    return '##' + r;
  }
  return '||' + r;
}

export function adblockAutoLabel(mode: string): string {
  if (mode === 'daily') {
    return '每天';
  }
  if (mode === '3days') {
    return '每三天';
  }
  if (mode === 'weekly') {
    return '每周';
  }
  if (mode === 'monthly') {
    return '每月';
  }
  return '关闭';
}

export function adblockAutoKey(label: string): string {
  if (label === '每天') {
    return 'daily';
  }
  if (label === '每三天') {
    return '3days';
  }
  if (label === '每周') {
    return 'weekly';
  }
  if (label === '每月') {
    return 'monthly';
  }
  return 'off';
}

export function adblockAutoIntervalMs(mode: string): number {
  if (mode === 'daily') {
    return 24 * 60 * 60 * 1000;
  }
  if (mode === '3days') {
    return 3 * 24 * 60 * 60 * 1000;
  }
  if (mode === 'weekly') {
    return 7 * 24 * 60 * 60 * 1000;
  }
  if (mode === 'monthly') {
    return 30 * 24 * 60 * 60 * 1000;
  }
  return 0;
}

export function buildAdblockScript(domains: string[], selectors: string[], pathRules: string[]): string {
  const hardSelectors: string[] = [
    '.adsbygoogle', 'ins.adsbygoogle', '[id^="ad-"]', '[class*="ad-banner"]',
    '[class*="advertisement"]', 'iframe[src*="doubleclick.net"]', 'iframe[src*="googlesyndication"]',
    '[id*="google_ads"]', '[id*="adunit"]', '[class*="adunit"]', '[class*="adsbox"]', '[data-ad-slot]',
    '.ad-container', '.ad-wrapper', '.ad-slot', '[class*="sponsored"]', 'div[id^="div-gpt-ad"]',
    'iframe[src*="googletagmanager"]', 'img[src*="doubleclick"]', 'img[src*="google-analytics"]',
    'script[src*="googletagmanager"]', 'script[src*="hotjar"]', 'script[src*="google-analytics"]',
    'link[href*="doubleclick"]', 'a[href*="/adclick"]'
  ];
  const rawSels: string[] = hardSelectors.slice();
  for (let i = 0; i < selectors.length && rawSels.length < 500; i++) {
    if (rawSels.indexOf(selectors[i]) < 0) {
      rawSels.push(selectors[i]);
    }
  }
  const mergedDomains: string[] = [];
  for (let b = 0; b < BUILTIN_AD_HOSTS.length; b++) {
    mergedDomains.push(BUILTIN_AD_HOSTS[b]);
  }
  for (let di = 0; di < domains.length && mergedDomains.length < 2000; di++) {
    if (mergedDomains.indexOf(domains[di]) < 0) {
      mergedDomains.push(domains[di]);
    }
  }
  const domainsJson: string = JSON.stringify(mergedDomains);
  const selsJson: string = JSON.stringify(rawSels);
  return '(function(){' +
    'if(window.__gbAdblockReady){return;}window.__gbAdblockReady=true;' +
    'var DL=' + domainsJson + ';var DS={};for(var i=0;i<DL.length;i++){DS[DL[i]]=1;}' +
    'var PR=' + JSON.stringify(pathRules.slice(0, 600)) + ';' +
    'function hostMatch(h,d){return d.length===0||h===d||h.endsWith("."+d);}' +
    'function isBlocked(u){try{if(!u){return false;}var U=new URL(u,location.href);var h=U.hostname.toLowerCase();var href=U.href.toLowerCase();' +
    'for(var pi=0;pi<PR.length;pi++){var pe=PR[pi];if(pe.indexOf("@@")===0){var eb=pe.substring(2);var ec=eb.indexOf("|");' +
    'if(ec>=0){var eh=eb.substring(0,ec);var ep=eb.substring(ec+1);if(hostMatch(h,eh)&&(ep.length===0||href.indexOf(ep)>=0)){return false;}}}}' +
    'var ps=h.split(".");for(var i=0;i<ps.length;i++){var d=ps.slice(i).join(".");if(DS[d]){return true;}}' +
    'var lp=U.pathname.toLowerCase();if(/\\.(jpe?g|png|gif|webp|bmp|ico)$/i.test(lp)){return false;}' +
    'var keys=["/banner/","/banners/","/advert/","/advertisement/","/ads/","/adframe","ad_banner","ad-banner","/sponsor/","/pagead/","/adsbygoogle","/analytics/","gtag/js","/gtm.js","hotjar","/prebid","/adservice","/adserver","/adclick","/tracking/","/pixel/"];' +
    'for(var ki=0;ki<keys.length;ki++){if(lp.indexOf(keys[ki])>=0){return true;}}' +
    'for(var pj=0;pj<PR.length;pj++){var pe2=PR[pj];if(pe2.indexOf("@@")===0){continue;}var cut=pe2.indexOf("|");if(cut>=0){' +
    'var rh=pe2.substring(0,cut);var rp=pe2.substring(cut+1);if(hostMatch(h,rh)&&(rp.length===0||href.indexOf(rp)>=0)){return true;}}}' +
    'return false;}catch(e){return false;}}' +
    'var RAW=' + selsJson + ';var host=location.hostname.toLowerCase();' +
    'function selAllowed(spec){var p=spec.indexOf("##");if(p<0){return true;}var ds=spec.substring(0,p).split(",");var pos=0;var ok=false;' +
    'for(var i=0;i<ds.length;i++){var t=ds[i];if(!t){continue;}if(t.charAt(0)==="~"){if(hostMatch(host,t.substring(1))){return false;}}' +
    'else{pos++;if(hostMatch(host,t)){ok=true;}}}return pos===0?true:ok;}' +
    'var S=[];for(var ri=0;ri<RAW.length;ri++){var spec=RAW[ri];if(!selAllowed(spec)){continue;}var sp=spec.indexOf("##");' +
    'var sel=sp>=0?spec.substring(sp+2):spec;if(S.indexOf(sel)<0){S.push(sel);}}' +
    'try{var st=document.createElement("style");st.id="__gb_ad_style";' +
    'var css=[];for(var si=0;si<S.length;si++){css.push(S[si]+"{display:none!important;}");}st.textContent=css.join("");' +
    '(document.head||document.documentElement).appendChild(st);}catch(e){}' +
    'function clean(){try{' +
    'var els=document.querySelectorAll("iframe,img,script,ins,embed,object");' +
    'for(var i=0;i<els.length;i++){var el=els[i];var u=el.getAttribute("src")||el.getAttribute("data-src")||el.getAttribute("href");' +
    'if(isBlocked(u)){el.remove();continue;}if(el.tagName==="IFRAME"){var w=parseInt(el.getAttribute("width")||"0");var h=parseInt(el.getAttribute("height")||"0");' +
    'if((w===300&&h===250)||(w===728&&h===90)||(w===320&&h===50)){el.remove();}}}' +
    'for(var k=0;k<S.length;k++){try{var ads=document.querySelectorAll(S[k]);for(var j=0;j<ads.length;j++){ads[j].remove();}}catch(e){}}' +
    '}catch(e){}}' +
    'clean();var tm=null;try{new MutationObserver(function(){if(tm){return;}tm=setTimeout(function(){tm=null;clean();},300);}).observe(document.documentElement,{childList:true,subtree:true});}catch(e){}' +
    'try{var of=window.fetch;if(of){window.fetch=function(input,init){var u=(typeof input==="string")?input:(input&&input.url);' +
    'if(isBlocked(u)){return Promise.resolve(new Response("",{status:200}));}return of.apply(this,arguments);};}}catch(e){}' +
    'try{var ox=XMLHttpRequest.prototype.open;XMLHttpRequest.prototype.open=function(m,u){this.__gbBlocked=isBlocked(u);return ox.apply(this,arguments);};' +
    'var os=XMLHttpRequest.prototype.send;XMLHttpRequest.prototype.send=function(){if(this.__gbBlocked){return;}return os.apply(this,arguments);};}catch(e){}' +
    '})();';
}

// 网页内广告元素点选脚本：点击元素后生成 CSS 选择器并写入 window.__liuliAdPick，供原生轮询取回
export function buildAdPickerScript(): string {
  return [
    '(function(){',
    '  try{ if(window.__liuliAdPickCleanup){ window.__liuliAdPickCleanup(); } }catch(e){}',
    '  window.__liuliAdPick="";',
    '  var ui=document.createElement("div");',
    '  ui.id="__liuli_ad_pick_ui";',
    '  ui.style.cssText="position:fixed;inset:0;z-index:2147483647;pointer-events:none;";',
    '  var box=document.createElement("div");',
    '  box.style.cssText="position:fixed;border:2px solid #0A84FF;background:rgba(10,132,255,0.14);border-radius:8px;pointer-events:none;display:none;box-sizing:border-box;z-index:2147483647;";',
    '  var tip=document.createElement("div");',
    '  tip.textContent="广告标记：点选要隐藏的元素";',
    '  tip.style.cssText="position:fixed;left:50%;top:18px;transform:translateX(-50%);padding:8px 14px;border-radius:999px;background:rgba(20,22,32,0.86);color:#fff;font-size:13px;font-family:sans-serif;pointer-events:none;z-index:2147483647;white-space:nowrap;";',
    '  var bar=document.createElement("div");',
    '  bar.style.cssText="position:fixed;left:12px;right:12px;bottom:24px;display:none;align-items:center;gap:8px;padding:10px 12px;border-radius:18px;background:rgba(20,22,32,0.92);color:#fff;font-family:sans-serif;pointer-events:auto;z-index:2147483647;box-sizing:border-box;";',
    '  var info=document.createElement("div");',
    '  info.textContent="点击“隐藏”保存为广告规则";',
    '  info.style.cssText="flex:1;min-width:0;font-size:12px;line-height:1.4;overflow:hidden;white-space:nowrap;text-overflow:ellipsis;";',
    '  function mkBtn(text,primary){',
    '    var b=document.createElement("div"); b.textContent=text;',
    '    b.style.cssText="flex:0 0 auto;height:34px;padding:0 14px;border-radius:12px;display:flex;align-items:center;justify-content:center;font-size:13px;font-weight:600;cursor:pointer;"+(primary?"background:#0A84FF;color:#fff;":"background:rgba(255,255,255,0.18);color:#fff;");',
    '    return b;',
    '  }',
    '  var cancelBtn=mkBtn("取消",false); var okBtn=mkBtn("隐藏",true);',
    '  bar.appendChild(info); bar.appendChild(cancelBtn); bar.appendChild(okBtn);',
    '  ui.appendChild(box); ui.appendChild(tip); ui.appendChild(bar);',
    '  (document.body||document.documentElement).appendChild(ui);',
    '  var chosen=null,lastEl=null;',
    '  function inUi(t){ try{ return !!(t&&t.closest&&t.closest("#__liuli_ad_pick_ui")); }catch(e){ return false; } }',
    '  function elementAt(x,y){ var el=document.elementFromPoint(x,y); if(!el||inUi(el)){ return null; } return el; }',
    '  function highlight(el){',
    '    if(!el){ box.style.display="none"; return; }',
    '    var r=el.getBoundingClientRect();',
    '    box.style.display="block";',
    '    box.style.left=Math.max(0,r.left)+"px"; box.style.top=Math.max(0,r.top)+"px";',
    '    box.style.width=Math.max(0,r.width)+"px"; box.style.height=Math.max(0,r.height)+"px";',
    '  }',
    '  function safeToken(s){',
    '    if(window.CSS&&window.CSS.escape){ try{ return window.CSS.escape(s); }catch(e){} }',
    '    var out="";',
    '    for(var i=0;i<s.length;i++){ var c=s.charCodeAt(i); var ch=s.charAt(i);',
    '      if((c>=48&&c<=57)||(c>=65&&c<=90)||(c>=97&&c<=122)||ch==="-"||ch==="_"){ out+=ch; } }',
    '    return out;',
    '  }',
    '  function classesOf(el){',
    '    var arr=[]; var raw=(el.className&&typeof el.className==="string")?el.className:""; var parts=raw.split(" ");',
    '    for(var i=0;i<parts.length&&arr.length<2;i++){ var c=parts[i];',
    '      if(c&&c.length<=30&&c.indexOf("__liuli")<0){ arr.push("."+safeToken(c)); } }',
    '    return arr.join("");',
    '  }',
    '  function selectorOf(el){',
    '    if(!el||!el.tagName){ return ""; }',
    '    if(el.id){ var idSel="#"+safeToken(el.id); try{ if(document.querySelectorAll(idSel).length===1){ return idSel; } }catch(e){} }',
    '    var parts=[]; var cur=el; var depth=0;',
    '    while(cur&&cur.nodeType===1&&cur!==document.documentElement&&depth<5){',
    '      if(cur.id&&cur!==el){ var cs="#"+safeToken(cur.id); try{ if(document.querySelectorAll(cs).length===1){ parts.unshift(cs); break; } }catch(e){} }',
    '      var p=cur.tagName.toLowerCase()+classesOf(cur); var par=cur.parentElement;',
    '      if(par){ var same=[]; var kids=par.children;',
    '        for(var j=0;j<kids.length;j++){ if(kids[j].tagName===cur.tagName){ same.push(kids[j]); } }',
    '        if(same.length>1){ for(var k=0;k<same.length;k++){ if(same[k]===cur){ p+=":nth-of-type("+(k+1)+")"; break; } } } }',
    '      parts.unshift(p); cur=par; depth++;',
    '    }',
    '    return parts.join(" > ");',
    '  }',
    '  function pointOf(e){',
    '    var t=(e.touches&&e.touches[0])||(e.changedTouches&&e.changedTouches[0]);',
    '    return t?{x:t.clientX,y:t.clientY}:null;',
    '  }',
    '  function onStart(e){',
    '    if(inUi(e.target)){ return; }',
    '    var p=pointOf(e); if(p){ lastEl=elementAt(p.x,p.y); highlight(lastEl); }',
    '    try{ e.preventDefault(); e.stopPropagation(); }catch(err){}',
    '  }',
    '  function onMove(e){',
    '    if(inUi(e.target)){ return; }',
    '    var p=pointOf(e); if(p){ var el=elementAt(p.x,p.y); if(el){ lastEl=el; highlight(el); } }',
    '    try{ e.preventDefault(); e.stopPropagation(); }catch(err){}',
    '  }',
    '  function onEnd(e){',
    '    if(inUi(e.target)){ return; }',
    '    try{ e.preventDefault(); e.stopPropagation(); }catch(err){}',
    '    if(lastEl){ chosen=lastEl; highlight(lastEl); var s=selectorOf(chosen); info.textContent=s.length>0?("将隐藏："+s):"无法识别该元素"; bar.style.display="flex"; }',
    '  }',
    '  function onCancel(e){ if(e){ e.preventDefault(); e.stopPropagation(); } window.__liuliAdPick="CANCEL"; cleanup(); }',
    '  function onOk(e){',
    '    if(e){ e.preventDefault(); e.stopPropagation(); }',
    '    if(!chosen){ return; }',
    '    var s=selectorOf(chosen);',
    '    if(s.length===0){ info.textContent="无法识别该元素，请换一个"; return; }',
    '    window.__liuliAdPick=s; cleanup();',
    '  }',
    '  document.addEventListener("touchstart",onStart,{capture:true,passive:false});',
    '  document.addEventListener("touchmove",onMove,{capture:true,passive:false});',
    '  document.addEventListener("touchend",onEnd,{capture:true,passive:false});',
    '  function onDocClick(e){ if(inUi(e.target)){ return; } try{ e.preventDefault(); e.stopPropagation(); }catch(err){} var el=e.target; if(el){ lastEl=el; chosen=el; highlight(el); var s=selectorOf(el); info.textContent=s.length>0?("将隐藏："+s):"无法识别该元素"; bar.style.display="flex"; } }',
    '  document.addEventListener("click",onDocClick,true);',
    '  cancelBtn.addEventListener("click",onCancel); okBtn.addEventListener("click",onOk);',
    '  function onKey(e){ if(e&&e.key==="Escape"){ onCancel(e); } }',
    '  document.addEventListener("keydown",onKey,true);',
    '  function cleanup(){',
    '    try{ document.removeEventListener("touchstart",onStart,true); document.removeEventListener("touchmove",onMove,true); document.removeEventListener("touchend",onEnd,true); document.removeEventListener("click",onDocClick,true); document.removeEventListener("keydown",onKey,true); }catch(e){}',
    '    try{ if(ui.parentNode){ ui.parentNode.removeChild(ui); } }catch(e){}',
    '    window.__liuliAdPickCleanup=null;',
    '  }',
    '  window.__liuliAdPickCleanup=function(){ cleanup(); };',
    '})();'
  ].join('\n');
}
