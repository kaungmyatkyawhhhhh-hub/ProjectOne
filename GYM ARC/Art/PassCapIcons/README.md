# Christmas Pass capstone item icons (9 Dec 2026)

Owner ask: Frost Grip and Christmas Crown showed a bicep and a trophy (stat icons). Each now shows the item itself.

| reward | row / lvl | image id | file |
|---|---|---|---|
| FROST GRIP (+10% EXP forever) | free, 40 | rbxassetid://81239316871661 | out/frost_grip.png |
| CHRISTMAS CROWN (+20% EXP forever) | premium, 40 | rbxassetid://102485338284122 | out/christmas_crown.png |

- No in-game model exists for either (they are EXP caps, not wearables), so the art is from **Gemini** (Nano Banana, chat "Frost Grip Icon"). The STYLE ref was `StorePasses/v2/raw/dna_token.jpg`, `coins_l.jpg` and `shakes.jpg` (the art the other pass rewards use).
- The crown is kept Christmas (fur band, holly, ornament tips) so it doesn't read as the VIP crown.
- `cut.py` crops each image to a 512 square with the same soft superellipse fade as `StorePasses/v2/cutout.py`. The glove gets saturation x1.25 (it came back greyer). `check_sheet.png` shows them on the tile colours and at 84 px.
- Uploaded from the owner's ALT account (Studio MCP upload_image, local server) on 9 Dec after the main account was moderated. The first uploads from the main account (124274620747384, 85366464382450) stayed Pending and are not used. Wired in `XmasPassClient` rewardArt (GRIP_IMAGE / CROWN_IMAGE).
- Checked the other pass rewards: Santa Hat, Frost Scarf, Gingerbread, Candy Cane Aura and the 6 boosts all use their own item art (no Icon3D ids), and coins, canes and DNA use their product art. Only the two capstones had the problem.
