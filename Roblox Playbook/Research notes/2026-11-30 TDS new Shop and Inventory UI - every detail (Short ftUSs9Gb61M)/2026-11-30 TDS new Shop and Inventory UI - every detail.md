# TDS new Shop and Inventory UI: every detail

- Video: https://www.youtube.com/shorts/ftUSs9Gb61M , "The NEW TDS Shop/Inventory UI!" by JustADuckie (34.7K subscribers).
- Posted 24 Feb 2026. 16 s. 3,757 views, 42 likes, 7 comments when watched.
- Watched 30 Nov 2026 with yt-dlp, ffmpeg frames (4 a second, plus 10 a second on each transition) and Whisper.
- Owner, 30 Nov: "look these, check every detail possible". Earlier the same day: "i think trainers menu should look like that and shop too".
- Sound was measured, not heard. Whisper found no speech (music only, a steady level near -25 dB the whole way).
- The game picture is a small band in a vertical Short (608 x 442 px), so sizes below are shares of the screen, not exact pixels.
- Raw files: `C:\Users\kaung\Downloads\ClipsToStudy\short_ftUSs9Gb61M_2026-11-30\`.

## What the video is
One screen recording with no cuts. A caption sits above it the whole time: "New TDS Shop/Inventory UI + the revamped lobby!".

| Time | What happens |
|---|---|
| 0.0 | The inventory is open on Soldier (owned, equipped). Button: UNEQUIP. |
| 0.9 | Click Medic (locked). Yellow border at once. The big model appears 0.4 s later. |
| 2.2 | Click the green "2,000" button. The confirm box comes in. |
| 2.9 | Click Purchase. A spinner turns in the button for about 1 s. |
| 4.0 | The whole UI is gone for about 0.5 s. Only the blurred lobby shows. |
| 4.5 | The UI is back with confetti. Medic is bright now. Button: Equip. |
| 5.0 | Click Skins. The list becomes "Medic Skins". |
| 8.0 | Click the Cyber skin (Rare, locked). Button: CRATE. |
| 10.5 | Click CRATE. The Premium Crate's contents with odds. |
| 11 to 15.8 | Hover and click items; the big model changes each time. Ends on OPEN. |

## The screen, piece by piece
![[01_towers_soldier_equipped.jpg]]

### The world behind
- The lobby is blurred hard. It keeps its colour and brightness: red building, sand, blue sky.
- There is no dark sheet over the whole screen. Only the confirm box dims the screen.
- There is no window. No frame, no title bar, no big panel behind everything.

### Top bar (centre top)
- One small black bar with rounded corners. About 30% of the screen width, 8% of the height.
- Four tiles: Towers, Crates, Items, Cosmetics. Each is a chunky 3D-looking icon with its word across the bottom of the icon, white with a black outline.
- The open tab is in full colour with a light edge. The other tabs are grey and dim.
- A red square with a white X sits at the right end, inside the same bar. That is the only close button.

### Left: the list
- A smoked glass panel: black at about 55 to 60% so the blurred lobby shows through. Rounded corners. No border line. About 52% of the screen width.
- A header row on top, a little darker and a little wider than the panel (its ends stick out):
  - a search field: dark, a magnifier, the words "[ Search ]" in brackets;
  - a small filter button (sliders icon);
  - a "PvE" chip with a small icon;
  - a yellow "Loadouts" button: orange-yellow fill, dark words, a small icon. The one coloured thing in the row.
- Sections: a white bold word ("Starter", "Intermediate") with a thin line running from the word to the right edge.
- A thin white scroll bar on the right edge.
- Cards, 5 in a row, a bit taller than wide (about 4 : 5):
  - a grey gradient face (darker at the top), a thin light border;
  - a white triangle notch in the top-left corner;
  - the character render fills the card and stands in front of the name;
  - the name along the bottom: small, white, black outline;
  - a status badge ON the top-right corner, half outside the card: a green square with a tick (owned), or a red square with a lock (not owned);
  - a locked card is dark: the character is close to a silhouette;
  - the picked card has a thick yellow border. In the skins list the picked card is also a little bigger and sits over its neighbours.
- Skins list: the card face is the rarity colour as a gradient (purple, blue, green, grey), with a border in the same colour. A locked skin shows the colour with a dark figure.

![[05_skins_view_locked.jpg]]

### Right: the detail (no panel at all)
- The name: big, heavy, white, with a thick black outline. Top left of the right side.
- Under it one word: the class ("Offense", "Support") in white, or the rarity in its colour ("Rare" in blue, "Common" in white).
- Stat rows under that: a small colour icon and a number each (cost 350, then three more). Small, left aligned, no box.
- The character stands big in the middle of the right side, sharp against the blurred lobby, moving a little (an idle pose).
- A small "Skins" button with a pencil at the model's left foot. Dark; it turns red while the skins list is open.
- A dark band across the right side under the model. It fades out at both ends. It holds two lines of description and, centred under them, the one action button:
  - UNEQUIP: grey;
  - "2,000" with a coin: green;
  - Equip: green;
  - LOCKED with a gold padlock: grey;
  - CRATE with a crate icon: cyan;
  - OPEN (cyan) and "60" (green, the paid currency) side by side.
- Under the band: the loadout. Five small square slots with the equipped towers. The picked one has a white border. The last one is a gold padlock with "Lv. 10".

![[02_medic_selected_price_button.jpg]]

### Confirm box
![[03_confirm_purchase.jpg]]
- Everything else goes dark (about 60% black) but stays visible.
- A black box with rounded corners and a thin grey edge, about 22% of the screen width.
- From the top: a red shopping basket icon, "Confirm Purchase?" in bold white, one small line ("Are you sure you want to purchase "Medic"?"), the price on a small dark chip (coin + 2,000), a full-width green "Purchase" button, a black "Cancel" button with a thin edge.
- It grows out from the button that was pressed and settles in the centre in about 0.2 s.
- After the click the Purchase button shows a small spinner at its left.

### Crate screen
![[07_crate_contents_odds.jpg]]
- Left title: "Open and recieve one of the following" with a line under it.
- 4 cards in a row. Each shows its drop chance where the name was ("17.02%", "4.26%"), big and white.
- Card colours follow rarity. Items you cannot get yet have the red lock badge and "0.00%".
- A grey "Return" button under the grid.
- Right: "Premium Crate", a small outlined chip "3 Remaining", the model of whichever item is picked, the description band, OPEN and "60".

## Motion and timing
- **Pick a card:** the border turns yellow on the same frame. The name, class, stats and button change on the same frame. The old model is gone at once. The new model comes 0.4 s later: one frame as a grey ghost, then in colour.
- **Confirm box:** grows from the pressed button, 0.2 s. The screen dims with it.
- **Buying:** spinner about 1 s, then the whole UI disappears for about 0.5 s (blurred lobby, darker at the bottom), then it is back with a confetti burst in many colours near the bought card. The card is bright, the button says Equip.
- **Switching list (Skins, Crate):** the left panel's content swaps at once. No slide.
- Nothing loops. Nothing glows or pulses. The only moving things are the model and the confetti.

## Why it reads as finished
1. One job per side: pick on the left, read and act on the right.
2. Almost no chrome: one smoked panel, one dark band, one small top bar. The lobby and the model carry the look.
3. Colour means something every time: yellow = picked, green = buy or equip, cyan = crate, red = close or locked, card colour = rarity.
4. The status badge on the card's corner tells owned from locked at a glance, before reading.
5. One action button at a time, always in the same place.
6. The purchase has a beat: a pause with nothing on screen, then confetti.

## GYM ARC beside it (30 Nov, place v2330)
| TDS | Ours now |
|---|---|
| No window, blurred lobby | Trainers and Store are still windows with a title row and a frame |
| A smoked list panel, the detail floats | Trainers' detail sits in its own box |
| 5 slim cards a row, thin border, corner badge | Trainer tiles have a thick double frame and the stage text inside |
| Sections with a rule line | One paged grid, Prev / Next |
| A big 3D model, sharp on the blur | A picture inside a card |
| One action button in a dark band | Equip, Best Equip, Feed, the next stage and Evolve All at once |
| Top bar with icon tabs and the X | A title, two count pills, EVOLUTIONS, a separate X |
| Confirm box, spinner, pause, confetti | A toast |

## Build list for GYM ARC
**Trainers (the same screen as TDS's Towers):**
1. No window: hide the modal's plate and title. Blur stays. A top bar in the centre with icon tabs (Trainers, Evolutions, Coach Dex) and the red X.
2. Left: one smoked panel. Header row: search, sort, a count chip ("OWNED 1/400"), the yellow button for the one main extra (BEST EQUIP).
3. Sections by rarity with a rule line, best first. Scroll instead of pages.
4. Card: rarity gradient, thin border, the notch, the picture filling it, the name at the bottom, level as a small chip, the corner badge (green tick = equipped, red lock = not owned in the Dex).
5. Right, no box: NAME, the rarity word in its colour, the boost rows with icons, the trainer himself big (the real model in front of the camera with DepthOfField for the blur, so no ViewportFrame is needed), the dark band with his line and ONE button (EQUIP / UNEQUIP), FEED and EVOLVE as small buttons like "Skins".
6. Under the band: the equipped slots as the loadout row, the locked slot with a padlock and "Spurt 4".
7. Picking a card: yellow border at once, the trainer pops in 0.4 s later.

**Store:** the same shell. Tabs in the top bar (Passes, Auras, Boosts). Cards on the left with the price on the card, the product big on the right, the dark band with the benefit line and the green price button. Coin buys get the confirm box; every buy gets the pause and the confetti.

**Everywhere:** yellow = picked, green = buy or go, cyan = second action, red = close or locked.
