"""Which picture is better, old or new? Blind, in both orders (26 Dec 2026). For every game; the workflow around it: Brain/Skills/reach-the-reference/SKILL.md
Why pairs: marks out of 10 drift from judge to judge, a choice between two pictures does not (GenArena: 0.86 against 0.36 agreement with people).
  python pair_judge.py make <out folder> <old.jpg> <new.jpg> [--ref real.jpg] [--zoom x,y,w,h ...]     (zoom: parts of the picture, 0 to 1)
      -> <out>/page_1.jpg and page_2.jpg (reference on top, A left, B right; page 2 has them the other way round) + the question.
         The key lies in <out>_key.json, outside the folder: never give it or this command's output to a judge.
  python pair_judge.py read <out folder> <answer on page 1: A or B> <answer on page 2: A or B>     -> NEW WINS, OLD WINS or TIE
Two FRESH judges, one page each: a judge who saw page 1 knows page 2."""
import json, random, sys
from PIL import Image, ImageDraw, ImageFont, ImageOps

QUESTION = {True: 'Open the page. On top is the REFERENCE, below are two pictures of a game, A and B; under them the same enlarged pieces of each.\n'
    'Which one is closer to the reference, A or B? You must choose. Then write at most seven faults of the one you chose, worst first, one line each:\n'
    'where | what is wrong (name the thing, not "looks cheap") | the reference has / the game has | must be fixed or can wait.\n'
    'Then three things in it that must stay as they are. Judge only what you see. You are not told which is newer.',
    False: 'Open the page: two pictures of the same place in a game, A and B; under them the same enlarged pieces of each.\n'
    'Which one looks better and more finished to a player, A or B? You must choose. Then at most seven faults of the one you chose, worst first, one line each:\n'
    'where | what is wrong (name the thing) | must be fixed or can wait. Then three things in it that must stay. You are not told which is newer.'}
W, PAD = 1000, 14

def font(n):
    for f in ('arialbd.ttf', 'DejaVuSans-Bold.ttf'):
        try: return ImageFont.truetype(f, n)
        except OSError: pass
    return ImageFont.load_default()
def fit(im, w): return im.resize((w, max(1, round(im.height * w / im.width))), Image.LANCZOS)
def page(ref, a, b, zooms, out):
    rows = []
    if ref: r = fit(ref, min(W + PAD // 2, ref.width * 2)); rows.append([('REFERENCE', r)])
    rows.append([('A', fit(a, W)), ('B', fit(b, W))])
    for x, y, w, h in zooms:
        cut = lambda im: im.crop((int(x * im.width), int(y * im.height), int((x + w) * im.width), int((y + h) * im.height)))
        rows.append([('A, enlarged', fit(cut(a), W)), ('B, enlarged', fit(cut(b), W))])
    f = font(30); H = sum(max(i.height for _, i in r) + 44 + PAD for r in rows) + PAD
    c = Image.new('RGB', (2 * W + 3 * PAD, H), (128, 128, 128)); d = ImageDraw.Draw(c); y = PAD
    for r in rows:
        x = PAD if len(r) == 2 else (c.width - r[0][1].width) // 2
        for name, im in r: d.text((x, y), name, fill=(255, 255, 255), font=f); c.paste(im, (x, y + 40)); x += im.width + PAD
        y += max(i.height for _, i in r) + 44 + PAD
    c.save(out, quality=90)

def make(args):
    import os
    zooms, ref, rest = [], None, []
    while args:
        a = args.pop(0)
        if a == '--ref': ref = args.pop(0)
        elif a == '--zoom':
            while args and args[0].count(',') == 3: zooms.append([float(v) for v in args.pop(0).split(',')])
        else: rest.append(a)
    out, old, new = rest; out = out.rstrip('/\\'); os.makedirs(out, exist_ok=True)
    op = lambda p: ImageOps.exif_transpose(Image.open(p)).convert('RGB') if p else None
    o, n, r = op(old), op(new), op(ref)
    if abs(o.width / o.height - n.width / n.height) > 0.03: sys.exit('old and new do not have the same shape: take both from the same camera, window size and hour')
    first = random.choice(['old', 'new']); pic = {'old': o, 'new': n}; other = {'old': 'new', 'new': 'old'}[first]
    page(r, pic[first], pic[other], zooms, out + '/page_1.jpg'); page(r, pic[other], pic[first], zooms, out + '/page_2.jpg')
    json.dump({'page_1': {'A': first, 'B': other}, 'page_2': {'A': other, 'B': first}}, open(out + '_key.json', 'w'))
    print('pages are in', out, '\n\nQUESTION for each judge (one page each):\n' + QUESTION[bool(ref)])
def read(out, one, two):
    k = json.load(open(out.rstrip('/\\') + '_key.json')); a, b = k['page_1'][one.upper()], k['page_2'][two.upper()]
    print('NEW WINS' if a == b == 'new' else 'OLD WINS: go back to the old one, change the idea' if a == b else 'TIE: the judges only like one side of the page. Measure it, or ask the owner')
if __name__ == '__main__':
    if len(sys.argv) > 4 and sys.argv[1] == 'make': make(sys.argv[2:])
    elif len(sys.argv) == 5 and sys.argv[1] == 'read': read(*sys.argv[2:])
    else: print(__doc__)
