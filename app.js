const PRESETS = {
  easy: '#bootloader\n#easyHYC\n\nU0 Main {\n    cls;\n    "HyperC v26 by Kristoff Kurt Realda Lubigan!";\n    memtest;\n    sysinfo;\n    cpuinfo;\n    rtc;\n    templecross;\n    halt;\n}',
  dual: '#NightlyHYC\n#easyHYC\n#bootloader/kernel\n\n#bootloader\nU0 Boot {\n    cls;\n    "[STAGE 1] 0x7C00 -> Loading Kernel...";\n    memtest;\n}\n\n#kernel\nU0 Kernel {\n    "[STAGE 2] 0x8000 Active!";\n    sysinfo;\n    rtc;\n    halt;\n}',
  web:  '#WebHYC\n\nU0 Main {\n    "HyperC v26 #WebHYC Hosted Site";\n    "Built by Kristoff Kurt Realda Lubigan at age 12.";\n}',
  sft:  '#softwareHYC\n\nU0 Main {\n    window("HyperC v26 Native X11 3D Cube");\n    cube;\n}',
  pong: '#softwareHYC\n\nU0 Main {\n    window("HyperC Pong (W/S or Up/Down)");\n    I64 p1_y = 160;\n    while (1) {\n        if (key_up) p1_y -= 7;\n        if (key_down) p1_y += 7;\n        clear;\n        rect(20, p1_y, 14, 80);\n        sleep(16);\n    }\n}'
};
const codeEl = document.getElementById('code'), nameEl = document.getElementById('fname'), statusEl = document.getElementById('statusLog');
let animId = null, pollId = null, keys = {}, ALL_MAN = [], FILT_MAN = [], manIdx = 0;
window.addEventListener('keydown', e => { keys[e.key] = true; });
window.addEventListener('keyup', e => { keys[e.key] = false; });
function logStatus(m) { statusEl.textContent = m; }
function buildBinaryBytes(src, fmt) {
  const isDual = src.includes('#kernel') && (src.includes('er/k') || src.includes('el/b'));
  const raw = new Uint8Array(fmt === 'img' ? 1474560 : (isDual ? 8704 : 512));
  let p = 0;
  [0xFA,0x31,0xC0,0x8E,0xD8,0x8E,0xC0,0x8E,0xD0,0xBC,0x00,0x7C,0xFB,0xFC].forEach(b => raw[p++] = b);
  if (src.includes('cls;')) { raw.set([0xB8,0x03,0x00,0xCD,0x10], p); p += 5; }
  if (src.includes('vga;') || src.includes('templecross;')) { raw.set([0xB8,0x13,0x00,0xCD,0x10], p); p += 5; }
  [...src.matchAll(/"([^"]+)"/g)].forEach(m => {
    const bs = [...m[1]].map(c => c.charCodeAt(0)).concat([13,10,0]);
    if (p + bs.length + 22 < 508) {
      raw[p++] = 0xEB; raw[p++] = bs.length;
      const addr = 0x7C00 + p; bs.forEach(b => raw[p++] = b);
      raw.set([0xBE, addr & 255, addr >> 8, 0xB4, 0x0E, 0xBB, 0x0F, 0x00, 0xAC, 0x84, 0xC0, 0x74, 0x04, 0xCD, 0x10, 0xEB, 0xF7], p);
      p += 17;
    }
  });
  raw[p++] = 0xFA; raw[p++] = 0xF4; raw[510] = 0x55; raw[511] = 0xAA;
  if (fmt === 'hlrt') { const h = new Uint8Array([0x7F,0x45,0x4C,0x46,2,1,1,0,0,0,0,0,0,0,0,0,2,0,0x3E,0]); const o = new Uint8Array(h.length + raw.length); o.set(h); o.set(raw, h.length); return o; }
  if (fmt === 'exe')  { const h = new Uint8Array([0x4D,0x5A,0x90,0x00,0x03,0x00,0x00,0x00,0x04,0x00]); const o = new Uint8Array(h.length + raw.length); o.set(h); o.set(raw, h.length); return o; }
  if (fmt === 'hmrt') { const h = new Uint8Array([0xCF,0xFA,0xED,0xFE,0x07,0x00,0x00,0x01]); const o = new Uint8Array(h.length + raw.length); o.set(h); o.set(raw, h.length); return o; }
  return raw;
}

