"""python notes.py: writes the three notes in City Legends/Guns against the real ones/ with the numbers of the last run (gun picture facts by hand)."""
import os, re, json
R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..')); V = os.path.join(R, '..', '..', 'City Legends', 'Guns against the real ones')
G = dict(
 padauk=dict(t='Padauk, the rifle', own='a short rifle with a curved magazine, a ribbed cover, a bare steel bolt in an open port, and dark red Burmese padauk wood on the stock, the grip and both hand guards. A small brass lotus sits in the stock.',
  src=['Whole gun on a work bench: a player\'s photo on Reddit (r/airsoft), found through Bing pictures. The reference for the top row.', 'Close-up of the worn receiver, magazine and grip: from Vecteezy, through Bing pictures. The reference for the bottom row.'],
  ten=['Black steel is dark grey and blue-grey, with a wide soft shine on top. Never pure black.', 'Bare metal shows only as thin, broken lines on edges that rub: cover, receiver edge, magazine ribs.', 'Rivets and pins are shinier than the plate around them, each with a small dark ring.', 'The cover is another tone than the receiver, and a dark line runs between them.', 'The wood is dark red-brown with long uneven black lines. No two pieces have the same grain.', 'Wood shine is patchy: glossy where hands go, dull elsewhere.', 'The magazine ribs are pressed, so their edges are round and catch a long thin light.', 'Fine scratches go in many directions, most of them hard to see.', 'Oil and dirt darken every inside corner.', 'The phone itself: little depth of focus up close, some grain, darker picture corners.'],
  rep=['Round 1: wood was too orange and striped (darker, finer rings); metal was lumpy (bumps lowered); grey "wear" on flat faces is gone.', 'Round 2: the magazine was blotchy (thinner, weaker wear); the lever left a ghost on the other side (each side now painted for itself).', 'After that: open spots and parts too close to each other fixed, an O-shaped mark on the gas block taken out, triangles under 12,000.'],
  lim='It is a familiar kind of rifle in outline (curved magazine, wooden guards). The parts and proportions are ours, no sign or number is on it.'),
 monsoon=dict(t='Monsoon, the short pump gun', own='a short pump gun with a walnut stock and grip in one piece, cut diamonds on the grip, a ribbed walnut pump, a brass bead and four red shells on the left side (as many as it holds).',
  src=['Pump gun with wooden furniture on a block outdoors: from woox (a maker of wooden stocks), through Bing pictures. Both rows; the bottom one is cut from the same photo, so it is soft.'],
  ten=['The receiver is an even satin dark grey. The light on it changes slowly from top to bottom.', 'The barrel is shinier than the receiver and carries one long thin light.', 'A clear step and a dark line where wood meets steel.', 'Walnut grain runs along the stock and bends at the grip.', 'Oiled wood shines on its round edges only.', 'The cut diamonds are a little darker, with light on their tips.', 'The rubber pad is matt, with lines, and never shines like the steel.', 'The tube under the barrel is brighter steel, because the pump rubs on it.', 'Pins are bright dots, each with its own shadow.', 'Small dirt sits in the grooves of the pump.'],
  rep=['Round 1: a crack along the stock, black gaps at the pad and an angular receiver (new rounded body without open edges); wood was too light.', 'Round 2: less grey speckle on the steel; pad, shells and rings got more room so far less can flicker. The cut diamonds were taken out of the roughness picture: the upload check said FAIL, they looked like a printed code there.'],
  look='the round primer of a shell',
  lim='The photo shows a longer gun in daylight; ours lies on a table indoors, so compare the materials, not the outline.'),
 cicada=dict(t='Cicada, the sub-machine gun', own='a pressed steel box with long ribs, a round barrel jacket with 24 holes, a wire stock, a ribbed walnut grip, and a straight magazine with look-in holes where brass shows.',
  src=['Old sub-machine gun on a wooden floor: from Birmingham Militaria, a shop for collectors, through Bing pictures. Both rows; the bottom one is cut from the same photo.'],
  ten=['The box is folded from one plate: soft round edges, no sharp corner.', 'Pressed ribs have the same dark colour as the plate, with only a thin light on the crest.', 'The steel is grey-green to grey-blue and a bit uneven.', 'Bare brown-grey metal shows where parts rub for years, not everywhere.', 'The parts have different blacks: box, magazine and stock never match.', 'Holes are dark, with a thin worn ring.', 'The sights stand between two ears that are rubbed at the tips.', 'The wire stock is dark, with one line of light along each rod.', 'Brass shows only as a small warm spot deep in a hole.', 'The shadow under the gun is soft and darkest where it touches the floor.'],
  rep=['Round 1: ribs and stock were solid silver (now dark, worn on the crest only), corners at the end cap had nicks, the guard was angular.', 'Round 2: less grey speckle near the magazine, less brown on the magazine\'s top (seen at a reload; a few stains are left), wood darker.'],
  look='a soft smudge of wear',
  lim='The pressed ribs are like those on some old guns; the layout is our own (magazine in front of the trigger, round jacket, wire stock).'))
