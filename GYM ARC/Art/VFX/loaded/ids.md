# LOADED shared art (22 Dec 2026) - see [[VFX direction]]
| Asset | Id | Notes |
|---|---|---|
| tongue (gold) | rbxassetid://136887325094468 | (v2, teardrop; the first one, 105606584693808, is retired) 4x4 one-shot, colours baked: leave Color white, LightEmission 0.15 |
| chalk | rbxassetid://90288362701344 | 4x4 one-shot, LightEmission 0 |
| chip (knurl diamond) | rbxassetid://85326621530302 | white, tint it |
| legend back piece (Model) | 88483926202877 | PlateGold, PlateDark, PlateLit, WreathGold, WreathStem |
| star8 (Model, lifting's) | 74111722297835 | North Star centrepiece; its file also has North Star's own plate arc. Source in northstar/ |
| light A, light B (v2, off the plate's groove) | rbxassetid://74537064602955, rbxassetid://111611155868249 | 10 x 10 studs at scale 1, colours baked |
| light fall (v2, tiles downward) | rbxassetid://115535465048627 | |
| light pool (v2, floor) | rbxassetid://128182171702101 | |
| arc_floor | not made yet | |

Sources: make_sprites.py, make_arc.py (Blender headless). Tests: `lune run test_hero.luau` (34 checks, fake clock, no Studio). install.luau made the first insert (AuraVFX, AuraRollClient, AuraClient); don't run it again, v4624 has later edits to AuraRollClient. Not proven yet: the hero comparison decides.

## Elemental (23 Dec 2026), sources in ../elemental
| Asset | Id |
|---|---|
| elemental back piece, in use (Model, 10 parts, 4,114 triangles) | 84436582094906 |
| elemental back piece, mirrored, unused | 89204110424243 |
| card picture | 76565560243201 |
| light A, light B | 105022238227439, 109253080879901 |
| fall fire, fall ice | 128409772171352, 127491416628606 |
| floor | 114794290861531 |
