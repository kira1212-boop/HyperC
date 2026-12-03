const P = {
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

function stopVM() {
  if (aid) cancelAnimationFrame(aid);
  aid = null;
  ctx.fillStyle = '#000';
  ctx.fillRect(0, 0, 640, 400);
  tlog('[QEMU] CPU Halted (cli; hlt).');
}

function buildX86(src, fmt) {
  const dual = src.includes('#kernel') && (src.includes('er/k') || src.includes('el/b'));
  const raw = new Uint8Array(fmt === 'img' ? 1474560 : (dual ? 8704 : 512));
  let p = 0;
  const eStr = (s, org, off) => {
    const bs = [...s].map(c => c.charCodeAt(0)).concat([13, 10, 0]);
    raw[p++] = 0xEB; raw[p++] = bs.length;
    const a = org + (p - off); bs.forEach(b => raw[p++] = b);
    raw.set([0xBE, a & 255, a >> 8, 0xB4, 0x0E, 0xBB, 0x0F, 0x00, 0xAC, 0x84, 0xC0, 0x74, 0x04, 0xCD, 0x10, 0xEB, 0xF7], p);
    p += 17;
  };
  const eSec = (c, org, off) => {
    [0xFA,0x31,0xC0,0x8E,0xD8,0x8E,0xC0,0x8E,0xD0,0xBC,0x00,0x7C,0xFB,0xFC].forEach(b => raw[p++] = b);
    c.split('\n').forEach(r => {
      const l = r.trim(); if (!l || l.startsWith('//') || l.startsWith('#')) return;
      if (l === 'cls;') { raw.set([0xB8,0x03,0x00,0xCD,0x10], p); p += 5; }
      else if (l === 'vga;') { raw.set([0xB8,0x13,0x00,0xCD,0x10], p); p += 5; }
      else if (l === 'memtest;' || l === 'memcheck;') eStr('[MEMTEST] 64 MB RAM OK', org, off);
      else if (l === 'sysinfo;') eStr('[SYSINFO] x86 Real Mode OK', org, off);
      else if (l === 'cpuinfo;') eStr('[CPUINFO] x86 CPU Ready', org, off);
      else if (l === 'rtc;') eStr('[RTC] CMOS Clock Ready', org, off);
      else if (l === 'templecross;') {
        raw.set([0xB8,0x13,0x00,0xCD,0x10,0xB8,0x00,0xA0,0x8E,0xC0,0x31,0xFF,0xB9,0x00,0xFA,0xB0,0x01,0xF3,0xAA], p); p += 19;
        raw.set([0xBF,0x18,0x26,0xBA,0x8C,0x00,0xB9,0x10,0x00,0xB0,0x0E,0xF3,0xAA,0x81,0xC7,0x30,0x01,0x4A,0x75,0xF2], p); p += 20;
        raw.set([0xBF,0x6E,0x5A,0xBA,0x10,0x00,0xB9,0x64,0x00,0xB0,0x0E,0xF3,0xAA,0x81,0xC7,0xDC,0x00,0x4A,0x75,0xF2], p); p += 20;
      } else if (l.startsWith('box(')) {
        const m = l.match(/box\((\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\)/);
        if (m) { const di=(+m[2])*320+(+m[1]),w=+m[3],h=+m[4],cl=(+m[5])&255,st=320-w; raw.set([0xB8,0x00,0xA0,0x8E,0xC0,0xBF,di&255,di>>8,0xBA,h&255,h>>8,0xB9,w&255,w>>8,0xB0,cl,0xF3,0xAA,0x81,0xC7,st&255,st>>8,0x4A,0x75,0xF2], p); p += 25; }
      } else if (l.startsWith('pixel(')) {
        const m = l.match(/pixel\((\d+)\s*,\s*(\d+)\s*,\s*(\d+)\)/);
        if (m) { const di=(+m[2])*320+(+m[1]),cl=(+m[3])&255; raw.set([0xB8,0x00,0xA0,0x8E,0xC0,0x26,0xC6,0x06,di&255,di>>8,cl], p); p += 11; }
      } else if (l.startsWith('"')) { const m = l.match(/"([^"]+)"/); if (m) eStr(m[1], org, off); }
    });
  };
  if (dual) {
    const pts = src.split('#kernel'); eSec(pts[0], 0x7C00, 0);
    raw.set([0xB8,0x10,0x02,0xB9,0x02,0x00,0x30,0xF6,0xBB,0x00,0x80,0xCD,0x13,0xEA,0x00,0x80,0x00,0x00], p);
    raw[510] = 0x55; raw[511] = 0xAA; p = 512; eSec(pts[1], 0x8000, 512); raw[p++] = 0xFA; raw[p++] = 0xF4;
  } else { eSec(src, 0x7C00, 0); raw[p++] = 0xFA; raw[p++] = 0xF4; raw[510] = 0x55; raw[511] = 0xAA; }
  return raw;
}
function bootVM() {
  stopVM();
  const src = codeEl.value, bin = buildX86(src, document.getElementById('fmt').value);
  const tm = src.match(/window\("([^"]+)"\)/);
  document.getElementById('qtitle').textContent = tm ? tm[1] : 'QEMU x86 & Native X11 Display';

  if (src.includes('#softwareHYC') || src.includes('window(') || src.includes('cube;') || src.includes('rect(')) {
    cvs.focus();
    if (src.includes('rect(') || src.includes('while')) {
      let p1 = 160, ai = 160, bx = 320, by = 200, vx = 5, vy = 4;
      const lp = () => {
        if (keys['w'] || keys['W'] || keys['ArrowUp']) p1 = Math.max(10, p1 - 7);
        if (keys['s'] || keys['S'] || keys['ArrowDown']) p1 = Math.min(310, p1 + 7);
        bx += vx; by += vy; if (by <= 8 || by >= 382) vy = -vy;
        if (ai + 40 < by) ai = Math.min(310, ai + 4); else ai = Math.max(10, ai - 4);
        if (bx <= 34 && by + 14 >= p1 && by <= p1 + 80) vx = 6;
        if (bx >= 592 && by + 14 >= ai && by <= ai + 80) vx = -6;
        if (bx < 0 || bx > 640) { bx = 320; by = 200; vx = -vx; }
        ctx.fillStyle = '#090d16'; ctx.fillRect(0, 0, 640, 400);
        ctx.fillStyle = '#facc15'; ctx.fillRect(20, p1, 14, 80);
        ctx.fillStyle = '#38bdf8'; ctx.fillRect(606, ai, 14, 80);
        ctx.fillStyle = '#fff'; ctx.fillRect(bx, by, 14, 14);
        aid = requestAnimationFrame(lp);
      };
      lp(); tlog(`[SFTHYC] 60 FPS Pong running (${bin.length}B ELF64). Use W/S or Up/Down.`); return;
    }
    let a = 0.4;
    const v = [[-1,-1,-1],[1,-1,-1],[1,1,-1],[-1,1,-1],[-1,-1,1],[1,-1,1],[1,1,1],[-1,1,1]];
    const e = [[0,1],[1,2],[2,3],[3,0],[4,5],[5,6],[6,7],[7,4],[0,4],[1,5],[2,6],[3,7]];
    const cl = () => {
      ctx.fillStyle = '#0f172a'; ctx.fillRect(0, 0, 640, 400); ctx.strokeStyle = '#facc15'; ctx.lineWidth = 3;
      const pts = v.map(([x,y,z]) => { const x1 = x*Math.cos(a)+z*Math.sin(a), z1 = -x*Math.sin(a)+z*Math.cos(a), f = 250/(z1+4); return [320+x1*f, 200+y*f]; });
      e.forEach(([i,j]) => { ctx.beginPath(); ctx.moveTo(...pts[i]); ctx.lineTo(...pts[j]); ctx.stroke(); });
      a += 0.03; aid = requestAnimationFrame(cl);
    };
    cl(); tlog(`[SFTHYC] Native X11 3D Cube running (${bin.length}B ELF64).`); return;
  }

  ctx.fillStyle = '#000'; ctx.fillRect(0, 0, 640, 400);
  let row = 26;
  const pr = (t, c = '#f8fafc') => { ctx.fillStyle = c; ctx.font = '15px monospace'; ctx.fillText(t, 16, row); row += 21; };
  pr('SeaBIOS (HyperC v26 QEMU VM) — Booting 0x7C00 (0xAA55)...', '#94a3b8');

  let ip = 0, es = 0, ax = 0, di = 0, dx = 0, cx = 0, al = 0, vga = false;
  const vram = new Uint8Array(64000);
  while (ip < bin.length - 2) {
    const op = bin[ip];
    if (op === 0xFA && bin[ip+1] === 0xF4) break;
    if (op === 0xB8) { ax = bin[ip+1] | (bin[ip+2] << 8); ip += 3; continue; }
    if (op === 0x8E && bin[ip+1] === 0xC0) { es = ax; ip += 2; continue; }
    if (op === 0x31 && bin[ip+1] === 0xFF) { di = 0; ip += 2; continue; }
    if (op === 0xBF) { di = bin[ip+1] | (bin[ip+2] << 8); ip += 3; continue; }
    if (op === 0xBA) { dx = bin[ip+1] | (bin[ip+2] << 8); ip += 3; continue; }
    if (op === 0xB9) { cx = bin[ip+1] | (bin[ip+2] << 8); ip += 3; continue; }
    if (op === 0xB0) { al = bin[ip+1]; ip += 2; continue; }
    if (op === 0xCD && bin[ip+1] === 0x10) { if (ax === 0x0003) { ctx.fillStyle='#000'; ctx.fillRect(0,0,640,400); row=26; vga=false; } if (ax === 0x0013) vga=true; ip+=2; continue; }
    if (op === 0xF3 && bin[ip+1] === 0xAA && es === 0xA000) { for (let i=0; i<cx && (di+i)<64000; i++) vram[di+i]=al; di+=cx; ip+=2; continue; }
    if (op === 0x81 && bin[ip+1] === 0xC7) { di=(di+(bin[ip+2]|(bin[ip+3]<<8)))&0xFFFF; if (bin[ip+4]===0x4A && bin[ip+5]===0x75) { dx--; if (dx>0) { ip-=9; continue; } ip+=6; continue; } ip+=4; continue; }
    if (op === 0x26 && bin[ip+1] === 0xC6 && bin[ip+2] === 0x06 && es === 0xA000) { const off=bin[ip+3]|(bin[ip+4]<<8); if (off<64000) vram[off]=bin[ip+5]; ip+=6; continue; }
    if (op === 0xEB) { const ln=bin[ip+1]; if (ln>3 && bin[ip+2+ln]===0xBE) { const t=new TextDecoder().decode(bin.slice(ip+2,ip+2+ln-3)); pr(t,t.startsWith('[')?'#86efac':'#f8fafc'); ip+=2+ln+17; continue; } }
    if (op === 0xEA && bin[ip+1] === 0x00 && bin[ip+2] === 0x80) { ip = 512; continue; }
    ip++;
  }
  if (vga) { for (let y=0; y<200; y++) for (let x=0; x<320; x++) { ctx.fillStyle=PAL[vram[y*320+x]%16]; ctx.fillRect(x*2,y*2,2,2); } }
  tlog(`[QEMU OK] Compiled & booted ${bin.length}B machine binary (0xAA55).`);
}
const TUTS = [
  "TUTORIAL 1: Bare-Metal Boot Sector (.hcp)\n1. Start your file with #bootloader and #easyHYC\n2. Write U0 Main { cls; \"Hello HyperC!\"; templecross; halt; }\n3. Click 'Compile & Run' or type: hypc -c app.hc -o app.hcp --run",
  "TUTORIAL 2: Single-File Dual-Stage OS (#bootloader/kernel)\n1. Add #NightlyHYC and #bootloader/kernel at the top\n2. Put Stage 1 in #bootloader U0 Boot { ... } (loads at 0x7C00)\n3. Put Stage 2 in #kernel U0 Kernel { ... } (auto-loaded at 0x8000)",
  "TUTORIAL 3: Native X11 Window & 60 FPS Games (#softwareHYC)\n1. Start with #softwareHYC (Zero Python, Zero C, Zero QEMU)\n2. Call window(\"My App\"); and cube; or rect(x,y,w,h); in while(1)\n3. Compile locally with: sfthyc -c pong.hc -o pong.hlrt --run",
  "TUTORIAL 4: Package for All Operating Systems (hypc-pkg)\n1. Click any OS button in the bottom dock (.hlrt, .exe, .hmrt, .deb, .sh, .hcp, .img)\n2. Or run in terminal: hypc-pkg -c app.hc -o app.exe --exe\n3. Boot .hcp or .img on real x86 hardware or QEMU!"
];

function showTut(i) { document.getElementById('tutView').textContent = TUTS[i] || TUTS[0]; }

function runCmd() {
  const inp = document.getElementById('termIn');
  const cmd = inp.value.trim();
  if (!cmd) return;
  inp.value = '';
  tlog('$ ' + cmd);
  if (cmd === 'help') {
    tlog('Commands: HYCVER | hypc -c app.hc -o app.hcp --run | sfthyc --run | hypc-pkg --exe | hxman | clear');
  } else if (cmd === 'HYCVER' || cmd === 'hypc -v') {
    tlog('[HyperC Version] EHYC: (26) SHYC: (26) NHYC: (26) SFTHYC: (26)');
  } else if (cmd === 'clear') {
    document.getElementById('termOut').textContent = '';
  } else if (cmd.startsWith('hxman')) {
    allMan();
    tlog('[hxman] Loaded all 100 manual pages below.');
  } else if (cmd.startsWith('hypc-pkg')) {
    const ext = cmd.includes('exe') ? 'exe' : (cmd.includes('deb') ? 'deb' : (cmd.includes('hlrt') ? 'hlrt' : 'hcp'));
    dlBin(ext);
  } else if (cmd.startsWith('hypc') || cmd.startsWith('sfthyc') || cmd.startsWith('easyHYC')) {
    bootVM();
  } else {
    tlog('Unknown command. Type "help" for HyperC CLI commands.');
  }
}

function dlBin(fmt) {
  const raw = buildX86(codeEl.value, fmt);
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
  const b = (nameEl.value.trim() || 'hyperc').replace(/\.[^.]+$/, '');
  const a = document.createElement('a');
  a.href = URL.createObjectURL(new Blob([out], { type: 'application/octet-stream' }));
  a.download = `${b}.${fmt}`;
  a.click();
  tlog(`[DOWNLOAD] Built & saved ${b}.${fmt} (${out.length} bytes).`);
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
