// view.js: lays a saved PlayerGui out the way Roblox does and draws it (preview.py puts it in a page)
const TEXT = { O: 1 / 1.482, B: 1 / 1.2, X: 1 / 1.2, M: 1 / 1.219 }; // CSS px for one Roblox TextSize (a font's line height)
const imgs = {}, checks = [];
const W = window.SW, H = window.SH;
const GUI = new Set('Frame TextLabel TextButton TextBox ImageLabel ImageButton ScrollingFrame ViewportFrame CanvasGroup'.split(' '));
const kid = (n, c) => n.kids.find(k => k.c === c);
const rgba = (c, a) => `rgba(${c[0]},${c[1]},${c[2]},${a})`;
const meas = document.createElement('canvas').getContext('2d');
function font(n) {
  let fam = 'B', w = 700;
  if (n.FontFace) { fam = /Oswald/.test(n.FontFace[0]) ? 'O' : /Extended/.test(n.FontFace[0]) ? 'X' : /Montserrat/.test(n.FontFace[0]) ? 'M' : 'B'; w = { ExtraBold: 800, Heavy: 800, Bold: 700, SemiBold: 700, Medium: 500, Regular: 500, Light: 500 }[n.FontFace[1]] || 700; }
  else if (n.Font) w = { GothamBlack: 800, GothamBold: 700, GothamMedium: 500, Gotham: 500 }[n.Font] || 700;
  return [fam, w];
}
function textW(n, size, t) { const [f, w] = font(n); meas.font = `${w} ${size * TEXT[f]}px ${f}, My`; return meas.measureText((t ?? n.Text ?? '').replace(/<[^>]*>/g, '')).width; }
function wrap(n, size, width) {
  const lines = [];
  for (const para of (n.Text || '').split('\n')) {
    if (!n.TextWrapped && !n.TextScaled) { lines.push(para); continue; }
    let cur = '';
    for (const word of (n.RichText ? para.replace(/<[^>]*>/g, '') : para).split(/(?<=[\s\u200b])/)) { if (cur && textW(n, size, (cur + word).trimEnd()) > width) { lines.push(cur); cur = word; } else cur += word; }
    lines.push(cur);
  }
  return lines;
}
const u = (d, p) => d[0] * p + d[1];
const isMy = s => /[\u1000-\u109f]/.test(s || '');
// size of a node (before its own UIScale) inside a parent of pw x ph
function sizeOf(n, pw, ph) {
  const s = n.Size || [0, 0, 0, 0];
  if (n.SizeConstraint === 'RelativeXX') ph = pw; else if (n.SizeConstraint === 'RelativeYY') pw = ph;
  let w = s[0] * pw + s[1], h = s[2] * ph + s[3];
  const auto = n.AutomaticSize;
  if (auto && auto !== 'None') {
    const [cw, ch] = content(n, w, h);
    if (auto.includes('X')) w = Math.max(w, cw);
    if (auto.includes('Y')) h = Math.max(h, auto.includes('X') ? ch : content(n, w, h)[1]);
  }
  const c = kid(n, 'UISizeConstraint');
  if (c) { if (c.MaxSize) { w = Math.min(w, c.MaxSize[0] || 1e9); h = Math.min(h, c.MaxSize[1] || 1e9); } if (c.MinSize) { w = Math.max(w, c.MinSize[0]); h = Math.max(h, c.MinSize[1]); } }
  const a = kid(n, 'UIAspectRatioConstraint');
  if (a) { const r = a.AspectRatio || 1; if (w / h > r) w = h * r; else h = w / r; }
  return [w, h];
}
const scaleOf = n => { const s = kid(n, 'UIScale'); return s ? (s.Scale ?? 1) : 1; };
const pad = n => { const p = kid(n, 'UIPadding'); return p ? [u(p.PaddingLeft || [0, 0], 0), u(p.PaddingTop || [0, 0], 0), u(p.PaddingRight || [0, 0], 0), u(p.PaddingBottom || [0, 0], 0)] : [0, 0, 0, 0]; };
function content(n, w, h) {
  let cw = 0, ch = 0;
  const p = pad(n);
  if (n.Text) {
    const lines = wrap(n, n.TextSize || 8, n.AutomaticSize.includes('X') && !(n.Size && n.Size[1]) ? 1e9 : w);
    cw = Math.max(...lines.map(l => textW(n, n.TextSize || 8, l.trimEnd()))); ch = lines.length * (n.TextSize || 8) * 1.05;
  }
  const place = layout(n, w, h);
  for (const q of place) { cw = Math.max(cw, q.x + q.w); ch = Math.max(ch, q.y + q.h); }
  return [cw + p[2], ch + p[3]];
}
// children with their places, in the node's own units
function layout(n, w, h) { const o = layout0(n, w, h), c = n.CanvasPosition; if (n.c === 'ScrollingFrame' && c && (c[0] || c[1])) for (const q of o) { q.x -= c[0] / (n._k || 1); q.y -= c[1] / (n._k || 1); } return o; }
function layout0(n, w, h) {
  const p = pad(n), iw = w - p[0] - p[2], ih = h - p[1] - p[3];
  const list = kid(n, 'UIListLayout'), grid = kid(n, 'UIGridLayout');
  let kids = n.kids.filter(k => GUI.has(k.c) && k.Visible !== false);
  const out = [];
  if (list || grid) {
    kids = kids.map((k, i) => [k, i]).sort((a, b) => (a[0].LayoutOrder || 0) - (b[0].LayoutOrder || 0) || a[1] - b[1]).map(x => x[0]);
    if ((list || grid).SortOrder === 'Name') kids.sort((a, b) => a.Name < b.Name ? -1 : 1);
  }
  if (grid) {
    const cs = grid.CellSize || [0, 100, 0, 100], cp = grid.CellPadding || [0, 5, 0, 5], cw = cs[0] * iw + cs[1], ch = cs[2] * ih + cs[3], gx = cp[1], gy = cp[3], vert = grid.FillDirection === 'Vertical';
    const max = grid.FillDirectionMaxCells || Math.max(1, Math.floor(((vert ? ih : iw) + gx) / ((vert ? ch : cw) + gx)));
    kids.forEach((k, i) => { const a = i % max, b = Math.floor(i / max), [cx, cy] = vert ? [b, a] : [a, b]; out.push({ n: k, x: p[0] + cx * (cw + gx), y: p[1] + cy * (ch + gy), w: cw, h: ch, s: scaleOf(k) }); });
    return out;
  }
  if (list) {
    const vert = (list.FillDirection || 'Vertical') === 'Vertical', gap = u(list.Padding || [0, 0], vert ? ih : iw);
    const it = kids.map(k => { const [a, b] = sizeOf(k, iw, ih), s = scaleOf(k); return { n: k, w: a, h: b, s, W: a * s, H: b * s }; });
    const lines = [[]]; let run = 0;
    for (const q of it) { const L = vert ? q.H : q.W; if (list.Wraps && lines.at(-1).length && run + L > (vert ? ih : iw)) { lines.push([]); run = 0; } lines.at(-1).push(q); run += L + gap; }
    let cross = 0;
    for (const line of lines) {
      const total = line.reduce((a, q) => a + (vert ? q.H : q.W), 0) + gap * Math.max(0, line.length - 1), thick = Math.max(0, ...line.map(q => vert ? q.W : q.H));
      const ha = list.HorizontalAlignment || 'Left', va = list.VerticalAlignment || 'Top';
      let at = vert ? (va === 'Center' ? (ih - total) / 2 : va === 'Bottom' ? ih - total : 0) : (ha === 'Center' ? (iw - total) / 2 : ha === 'Right' ? iw - total : 0);
      for (const q of line) {
        const free = lines.length > 1 ? thick : (vert ? iw : ih), mine = vert ? q.W : q.H, al = vert ? ha : va;
        const c = cross + (al === 'Center' ? (free - mine) / 2 : al === 'Right' || al === 'Bottom' ? free - mine : 0);
        out.push({ n: q.n, x: p[0] + (vert ? c : at), y: p[1] + (vert ? at : c), w: q.w, h: q.h, s: q.s });
        at += (vert ? q.H : q.W) + gap;
      }
      cross += thick + gap;
    }
    return out;
  }
  for (const k of kids) {
    const [a, b] = sizeOf(k, iw, ih), s = scaleOf(k), q = k.Position || [0, 0, 0, 0], an = k.AnchorPoint || [0, 0];
    out.push({ n: k, x: p[0] + q[0] * iw + q[1] - an[0] * a * s, y: p[1] + q[2] * ih + q[3] - an[1] * b * s, w: a, h: b, s });
  }
  return out;
}
const mix = (k, t, f) => { for (let i = 1; i < k.length; i++) if (t <= k[i][0]) { const d = k[i][0] - k[i - 1][0]; return f(k[i - 1][1], k[i][1], d ? (t - k[i - 1][0]) / d : 1); } return k.at(-1)[1]; };
const lerp = (a, b, t) => a + (b - a) * t, lerp3 = (a, b, t) => a.map((v, i) => lerp(v, b[i], t));
function stops(g) {
  const ts = [...new Set([...(g.Color || []).map(k => k[0]), ...(g.Transparency || []).map(k => k[0]), 0, 1])].sort((a, b) => a - b);
  return ts.map(t => [t, g.Color ? mix(g.Color, t, lerp3) : [255, 255, 255], g.Transparency ? 1 - mix(g.Transparency, t, lerp) : 1]);
}
function cssGrad(g, base, alpha) { return `linear-gradient(${(g.Rotation || 0) + 90}deg,${stops(g).map(([t, c, a]) => rgba(c.map((v, i) => Math.round(v * base[i] / 255)), a * alpha) + ' ' + (t * 100).toFixed(2) + '%').join(',')})`; }
function picture(n, w, h, scale) {
  const src = imgs[n.Image]; if (!src) return null;
  const cv = document.createElement('canvas'), q = 2 * scale; cv.width = Math.max(1, Math.round(w * q)); cv.height = Math.max(1, Math.round(h * q));
  cv.style.cssText = 'position:absolute;inset:0;width:100%;height:100%';
  const c = cv.getContext('2d'); c.imageSmoothingQuality = 'high';
  const o = n.ImageRectOffset || [0, 0], r = n.ImageRectSize && n.ImageRectSize[0] ? n.ImageRectSize : [src.width, src.height];
  c.scale(cv.width / w, cv.height / h);
  if (n.ScaleType === 'Slice') {
    const s = n.SliceCenter, k = n.SliceScale || 1, xs = [0, s[0], s[2], r[0]], ys = [0, s[1], s[3], r[1]];
    let fx = 1; const lw = s[0] * k + (r[0] - s[2]) * k, lh = s[1] * k + (r[1] - s[3]) * k; const kx = lw > w ? w / lw : 1, ky = lh > h ? h / lh : 1;
    if (kx < 1 || ky < 1) checks.push(`${n.Name}: slice ends squeezed at ${w.toFixed(0)}x${h.toFixed(0)}`);
    const dx = [0, s[0] * k * kx, w - (r[0] - s[2]) * k * kx, w], dy = [0, s[1] * k * ky, h - (r[1] - s[3]) * k * ky, h];
    for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) if (xs[i + 1] > xs[i] && ys[j + 1] > ys[j] && dx[i + 1] - dx[i] > .01 && dy[j + 1] - dy[j] > .01) c.drawImage(src, o[0] + xs[i], o[1] + ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j], dx[i], dy[j], dx[i + 1] - dx[i] + (i < 2 ? .3 : 0), dy[j + 1] - dy[j] + (j < 2 ? .3 : 0));
  } else if (n.ScaleType === 'Tile') { const t = n.TileSize || [1, 0, 1, 0], tw = t[0] * w + t[1], th = t[2] * h + t[3]; for (let x = 0; x < w; x += tw) for (let y = 0; y < h; y += th) c.drawImage(src, x, y, tw, th); }
  else if (n.ScaleType === 'Fit' || n.ScaleType === 'Crop') { const f = (n.ScaleType === 'Fit' ? Math.min : Math.max)(w / r[0], h / r[1]); c.drawImage(src, o[0], o[1], r[0], r[1], (w - r[0] * f) / 2, (h - r[1] * f) / 2, r[0] * f, r[1] * f); }
  else c.drawImage(src, o[0], o[1], r[0], r[1], 0, 0, w, h);
  const tint = n.ImageColor3, g = kid(n, 'UIGradient');
  if (tint || g) {
    const copy = document.createElement('canvas'); copy.width = cv.width; copy.height = cv.height; copy.getContext('2d').drawImage(cv, 0, 0);
    const grad = f => { const a = (g.Rotation || 0) * Math.PI / 180, L = Math.abs(Math.cos(a)) * w + Math.abs(Math.sin(a)) * h, x = Math.cos(a) * L / 2, y = Math.sin(a) * L / 2, l = c.createLinearGradient(w / 2 - x, h / 2 - y, w / 2 + x, h / 2 + y); for (const s of stops(g)) l.addColorStop(s[0], f(s)); return l; };
    if (tint) { c.globalCompositeOperation = 'multiply'; c.fillStyle = rgba(tint, 1); c.fillRect(0, 0, w, h); }
    if (g && g.Color) { c.globalCompositeOperation = 'multiply'; c.fillStyle = grad(s => rgba(s[1].map(Math.round), 1)); c.fillRect(0, 0, w, h); }
    if (g && g.Transparency) { c.globalCompositeOperation = 'destination-in'; c.fillStyle = grad(s => rgba([0, 0, 0], s[2])); c.fillRect(0, 0, w, h); }
    c.globalCompositeOperation = 'destination-in'; c.setTransform(1, 0, 0, 1, 0, 0); c.drawImage(copy, 0, 0);
  }
  return cv;
}
function draw(q, host, k, order, path) {
  const n = q.n, w = q.w, h = q.h, el = document.createElement('div'), an = n.AnchorPoint || [0, 0];
  k *= q.s; n._k = k;
  let css = `position:absolute;box-sizing:border-box;isolation:isolate;left:${q.x}px;top:${q.y}px;width:${w}px;height:${h}px;z-index:${(n.ZIndex || 1) * 1000 + order};transform-origin:0 0;`;
  const tf = []; if (q.s !== 1) tf.push(`scale(${q.s})`); if (n.Rotation) { tf.push(`translate(${w / 2}px,${h / 2}px) rotate(${n.Rotation}deg) translate(${-w / 2}px,${-h / 2}px)`); }
  if (tf.length) css += `transform:${tf.join(' ')};`;
  const corner = kid(n, 'UICorner'), rad = corner ? (corner.CornerRadius ? corner.CornerRadius[0] * Math.min(w, h) + corner.CornerRadius[1] : 8) : 0;
  if (rad) css += `border-radius:${Math.min(rad, Math.min(w, h) / 2)}px;`;
  const isText = n.c.startsWith('Text'), grad = kid(n, 'UIGradient'), alpha = 1 - (n.BackgroundTransparency ?? 0), base = n.BackgroundColor3 || [163, 162, 165];
  if (alpha > 0) css += grad && !n.Image && !(isText && n.Text) ? `background:${cssGrad(grad, base, alpha)};` : `background:${rgba(base, alpha)};`;
  const strokes = n.kids.filter(c => c.c === 'UIStroke' && c.Enabled !== false);
  for (const s of strokes) if (!isText || s.ApplyStrokeMode === 'Border') { const t = s.Thickness ?? 1; css += `box-shadow:0 0 0 ${t}px ${rgba(s.Color || [0, 0, 0], 1 - (s.Transparency || 0))};`; }
  if (n.ClipsDescendants || n.c === 'ScrollingFrame' || n.c === 'CanvasGroup') css += 'overflow:hidden;';
  if (n.GroupTransparency) css += `opacity:${1 - n.GroupTransparency};`;
  el.style.cssText = css; el.dataset.n = path + '/' + n.Name;
  if (n.Image) { const p = picture(n, w, h, k); if (p) { p.style.opacity = 1 - (n.ImageTransparency || 0); el.append(p); } else if (n.Image !== '') { el.insertAdjacentHTML('beforeend', `<div style="position:absolute;inset:0;border:1px dashed #fff6"></div>`); } }
  if (n.c === 'ViewportFrame') el.insertAdjacentHTML('beforeend', '<div style="position:absolute;inset:0;display:grid;place-items:center;font:700 12px B;color:#fff8;border:1px dashed #fff4">3D car</div>');
  if (isText && n.Text && n.MaxVisibleGraphemes !== 0) {
    let size = n.TextSize || 8; const box = pad(n), iw = w - box[0] - box[2], ih = h - box[1] - box[3], cap = kid(n, 'UITextSizeConstraint');
    if (n.TextScaled) { /* (Roblox: the limits are screen px) */ size = Math.min(100, cap ? cap.MaxTextSize || 100 : 100) / k; const min = (cap ? cap.MinTextSize || 1 : 1) / k; while (size > min) { const l = wrap(n, size, iw); if (l.length * size <= ih + 1 && Math.max(...l.map(x => textW(n, size, x.trimEnd()))) <= iw + .5) break; size -= .5; } }
    // LangUI's one-line fit for Burmese
    if (n.En && !n.TextScaled && (n.AutomaticSize || 'None') === 'None' && !n.TextWrapped) { size = Math.ceil(size * (size <= 12 ? 1.15 : 1)); while (size > 9 && textW(n, size) > iw - 2) size--; if (size <= 10) checks.push(`Burmese small (${size}): ${n.Text} in ${n.Name}`); }
    const lines = wrap(n, size, iw), [f, wt] = font(n), px = size * TEXT[f];
    const wide = Math.max(...lines.map(l => textW(n, size, l.trimEnd())));
    if (!n.TextTruncate && (n.AutomaticSize || 'None') === 'None' && wide > iw + 1.5 && (1 - (n.TextTransparency || 0)) > 0) checks.push(`too wide ${wide.toFixed(0)} > ${iw.toFixed(0)}: "${n.Text}" (${n.Name})`);
    if (size * k < 10.9 && !/^\s*$/.test(n.Text)) checks.push(`small text ${(size * k).toFixed(1)}: "${n.Text}" (${n.Name})`);
    const t = document.createElement('div'), jc = { Left: 'flex-start', Right: 'flex-end' }[n.TextXAlignment] || 'center', ac = { Top: 'flex-start', Bottom: 'flex-end' }[n.TextYAlignment] || 'center';
    t.style.cssText = `position:absolute;left:${box[0]}px;top:${box[1]}px;width:${iw}px;height:${ih}px;display:flex;flex-direction:column;justify-content:${ac};align-items:${jc};white-space:pre;font:${wt} ${px}px/${size}px ${f},My;color:${rgba(n.TextColor3 || [0, 0, 0], 1 - (n.TextTransparency || 0))};paint-order:stroke fill;overflow:visible;` + (n.TextTruncate && n.TextTruncate !== 'None' ? 'overflow:hidden;' : '');
    const st = strokes.find(s => s.ApplyStrokeMode !== 'Border');
    if (st) t.style.cssText += `-webkit-text-stroke:${(st.Thickness ?? 1) * 2}px ${rgba(st.Color || [0, 0, 0], 1 - (st.Transparency || 0))};stroke-linejoin:round;`;
    else if ((n.TextStrokeTransparency ?? 1) < 1) t.style.textShadow = `0 0 1px ${rgba([0, 0, 0], 1 - n.TextStrokeTransparency)},0 1px 1px ${rgba([0, 0, 0], 1 - n.TextStrokeTransparency)}`;
    for (const l of (n.RichText ? n.Text.split('\n') : lines)) { const d = document.createElement('div'); if (n.RichText) d.innerHTML = l.replace(/<font color="?(#\w+|rgb\([^)]*\))"?>/g, '<span style="color:$1">').replace(/<font[^>]*>/g, '<span>').replace(/<\/font>/g, '</span>'); else d.textContent = l.trimEnd() || ' '; if (grad) { const g = document.createElement('div'); g.textContent = d.textContent; d.style.position = 'relative'; g.style.cssText = 'position:absolute;inset:0;-webkit-text-stroke:0 transparent;color:transparent;'; g.style.background = cssGrad(grad, n.TextColor3 || [255, 255, 255], 1); g.style.opacity = 1 - (n.TextTransparency || 0); g.style.webkitBackgroundClip = 'text'; d.append(g); } t.append(d); }
    el.append(t);
  }
  host.append(el);
  if (n.c.endsWith('Button') && (w * k < 40 || h * k < 40) && window.PHONE) checks.push(`tap ${(w * k).toFixed(0)}x${(h * k).toFixed(0)}: ${path}/${n.Name}`);
  layout(n, w, h).forEach((c, i) => draw(c, el, k, i, path + '/' + n.Name));
}
async function main() {
  await document.fonts.load('800 20px B'); await document.fonts.load('700 20px B'); await document.fonts.load('500 20px B'); await document.fonts.load('700 20px X'); await document.fonts.load('700 20px O'); for (const w of [500, 700, 800]) await document.fonts.load(w + ' 20px M'); await document.fonts.load('400 20px My', 'က');
  await Promise.all(Object.entries(window.PICS).map(([id, url]) => new Promise(r => { const i = new Image(); i.onload = () => { imgs[id] = i; r(); }; i.onerror = r; i.src = url; })));
  const guis = window.TREE.kids.filter(g => g.c === 'ScreenGui' && g.Enabled !== false).sort((a, b) => (a.DisplayOrder || 0) - (b.DisplayOrder || 0));
  guis.forEach((g, i) => {
    const core = g.ScreenInsets === 'CoreUISafeInsets' || (!g.ScreenInsets && !g.IgnoreGuiInset), top = core ? window.INSET : 0, el = document.createElement('div');
    el.style.cssText = `position:absolute;left:0;top:${top}px;width:${W}px;height:${H - top}px;z-index:${i};isolation:isolate`;
    document.body.append(el);
    layout(g, W, H - top).forEach((c, j) => draw(c, el, 1, j, g.Name));
  });
  if (window.INSET > 40) document.body.insertAdjacentHTML('beforeend', '<div style="position:absolute;left:12px;top:7px;width:44px;height:44px;border-radius:22px;background:#0009;z-index:99"></div><div style="position:absolute;left:62px;top:7px;width:44px;height:44px;border-radius:22px;background:#0009;z-index:99"></div>');
  const pre = document.createElement('pre'); pre.id = 'checks'; pre.style.display = 'none'; pre.textContent = [...new Set(checks)].join('\n'); document.body.append(pre);
}
main();
