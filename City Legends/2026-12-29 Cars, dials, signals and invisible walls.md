# 29 Dec 2026: cars, dials, traffic lights, invisible walls

Owner's list of the day (his words are in the session). What was wrong, what it is now, how it was checked.

| Owner said | Cause | Now | Checked |
|---|---|---|---|
| "like 2 speedometers and gauges, overlaps and flickers" | Our live dials floated only 2 to 4 mm before the model's printed ones. 35,000 studs from the map's middle Roblox can't tell that apart, so they swapped while driving. | Always 11 mm (`FLOAT` in CarSkin, +9 mm in OwnDials). Never under 1 cm. | Play: Gallardo, SVJ, BRZ, Bentayga, CLA one clean set |
| (same) white glowing dials | At low quality there are no shadows: the noon sun shines through the roof onto white dials. | New `client/CabinShade.lua`: with shadows off the inside of your car is drawn darker by day. Dials 85% their own light. | Play, same spot before and after |
| "invisible thing between sule pagoda and the city hall" | Buildings carry big see-through blocks; City Hall's was one 357 x 255 box over the ring road. | `tools/yangon/CutInvisible29.luau` cuts the 4-stud squares over roads out of every such block (26 blocks). | A car-sized box on every lane of the city, 1.17 million spots: 0 invisible walls left on a road. Drove the ring. |
| "tire screech in the middle of launch control" | The held car counted as slipping. | Silent while held, cries after the release. | Logged: 0 frames while held, first cry at release |
| "turbo tuning blowoff making it loud" | | Blow-off x 0.4, added turbo whistle x 0.65; R35 exhaust x 1.35 | not heard by a person yet |
| "flames while revving too" | Flames only came on a lift or a shift. | Flame Tune: also in neutral, with the clutch in and while launch control holds. | One bang every 0.8 s while held |
| "revert the tuning" | | Workshop: BACK TO STOCK / PUT PARTS BACK, both free | Server: off, back, back again refused. The button itself not looked at yet |
| "multiple traffic lights, old and new" | 28 old kit poles; new ones doubled where two stop lines lie close | Old ones out of the data, one pole per way | 28 found and cut; junctions not looked at yet |

**Lessons**
- Two faces on a car need 1 cm between them, not 3 mm, as long as the city lies far from the middle of the map.
- Studio on this PC runs in low quality by itself (memory). Look at a car both with and without shadows before calling the inside good.
- A sound or light counter in low quality misses lamps that are switched off there: count the sound instead.
- Fresh cars show holes for some seconds (parts still loading): wait and look again before calling it a bug.

**Seen, not fixed yet:** Sule's shop ring (flat yellow boards, grass under the shutters); R34 boot lamp a little sunk with a black corner under it; CLA gaps round the dial hood (with the wheel job); MTower wall over a lane at (27047,49,27969); a flagpole on a lane at the Meliá forecourt.

**Undo:** version 3261 is the place before all of this.
