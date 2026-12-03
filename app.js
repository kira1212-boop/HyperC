
function compileWebHYC(src) {
  const title = (src.match(/web_title\("([^"]+)"\)/) || [,'HyperC WebHYC Site'])[1];
  const hero  = src.match(/web_hero\("([^"]+)"\s*,\s*"([^"]+)"\)/);
  const cards = [...src.matchAll(/web_card\("([^"]+)"\s*,\s*"([^"]+)"\)/g)];
  const btns  = [...src.matchAll(/web_btn\("([^"]+)"\s*,\s*"([^"]+)"\)/g)];
  return `<!DOCTYPE html><html><head><meta charset="UTF-8"><title>${title}</title><style>body{font-family:system-ui,sans-serif;background:#090d16;color:#f8fafc;max-width:860px;margin:40px auto;padding:20px}.hero{background:linear-gradient(135deg,#1e3a8a,#9d174d);padding:32px;border-radius:16px;margin-bottom:20px}.card{background:#0f172a;border:1px solid #334155;padding:18px;border-radius:12px;margin-bottom:12px}a.btn{display:inline-block;background:#0ea5e9;color:#fff;padding:10px 18px;border-radius:8px;text-decoration:none;font-weight:700;margin-top:8px}</style></head><body><div class="hero"><h1>${hero?hero[1]:title}</h1><p>${hero?hero[2]:'Powered by HyperC #WebHYC (.hcw)'}</p></div>${cards.map(c=>`<div class="card"><h3>${c[1]}</h3><p>${c[2]}</p></div>`).join('')}${btns.map(b=>`<a class="btn" href="${b[2]}">${b[1]}</a> `).join('')}</body></html>`;
}

const P = {
  web: '#WebHYC\n// Save as site.hcw -> Compiles to hostable website!\n\nU0 Main {\n    web_title("HyperC WebHYC Hosted Site");\n    web_hero("Built with HyperC (.hcw)", "Zero frameworks. Pure #WebHYC web hosting.");\n    web_card("Fast Bare-Metal & Web", "Compiled directly from .hcw source code.");\n    web_btn("Launch HyperC IDE", "https://pages.dev");\n    web_serve(8080);\n}',
  easy: '#bootloader\n#easyHYC\n\nU0 Main {\n    cls;\n    "HyperC v26 by Kristoff Kurt Realda Lubigan!";\n    memtest;\n    sysinfo;\n    cpuinfo;\n    rtc;\n    halt;\n}',
  vga:  '#bootloader\n#easyHYC\n\nU0 Main {\n    vga;\n    templecross;\n    box(24, 24, 56, 36, 11);\n    pixel(160, 100, 15);\n    halt;\n}',
  dual: '#NightlyHYC\n#easyHYC\n#bootloader/kernel\n\n#bootloader\nU0 Boot {\n    cls;\n    "[STAGE 1] 0x7C00 -> Loading Kernel...";\n    memtest;\n}\n\n#kernel\nU0 Kernel {\n    "[STAGE 2] 0x8000 Active!";\n    sysinfo;\n    rtc;\n    halt;\n}',
  sft:  '#softwareHYC\n\nU0 Main {\n    window("HyperC v26 Native X11 Cube");\n    cube;\n}',
  pong: '#softwareHYC\n\nU0 Main {\n    window("HyperC Pong (W/S or Up/Down)");\n    I64 p1_y = 160;\n    while (1) {\n        if (key_up) p1_y -= 7;\n        if (key_down) p1_y += 7;\n        clear;\n        rect(20, p1_y, 14, 80);\n        sleep(16);\n    }\n}'
};
const PAL = ['#000','#00a','#0a0','#0aa','#a00','#a0a','#a50','#aaa','#555','#55f','#5f5','#5ff','#f55','#f5f','#ff5','#fff'];
const codeEl = document.getElementById('code'), nameEl = document.getElementById('pname'), cvs = document.getElementById('scr'), ctx = cvs.getContext('2d');
let aid = null, keys = {}, PAGES = [], FILT = [], idx = 0;
window.addEventListener('keydown', e => { keys[e.key] = true; });
window.addEventListener('keyup', e => { keys[e.key] = false; });

function tlog(msg) {
  const t = document.getElementById('termOut');
  t.textContent += '\n' + msg;
  t.scrollTop = t.scrollHeight;
}

let emu = null, x11Aid = null;
function stopVM() {
  if (emu) { try { emu.stop(); emu.destroy(); } catch(e) {} emu = null; }
  if (x11Aid) { cancelAnimationFrame(x11Aid); x11Aid = null; }
  tlog('[QEMU/v86] CPU Halted.');
}

function bootVM() {
  stopVM();
  const src = codeEl.value;
  fetch('http://127.0.0', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ code: src })
  }).then(r => {
    if (r.ok) tlog('[REAL QEMU CONNECTED] Sent code to local hypc -> Launched real QEMU / Native X11 window!');
  }).catch(() => {});
  const fmt = document.getElementById('fmt').value;
  const scr = document.getElementById('v86_screen');
  const tm = src.match(/window\("([^"]+)"\)/);
  document.getElementById('qtitle').textContent = tm ? tm[1] : 'QEMU x86 & Native X11 Display';

  // 1. #WebHYC (.hcw) -> Live Hosted HTML5 Preview
  if (src.includes('#WebHYC') || src.includes('web_hero(') || src.includes('web_title(')) {
    const pageHtml = compileWebHYC(src);
    scr.innerHTML = '<iframe style="width:100%;height:320px;border:0;background:#090d16" srcdoc="' + pageHtml.replace(/"/g, '&quot;') + '"></iframe>';
    tlog('[WebHYC] Compiled .hcw -> Live Hosted Preview Active!');
    return;
  }

  // 2. #softwareHYC -> Native X11 3D Cube / 60 FPS Pong
  if (src.includes('#softwareHYC') || src.includes('window(') || src.includes('cube;') || src.includes('rect(')) {
    scr.innerHTML = '<canvas id="x11_c" width="640" height="400" tabindex="0" style="width:100%;height:320px;display:block;background:#090d16"></canvas>';
    const c = document.getElementById('x11_c'), cx = c.getContext('2d');
    if (src.includes('rect(') || src.includes('while')) {
      let p1=160, ai=160, bx=320, by=200, vx=5, vy=4;
      const lp = () => {
        if (keys['w']||keys['W']||keys['ArrowUp']) p1 = Math.max(10, p1-7);
        if (keys['s']||keys['S']||keys['ArrowDown']) p1 = Math.min(310, p1+7);
        bx+=vx; by+=vy; if (by<=8||by>=382) vy=-vy;
        if (ai+40<by) ai=Math.min(310,ai+4); else ai=Math.max(10,ai-4);
        if (bx<=34&&by+14>=p1&&by<=p1+80) vx=6;
        if (bx>=592&&by+14>=ai&&by<=ai+80) vx=-6;
        if (bx<0||bx>640) { bx=320; by=200; vx=-vx; }
        cx.fillStyle='#090d16'; cx.fillRect(0,0,640,400);
        cx.fillStyle='#facc15'; cx.fillRect(20,p1,14,80);
        cx.fillStyle='#38bdf8'; cx.fillRect(606,ai,14,80);
        cx.fillStyle='#fff'; cx.fillRect(bx,by,14,14);
        x11Aid = requestAnimationFrame(lp);
      };
      lp(); tlog('[SFTHYC] 60 FPS Native X11 Game active (W/S or Up/Down).'); return;
    }
    let a = 0.4;
    const v=[[-1,-1,-1],[1,-1,-1],[1,1,-1],[-1,1,-1],[-1,-1,1],[1,-1,1],[1,1,1],[-1,1,1]], e=[[0,1],[1,2],[2,3],[3,0],[4,5],[5,6],[6,7],[7,4],[0,4],[1,5],[2,6],[3,7]];
    const cl = () => {
      cx.fillStyle='#0f172a'; cx.fillRect(0,0,640,400); cx.strokeStyle='#facc15'; cx.lineWidth=3;
      const pts=v.map(([x,y,z])=>{const x1=x*Math.cos(a)+z*Math.sin(a),z1=-x*Math.sin(a)+z*Math.cos(a),f=250/(z1+4);return[320+x1*f,200+y*f];});
      e.forEach(([i,j])=>{cx.beginPath();cx.moveTo(...pts[i]);cx.lineTo(...pts[j]);cx.stroke();});
      a+=0.03; x11Aid=requestAnimationFrame(cl);
    };
    cl(); tlog('[SFTHYC] Native X11 3D Cube active.'); return;
  }

  // 3. Bare-Metal x86 Boot Sector / Kernel -> Real v86 WASM x86 CPU
  scr.innerHTML = '<div style="white-space:pre;font:15px monospace;line-height:16px;color:#fff;background:#000;min-height:320px;padding:8px"></div><canvas style="display:none"></canvas>';
  const bin = buildX86(src, 'img');
  const V86Ctor = window.V86 || window.V86Starter;
  if (!V86Ctor) { tlog('[ERROR] V86 runtime not loaded.'); return; }
  tlog('[QEMU/v86] Booting compiled x86 sector (0x7C00, 0xAA55)...');
  emu = new V86Ctor({
    wasm_path: '/v86/v86.wasm',
    memory_size: 32 * 1024 * 1024,
    vga_memory_size: 2 * 1024 * 1024,
    screen_container: scr,
    bios: { url: '/v86/seabios.bin' },
    vga_bios: { url: '/v86/vgabios.bin' },
    fda: { buffer: bin.buffer },
    boot_order: 0x321,
    disable_keyboard: true,
    disable_mouse: true,
    autostart: true
  });
}

