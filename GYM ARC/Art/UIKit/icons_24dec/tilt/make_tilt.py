# The Shop drawing with the 3D tilt: "SHOP 3D TILT.html" (move the mouse) and "SHOP 3D TILT.mp4". Same numbers and sums as IconMenus/Tilt.luau.  python make_tilt.py [html|mp4]
import base64, math, os, re, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)).replace('\\', '/'); sys.path.insert(0, HERE + '/..')
import gen                                           # (gen moves to its own folder)
D = gen.D
OPEN, CLOSE, FROM, EDGE, LEAN = .6, .24, .3, .98, .45
CHROME = 'C:/Program Files/Google/Chrome/Application/chrome.exe'
def uri(m):
    p = m.group(1); kind = 'font/ttf' if p.endswith('ttf') else 'image/jpeg' if p.endswith('jpg') else 'image/png'
    return m.group(0).replace(p, f'data:{kind};base64,' + base64.b64encode(open(p, 'rb').read()).decode())
def inline(s): return re.sub(r'url\((?!data)([^)]+)\)', uri, re.sub(r'src=(?!data)([^\s>"]+\.png)', uri, s))
def window(pc):
    W, H = (1220, 745) if pc else (844, 390); z = 1.4 if pc else 1
    h = gen.shop().replace('<img class=a src=%s' % gen.PK('bag'), '<img id=bag class=a src=%s' % gen.PK('bag'), 1)
    return W, H, f'<div class=a style="left:0;top:0;width:844px;height:390px;transform-origin:0 0;transform:translate({(W-844*z)/2}px,{(H-390*z)/2}px) scale({z})">{h}</div>'
def world(pc): return '../gui_22dec/ironhouse/%s.jpg' % ('walk' if pc else 'walkph')

