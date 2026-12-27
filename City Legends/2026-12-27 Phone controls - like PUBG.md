# Phone controls on foot, like PUBG Mobile (27 Dec 2026)

Owner: "for mobile controls i think people are compatible with pubg controls since most of the mobile players play pubg or mobile legends". We take only where things sit and how they react. Pictures, words and look are ours (PackKit; the round map's ring).

**Status: built and tested without Studio. Not yet played, not yet seen by the owner.** Files: `client/UI.lua` (buildFoot, UI.round), `Sprint.lua`, `Punch.lua`, `GunsClient.lua`, `GunBar.lua`. Test: `python tools/round/test_touch.py` (12 s; `--prove` plants 6 faults, `--pics folder` draws every state).

## Measured (middle of the thing, % of the screen's width / height)
| | PUBG default | Mobile Legends | ours, Samsung A51 |
|---|---|---|---|
| Stick | 16 / 75 | 24 / 73 | Roblox's own: 11 / 86, then wherever the thumb comes down |
| Run lock | 16 / 28 | none | 11 / 61, over the thumb |
| Main button | 87 / 74 (16% of the height wide) | 87 / 76 (32%) | 86 / 80 (21%) |
| Jump | 97 / 68 | none | 95 / 76 |
| Reload | 81 / 94 | none | 78 / 92 |
| Get in | 74 / 54 | none | 77 / 71 |
| Weapon bar | 39 to 61, bottom | none | 38 to 65, bottom |

Ours sits a little lower because the goal and the gift row stand under the map.
Sources, measured on the pictures: [PUBG layout 1](https://play-lh.googleusercontent.com/bIAyd4fZ4HAt82-ctlrxc4-SLNpi3gT6c1BoLThk8yaSRonfmvfgrHavE4P0xLdifapjv3CIQxM=w3840-h2160), [PUBG tutorial](https://mmos.com/wp-content/gallery/pubg-mobile/pubg-mobile-tutorial-controls.jpg), [PUBG vehicle settings](https://img.gurugamer.com/resize/740x-/2020/06/23/pubg-mobile-vehicle-settings-63ca.jpg), [PUBG car](https://cdn-www.bluestacks.com/bs-images/PUBGM_Vehicles_Guide_EN_8.jpg), [Mobile Legends](https://pic.bittopup.com/apiUpload/1180549ae9c5db15827291afcf824b2e.jpg). Roblox: its PlayerModule on this PC (Dec 2026) and the docs page on cross-platform design.

## Our numbers (drawing px on a 390 high phone, from the safe corner bottom right to the middle)
- Main button 118, 78, size 80 (`UI.MAIN`): PUNCH, FIRE, ZAP, CUFF. A drag that starts on it turns the camera.
- JUMP 41, 95, size 62: Roblox's own button, moved and dressed; Roblox puts it back now and then, we follow.
- RELOAD 189, 31, size 50. GET IN / RIDE / GET OUT (as a passenger) 196, 112, size 62.
- Weapon bar: bottom middle, slots 56 x 47, gap 4, 8 over the edge.
- Run: 52 from where the thumb came down (back to a walk at 40), in every direction. The lock is 74 to 100 straight up, never on the money or the level. It lets go for: the stick, a car, a menu, the stun gun, handcuffs, a hand game, a lock card, a new body.

## In the car (nothing changed)
PUBG's default is the other way round from what we thought: **forward and back LEFT, steering RIGHT**, with a box "Swap left and right controls". Ours (steering left, GAS and BRAKE right) is PUBG with that box ticked. PUBG also has a horn, and get out at the right edge; ours is at the bottom middle. Idea: the same swap in our Settings.

## Open
1. **RELOAD stays hidden until the server knows it** (it counts the bullets; a button on the phone alone would make shots fail). For `server/Guns.lua`, tried on a copy (7 checks good, the 56 old ones too). In `Guns.init`: `workspace:SetAttribute("GunReload", true)`. Before `calls.away`:
```lua
calls.reload = function(player, id)
	local s = stateOf(player)
	local gun = G.Guns[s.id]
	local t = os.clock()
	if id ~= s.id or not s.tool or gun.cuffs or gun.stun or t < (s.ready[id] or 0) or (s.ammo[id] or gun.mag) >= gun.mag then
		return false
	end
	s.ammo[id] = gun.mag
	s.ready[id] = t + gun.reload - G.Early
	return true
end
```
2. With one gun its tile stays at the bottom middle: without it a phone player could not take the gun out.
3. A drag on FIRE or PUNCH turns 0.0075 rad per px (as FIRE did before). To feel in a Play against Roblox's own drag.
4. On a 667 px phone the prison card touches the Menu tile's red number (1 to 2 px, was so before; `JailClient.lua`).
