"""GYM ARC game-page video v2: zoomed shots, push-ins, punch zooms, kinetic captions, flashes.
Video only (audio is mixed by make_audio.py and muxed at the end).
Usage: python render_v2.py RAW.mkv OUT_video.mp4
"""
import sys, json, subprocess, math
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont

RAW, OUT = sys.argv[1], sys.argv[2]
import os
HERE = os.path.dirname(os.path.abspath(__file__))
W, H, FPS = 1920, 1080, 30
FONT = "C:/Windows/Fonts/seguibli.ttf"  # Segoe UI Black Italic (close to the game's UI font)

# Colour grade (owner 6 Dec: "the coloring looks wrong and too plain"): the raw footage has a muddy orange cast,
# flat contrast and blown highlights. Cool the white balance first, S-curve with a highlight roll-off, then
# vibrance (lifts the dull colours more than the already-loud ones), a soft vignette and light sharpening.
# Applied to the gameplay only, before the captions, so caption colours stay pure.
GRADE = ("format=rgb24,"  # must run in packed RGB: on the yuv/gbrp path the same filters crush blacks and go neon
         "colortemperature=temperature=8200:mix=0.85,"
         "curves=all='0/0.01 0.2/0.14 0.5/0.53 0.85/0.88 1/0.93',"
         "vibrance=intensity=0.55:rbal=0.8:bbal=1.2,eq=contrast=1.08:saturation=1.1,"
         "vignette=PI/4.5,unsharp=5:5:0.9")

shots = json.load(open(sys.argv[3] if len(sys.argv) > 3 else HERE + "/shots_v2.json"))

def ease(t):  # smoothstep
    t = max(0.0, min(1.0, t)); return t * t * (3 - 2 * t)

