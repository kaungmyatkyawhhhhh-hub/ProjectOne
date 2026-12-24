# The bought VFX pack: five bursts in v4894, auras wait for the owner's yes (25 Dec 2026)

Saved as **v4894, not published**, on top of v4890. FreshPlayer still ON.

| Moment | Burst | Phone A06 | PC |
|---|---|---|---|
| 25+ coins at once, off a machine | MoneyCollect | once | once |
| Muscle level, stamina or lifter rank up (30 s apart) | Upgrade | once | once |
| Present, gift, day reward | Collect (waits up to 8 s for a window to close) | once | once |
| New PR, after the tutorial | ElectricShock | once | once |
| Growth Spurt | Rebirth, on top of the old burst | not run | once |

- Quiet when they should be: +10 coins, a second level within 30 s, a PR in the tutorial.
- Nothing left behind; all pictures loaded; no script errors on the phone run. The PC run had three errors, all from incomplete test messages.
- Not tested: a rep on a real machine, a real claim tapped in a window, a real purchase, a second player's Growth Spurt, Reduced Motion.
- A real coin purchase of 25+ coins also gives MoneyCollect, because it goes by the size of the gain.

## Weight (A06 size, graphics 1, low end; PC busy, so noisy)
Plain 37.2 and 32.6 ms; six bodies bursting 34.8 and 36.8 ms. Draw calls about 562 and 571. No difference beyond the noise. Not a real phone.

## Auras: NOT in the place
![[auras_now_beside_new.jpg]]
Code: `Art/VFX/pack/PackAura.luau`. To install after the yes: the module, one branch in AuraClient, then a Play with frame time.
Six auras in an empty test room (their own rate, not low end): 101 draw calls today, 125 with the layers.
`AuraService` 1346486111 and `Config.Auras` 2671884770: the same marks as before.

Undo the bursts: disable `StarterPlayerScripts.PackBurstClient` and delete the two PackBursts lines in GrowthFX.
Code: `Art/VFX/pack/` (PackBursts, PackBurstClient, signals_check).