for n, g in G.items():
    o = os.path.join(R, 'build', 'guns28', n); J = json.load(open(os.path.join(o, 'points.json'))); log = open(os.path.join(o, 'log.txt'), errors='ignore').read(); tris = sum(p['tris'] for p in J['parts'].values()); far = re.search(r'FAR (\d+)', log).group(1)
    ray = [(int(a), sum(map(int, re.findall(r": \((\d+), \[", b))), sum(map(int, re.findall(r": \((\d+), \[", c)))) for a, b, c in re.findall(r'RAYS (\d+) inside (.*?) flicker (.*)', log)]
    mv = '\n'.join('- `%s`: %s%s. %s triangles.' % (k, p['move'], ', %.3f studs' % p['travel'] if 'travel' in p else ', %d degrees' % p['turn_deg'] if 'turn_deg' in p else '', format(p['tris'], ',')) for k, p in J['parts'].items() if 'move' in p)
    pt = ', '.join('%s %s' % (k, tuple(v)) for k, v in J['points'].items())
    ck = open(os.path.join(o, 'check.txt')).read(); up = re.search(r'\d+ pictures: .*', ck).group(0).strip(); look = ' The LOOK is on the metalness picture; seen at eight times the size: ' + g.get('look', 'NOT LOOKED AT YET') + ', not a code.' if ' 0 LOOK' not in up else ''
    s = f"""# {g['t']}: against a real one (28 Dec 2026)

Owner: guns so real that nobody on social media knows it is a game. **Our own design:** {g['own']} No maker's name, number or sign.

Pictures: `Games/CityLegends/build/guns28/{n}/compare.jpg` (ours left, real right); earlier rounds `compare_round1.jpg`, `compare_round2.jpg`. **Only its maker has judged it so far. Not in Studio, not uploaded.**

## Photos looked at
""" + '\n'.join('- ' + x for x in g['src']) + "\n\nThey are other people's photos: only to look at, never in the game or online.\n\n## Ten things that make the photo look real\n" + '\n'.join(f'{i}. {x}' for i, x in enumerate(g['ten'], 1)) + f"""

## Built
- **{tris:,} triangles** (limit 12,000), far version **{int(far):,}** (limit 2,500), one 1024 picture set for both.
- Model name `{J['model']}`. Hand, off hand and muzzle are where they were. Points in studs: {pt}.
{mv}
- Files: `Games/CityLegends/imports/sync/guns28/`: `{n}.glb`, `{n}_far.glb`, `{n}_color.png`, `{n}_normal.png`, `{n}_roughness.png`, `{n}_metalness.png`, `{n}_points.json`, `icon_{n}.png` (weapon bar, 512, see-through).
- Script: `Games/CityLegends/tools/guns/long28/` (`{n}.py` shape, `mats.py` materials, `job.sh {n}` makes everything again, `check.sh {n}` checks it).

## Repairs
""" + '\n'.join('- ' + x for x in g['rep']) + f"""

## Checks
- 3D gate: triangles, sheet and views PASS; shade "look by eye", looked at. The sheet is made from our own model, not from a drawing made before.
- Upload check: {up}.{look}
- Rays from 26 sides: {ray[0][1]} of {ray[0][0]:,} see the inside of a face, {ray[0][2]} hit two faces closer than 0.004 studs (they could flicker). With the parts moved: {ray[1][1]} and {ray[1][2]} of {ray[1][0]:,}.

## Limits
- {g['lim']}
- The gun was photographed on a table, not in a Roblox hand. How it looks in the game's own light is not tested.
"""
    os.makedirs(V, exist_ok=True); open(os.path.join(V, n + '.md'), 'w', encoding='utf-8', newline='\n').write(s); print(n, tris, far, ray)