function downloadFile(forcedFmt) {
  const fmt = forcedFmt || document.getElementById('fmt').value;
  const src = codeEl.value;
  const base = (nameEl.value.trim() || 'hyperc_app').replace(/\.[^.]+$/, '');
  const blob = fmt === 'hcw' ? new Blob([src], { type: 'text/plain' }) : new Blob([buildBinaryBytes(src, fmt)], { type: 'application/octet-stream' });
  const a = document.createElement('a');
  a.href = URL.createObjectURL(blob);
  a.download = `${base}.${fmt}`;
  document.body.appendChild(a); a.click(); document.body.removeChild(a);
  logStatus(`[DOWNLOAD OK] Compiled & saved ${base}.${fmt} (${blob.size} bytes).`);
}
function haltOut() {
  if (animId) { cancelAnimationFrame(animId); animId = null; }
  if (pollId) { clearInterval(pollId); pollId = null; }
  document.getElementById('display_box').innerHTML = '<canvas id="vm_canvas" width="640" height="400"></canvas>';
  logStatus('[HALTED] Real VM stopped.');
}

function compileRun() {
  haltOut();
  const src = codeEl.value, box = document.getElementById('display_box');
  if (src.includes('#WebHYC') || src.includes('web_')) {
    const cards = [...src.matchAll(/"([^"]+)"/g)].map(m => `<div style="background:#111827;border:1px solid #334155;padding:14px;border-radius:10px;margin:10px">${m[1]}</div>`).join('');
    box.innerHTML = `<iframe srcdoc='<!doctype html><html><body style="font-family:sans-serif;background:#0b1120;color:#f8fafc;padding:12px"><h2>HyperC #WebHYC</h2>${cards}</body></html>'></iframe>`;
    logStatus('[WebHYC OK] Compiled .hcw -> Real HTML5 output rendered.');
    return;
  }

  box.innerHTML = '<canvas id="vm_canvas" width="640" height="400"></canvas><img id="x11_img" style="display:none;width:100%;height:100%;object-fit:contain">';
  const cvs = document.getElementById('vm_canvas'), ctx = cvs.getContext('2d'), imgEl = document.getElementById('x11_img');

  fetch('http://127.0.0', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ code: src })
  }).then(r => {
    if (!r.ok) throw new Error();
    const isSft = src.includes('#softwareHYC');
    logStatus(isSft ? '[REAL X11 + SFTHYC] Streaming real compiled ELF64 window...' : '[REAL QEMU] Streaming real QEMU x86 framebuffer...');
    pollId = setInterval(async () => {
      try {
        const res = await fetch('http://127.0.0?' + Date.now());
        if (res.status !== 200) return;
        const ct = res.headers.get('Content-Type') || '';
        const blob = await res.blob();
        if (ct.includes('png')) {
          cvs.style.display = 'none'; imgEl.style.display = 'block';
          imgEl.src = URL.createObjectURL(blob);
          return;
        }
        imgEl.style.display = 'none'; cvs.style.display = 'block';
        const buf = new Uint8Array(await blob.arrayBuffer());
        let nl = 0, hdrEnd = 0, hdrTxt = '';
        for (let i = 0; i < Math.min(buf.length, 64); i++) {
          hdrTxt += String.fromCharCode(buf[i]);
          if (buf[i] === 10 && ++nl === 3) { hdrEnd = i + 1; break; }
        }
        const m = hdrTxt.match(/P6\s+(\d+)\s+(\d+)\s+255/);
        if (!m) return;
        const w = +m[1], h = +m[2];
        cvs.width = w; cvs.height = h;
        const idata = ctx.createImageData(w, h), px = buf.subarray(hdrEnd);
        for (let s = 0, d = 0; s + 2 < px.length && d + 3 < idata.data.length; s += 3, d += 4) {
          idata.data[d] = px[s]; idata.data[d+1] = px[s+1]; idata.data[d+2] = px[s+2]; idata.data[d+3] = 255;
        }
        ctx.putImageData(idata, 0, 0);
      } catch (e) {}
    }, 150);
  }).catch(() => {
    // Public HTTPS fallback when 127.0.0.1:7726 isn't reachable
    if (src.includes('#softwareHYC') || src.includes('window(') || src.includes('cube;') || src.includes('rect(')) {
      let a = 0.4, p1 = 160, bx = 320, by = 200, vx = 5, vy = 4;
      const v = [[-1,-1,-1],[1,-1,-1],[1,1,-1],[-1,1,-1],[-1,-1,1],[1,-1,1],[1,1,1],[-1,1,1]], e = [[0,1],[1,2],[2,3],[3,0],[4,5],[5,6],[6,7],[7,4],[0,4],[1,5],[2,6],[3,7]];
      const loop = () => {
        ctx.fillStyle = '#0b1120'; ctx.fillRect(0,0,640,400);
        if (src.includes('rect(') || src.includes('while')) {
          if (keys['w']||keys['W']||keys['ArrowUp']) p1 = Math.max(10, p1-7);
          if (keys['s']||keys['S']||keys['ArrowDown']) p1 = Math.min(310, p1+7);
          bx += vx; by += vy; if (by<=8||by>=382) vy=-vy; if (bx<=34&&by+14>=p1&&by<=p1+80) vx=6; if (bx>=610) vx=-6; if (bx<0) { bx=320; vx=5; }
          ctx.fillStyle='#facc15'; ctx.fillRect(20,p1,14,80); ctx.fillStyle='#38bdf8'; ctx.fillRect(606,by-30,14,80); ctx.fillStyle='#fff'; ctx.fillRect(bx,by,14,14);
        } else {
          ctx.strokeStyle='#38bdf8'; ctx.lineWidth=3;
          const pts=v.map(([x,y,z])=>{const x1=x*Math.cos(a)+z*Math.sin(a),z1=-x*Math.sin(a)+z*Math.cos(a),f=240/(z1+4);return[320+x1*f,200+y*f];});
          e.forEach(([i,j])=>{ctx.beginPath();ctx.moveTo(...pts[i]);ctx.lineTo(...pts[j]);ctx.stroke();}); a+=0.03;
        }
        animId = requestAnimationFrame(loop);
      };
      loop();
      logStatus('[WEB PREVIEW] Click "Open Real Local QEMU/X11 (127.0.0.1:7726)" for native ELF64 Xvfb.');
      return;
    }
    ctx.fillStyle = '#000'; ctx.fillRect(0, 0, 640, 400);
    let y = 26;
    const pr = (t, c = '#f8fafc') => { ctx.fillStyle = c; ctx.font = '15px monospace'; ctx.fillText(t, 16, y); y += 21; };
    pr('SeaBIOS (HyperC v26) — Booting 0x7C00 (0xAA55)...', '#94a3b8');
    if (src.includes('cls;')) { ctx.fillStyle = '#000'; ctx.fillRect(0, 0, 640, 400); y = 26; }
    [...src.matchAll(/"([^"]+)"/g)].forEach(m => pr(m[1]));
    if (src.includes('memtest;')) pr('[MEMTEST] 64 MB RAM OK', '#4ade80');
    if (src.includes('sysinfo;')) pr('[SYSINFO] x86 Real Mode OK', '#38bdf8');
    if (src.includes('cpuinfo;')) pr('[CPUINFO] x86 CPU Ready', '#38bdf8');
    if (src.includes('rtc;')) pr('[RTC] CMOS Clock Ready', '#fde047');
    if (src.includes('templecross;')) { setTimeout(() => { ctx.fillStyle = '#00a'; ctx.fillRect(0, 0, 640, 400); ctx.fillStyle = '#ff5'; ctx.fillRect(304, 60, 32, 280); ctx.fillRect(220, 144, 200, 32); }, 350); }
    logStatus('[WEB PREVIEW] Click "Open Real Local QEMU/X11 (127.0.0.1:7726)" for real QEMU.');
  });
}