_cap_cache = {}
def caption_img(text, color, size):
    key = (text, color, size)
    if key in _cap_cache: return _cap_cache[key]
    f = ImageFont.truetype(FONT, size)
    pad = size // 2
    bb = f.getbbox(text, stroke_width=size // 9)
    im = Image.new("RGBA", (bb[2] - bb[0] + pad * 2, bb[3] - bb[1] + pad * 2), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # soft shadow
    sh = Image.new("RGBA", im.size, (0, 0, 0, 0)); ds = ImageDraw.Draw(sh)
    ds.text((pad - bb[0] + size // 14, pad - bb[1] + size // 10), text, font=f, fill=(0, 0, 0, 160),
            stroke_width=size // 9, stroke_fill=(0, 0, 0, 160))
    from PIL import ImageFilter; sh = sh.filter(ImageFilter.GaussianBlur(size // 18))
    im.alpha_composite(sh)
    d.text((pad - bb[0], pad - bb[1]), text, font=f, fill=color, stroke_width=size // 9, stroke_fill=(10, 10, 14, 255))
    arr = np.array(im)
    _cap_cache[key] = arr
    return arr

def paste_rgba(dst, src, cx, cy, scale, alpha):
    if scale <= 0.01 or alpha <= 0.01: return
    h, w = src.shape[:2]
    nw, nh = max(1, int(w * scale)), max(1, int(h * scale))
    s = cv2.resize(src, (nw, nh), interpolation=cv2.INTER_LINEAR if scale > 1 else cv2.INTER_AREA)
    x0, y0 = int(cx - nw / 2), int(cy - nh / 2)
    xa, ya, xb, yb = max(0, x0), max(0, y0), min(W, x0 + nw), min(H, y0 + nh)
    if xa >= xb or ya >= yb: return
    sub = s[ya - y0:yb - y0, xa - x0:xb - x0].astype(np.float32)
    a = sub[:, :, 3:4] / 255.0 * alpha
    roi = dst[ya:yb, xa:xb].astype(np.float32)
    dst[ya:yb, xa:xb] = (roi * (1 - a) + sub[:, :, :3] * a).astype(np.uint8)

def pop_scale(t):  # 0..: overshoot pop in 0.22 s
    if t < 0: return 0
    if t < 0.12: return 0.55 + (1.15 - 0.55) * (t / 0.12)
    if t < 0.22: return 1.15 - 0.15 * ((t - 0.12) / 0.10)
    return 1.0

enc = subprocess.Popen(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-f", "rawvideo", "-pix_fmt", "bgr24",
                        "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-c:v", "libx264", "-preset", "slow", "-crf", "16",
                        "-pix_fmt", "yuv420p", OUT], stdin=subprocess.PIPE)
gframe = 0
for sh in shots:
    n = round(sh["len"] * FPS)
    src_len = sh["len"] * sh.get("speed", 1.0)
    dec = subprocess.Popen(["ffmpeg", "-hide_banner", "-loglevel", "error", "-ss", str(sh["src"]), "-t", str(src_len + 0.2),
                            "-i", sh.get("raw", RAW), "-vf", (f"crop={sh['crop'][2]}:{sh['crop'][3]}:{sh['crop'][0]}:{sh['crop'][1]},scale={W}:{H}:flags=lanczos," if sh.get("crop") else "") + f"setpts=PTS/{sh.get('speed',1.0)},fps={FPS},{sh.get('grade', GRADE)}", "-f", "rawvideo",
                            "-pix_fmt", "bgr24", "-"], stdout=subprocess.PIPE)
    cx, cy = sh["cx"], sh["cy"]
    z0, z1 = sh["z0"], sh["z1"]
    last = None
    for i in range(n):
        buf = dec.stdout.read(W * H * 3)
        if len(buf) < W * H * 3:
            fr = last
        else:
            fr = np.frombuffer(buf, np.uint8).reshape(H, W, 3); last = fr
        t = i / FPS
        z = z0 + (z1 - z0) * ease(i / max(1, n - 1))
        # punch zoom + shake on hits
        shake_x = shake_y = 0.0; flash = 0.0
        for hit in sh.get("hits", []):
            dt = t - hit["t"]
            if 0 <= dt < 0.35:
                k = math.exp(-dt / 0.09)
                z += hit.get("punch", 0.08) * k
                amp = hit.get("shake", 0) * k
                shake_x += amp * math.sin(dt * 90); shake_y += amp * math.cos(dt * 77)
            if 0 <= dt < 0.16 and hit.get("flash"):
                flash = max(flash, hit["flash"] * (1 - dt / 0.16))
        cw, ch = W / z, H / z
        x0 = min(max(cx - cw / 2 + shake_x, 0), W - cw); y0 = min(max(cy - ch / 2 + shake_y, 0), H - ch)
        M = np.float32([[z, 0, -x0 * z], [0, z, -y0 * z]])
        out = cv2.warpAffine(fr, M, (W, H), flags=cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)
        # whip blur on the first 3 frames of a shot (not the first shot)
        if gframe > 0 and i < 3:
            k = [31, 17, 7][i]
            out = cv2.blur(out, (k, 1))
        if flash > 0:
            col = np.array(sh.get("flash_col", [255, 255, 255])[::-1], np.float32)
            out = (out.astype(np.float32) * (1 - flash) + col * flash).astype(np.uint8)
        for c in sh.get("caps", []):
            dt = t - c["t"]
            if dt < 0 or dt > c["dur"]: continue
            fade = 1.0 if dt < c["dur"] - 0.12 else max(0, (c["dur"] - dt) / 0.12)
            col = tuple(c.get("col", [255, 255, 255])) + (255,)
            img = caption_img(c["text"], col, c.get("size", 96))
            paste_rgba(out, img[:, :, [2, 1, 0, 3]], W / 2, c.get("y", 880), 1.0 if c.get("nopop") else pop_scale(dt), fade)
        enc.stdin.write(out.tobytes())
        gframe += 1
    dec.stdout.close(); dec.wait()
enc.stdin.close(); enc.wait()
print("frames", gframe, "seconds", gframe / FPS)
