---
tags: [gymarc, progress, ui]
---
# The bright menu look is in the game: v4849 (24 Dec 2026, saved, NOT published)

Owner's answer: "with rays". Pictures: `refs_2026-12-24_icon_menus/v4849 PC.jpg` and `v4849 phone.jpg`.

## What is on
- `IconSkin` (bright look, rays and dots) and `IconLive` (your live character on the VIP card). FreshPlayer still ON: onboarding turns it off last.
- The phone's music row fits: coins, EXP, Xmas and the growth card step aside while it is open; it folds after 8 s.
- The four older Christmas pages have the new frame.
- Uploaded: three plain white shapes, nothing else (plate 71849075510664, rays 114309490114961, dots 127825922623714).

## VIP card: the live character stays on
| Test (this PC, phone size, graphics 1) | Result |
|---|---|
| Shop open, live on / off, six rounds each | 59.5 / 59.1 frames a second |
| 60 moving copies at once | 16.7 ms a frame, the same as none |

Frames stop at 60 here, so the 60 copies are the real proof. **Not measured on a real phone.** Without shirt and trousers loaded, the head with the crown shows.

## Found in Play and fixed
1. Phone: Next, station and volume ran off the right edge. The offline test had missed it (it gave the closed layer the right size).
2. Phone: the new frame of the old Christmas window was narrower than its header.
3. A white ring stayed on a tile after a click.
4. Shop scroll bar outside the window; hairlines in Items; old corners behind the new frame; words tight to the edge on small cards.

## Checked
PC (tilted) and iPhone 7 size (666 x 374). Every tab, all 12 cards in More, Use, Put back, Get, New task, Open all, "?", Body, the growth card's buttons, music. Buy buttons: hover only. Invite and the aura roll were not pressed. 0 script errors in the last Play. Doctor "ui" on the phone: 11 FAIL, all judged false by eye (it counts folded music buttons and soft margins).

## Left over (after Christmas)
- The four older Christmas pages still have the old inside: small words on a phone, a nearly empty Rewards page.
- Saturday page says "Sat 12 Dec".
- The Top list covers the first boost label.
- Pass, Trainers, Genes, Crew, Emotes, Settings, Physique and Home still have the old look.
- Once, in an earlier Play, StageBodyClient line 1319 ran out of time while loading (body owner).

## Way back
`IconSkin = false` in `Config/GlowUI` = v4841's look (`IconLive` then does nothing). Whole place: v4841. The music fix has no switch.
