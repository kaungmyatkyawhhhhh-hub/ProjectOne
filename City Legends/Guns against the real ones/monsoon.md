# Monsoon, the short pump gun: against a real one (28 Dec 2026)

Owner: guns so real that nobody on social media knows it is a game. **Our own design:** a short pump gun with a walnut stock and grip in one piece, cut diamonds on the grip, a ribbed walnut pump, a brass bead and four red shells on the left side (as many as it holds). No maker's name, number or sign.

Pictures: `Games/CityLegends/build/guns28/monsoon/compare.jpg` (ours left, real right); earlier rounds `compare_round1.jpg`, `compare_round2.jpg`. **Only its maker has judged it so far. Not in Studio, not uploaded.**

## Photos looked at
- Pump gun with wooden furniture on a block outdoors: from woox (a maker of wooden stocks), through Bing pictures. Both rows; the bottom one is cut from the same photo, so it is soft.

They are other people's photos: only to look at, never in the game or online.

## Ten things that make the photo look real
1. The receiver is an even satin dark grey. The light on it changes slowly from top to bottom.
2. The barrel is shinier than the receiver and carries one long thin light.
3. A clear step and a dark line where wood meets steel.
4. Walnut grain runs along the stock and bends at the grip.
5. Oiled wood shines on its round edges only.
6. The cut diamonds are a little darker, with light on their tips.
7. The rubber pad is matt, with lines, and never shines like the steel.
8. The tube under the barrel is brighter steel, because the pump rubs on it.
9. Pins are bright dots, each with its own shadow.
10. Small dirt sits in the grooves of the pump.

## Built
- **10,176 triangles** (limit 12,000), far version **2,499** (limit 2,500), one 1024 picture set for both.
- Model name `Shotgun`. Hand, off hand and muzzle are where they were. Points in studs: Grip (0.0, 0.0, 0.0), OffHand (0.0, 0.32, -1.353), Muzzle (0.0, 0.653, -1.967), Shell (0.107, 0.627, -0.573).
- `ShotgunBolt`: slides back with the pump along +Z, 0.220 studs. 386 triangles.
- `ShotgunPump`: slides back along +Z, 0.220 studs. 2,458 triangles.
- `ShotgunTrigger`: turns about X, pulled back, 14 degrees. 308 triangles.
- Files: `Games/CityLegends/imports/sync/guns28/`: `monsoon.glb`, `monsoon_far.glb`, `monsoon_color.png`, `monsoon_normal.png`, `monsoon_roughness.png`, `monsoon_metalness.png`, `monsoon_points.json`, `icon_monsoon.png` (weapon bar, 512, see-through).
- Script: `Games/CityLegends/tools/guns/long28/` (`monsoon.py` shape, `mats.py` materials, `job.sh monsoon` makes everything again, `check.sh monsoon` checks it).

## Repairs
- Round 1: a crack along the stock, black gaps at the pad and an angular receiver (new rounded body without open edges); wood was too light.
- Round 2: less grey speckle on the steel; pad, shells and rings got more room so far less can flicker. The cut diamonds were taken out of the roughness picture: the upload check said FAIL, they looked like a printed code there.

## Checks
- 3D gate: triangles, sheet and views PASS; shade "look by eye", looked at. The sheet is made from our own model, not from a drawing made before.
- Upload check: 5 pictures: 4 PASS, 1 LOOK, 0 FAIL. The LOOK is on the metalness picture; seen at eight times the size: the round primer of a shell, not a code.
- Rays from 26 sides: 1 of 67,931 see the inside of a face, 72 hit two faces closer than 0.004 studs (they could flicker). With the parts moved: 1 and 66 of 67,506.

## Limits
- The photo shows a longer gun in daylight; ours lies on a table indoors, so compare the materials, not the outline.
- The gun was photographed on a table, not in a Roblox hand. How it looks in the game's own light is not tested.