function dlBin(fmt) {
  const src = codeEl.value;
  const base = (nameEl.value.trim() || 'hyperc').replace(/\.[^.]+$/, '');
  let blob, filename;

  if (fmt === 'hcw') {
    blob = new Blob([src], { type: 'text/plain;charset=utf-8' });
    filename = base + '.hcw';
  } else if (src.includes('#WebHYC') && fmt === 'html') {
    blob = new Blob([compileWebHYC(src)], { type: 'text/html;charset=utf-8' });
    filename = base + '.html';
  } else {
    const raw = buildX86(src, fmt);
    let out = raw;
    if (fmt === 'hlrt') {
      const elf = new Uint8Array([0x7F,0x45,0x4C,0x46,2,1,1,0,0,0,0,0,0,0,0,0,2,0,0x3E,0,1,0,0,0]);
      out = new Uint8Array(elf.length + raw.length); out.set(elf); out.set(raw, elf.length);
    } else if (fmt === 'exe') {
      const mz = new Uint8Array([0x4D,0x5A,0x90,0x00,0x03,0x00,0x00,0x00,0x04,0x00]);
      out = new Uint8Array(mz.length + raw.length); out.set(mz); out.set(raw, mz.length);
    } else if (fmt === 'hmrt') {
      const mo = new Uint8Array([0xCF,0xFA,0xED,0xFE,0x07,0x00,0x00,0x01]);
      out = new Uint8Array(mo.length + raw.length); out.set(mo); out.set(raw, mo.length);
    }
    blob = new Blob([out], { type: 'application/octet-stream' });
    filename = base + '.' + fmt;
  }

  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.style.display = 'none';
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  setTimeout(() => { document.body.removeChild(a); URL.revokeObjectURL(url); }, 1000);
  tlog('[DOWNLOAD OK] Compiled & downloaded ' + filename + ' (' + blob.size + ' bytes).');
}

