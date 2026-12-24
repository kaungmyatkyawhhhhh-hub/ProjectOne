# New looks on 11 auras in v4904 (25 Dec 2026)

Owner's yes to the picture, passed on by the coordinator. Saved as **v4904, not published**, on top of v4902. FreshPlayer still ON.

![[auras_v4904.jpg]]
Top: big and small body (Living Legend; Storm and Golden; Elemental and Forged from behind). Bottom: Galaxy A06 size at graphics 1 (Elemental, Golden).

| Check | Result |
|---|---|
| Every changed aura has its layers, through AuraClient | 11 of 11 on PC and phone (v4902: no layers exist) |
| North Star, Blizzard, Fairy Lights, Candy Cane | 0 layers, unchanged |
| Aura off | nothing left |
| Odds, pity, prices, perks | `AuraService` 1346486111, `Config.Auras` 2671884770, as before |
| Big body beside small | the layers fit both; drawn behind the body, no face covered in the pictures |
| Script errors | none |

## Weight, six auras in view (this PC was busy, so the times are noisy)
| | old | new |
|---|---|---|
| PC, full graphics | 26.2 and 23.1 ms, 486 draws | 33.3 and 21.1 ms, 510 draws |
| Phone size, graphics 1 | 21.8 and 17.8 ms, 568 draws | 21.0 and 16.6 ms, 591 draws |

About 24 more draw calls, same triangles. Not a real phone.

- Found and fixed: MobilePerfClient halves every emitter on phones, so ours were halved twice (a quarter).
- On phones and low graphics you see the layers on your own aura; other players keep today's look there.
- Not tested: a second real player, a real roll, an aura while lifting, Reduced Motion.
- Undo: delete the `elseif PackAura.Has(preset)` branch in AuraClient.

Checks: `Art/VFX/pack/auras_check.luau`, `check.luau`.