def html():
    out = gen.CSS.replace('</style>', '''
body{background:#0a0b0e;overflow:auto;padding:14px;min-height:100vh}.s{position:relative;overflow:hidden;border-radius:14px;margin:0 auto 10px;touch-action:none;cursor:default}
.w{position:absolute;inset:-20px;background-size:cover;transition:filter .2s}.on .w{filter:blur(8px) brightness(.4) saturate(.85)}.p{position:absolute;inset:0}.t{will-change:transform;position:absolute;inset:0;transform-origin:50% 50%}
h2{font-size:17px;text-align:center;margin:6px 0 8px;font-weight:900}button{font:900 17px M;color:#fff;background:#16a957;border:0;border-radius:10px;padding:12px 22px;display:block;margin:0 auto 26px;cursor:pointer}</style>''')
    out = '<title>GYM ARC: Shop in 3D</title><meta name=viewport content="width=device-width">' + out
    for pc in (1, 0):
        W, H, w = window(pc)
        out += f'<h2>{"PC: move the mouse over it" if pc else "Phone: tap the left or the right side"}</h2><div style="width:{W}px;max-width:100%;margin:0 auto"><div class="s on" data-pc={pc} data-w={W} data-h={H} style="width:{W}px;height:{H}px;transform-origin:0 0"><div class=w style="background-image:url({world(pc)});background-position:{"center" if pc else "top"}"></div><div class=p><div class=t>{w}</div></div></div></div><button>Close and open</button>'
    out += '''<script>
const D2R=Math.PI/180,OPEN=.6,CLOSE=.24,FROM=.3,EDGE=.98,LEAN=.45,A=Math.tan(35*D2R),still=matchMedia('(prefers-reduced-motion: reduce)').matches;
const pop=t=>{const u=Math.min(Math.max(t,0),1)-1;return FROM+(1-FROM)*(1+2.70158*u**3+1.70158*u*u)};
function push(yaw,pitch,ax,size){let p=0;const e=EDGE*Math.min(size,1);for(const x of[-e,e])for(const y of[-e,e]){const Y=y*A,z0=Y*Math.sin(pitch),X=x*ax*Math.cos(yaw)-z0*Math.sin(yaw),z=x*ax*Math.sin(yaw)+z0*Math.cos(yaw);
 const need=Math.max(Math.abs(X)/ax,Math.abs(Y*Math.cos(pitch))/A)/EDGE;p=Math.max(p,need-1-z)}return p}
document.querySelectorAll('.s').forEach(s=>{const pc=+s.dataset.pc,W=+s.dataset.w,H=+s.dataset.h,t=s.querySelector('.t'),bag=s.querySelector('#bag'),d=H/2/A,ax=A*W/H,most=pc?[10,7]:[4,3];
 s.querySelector('.p').style.perspective=d+'px';let mouse=null,touch=null,now=[0,0],began=performance.now(),ended=0,last=began;
 const fit=()=>{const k=Math.min(1,s.parentNode.clientWidth/W);s.style.transform='scale('+k+')';s.style.marginBottom=(k-1)*H+10+'px'};fit();addEventListener('resize',fit);
 const at=e=>{const r=s.getBoundingClientRect();return[(e.clientX-r.left)/r.width*2-1,(e.clientY-r.top)/r.height*2-1]};
 s.onpointermove=e=>{if(pc)mouse=at(e);else if(touch&&Math.hypot(e.clientX-touch.x,e.clientY-touch.y)>10)touch=null};s.onpointerleave=()=>mouse=null;s.onpointerdown=e=>{if(!pc)touch={v:at(e),t:performance.now(),x:e.clientX,y:e.clientY};else mouse=at(e)};
 s.parentNode.nextElementSibling.onclick=()=>{if(!ended){ended=performance.now();s.classList.remove('on')}};
 function step(n){const dt=Math.min((n-last)/1000,.1);last=n;let q=(n-began)/1000/OPEN,out=ended?(n-ended)/1000/CLOSE:0;
  if(out>=3){ended=0;out=0;began=n;q=0;now=[0,0];s.classList.add('on')}
  t.style.visibility=out>=1?'hidden':'';out=Math.min(out,1);
  let want=[0,0];if(q>=1&&!ended){if(pc&&mouse)want=mouse;if(!pc&&touch&&n-touch.t<LEAN*1000)want=touch.v}
  now=now.map((v,i)=>v+(want[i]-v)*(1-Math.exp(-dt*7)));
  const swing=pc?0:4*(1-Math.min(q/1.6,1))**2,yaw=(now[0]*most[0]+swing)*D2R,pitch=now[1]*most[1]*D2R,size=pop(q)*(1-out*out*.7);
  if(still){t.style.transform='';return requestAnimationFrame(step)}
  t.style.transform=`translateZ(${-push(yaw,pitch,ax,size)*d}px) rotateY(${yaw}rad) rotateX(${-pitch}rad) scale(${size})`;
  bag.style.rotate=(q<1?-90*(1-Math.min(q*1.2,1))**2:Math.sin((q-1)*1.1)*5)+'deg';requestAnimationFrame(step)}
 requestAnimationFrame(step)});
</script>'''
    open(HERE + '/SHOP 3D TILT.html', 'w', encoding='utf-8').write('<!doctype html>' + inline(out).replace('<!doctype html>', '', 1))