const TUTS = [
  "1. Bare-Metal Boot Sector (.hcp):\n   Start with #bootloader and #easyHYC, write U0 Main { cls; \"Hi\"; halt; }, then click Compile & Run or Download.",
  "2. Dual-Stage OS (#bootloader/kernel):\n   Use #NightlyHYC + #bootloader/kernel to put Stage 1 (0x7C00) and Stage 2 (0x8000) in one file.",
  "3. Native X11 GUI & Games (#softwareHYC):\n   Start with #softwareHYC, call window(\"Title\"); and cube; or rect(x,y,w,h); in while(1).",
  "4. Hostable Websites (#WebHYC .hcw):\n   Start with #WebHYC, write quoted sections, and compile with: hypc -c site.hcw -o index.html --run"
];
function setTut(i) { document.getElementById('tutBox').textContent = TUTS[i] || TUTS[0]; }
function execShell() {
  const inp = document.getElementById('shellIn'), out = document.getElementById('shellOut'), c = inp.value.trim();
  if (!c) return; inp.value = ''; out.textContent += '\n$ ' + c;
  if (c === 'help') out.textContent += '\nCommands: HYCVER | hypc --run | hxman | download | clear';
  else if (c === 'HYCVER') out.textContent += '\n[HyperC Version] EHYC: (26) SHYC: (26) NHYC: (26) SFTHYC: (26) WebHYC: (26)';
  else if (c === 'clear') out.textContent = '';
  else if (c.startsWith('hxman')) { viewAllPages(); out.textContent += '\n[hxman] Showing all 100 pages below.'; }
  else if (c.startsWith('download')) downloadFile();
  else compileRun();
  out.scrollTop = out.scrollHeight;
}
function loadPreset() { codeEl.value = PRESETS[document.getElementById('preset').value]; autoSave(); compileRun(); }
function autoSave() { localStorage.setItem('hyc_v26_code', codeEl.value); localStorage.setItem('hyc_v26_name', nameEl.value); }
function saveWork() { const db = JSON.parse(localStorage.getItem('hyc_v26_db') || '{}'); db[nameEl.value.trim() || 'app'] = codeEl.value; localStorage.setItem('hyc_v26_db', JSON.stringify(db)); renderSaved(); logStatus('[SAVED] Project stored in browser.'); }
function loadWork(k) { const db = JSON.parse(localStorage.getItem('hyc_v26_db') || '{}'); nameEl.value = k; codeEl.value = db[k]; autoSave(); compileRun(); }
function renderSaved() { const db = JSON.parse(localStorage.getItem('hyc_v26_db') || '{}'); document.getElementById('savedBar').innerHTML = Object.keys(db).map(k => `<button onclick="loadWork('${k}')">${k}.hc</button>`).join(''); }