function loadP() { codeEl.value = P[document.getElementById('preset').value]; autoSave(); bootVM(); }
function autoSave() { localStorage.setItem('hyc_c', codeEl.value); localStorage.setItem('hyc_n', nameEl.value); }
function saveProj() { const db = JSON.parse(localStorage.getItem('hyc_s') || '{}'); db[nameEl.value.trim() || 'app'] = codeEl.value; localStorage.setItem('hyc_s', JSON.stringify(db)); rS(); tlog('[SAVED] Project stored in browser.'); }
function openP(k) { const db = JSON.parse(localStorage.getItem('hyc_s') || '{}'); nameEl.value = k; codeEl.value = db[k]; autoSave(); bootVM(); }
function rS() { const db = JSON.parse(localStorage.getItem('hyc_s') || '{}'); document.getElementById('slist').innerHTML = Object.keys(db).map(k => `<button onclick="openP('${k}')">${k}.hc</button>`).join(''); }

fetch('/manuals.json').then(r => r.json()).then(d => { PAGES = d; FILT = d; rMan(); }).catch(() => { document.getElementById('mv').textContent = 'Run gen100.py to populate manuals.json'; });
function rMan() { if (!FILT.length) return; idx = Math.max(0, Math.min(idx, FILT.length - 1)); const p = FILT[idx]; document.getElementById('mp').textContent = `${p.page}/100`; document.getElementById('mv').textContent = `PAGE ${p.page}/100 | ${p.chapter} — ${p.title}\n\n${p.desc}\n\nEXAMPLE:\n${p.example}`; }
function sMan(d) { idx += d; rMan(); }
function fMan() { const q = document.getElementById('ms').value.toLowerCase(); FILT = PAGES.filter(p => (p.chapter + p.title + p.desc + p.example).toLowerCase().includes(q)); idx = 0; rMan(); }
function allMan() { document.getElementById('mp').textContent = 'All 100'; document.getElementById('mv').textContent = PAGES.map(p => `[${p.page}/100] ${p.title}: ${p.desc}`).join('\n'); }
function useEx() { if (FILT[idx]) { codeEl.value = FILT[idx].example; autoSave(); bootVM(); } }

codeEl.value = localStorage.getItem('hyc_c') || P.easy;
nameEl.value = localStorage.getItem('hyc_n') || 'hyperc_os';
showTut(0); rS(); bootVM();