def mp4():
    import cv2, numpy as np
    from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance
    tmp = tempfile.mkdtemp().replace('\\', '/'); FPS = 30
    def shot(name, body, W, H, z):
        f = f'{D}/_{name}.html'
        open(f, 'w', encoding='utf-8').write(gen.CSS.replace('background:#0a0b0e', '') + f'<body style="width:{W}px;height:{H}px">{body}')
        subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--allow-file-access-from-files', '--default-background-color=00000000', f'--force-device-scale-factor={z}', f'--window-size={W},{H}', f'--screenshot={tmp}/{name}.png', f'--user-data-dir={tmp}/{name}', f'file:///{f}'], capture_output=True, timeout=90)
        os.remove(f); return np.array(Image.open(f'{tmp}/{name}.png').convert('RGBA')).astype(np.float32)
    pop = lambda t: FROM + (1 - FROM) * (1 + 2.70158 * (min(max(t, 0), 1) - 1) ** 3 + 1.70158 * (min(max(t, 0), 1) - 1) ** 2)
    A = math.tan(math.radians(35))
    def corners(yaw, pitch, ax, size):
        def at(x, y):
            Y = y * A; z0 = Y * math.sin(pitch)
            return x * ax * math.cos(yaw) - z0 * math.sin(yaw), Y * math.cos(pitch), x * ax * math.sin(yaw) + z0 * math.cos(yaw)
        e = EDGE * min(size, 1); p = 0
        for x in (-e, e):
            for y in (-e, e): X, Y, z = at(x, y); p = max(p, max(abs(X) / ax, abs(Y) / A) / EDGE - 1 - z)
        r = []
        for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1)): X, Y, z = at(x * size, y * size); r.append((X / (1 + p + z) / ax, Y / (1 + p + z) / A))
        return r
    ff = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', '1280x780', '-r', str(FPS), '-i', '-', '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-crf', '19', '-movflags', '+faststart', HERE + '/SHOP 3D TILT.mp4'], stdin=subprocess.PIPE)
    F = ImageFont.truetype(D + '/../gui_22dec/ironhouse/Montserrat-Black.ttf', 21)
    stills = {}
    for pc in (1, 0):
        W, H, w = window(pc); z = 1 if pc else 1.5
        nobag = w.replace('<img id=bag class=a', '<img id=bag class=a hidden')
        win = shot('win%d' % pc, nobag, W, H, 2)
        hide = '<style>.a:not(:has(#bag)):not(#bag),.c{visibility:hidden!important}#bag{visibility:visible!important}</style>'
        bag = shot('bag%d' % pc, hide + w, W, H, 2)
        ys, xs = np.where(bag[..., 3] > 8); mid = (float(xs.min() + xs.max()) / 2, float(ys.min() + ys.max()) / 2)
        cw, ch = round(W * z), round(H * z)
        bg = Image.open(D + '/' + world(pc)).convert('RGB'); k = max(cw / bg.width, ch / bg.height); bg = bg.resize((math.ceil(bg.width * k), math.ceil(bg.height * k)))
        x0 = (bg.width - cw) // 2; y0 = (bg.height - ch) // 2 if pc else 0; bg = bg.crop((x0, y0, x0 + cw, y0 + ch))
        dark = np.array(ImageEnhance.Brightness(bg.filter(ImageFilter.GaussianBlur(9 * z))).enhance(.4)).astype(np.float32); bg = np.array(bg).astype(np.float32)
        # time -> where the mouse or the finger is
        if pc: secs = 10; path = [(0, 0, 0), (1.2, 0, 0), (2.4, .9, -.7), (3.6, .9, .7), (4.8, -.9, .7), (6, -.9, -.7), (7.4, .3, .1), (8.4, 0, 0), (10, 0, 0)]; shut, again = 8.4, 9.0
        else: secs = 8.6; taps = [(2.0, .85, -.2), (3.4, -.85, .3), (4.8, .8, .75)]; shut, again = 6.4, 7.0
        now = [0, 0]
        for i in range(int(secs * FPS)):
            s = i / FPS; began = again if s >= again else .3
            q = (s - began) / OPEN; out = (s - shut) / CLOSE if shut <= s < again else 0
            hand = None; want = (0, 0)
            if pc:
                for a, b in zip(path, path[1:]):
                    if a[0] <= s <= b[0]: u = (s - a[0]) / (b[0] - a[0]); u = u * u * (3 - 2 * u); hand = (a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u)
                if q >= 1 and out == 0: want = hand
            else:
                for t0, x, y in taps:
                    if t0 <= s < t0 + LEAN: hand = (x, y); want = hand
            now = [v + (want[j] - v) * (1 - math.exp(-7 / FPS)) for j, v in enumerate(now)]
            m = (10, 7) if pc else (4, 3)
            swing = 0 if pc else 4 * (1 - min(max(q, 0) / 1.6, 1)) ** 2
            size = pop(q) * (1 - min(out, 1) ** 2 * .7)
            shown = q >= 0 and out < 1
            f = min(max(q * 3, 0), 1) * (1 - min(out, 1)) if s >= .3 else 0
            im = bg * (1 - f) + dark * f
            if shown:
                r = corners(math.radians(now[0] * m[0] + swing), math.radians(now[1] * m[1]), A * W / H, size)
                dst = np.float32([((x + 1) / 2 * cw, (y + 1) / 2 * ch) for x, y in r]); src = np.float32([(0, 0), (2 * W, 0), (2 * W, 2 * H), (0, 2 * H)])
                M = cv2.getPerspectiveTransform(src, dst)
                turn = -90 * (1 - min(q * 1.2, 1)) ** 2 if q < 1 else math.sin((q - 1) * 1.1) * 5
                R = np.vstack([cv2.getRotationMatrix2D(mid, -turn, 1), [0, 0, 1]])
                for tex, MM in ((win, M), (bag, M @ R)):
                    pre = tex.copy(); pre[..., :3] *= pre[..., 3:] / 255
                    # (twice as big, then halved: clean edges)
                    big = cv2.warpPerspective(pre, np.diag([2., 2., 1.]) @ MM, (cw * 2, ch * 2), flags=cv2.INTER_LINEAR); lay = cv2.resize(big, (cw, ch), interpolation=cv2.INTER_AREA)
                    fade = min(q * OPEN / .2, 1) if out == 0 else 1 - out
                    im = im * (1 - lay[..., 3:] / 255 * fade) + lay[..., :3] * fade
            P = Image.fromarray(im.clip(0, 255).astype(np.uint8)); d = ImageDraw.Draw(P, 'RGBA')
            if hand and pc:
                x, y = (hand[0] + 1) / 2 * cw, (hand[1] + 1) / 2 * ch; d.polygon([(x, y), (x, y + 24), (x + 6, y + 18), (x + 17, y + 17)], fill='white', outline='black')
            elif hand: x, y = (hand[0] + 1) / 2 * cw, (hand[1] + 1) / 2 * ch; d.ellipse([x - 26, y - 26, x + 26, y + 26], fill=(255, 255, 255, 120), outline='white', width=3)
            C = Image.new('RGB', (1280, 780), '#0a0b0e'); C.paste(P, ((1280 - cw) // 2, 34 + (745 - ch) // 2)); d = ImageDraw.Draw(C)
            d.text((640, 17), 'PC: it turns with the mouse' if pc else 'Phone: it leans to your finger, then goes flat', font=F, fill='white', anchor='mm')
            d.text((1270, 17), 'drawing, not the game yet', font=F.font_variant(size=12), fill='#9aa3b5', anchor='rm')
            ff.stdin.write(C.tobytes())
            for n, at in (('pc_open', .42), ('pc_corner', 2.4), ('pc_corner2', 4.8)) if pc else (('ph_open', .5), ('ph_tap', 2.43), ('ph_flat', 3.3)):
                if i == round(at * FPS): stills[n] = C
    ff.stdin.close(); ff.wait()
    S = Image.new('RGB', (1280, 1170), '#0a0b0e')
    for i, im in enumerate(stills.values()): S.paste(im.resize((640, 390)), (i % 2 * 640, i // 2 * 390))
    S.save(HERE + '/tilt_stills.jpg', quality=88)
what = sys.argv[1:] or ['html', 'mp4']
if 'html' in what: html()
if 'mp4' in what: mp4()