fetch('/manuals.json').then(r => r.json()).then(d => { ALL_MAN = d; FILT_MAN = d; renderMan(); }).catch(() => { document.getElementById('manualBox').textContent = 'Manual ready.'; });
function renderMan() { if (!FILT_MAN.length) return; manIdx = Math.max(0, Math.min(manIdx, FILT_MAN.length - 1)); const p = FILT_MAN[manIdx]; document.getElementById('pageLabel').textContent = `Page ${p.page} / 100`; document.getElementById('manualBox').textContent = `PAGE ${p.page}/100 | ${p.chapter} — ${p.title}\n\n${p.desc}\n\nEXAMPLE:\n${p.example}`; }
function turnPage(d) { manIdx += d; renderMan(); }
function searchManual() { const q = document.getElementById('manFilter').value.toLowerCase(); FILT_MAN = ALL_MAN.filter(p => (p.chapter + p.title + p.desc + p.example).toLowerCase().includes(q)); manIdx = 0; renderMan(); }
function viewAllPages() { document.getElementById('pageLabel').textContent = 'All 100 Pages'; document.getElementById('manualBox').textContent = ALL_MAN.map(p => `[${p.page}/100] ${p.title}: ${p.desc}`).join('\n'); }
function copyManualExample() { if (FILT_MAN[manIdx]) { codeEl.value = FILT_MAN[manIdx].example; autoSave(); compileRun(); } }

codeEl.value = localStorage.getItem('hyc_v26_code') || PRESETS.easy;
nameEl.value = localStorage.getItem('hyc_v26_name') || 'hyperc_app';
setTut(0); renderSaved(); compileRun();
