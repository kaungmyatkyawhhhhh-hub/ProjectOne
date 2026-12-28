---
name: roblox-ui-pro
description: "Use for ANY Roblox UI work: building, fixing, restyling or reviewing a HUD, shop, inventory, index, settings, popup, reward screen or menu. Ships the owner-approved house style (Develuper 'UI 10x', copied 1:1 from measured video frames) as a code generator: SVG pieces rendered to PNG, uploaded, 9-sliced in Luau. Also covers correct ScreenGui setup (respawn, safe areas, phone/tablet/console, touch and gamepad), AI-slop checks, and a Studio MCP loop that screenshots the UI on phone and PC sizes until it passes. Use it even when the user only says 'make the UI better', 'the shop looks bad', 'add a button', or 'it breaks on mobile'."
---

# Roblox UI Pro

Build Roblox UI that works on every device, looks like the owner's approved style, and is proven in Studio. Do three jobs in this order:

1. **Correct:** it works on phone, tablet, PC and console.
2. **Readable:** a kid gets it in one glance.
3. **On-style:** it uses the house kit and is never improvised.

Never decorate a broken layout.

**HUD lesson (18 Nov 2026, EVOLVE).** The owner put our Neon HUD next to a ChatGPT mock of the same HUD and called the mock "SIGNIFICANTLY WAY BETTER". What the mock had and ours lacked:
- light blue bevelled rims on deep navy, with navy outlines instead of pure black;
- a character portrait in a gold hex;
- the title on a painted brush band, with the key number in gold;
- slot rows with an icon each, and the number in cyan;
- one colour per menu button (green, blue, purple);
- the currency icon breaking out of its plate.

The fix is `assets/develuper-kit/hud.html`, the mock look as a generator. It has 9-slice insets per piece and a parametric face generator for the species portraits. **When the owner shows a mock they like, match the mock**, not the kit, and start a HUD from `hud.html`. Ask for or make a ChatGPT mock of the screen early; it is a cheap target.

**Popup lesson (26 Nov 2026, GYM ARC muscle picker).** A ChatGPT-art popup (gold bolted frame, sparkles, glossy pills, cartoon hero icons) got "this is very bad. study modern GUI's", then "the pictures that chatgpt made look very AI generated and not modern GUI looking". What passed is the TDS lobby look (vault: `Research - Modern lobby HUD ... (TDS)`):
- no frame: the world blurs (BlurEffect ~14, 0.12 s in) and the HUD steps aside; the choices float;
- a white header with a thin rule line after it, a small grey helper line under it (e.g. "Auto-picks in 4s");
- solid-colour cards (one colour per choice, top-lit gradient, 8 px corners, a 1.5 px light edge), the name inside the card on a dark bottom fade, the card itself is the button (hover lights the edge, the pick snaps a gold outline), cards slide in 50 ms apart;
- the art fills the card and may break out of the top. **No ViewportFrames anywhere** (owner: "laggy and theres no good lighting"); art is a plain image, and the owner makes the pictures himself unless he asks.
- Never put a heavy ornamental frame around a modern popup.

**Overhaul lesson (30 Nov 2026, GYM ARC).** After weeks of piece-by-piece polish, each piece reviewed to "10/10", the owner said the whole game still looked bad and couldn't say why: "u see how tds changed so much after the quality of life update, i just want my game to be like that too". What we found, and what moved the HUD from 5.8 to 8.6 against TDS's 9.0 in one day (vault: `GYM ARC/Overhaul/00 Overhaul bible`):
- **The cause was no single art direction.** Each part was detailed but designed alone: an outline-icon HUD, casino gold panels, a sports logo and a low-poly world. More polish on single parts cannot fix that. Write the art bible first (one colour system by job, one type scale, one icon style, one panel style), then rebuild against it.
- **Review side by side or not at all.** A reviewer shown our work alone grades it against itself. A sign set had 10/10 and the owner called it ugly. Put ours beside a real frame from a top game, ask "what makes ours look amateur next to it, most damaging first", fix that, and only then ask for a score. Ask the reviewer to score the reference too (TDS got 9.0), so the ceiling is known.
- **Object icons are our own 3D renders, never outline icons.** Thin white line icons in dark squares read as "an administrative dashboard". Model chunky low-poly objects by script, render them headless in Blender with one camera and one light rig, add the outline in post (GYM ARC: `Art/HudIcons/hud_icons.py` + `post.py`, 27 icons in about 15 s). Control glyphs (check, x, chevron, lock, plus) stay line icons.
- **Find the one lever.** The kit's colour table and the one icon function each restyled the whole game in a single edit. Look for these before patching forty scripts.
- **HUD rules that came out of it:**
  - at most five permanent buttons, the rest in one MENU drawer (a deliberate 2 x 2 grid with a title);
  - one prompt on screen at a time: a shared "moment" gate and a "top card" lane that every toast, invite and event chip asks;
  - no permanent offer card: show it briefly, then leave a small tag on SHOP;
  - no floating fold arrows or pagers;
  - one HUD piece that is only this game's (GYM ARC: the height bar at the bottom centre);
  - quiet containers: one border, one depth lip, no coloured strips. The icons carry the colour.
- **Colour by job:** navy panels; red for the one main action; blue for progress; yellow for rewards only; green for go, done and owned. "No thanks" is a quiet button, never red.
- **Type:** one family. Heavy italic only for the logo, the main action, boss intros and achievement titles; everything else upright.
- **Store rules that came out of it (30 Nov, GYM ARC Store: ChatGPT 5.8 -> 9.8, Gemini 5.5 -> 9.0, against TDS's store at 9.0 / 7.5, five rounds):**
  - every product card is the same navy card (one border, one dark lip); the product's colour is only a soft glow behind its picture, about 85% of the card's width. Full coloured cards "all shout"; fully uniform cards "lose personality".
  - one buy button for the whole window, green, in the detail panel. Grid cards show a plain price row (icon + number), never a second button. The picked card keeps its price: a lighter face, a yellow edge and a 1 px inner top highlight mark it.
  - the detail panel is plain navy, not a coloured advert. A pack's contents are one short line each, left-aligned, the first line yellow; never a centred paragraph.
  - a short last row sits in the middle (lay the cards out by hand; `UIGridLayout` cannot centre a partial row). One row only = cards 75% of the height, centred, never stretched.
  - two products that share a picture get a small badge that says what each is (`+1 SLOT`, `4TH SLOT`).
  - links to other shops are a quiet footer row with a label, each link with its own icon and a chevron; never styled like purchases.
  - with a window open: the HUD (boost row, tags, top cards) hides, the scrim is darker, and a toast shows only if it answers the player's own tap (pushed within ~2.5 s of an input, or key `purchase`); the rest wait until the window closes.
  - size the window from the phone: the smallest height keeps a margin under the top bar, and `maxHeight` lets it grow on a big screen. Re-measure when the window opens, not only at startup.
  - traps: `Kit.Fit` measures at the default line height, so a taller `LineHeight` overflows and cuts the last line; `AutomaticSize.X` with `TextTruncate.AtEnd` gave a toast's second line only the first line's width (measure it and set the width); a long `execute_luau` wait during a cutscene leaves the camera Scriptable.
  - when the two reviewers disagree (one wanted SELECTED on the picked card, the other the price), pick what helps the player compare and decide, and tell the other why.
- **Flat is not finished (owner, 30 Nov 2026, the same day): "if u take a look at our new UI, it looks more like a placeholder GUI."** The flat navy version above had just scored ChatGPT 9.8 and Gemini 9.0. Every round the reviewers asked for less ("one border", "remove gloss", "every card the same navy"), and five rounds of that produced a wireframe.
  - Keep the system (colour by job, one prompt at a time, layout, hierarchy). Take away clutter (rings, double frames), never depth.
  - Every surface needs finish: a top-lit gradient face, a clear outline (the item's own colour, or dark), an inner highlight ring, a gloss band across the top, a real bottom lip in the dark shade of its colour, a dark pill behind a price.
  - Colour identity comes back: a card or HUD tile wears its item's colour (face tint, edge, lip). The owner's 13 Oct rule was "keep the coloured tiles"; the overhaul had quietly dropped it.
  - Buttons stay chunky kit buttons (gradient, lip, gloss), including the close X (red) and footer links.
  - Test before calling UI done: with the icons removed, would this pass as a grey-box wireframe? If yes, it is not finished.
  - A reviewer score is not the owner's eye. When a round's advice is all subtraction, stop and look at the screen beside the benchmark games yourself.
- **Buttons, from Roblox UI designers' videos (owner, 30 Nov 2026, after the finish pass: "it still looks placeholder GUI, especially the buttons. why dont u take a look at the reference from Roblox UI Designers in youtube?").** Research note: vault `Roblox Playbook/Research notes/2026-11-30 Roblox UI designers on YouTube - what finished buttons look like/`. Study designers' tutorials before designing, not reviewer scores after.
  - A button is: a gradient face (bright top, darker bottom) with a hard lighter band across its top half, a solid darker lip under it, one thick dark outline (3 to 4 px) round face and lip together, a lighter inner stroke, a shine stripe, and white words with a dark stroke.
  - Every button in a game is that one button in another colour (green go / buy, red close / decline, blue quiet, grey filter). A secondary button is still a button: never a dark plate with a hairline.
  - Prices on cards are small green tags built the same way.
  - What a designer marks down: pure black frames, a pattern at full strength, a giant scrollbar, no backdrop behind the UI, weak text.
  - In GYM ARC this lives in `Theme` (`gradientFor`, `SetButtonStyle`) so one edit changed every button.
- **Frames, same day (owner: "this is better but theres still placeholder looking buttons & frames").** A frame gets the same care as a button:
  - one thick dark outline (3 to 3.5 px, solid, not a 35% see-through hairline), a lighter inner rim a few pixels inside it, and a lit top;
  - a window's title sits on its own header plate (a lit band with a dark edge), never straight on the body;
  - pills and chips too: dark outline plus inner rim;
  - buttons drawn by a second code path (GYM ARC's "chrome" buttons) must use the same face as the rest, or they stay behind as the old look;
  - in GYM ARC the lever is `Theme.Surfaces` (panel, hud_box, card, well, chip, pill) plus `Kit.Modal`'s `HeaderPlate`;
  - after changing a lever, open every window once: the wider close button and thicker pills can make a tight header row overlap (Trainers).
- **Icons and art style, same day (owner: "they look fake", then "black + transparent + some vfx art + animations + motion vfx + sfx would go better than just this blue accent", then "glass like iphone's liquid glass & tds liquid glass design are good").**
  - Never build a UI icon from primitives in code (a "bicep" made of a ball on a tube is not an arm). Icons are drawn art of the real object: generate a sheet in Gemini with the owner's own approved icons attached as the style reference, flat magenta background, six per sheet, "each object must look like the real thing"; cut with `GYM ARC/Art/HudIcons/drawn/cut_icons.py` (border flood key, a soft global pass for enclosed pockets, 2 px defringe, a dark outline).
  - Let ChatGPT and Gemini STUDY top games' icons before building (rules first, then judge ours icon by icon), not only score after. Their study of the block icons: 7.2 and 5.0; the drawn set: 8 to 9 per icon from Gemini.
  - An icon on a tile of its own hue merges into one mass (blue chart on a blue tile). The tile is neutral glass; the icon carries the colour.
  - Liquid glass in Roblox (no real backdrop blur): a black face at 0.3 to 0.45 transparency, a soft dark edge at about 0.4 transparency instead of a thick outline, and a white rim stroke with a vertical UIGradient on the stroke (opaque at the top, gone by three quarters down) so light seems caught on the top edge.
  - UI must move and sound: icons float and tilt a little, a light band sweeps across glass now and then, hover pops with a tick. Honour reduced motion.
  - A fresh image upload that stays blank while its neighbours load is held in moderation: upload a slightly resized copy for a new asset id.
  - TopbarPlus pills overlap when their words are too long for the screen: shorten the widest pill on narrow screens. `string.gsub` returns two values, so never nest two gsubs, and "·" is two bytes, so it cannot take a `?`.

**Bland lesson (15 Dec 2026, GYM ARC LOADLINE; owner: "Our GUI looks so bland with no creativity in every GUI").** A restrained, on-brand dark kit (one graphite for every panel, flat buttons the same grey as their cards, small type, monogram item art) reads as "a grey admin dashboard". ChatGPT's diagnosis, most damaging first: everything has the same importance (give each screen one hero), no artwork, colour banned everywhere but the button, wasted space with small content, nothing feels physical. The fix is in the kit lever, not per screen: every surface lit from above (3-stop vertical face + a 1 px lit top edge; wells lit on the bottom edge), windows cast a soft shadow, buttons are slabs with a visible depth that the face drops onto when pressed, a raised header plate, type one step bigger, and one colour per system (blue EXP, violet genes, red bosses, rarity plates) living in the CONTENT's light, never in the panels. Roblox's `UIShadow` gives drop shadows, solid button lips (blur 0) and round coloured glows without uploading art. Guide: vault `GYM ARC/Progress/2026-12-15 LOADLINE 2.0 - creative UI guide (ChatGPT).md`.

**Personality lesson (23 Dec 2026, GYM ARC; owner: "our ui need to look creative cuz rn it just looks like a corporation's GUI that has no personality").** Said 8 days after the Bland lesson: lighting, depth and accent colour on grey panels still gave grey panels, and the screens scored 7-8 for tidiness. Don't decorate a panel. First try (REJECTED): let an object from the game's own world BE the control (gym: weight plates as buttons, plates loaded on a barbell as progress, athletic tape as labels, a coach's clipboard as the window). Test: cover all the text; can you still tell which game it is? Score ease of use and personality separately. Rejected example: vault `GYM ARC/Progress/2026-12-23 GUI direction - IRON HOUSE.md`. **What failed next, same day:** tape, paper, a clipboard and a marker font got "it looks old school and unprofessional and outdated". So real-world objects as controls is NOT the answer either. Personality has to come from modern things: clean heavy type, very large numbers, one bold colour, strong shapes, motion, and the character breaking out of the frame. When a look has been rejected twice, draw 3 clearly different ones and let the owner pick a letter. **Look D (colour cards, slanted slabs, huge numbers, flat two-tone icons) then failed too:** "looks bad, i cant describe it". He agreed on why: too many loud colours, flat stickers in a realistic gym, everything slanted and huge, style kept changing. **Look E was approved ("Yes, use this")** and is locked for GYM ARC: calm dark glass, one soft glow per card, only the next thing glows strongly, lit 3D art, character in the middle (GYM ARC `Progress/2026-12-23 GUI look E - build sheet.md`). Method: when the owner can't describe it, show numbered real game screens, name what is wrong, agree, then draw ONE screen.

**Resolution lesson (8 Dec 2026, GYM ARC; owner: "everything always change when my resolution change").** At the owner's window size the cane row's "+10% BONUS" / "+30% BEST VALUE" labels drifted onto the wrong buttons and overlapped, "HOLIDAY PASS x2 399" overflowed its button, Christmas card descriptions and progress bars slid under the buy buttons, and a pill showed a second offset layer. Every one passed review at the size it was built at.
- A label that belongs to a button is a CHILD of that button, placed in the button's own Scale space. Never place it once from AbsolutePosition, or in pixels relative to the row.
- Card content goes in reserved rows (art / name / perk / desc-or-bar / button), each a fixed Scale share of the card. Text is TextScaled with UITextSizeConstraint, or truncated. It never runs under another element.
- Re-layout on AbsoluteSize/ViewportSize change, not only when the window opens.
- **Required test matrix for every UI change:** 844x390, 1334x750, 1024x768, 1366x768, 1600x900, 1920x1080, 2560x1440, plus a live resize with the window open. One contact sheet per screen. A screen is not done until nothing drifts, overlaps, clips or overflows at any size.

**Painted overlays lesson (30 Nov 2026, GYM ARC).** Three passes of code-drawn buttons (flat, then a two-tone band with a lip, then TDS colours with a thin edge) all got "these buttons look placeholder". What passed was a different method, in this order:
1. **Let ChatGPT make the target, not a score** (owner: "dont just let chatgpt rate it, let it make the work better and not just judge"). Upload our own screenshot plus the owner's references. Ask for ONE paintover image of the same screen (same layout, same words), finished the way a top Roblox UI artist would ship it. Then ask for its build recipe (hex stops, rim colours, where the gloss sits) and its motion and sound touches. Build to that picture.
2. **Gradients and strokes cannot draw a gloss, a rim light or an inner shade. Paint them.** Render 9-slice OVERLAYS (white and black with alpha) in Python and lay them over a frame that keeps its own colour gradient. One overlay then serves every colour. GYM ARC: vault `GYM ARC/Art/UIKit/make_kit.py`, `Theme.Overlay`.
   - A jelly button = a smooth body gradient + a dark edge in its own colour + the gloss overlay (a soft lit dome on top, a rim light, a bottom shade, light coming up through the bottom, a short bright stroke and a dot on the top-left shoulder). Full pill.
   - Glass = a see-through dark body + the rim overlay (bright on the top edge, a warm glint in one corner and a cool one in another, a soft glow hugging the edge, a white shine wedge in the top-left corner like TDS's notch, a darker floor).
   - The 9-slice rule: nothing may change along x between the side slices or along y between the top and bottom slices. Put every highlight in a corner or an edge slice. Make the left slice wider when the corner shine needs room. Assert it in the script. A full pill has no centre at all, so the top and bottom slices must meet without a jump.
   - `SliceScale = min(corner radius / art corner, width / (left + right), height / (top + bottom))`, worked out in the frame's own units (divide AbsoluteSize by every UIScale above it).
   - Put the overlay in a Folder when the frame has a UIListLayout, so the layout never sees it.
3. **A portrait needs lighting or it reads as placeholder** (owner: "those icons like benny dont have good lighting"). Warm key from the upper left, cool rim on the far side, a lit backdrop with a vignette, a soft glow behind the head.
4. **TDS's top-right row:** settings, daily and event buttons as small glass tiles with an icon and a word, drawn by us. A custom player list instead of Roblox's.
5. **Not bubbly (owner, the same day, on the first overlay set: "these buttons are so ugly, this is not a sea life game, this is GYM ARC ... rounded bubbly looking buttons are ugly", "that bubbly style dont even look like tds's style").** I had read ChatGPT's mockup as full pills with a dome of gloss and a shine blob. That is a candy or sea-game look. What stayed: a SOLID PLATE: 8 px corners, a crisp light line on the top edge, a thin rim down the sides, a hard darker lip along the bottom, no dome, no blob. Match the game's theme (a gym is hard and heavy) and the reference the owner named (TDS buttons are small-cornered rectangles), not the prettiest reading of a mockup. Check a mockup's button shape against the owner's reference before building it.
6. Dialogue boxes and bottom bars are frames too: see-through like the rest, never a solid slab.
7. After patching a module by string replace, compile it (`loadstring(scr.Source)` in Edit) before Play. A comment dropped into the middle of a one-line table broke `Theme` and left the game on the main menu.

**Sales vs info cards (7 Dec 2026, GYM ARC Store + Starter Pack: "it still dont look tempting. starter pack is even worse now. u need to study about those details").** The calm glass style the owner liked for an INFO card (NEXT BOSS) was put on the Starter Pack OFFER card and it got worse. A store or offer card follows different rules: the product art is the biggest thing (about half the card or more) and breaks the frame; a themed light (glow + soft rays) sits behind it while the card body stays dark, so the colour is in the light and the rim, not a full fill; contents read as picture + big number + word ("60K COINS", never "+60K" / "x3" / "2x 30m" alone); the price is the kit's buy button with the Robux icon, never "R$ 27" text; names sit under the art, never on it; badges are flat ribbons on the frame edge, never a tilted sticker over the art; one hero, the rest step back. Before building a sales screen, study top games' offer screens detail by detail (GYM ARC: `2026-12-07 GYM ARC - Offer and store design study.md`), then get a ChatGPT paintover target (method above).

**Glow lesson (4 Dec 2026, GYM ARC PLAY button).** The owner asked for a glow instead of the see-through ring around PLAY. I stacked 7 fading UIStrokes; he said "now theres multiple layers of transparent outlines. what i meant is the glow in roblox ui's". A Roblox UI glow is a soft blurred IMAGE: a 9-slice PNG (white, gaussian falloff outside a rounded-rect hole), tinted with ImageColor3, laid round the button, breathing slowly (GYM ARC: `Art/UIKit/glow_4dec/make_glow.py`, `Theme` HeroSoftGlow). Never build a glow from strokes. Same day: full-round "bubbly" pills read as AI-made; GYM ARC pills and chips are 10 px-corner plates like its panels. And new icons match the icons the owner has accepted (the SHOP bag and TRAINERS whistle: soft matte 3D clay), never just the newest set: flat-vector icons with a thick ink line got "look ai generated".

**The look is settled for new games; GYM ARC has its own.** The house style is Develuper's "UI 10x", copied 1:1. The owner approved it on 18 Nov 2026 ("these are so great") after rejecting four other looks. Use it for every game unless the owner asks for something else. Build new pieces with the kit's generator. Never hand-tune by eye, and never draw plates out of Frames and UIStroke.

## Files

| File | Read when |
|---|---|
| `references/develuper-style.md` | **Any visual work.** The recipe, measured numbers, layout sizes, the pipeline from SVG to Studio, fitting, gotchas, and the rejected styles. |
| `assets/develuper-kit/` | Making or changing art. It contains:<br>- `hud.html`: the owner-preferred HUD look (bevel plate, gold hex portraits, slot rows, coloured square buttons); `export.py` renders it too;<br>- `kitgen.html`: frame pieces;<br>- `icons.html`: item and HUD icons;<br>- `export.py`: PNG export, ≤1024 px, transparent;<br>- `artlua.py`: the Luau ART table with trim rect and 9-slice;<br>- `exact.html`/`card.html` + `fit*.py`/`rows.py`: fitting against his frames;<br>- `EvolutionUI_example.luau`: a full HUD, shop, list, grid and toast wired to the kit. |
| `references/roblox-ui-api.md` | Writing or fixing UI code: containers, insets, layouts, text, input, focus. |
| `references/components.md` | Behaviour recipes: tab bar, modal, toast queue, reward reveal. Take the behaviour only; the look comes from the kit. |
| `references/design-tokens.md` | Spacing, type scale and motion timings. Its colour and plate presets are **superseded** by the house style. |
| `references/slop-check.md` | Before saying any UI is done, or when the owner says it looks cheap or AI-made. |
| `references/verify-in-studio.md` + `scripts/ui_audit.luau` | Every finished change, when Studio MCP is connected. The audit is read-only. |
| `assets/UIKitStarter.luau`, `assets/UIFx.luau` | Structure only: screens, toast queue, effects. **Never use their Frame-drawn plates as the look.** |

## 1. Read the game first

- **Find the existing UI script and kit.** Look for an `ART` table, a `UI/Kit` module, or a script like `EvolutionUI`. Extend what is there. If the game already uses the house kit, add pieces to the same `ids.json`/ART table.
- **See the real thing.** Start Play and screenshot the screen. Most games build their UI at runtime, so Edit mode shows nothing.
- **Record what must keep working:**
  - instance names other scripts look up (`WaitForChild`, PlayerGui paths);
  - RemoteEvents;
  - attributes;
  - tags.

  Search the scripts before renaming anything.

## 2. Plan the screen

Write a short plan; skip it only for a one-line tweak. It covers:

- **Job and focal point:** the screen's job in one sentence, and the one thing the eye hits first.
- **Regions:** what moves on a phone in landscape. That is the kids' main device.
- **States:**
  - default, empty (tell the kid what to do), locked (show the reason, e.g. "Unlocks at Ape");
  - owned or equipped;
  - pressed or disabled.
- **Input:** touch, mouse and gamepad; what is selected first; how to close.
- **What else can pop up at the same time.** Two things never shout at once; use the toast queue.
- **Choice screens are for kids (owner, 27 Nov 2026, GYM ARC muscle picker):** "dont make it overcomplicated or overstimulating with many texts and making them hard to choose". Each option gets one big icon, one big word and at most one short line. No stat bars, percentages or lists on the cards. Show one clear default. Modern references (TDS, RIVALS) give the style, not the amount of detail.
- **Simple doesn't mean plain (owner, 27 Nov 2026):** flat dark cards with thin line icons read as unfinished ("plain background"). Keep the text few, but fill each card's surface: either a lit art scene in the top two-thirds with a dark text band below (TDS mode cards), or a rich colour fill (gradient, faint stripes, grain, top shine, a huge faded silhouette as a watermark).
- **Finished, not placeholder: craft over decoration (owner, 27 Nov 2026, "Soft Sporty"):**
  - Big cards look like placeholder buttons. Make a short tutorial choice about 25% narrower (GYM ARC: 3 × 176×112, gap 14).
  - Use symmetrical cards. The slanted edges were tried and rejected because the text looked off-centre.
  - Borders are a lighter tint of the card's own colour, never white, and that includes the selected state.
  - Add a 1 px inner top highlight and a lip in a darker shade of the same hue. Every card gets the same lip; the default card is never scaled up.
  - Text shadow: a soft one in the lip colour.
  - Centre text optically on the face, not the lip: about 2 px left for italics and about 1 px up for all-caps.
  - A surface texture must be tone-on-tone and barely visible, e.g. a halftone in the lip colour at 0.86 transparency.
  - Hide world highlights (machine glows) while a choice screen is up.
  - Countdown: a 6 px bar with a darker track and a hairline stroke, plus white 15 pt text.

## 3. Build it correctly

Details: `references/roblox-ui-api.md`.

- **ScreenGuis:**
  - One `ScreenGui` per role, with `ResetOnSpawn = false` and `ZIndexBehavior = Sibling`.
  - `DisplayOrder` bands, lowest to highest: HUD (10), toasts (15), menus (20), modals and reveals above.
- **Safe areas:** interactive UI keeps `ScreenInsets = CoreUISafeInsets`. Nothing goes under the notch, the topbar, the thumbstick or the jump button.
- **Don't cover the game (owner + friends, 18 Nov 2026, EVOLVE).** A 1.7x HUD in the top centre plus a toast over the character got "i cannot see at all, so annoying". Their tests: "every user's experience" wants the middle clear. So:
  - Persistent plates (status, currency, menu) go in the **top-left corner cluster**, never centred.
  - Toasts go under that cluster. Frequent celebrations (every life) go in the **lower third**, off the character.
  - **Cap the scale at 1.2**, so PC gets more game, not a bigger UI. Shrink corner plates to about 0.8 on PC, and keep them at 1 on phones so text stays at 13 px or more.
- **One design size, scaled:**
  - Put everything in a 720×360-point root.
  - The root gets a `UIScale` of `k = clamp(min(W/760, H/400), .72, 1.2)` (it was `clamp(min(W/720, H/360), .75, 1.8)`; at 1.8x the HUD buried the game on PC) and a size of `(W/k, H/k)`.
  - Lay out in points.
  - Design the narrow case explicitly, switching on `AbsoluteSize`.
- **Text:** Fredoka One only.
  - Info at least 13 pt, names and prices 15–18 pt, window titles 28 pt.
  - Every label is white with a black `UIStroke` (`Contextual`, size/9) and a black depth copy (size/12 down).
- **Buttons:**
  - Use `Activated`, with `AutoButtonColor = false`.
  - Add a squish on press (scale 0.93, 0.06 s).
  - Disabled: grey tint, muted text, and the reason in the label.
- **Gamepad:**
  - Select the first button on open only when `PreferredInput` is a gamepad.
  - Trap focus in modals.
  - Restore focus on close.
- **Lifecycle:**
  - Cancel the opposite tween before starting one.
  - One window open at a time, with a dim backdrop that closes it.
  - Close windows on `GuiService.MenuOpened`.
- **Full-screen pictures (loading screen, menu art) must be TILES (owner, 29 Nov 2026, GYM ARC: "why do the loading screen pictures always look blurry").** Roblox stores every uploaded image at most 1024 px per side, so one 1920x1080 picture becomes about 1024x576 and a full-screen `Crop` + slow zoom stretches it ~2x on PC. So:
  - Capture each picture at full HD or more, lossless or near-lossless. Studio's viewport is only ~1220x730, so stitch rotation-only tiles: set a narrower FOV, grab overlapping views from the same camera position, and merge them exactly with the homography `K_tile S R_tileᵀ R_target S K_target⁻¹` (`S = diag(1,-1,-1)`). Freeze particles first (`ParticleEmitter.TimeScale = 0`) so the tiles agree. Render bigger than the target (~1.1-1.5x), then downscale with Lanczos plus a light unsharp mask.
  - Cut it into tiles of at most 1024 px (two 960x1080 halves) and upload each.
  - Draw them side by side inside ONE holder Frame. The holder covers the screen at the picture's aspect, and its `UIScale` does the zoom, so the tiles move as one picture. Every tile except the last reaches 1 px under its neighbour, so no hairline seam shows mid-zoom. Crossfade the tiles together.
  - Config entry: `{ W = 1920, H = 1080, { Id = ..., X = 0, Width = 960 }, ... }`. Keep plain ids working. Preload all of the first picture's tiles.
  - Check by zooming into a PC 1920x1080 screenshot: edges sharp, no seam during the zoom.
  - **Tile traps (29 Nov, GYM ARC round 2-5):**
    - A tile at `ImageTransparency = 1` is never fetched (IsLoaded stays false and the slide shows blank for seconds). Start new tiles at 0.99.
    - Fade the tiles in only once EVERY tile `IsLoaded` (with a ~6 s cap), or half a picture shows.
    - Add the 1 px overlap only AFTER the fade-in: overlapping tiles fading together draw the shared column twice (a faint line).
    - Start the slide timer once the picture is actually visible, not when it was asked for (or a slow-loading hero shows for 1 s).
    - A fresh upload can stay `AssetFetchStatus.Loading`/`Failure` for minutes while Roblox processes it. Re-check before judging a blank slide. Uploading identical bytes returns the same id.
  - **Framing (reviewers flagged every one of these):**
    - The stitched 16:9 frame is WIDER than Studio's ~1.67 viewport, so props just outside the preview appear at the edges. Look at the stitched edges before cropping.
    - Keep the bottom ~30% free of key subjects and text (the bar, labels and tips sit there), and keep the logo's corner clear of busy props.
    - Hide NPCs and players for the shot. Crop out half-cut props at the edges.
    - A per-picture `FocusY` (0 = top) keeps the subject's top visible on wide phones (844x390 crops top and bottom).
    - A light warm grade (+10% saturation, warm highlights, soft vignette) took "cold and matte" midday captures to 9.5+. Tint blown-out white lamp glass cream with a soft glow.
  - **Luau source edits:** never insert a `--` comment mid-line. It silently swallows the rest of the line (three loading-screen properties were lost this way). Put notes on their own line.
- **The server decides** purchases, rewards and equips. Paid random items show exact odds and pass a PolicyService check. No fake timers and no "was" prices.

## 4. Make it look like the house style

Everything is in `references/develuper-style.md`. The short version:

- **Pieces are PNGs from the generator, 9-sliced.** Code only places images, text and motion.
  - New piece: add it to `PIECES` in `kitgen.html` with an existing recipe (`pill`, `button`, `card`) and colour set.
  - New icon: add it to `ICONS` in `icons.html`, drawn in the navy-outline, cel-shaded style.
  - Then run export → upload → `artlua.py` → paste into the ART table.
- **In Luau:**
  - always set `ImageRectOffset/Size` from `rect`;
  - set `SliceCenter` relative to the rect;
  - use `SliceScale = 0.5`, because the art is 2 px per point.
- **Screen anatomy:**
  - white panel;
  - green "Title!" bar with an icon, overlapping the top-left;
  - red **"Close"** text button at the top right;
  - tier-coloured cards (hero yellow first and wider, then magenta, purple, cyan, green);
  - every price on a green pill with the currency glyph;
  - lists made of cyan rows, with a green action button and yellow for the current pick.
- **Shops are cards with big art**, not text rows. Each card has, top to bottom: the name, the art (about 35% of the card), one benefit line, and the price pill. Owned items are dimmed with "Owned". The next card peeks in at the edge, and tabs split DNA from Robux.
- **Motion with a job:**
  - press squish;
  - window pop (0.9 → 1, Back, 0.18 s);
  - toast slide.

  Keep each one 0.06–0.3 s, honour `ReducedMotionEnabled`, and never loop every frame.
- **Sound with a job:** use the `roblox-game-sounds` skill.
- **Off-limits:** spiky sunburst rays, radial glows behind items, emoji icons, default grey Frames, and stock Roblox icons.
- **When the owner dislikes a result:** measure it against his frame and fix the numbers (see "Fitting" in the reference). Then write the lesson into the reference file and the vault copy.
- **Shop and reward items are cut-out icons, never world screenshots** (owner, 27 Nov, GYM ARC Christmas shop: "it look so bad. i thought u took tips from the popular games").
  - Shoot the model in Play on a magenta key wall, then have ChatGPT polish it into a glossy game icon with a thick navy outline on flat magenta. Key it out (`GYM ARC/Scripts/make_shop_card.py` in the vault does the key and the outline).
  - The item stands on a dark per-item stage, with a **soft** glow in the item's colour behind it (a soft blur only, never rays). This is the one allowed exception to "no radial glows". Add a rarity chip in the corner, and give the top item a wider card, a faint shimmer (about 14%) and a few drifting motes.
  - Calendar or collection grids: give rarer slots their own art (for example a purple epic present and a deluxe final one), a faint rarity fill, a gold fill plus an "OPEN!" pill on ready slots, a dimmed slot with a green check once claimed, and a "x/24 OPENED" line.
  - The pill at the top right shows what matters on that tab: the currency on the shop tab, "N READY!" or a countdown on the calendar tab. Add a small "ENDS IN N DAYS" when the event is timed.
- **In-world signs (SurfaceGui) are UI too: one sign system, restyled in place** (GYM ARC, 29 Nov: owner "all the signs are trash rn"; 10/10 from ChatGPT in 7 rounds). The builder is `GYM ARC/Art/Signs/SignKit.luau` in the vault.
  - **Rules:**
    - Path patterns map each sign to a theme (panel colour, rim, title gradient, sub colour).
    - Each sign gets a rounded panel Frame (rim 4.5% of the short side, lighter top, thin shine line).
    - Titles: Montserrat Heavy Italic with the theme gradient and an ink #080D17 stroke at about 6% of the text height.
    - Subtitles: Montserrat Bold.
    - Street and direction signs stay upright and plain.
  - **Keep every label NAME.** Client scripts find `Title`, `Rule`, `Small`, `Plate`, `Price` and `TextLabel` by name; grep them first.
  - **Keep realistic signs realistic:** shop fronts, posters, plates, treadmill screens and leaderboard rows.
  - **Prices:** the currency icon goes LEFT of the number, in a pill or a centred row, never the word "COINS". The icon hides when the item is OWNED (green). Say where to buy, e.g. "BUY AT THE CANDY CANE SHOP".
  - **Lock wording:** every lock uses one voice: "LOCKED / REACH ALTER 15" or "REACH GROWTH SPURT 2", with the requirement in gold. Change the live script's text too, not just the Edit text.
  - **`TextWrapped = false` turns `TextScaled` off,** and labels fall back to TextSize 8. Re-enable TextScaled afterwards.
  - **To review all signs:** clone each SurfaceGui's children into a ScreenGui contact sheet in StarterGui, scaled with UIScale. The sheet needs `ZIndexBehavior = Sibling`, or the panels vanish. Wide (10:1) signs look tiny on a sheet; check them in the world.
  - **Never put a glow behind the game logo** on the loading screen or menu (owner: "makes it look worse"). On a Christmas update, hue-shift the logo to Christmas red.
- **Loading screens: what 15 popular games do (30 Nov 2026 study, `GYM ARC/Research/Popular games study 2026-11-29`).** The owner called our slideshow loader + separate menu "bad", and the study agrees:
  - Nobody uses a picture slideshow. It is one still image (Gym Monster, Adopt Me) or the blurred live world (Grow a Garden, Brookhaven), or nothing.
  - Nobody has a loading screen AND a separate menu. One screen, and if it has a button it is ONE button (PLAY, or "Click Anywhere to Play") sitting on the live world.
  - Spend the effort on the first 10 seconds after it: one free reward with one Claim, or a short skippable story, or one goal sentence with an arrow.
  - One tip line with one coloured key word; Skip once the wait passes a few seconds.
  - **How GYM ARC did it (30 Nov, 10/10 from both in 3 rounds):** the loading ScreenGui keeps one picture until the menu's flyover is ready, then tweens its background and picture to transparent over the live map; at 100% the bar is swapped for PLAY. PLAY only sets a LocalPlayer attribute; the old menu script keeps its `play()` and is never shown. Traps: a HUD guard that waited to "see" the menu screen held the HUD for 20 s (give it the played attribute); an NPC statue streamed in late and popped in on the flyover's first shot (open on scenery that is always there); `start_stop_play` stop takes several seconds, so check `get_studio_state` says Edit before editing.
- **A text restyle is the LOOK, not the words (owner, 30 Nov 2026: "it just revamped the text, not the fonts or anything or details"; "the big games never do ugly things").** When asked to revamp text, change all of these, on every text (world signs, HUD, windows, toasts, nameplates, billboards), not only the example the owner shows:
  - **Font by role, two families.** Titles, buttons and hype words: heavy italic display. Numbers, prices and nameplates: the same family upright. Labels, tile words, tabs and sentences: the reading font upright. "Everything in one heavy italic" is the first thing both reviewers called cheap.
  - **Outline as a share of the text height** (7% settled; reviewers split 5% vs 9%), dark ink, round joins. A fixed 1 to 1.5 px outline disappears on big words.
  - **A depth copy** under display words 20 px and up: the same words 8% lower in a darker colour (slate under white, bronze under gold), with the same outline. It must be a SIBLING under the label (a child draws on top), so it cannot sit in a list or grid layout unless the label is wrapped in a holder. It must copy the label's UIPadding and UITextSizeConstraint and follow its text, size, place, fade and visibility, or it shows bigger than the title.
  - **Size hierarchy.** Raise small text where it is used (tile words, prices, descriptions, second lines), not by bumping the small role sizes: +1 px on every small role overflowed tight pills in another window at once.
  - **Plates behind words:** a lit top band, the body, a dark bottom lip and a rim (a 6-stop UIGradient + UIStroke does it without art; signs use 9-sliced PNG plates). Check every pill of a row: one TopbarPlus pill had lost its backing and looked flat next to the others.
  - **Motion:** toast in 0.16 s with a small pop (0.94 to 1.025 to 1), out 0.16 s.
  - **Put it in the kit.** Almost all text goes through one text function, so the font roles, outline and depth go there and reach the whole game. Then fix the screens that build their own labels.
  - **A helper name can collide with a table that already exists in the module** (`Theme.Depth` was a table; my function with that name broke every screen). Grep the module for the name before adding it.
  - **Review method:** one sheet of real captures per round (HUD, toast, a window, the signs near and far, phone size), both ChatGPT and Gemini, exact fixes only. Tell each reviewer when they disagree and what is settled. Gemini climbs about half a point a round and keeps asking for small text 5 to 8% bigger, so overshoot its size asks.
  - **Things in front of a sign count as text bugs:** a lamp poked through a banner and string lights crossed it from some angles. Shoot signs from the player's eye height.
- **A score on our captures alone is worthless (owner, 30 Nov 2026: the text pass above scored 10/10 from both and he still called the signs ugly).** Reviewers shown only our work grade it against itself and ask for MORE decoration (thicker outlines, ribbons, depth copies, plates). Shown the same signs beside real frames from top games, the same reviewers said the opposite: "the signs look like shop UI mounted on walls". So:
  - Every review sheet puts OURS beside real top-game frames of the same kind of thing (world next to world, HUD next to HUD), labelled.
  - First ask "what makes ours look amateur next to these, in order of damage, with exact fixes" and no score. Fix that list. Only then ask for the score.
  - For GYM ARC the direction is the overhaul bible (`GYM ARC/Overhaul/00 Overhaul bible ...md`): flat navy faces with one border, upright Montserrat, colour by job, no gradients, depth copies, gloss or metal rims on signs. The depth-copy and plate recipe above is kept only as history for HUD work; do not put it on world signs again.
  - Lighting that both reviewers accepted as "the right direction": a cool indoor fill instead of a brown ambient, a lower base exposure so snow does not blow out with each interior's own exposure raised to match, softer shadows (0.65), less specular (0.35) and bloom (0.14), a small warm ColorShift_Top for the key. Keep the old values as attributes on Lighting before changing them.
- **A fresh upload can fail to load for good.** One tile in four kept returning `Failure` for minutes. Re-upload a renamed copy instead of waiting, and check every new id loads (ImageLabel + `PreloadAsync` retry) before swapping it in.
- **`screen_capture` lags behind Luau state.** Capture right after the state check, with no long waits, or you get the previous slide.

## 5. Verify in Studio (the loop)

When Studio MCP is connected, do this before calling anything done. Full steps: `references/verify-in-studio.md`.

1. Start Play. Open each screen from the `Client` datamodel (set `Visible` on the window and its backdrop), then `screen_capture` it.
2. Check the PC size, then a phone. Use the Device Simulator, or emulate the phone: set each `Root.UIScale` to `k` and `Root.Size` to `(W/k, H/k)` for 844×390 and 667×375.
   - Look for clipping at the top: the title bar and Close overhang the panel by 22 pt.
   - Look for an empty band under the cards.
   - Check that text is readable.
3. Run `scripts/ui_audit.luau` in `Client`. Fix every ERROR. Fix every WARN unless you can explain it.
4. Stop Play.

New uploads can show blank for a few minutes while moderation runs; re-screenshot before you debug the ids. With no Studio connection, say so. Never claim it works on phones without seeing it.

**Preload image INSTANCES, never bare id strings (GYM ARC loading screen, 29 Nov 2026).** `ContentProvider:PreloadAsync({ "rbxassetid://…" })` returns `Failure` at once without fetching. GYM ARC's loading screen "waited" for its picture that way, so players saw a black screen with a stray glow and no logo ("especially loading screen" was the owner's complaint). Preload `ImageLabel`s with `.Image` set (logo included), capped at about 3 s. To test whether an id loads, put it on an ImageLabel and read `IsLoaded`; a string `PreloadAsync` test lies. Capture the loading screen in the first second of Play: in Studio it finishes before slow images arrive, which hides the bug.

Do not save or publish the place without the owner's OK. Play sessions are fine.

## 6. Judge the look

- Check the screenshots against `references/slop-check.md`.
- Put the result next to his frame and check that it reads as the same style.
- For screens players judge by eye, also run `quality-nerd-kid-sim`.
- Where popups stack, run `overstimulated-kid-sim`.
- For first-minute flows, run `impatient-kid-sim`.
- **Review loop to 10/10** (owner, 27 Nov: "above 9/10"; raised 29 Nov: "actually not 9+, do max like 10/10"; reminded again 29 Nov when a session stopped at 9.6: "its still doing 9+ and not 10/10"; 30 Nov: "ALWAYS USE IT ON EVERYTHING ... it needs 10/10 and not 9/10", meaning every text, sign and small fix too, not only big screens):
  - Put both tabs side by side in one live Play screenshot and upload it to ChatGPT and Gemini in the owner's Chrome (`file_upload` on the hidden file input; on Gemini, open "Upload & tools" first).
  - Ask each for a strict score per tab against named top games (GYM ARC: Pet Sim 99, +1 Venom Evolution, current gym games like Silver's Gym), plus only the concrete changes still needed.
  - Apply the changes, re-shoot, and repeat until BOTH rate every tab exactly 10/10. A 9.x is NOT done: ask what stops it being a 10 and fix that. Say what was kept on purpose (the house kit, kids' rules, no false stat tags) so they stop asking for it.
  - Show the owned and claimed states too, through the real remotes on FreshPlayer data. Reviewers mark down what they can't see.
  - The GYM ARC Christmas panel took 5 rounds (6.5 → 9.0 Rewards, 5.5 → 9.2 Calendar).
  - **Loading screen + main menu (GYM ARC, 29 Nov, 6 rounds to 10/10 from both; ChatGPT 7.6/8.1 → 10/10, Gemini 6.0/6.5 → 10/10).** Target is 10/10 now. What moved the scores most:
    - **Sell the game, not the season.** Both said "advertises Christmas better than the game". The fix was a hero of what you become (the giant Frost Titan alter) as the FIRST loading slide and FIRST menu shot, at ~45-50% of screen height, right of the button column. Shoot it as a real Play frame with every ScreenGui disabled and the camera held by a `BindToRenderStep` at Camera+5.
    - **Cinematography is graded like UI:** no sun disc or bloom blob in frame (pitch down, menu bloom ≤0.3, rays ≤0.05), no half-cropped props at frame edges, no plaque or prop under the progress bar, and a front fill light (SpotLight) so a backlit hero's face reads. A turntable statue must be captured facing camera (poll its root LookVector).
    - **The bar is a gauge:** ticks inside the bar, a cream top highlight + darker bottom lip + thin inner edge, a moving sheen, and a `CanvasGroup` fill so they all clip to the rounded ends (a Frame's ClipsDescendants clips square). Milestone labels turn gold when passed; the end bubble's point sits on the real end of the fill.
    - Secondary buttons tinted to the screen's mood (winter navy, slate edge, white icons, 1 px top highlight); tips 4-7 words; text outlines ~1.1 px, not 1.6.
    - Check the flyover's own extra shots: MenuFlyover inserted a summer statue orbit every 3rd shot (now `MenuCameraPath.StatueOrbit = false` turns it off). Studio's Reduced Motion holds each shot on its Start.
    - Say what is kept on purpose (EXP instead of levels, brand red PLAY, the logo) or they keep asking for it.
- `Kit.Modal.open()` waits while the player is on a machine (the "never opens by itself while training" rule). To screenshot a window, press the machine's STOP first (`MachineHud.Root.Group.Exit` via `user_mouse_input` with `instance_path`).
- `Kit.Text` adds a `TextStroke` UIStroke. Remove it for dark text on a gold pill, or the text turns to mush.

## 7. Report

Keep it short:

- What changed: screens, scripts, new pieces and their asset ids.
- Verify table: size | what the screenshot showed | fixes.
- What is not verified: console, portrait, tablet.

## Fixing an existing UI (upgrade order)

Work in this order and stop when the UI is good:

1. Inspect how it behaves now.
2. List what must keep working.
3. Fix structural bugs: respawn, insets, ZIndex, dead tweens.
4. Fix responsiveness.
5. Fix hierarchy.
6. Swap its art to the house kit.
7. Add motion and sound.
8. Re-run the verify loop.

Keep the old script as a disabled backup in ServerStorage until the owner signs off.

## Lessons (owner, 6-7 Dec 2026, GYM ARC)
- **A window's tab row must fit, and the picked tab must look picked (owner, 18 Dec 2026, Coach Dex: "cant see all tabs").** The 5th tab ran under the coins pill and the X, and the picked tab was the dimmest (its style changed only the text, to near-black, on an unchanged dark face). Fit the row against whatever sits right of it in the header, step by step (min widths off, tighter padding, smaller tab words, smaller title, last the title's words), re-check on resize, never clip; picked = a filled face in the action colour with white words, others calmer but readable. Measure every window's header at the phone size, not just the one reported.
- **Reviewer rounds can strip a card bare (owner, 18 Dec 2026, GYM ARC growth card: "Growth card is bad").** Five blind rounds took it to 7.5 / 6.2, but each round removed something (the reward arrow, the button plates, the stub) and the owner called the result bad. Every HUD card keeps its 3D icon like its neighbours; a gauge should look like the game's own object (GYM ARC: a barbell with painted weight-plate caps as a 9-slice PNG over Kit.Bar), never a boxed segmented bar that reads as a phone battery; controls inside a card are small kit plates, not bare glyphs. When a piece stalls under 8 after two rounds, stop patching: get a ChatGPT paintover of that one piece and rebuild to it.
- **Two HUD groups must never share one look in one line.** The active-boost row and the item hotbar used the same square tile side by side, and the owner said "both of them mixes up like the toolbar and the boosts". Give each group its own place and its own shape (e.g. boosts as smaller badges with a timer pill, above or away from the hotbar, with a clear gap). Study how top games separate them first (Pet Simulator 99's boost column).
- **Boosts never sit in the bottom middle (owner, 16 Dec 2026, GYM ARC: "the boosts in middle arent good ... it has to not bother mobile players").** A centred boost row crosses the character on phones and sits in the thumb area. Put active boosts in a right-aligned column under the progress card (under its fold tab when folded), and on phone-size screens show only icon + number ("2.25x", "2x · 8h"). Wrap into a second column before the stack passes about 2/3 of the screen height.
- **No ProximityPrompts for NPC shops.** Build our own prompt in the game's kit style (key hint on PC, tap button on phone, gamepad button), ONE prompt per NPC. If an NPC has several shops, they become tabs, with the most used one first (Coach Dex: PLATES first).
- **Selected / delete states get the kit too.** A pink wash with a big white X over a card read as "outdated". Use a slight dim, a crisp red outline and lip, and a small kit badge.
- **Never fade gameplay objects.** Plates always draw solid. Things that block the camera (trainers) fade to about 30% with an outline; they never vanish.
- **Progress bars: no see-through white slab on top (owner, 7 Dec 2026).** A white frame at 60% transparency over the top third of a red fill read as a cheap second bar ("the progress bar have like an another bar that is transparent white on top"). A finished bar: a dark INSET track (shadow at its top, a faint lit lip at its bottom), a two-tone fill in its OWN colour (lighter band on the top ~40% with a crisp edge, the body, a darker bottom lip ~14%), full pill ends with the fill never thinner than it is tall, one near-black outline (~0.1 x height), the count inside in white with a thick dark stroke, a 0.3 s Quad Out fill tween and a one-shot shine sweep on gains (instant under reduced motion and for per-frame countdowns). Make it ONE kit component (GYM ARC: `Kit.Bar`, `Kit.PaintFill`, `Kit.PaintTrack`) and route every bar through it. Study: `GYM ARC/2026-12-07 GYM ARC - Progress bar study.md`.
- **Chips/counts/pills/rarity tags are never a flat rounded rect (owner, 7 Dec 2026).** "5 LB", "x7", RARE/EPIC/LEGENDARY and "+1 SLOT" all read as placeholders. Finish them with one kit helper (GYM ARC: `Kit.Badge` / `Kit.Tag` / `Kit.RarityTag`): lit top, short darker bottom lip, near-black edge ~0.1 x height, painted gloss rim; padding on the word, not the frame. At <=18 px keep the colour full on the top half and the edge near-black: a heavy grey shade or an edge in the colour's own dark shade turns small tags muddy.
- **Never size UI from the camera (owner, 7 Dec 2026: "why those buttons are not middle like the play button isnt").** On a cutout phone `Camera.ViewportSize` can be the safe area while a `ScreenInsets.None` gui covers the whole display: UI sized in px from the camera lands ~4% small and off-centre (PLAY left of the middle, a dim backdrop missing the right and bottom strip). Size from the gui's own `AbsoluteSize` or with scale; full-screen backdrops = `fromScale(1, 1)` in a `ScreenInsets.None` gui; notch padding measured per side. Grep every UI script for `ViewportSize` before a phone pass. Give the game ONE helper for the real screen size (GYM ARC: `Layout.Screen()`, a hidden full-screen ScreenGui with IgnoreGuiInset + ScreenInsets None, named so hide-every-screen loops skip it; fall back to the camera while it is disabled, as a disabled gui reads a fake 800x600; never force it back on, as that ping-pongs every frame). Keep `Camera.ViewportSize` only for 3D maths paired with WorldToViewportPoint. Studio's emulator does NOT reproduce it, so check the rule in code and test the size list: 2.17:1 wide phone, iPhone notch, 896x414, 844x390, 4:3 tablet, 1920x1080, 1366x768, a small window, ultrawide.
- **Every open window, not only the HUD; one top lane (owner, 7 Dec 2026 phone test).** Open each window on the phone size: the HUD, the boosts row and world ProximityPrompts must hide under it (GYM ARC: `Kit.Modal` sets WindowOpen and turns `ProximityPromptService.Enabled` off until the last window closes). Countdown chips on a short screen become a one-line strip with a kit X that folds them to a small clock chip. A spoken story line outranks them in the top lane. Nothing may overlap: measure the real slot tops instead of fixed heights.
- **A flat slab is not a button (owner, 16 Dec 2026, GYM ARC LOADLINE TRAIN: "This looks so low effort and low quality").** A flat ember fill with one clipped corner and small dark words passed as "on-brand" for weeks. Every kit button needs the full finish, routed through the one lever (GYM ARC: `Loadline.Finish`, called by `Theme.SetButtonStyle` and `Loadline.SetButton`): a lip in the dark shade, a 3-stop face lit from above, a painted sheen and rim light (9-slice PNGs), a thin TINTED outline (~1.8 px, never pure black), light words with a dark tinted stroke of ~6% of the text size, a press that sinks the face into the lip, hover lighting the rim, and a slow shine only on the one main CTA. Traps: a layout's UIPadding insets full-size layers (size them by the negative padding to the button's real edges); equal-ZIndex sibling layers draw in no fixed order (give each its own step); centre the words on the FACE, not face + lip. A blind ChatGPT review went 6.8 -> 7.9 -> 8.3 in three rounds; its first asks were thinner tinted outlines, a smaller corner cut and cleaner 3-stop gradients.
- **A picture of a real object must read like the real object (owner, 18 Dec 2026, GYM ARC growth-card barbell: "the weights are facing wrong side ... positioned wrongly").** Before drawing a gauge or icon of a real thing, write down its real order and check the art against it. A barbell from each end inward: sleeve stub, collar, small plate, BIG plate nearest the middle, inner collar, then the bar. The fill runs only on the bar between the inner collars, never under the plates. Left and right are exact mirrors (assert it in the script). Lighten the lower half of dark metal art: on a dark card a dark lower half vanishes and the plates look cut off.
- **9-slice with zero top/bottom insets can draw only half the image.** `SliceCenter = Rect(46, 0, 210, 64)` on a 31 pt tall label drew just the top half of each end (the cut moved with the label, nothing covered it). For two fixed end pieces, use two plain ImageLabels cut with `ImageRectOffset`/`ImageRectSize` instead of one 9-slice.
- **Tricks from the owner's packs (24 Dec, owner: "theyre really good in GUIs"):** black outline on every panel (4-5 px) and text (1.5-2.6), light-to-dark on every surface, one solid window with a title band and X that stick out, product breaks out of its card, one big banner, nearly square corners, one honest tilted ribbon. Keep the game's own colours: a new style (flat road-sign boards for City Legends) was rejected as "dont fit our game style". Numbers: vault `Roblox Playbook/GUI tricks from the owner's packs.md`.
- **Logos and titles (24 Dec, Myanmar City):** never typed letters, never a hard two-tone "chrome" gradient (owner: "This gradient is bad"). Flat colour + thin bevel + dark side + black then white outline round the whole logo, one real subject on top. Pick by rounds: 10 ideas, 3 fresh judges who don't know ours, winner stays in, 10 new from it, stop when the winner holds. Check at 88 px wide: dark letters, windows in letters and skylines turn to mush.
- **Restyling a whole game (24 Dec, GYM ARC steel menus):** put the look in one table, then list every ScreenGui the game holds, also those opened another way (offers, packs, lifting, world boards), and look at each one. A window nobody opened is a window in the old style. Fit words to a size once, in a queue, with whole numbers. A new coat does not fix an old layout: small boxes keep small words, so list the windows that need new layout and say so. A picture keeps at least a third of its card: when words do not fit, words go, not the picture. Two things for sale never share a picture, their title icons included.
- **The menus belong to the same place as the map (25 Dec, GYM ARC, owner: "we dont have studs in our game, so we need to get another texture and not studs. and also the guis are colorful but our map isnt so we can evenly balance it out").** Take menu colours from things that stand in the game (here: the gym's own weight plates), not from a bought pack's brightest colours, and take the surface from a material the map has (brushed steel). No small repeated pattern of studs or tread: it reads as another game's look. Show the owner NOW beside NEW on real screens before building. Keep the few loud things loud (X, red dots, icons): they stand out more on calm cards. Colours that a screen brings along itself (a prize, a rank) go through one function that brings them down too, or they are the only shouting cards left. Calm colours are still too many when there are six (owner, same day: "we need to have like a colorstyle"): give every window, card, slot and bar a MEANING (title, best, money, training, go, stop, plain) in one table and let two or three colours serve them all. Icons bring the rest.
- **A flat icon never sits on a 3D character as if it were worn (25 Dec, GYM ARC, owner: "it looks like u just put a 2d crown on a 3d characters head").** Put the icon on the words or the card's corner; what a character wears is a real 3D item. Let a live character run behind the button to the card's edge, and look at a small body, a big body and a tall hat.
- **Scales, gradients and shared looks (24 Dec, GYM ARC):** a panel obeys one UIScale; if a second script adds its own, the window silently gets the wrong size, so look for one before adding one, and measure the bottom edge on the smallest phone. A UIGradient on a CanvasGroup tints everything inside it, words too: put the colour on a layer of its own. A window drawn on a tilted plate has no top bar above it: do not count the top bar twice. Judge motion from a film, not a still.
- **Automatic size counts your own plates (25 Dec, GYM ARC):** a full-size plate with an overhang inside a frame with AutomaticSize makes the frame grow for ever, in height just as in width. Take the size from the UIListLayout's AbsoluteContentSize plus the padding, and check every card's height against its content, on every card, not only the one on screen.
- **Measure only what is drawn (25 Dec, GYM ARC):** a disabled ScreenGui reports made-up sizes. Enable it first, place the card, then place it once more about 0.1 s later. Test on a notch phone, where the error shows. A card placed between two HUD groups needs both edges as limits, and a shorter line for the narrow case.
- **A window that turns the camera (25 Dec, GYM ARC Poses):** give the camera back on close, on death and on respawn, and hide people who stand in front of it. Studio's execute_luau resets the camera when the call ends, so open such a window with task.delay before judging it.
- **A calmer walking screen (25 Dec, GYM ARC):** add up what the boxes cover first (ours 44%, goal 15%). One column of 45 px tiles with the word under it, one slim bar, one BOOSTS button that opens a list, hints as one line for 4 s with the arrow left behind. Hide it per state (walking, lifting), and test each piece in every state: something that becomes ready while lifting must not draw over the lift. Never read a state from a label's words; the kit may change their capitals. Set the emulated phone size at the same moment in both pictures you compare, else the words differ in size.
- **Swapping the letters of a whole game (27 Dec, GYM ARC, menu look A):** narrow letters look smaller at the same size, so compare the height of the LETTERS, old and new, on the same spot, PC and phone (first try: smaller than before, sent back). Roblox does not grow a `UITextSizeConstraint` with a UIScale: on a phone 426 words stayed small in big boxes; set `MaxTextSize` = own cap x scale, once, centrally. An empty bar needs a lighter edge or it reads as a hole. A long thin picture (dumbbell) fills a square tile only when it stands steeply and bigger; a soft light behind it lifts dark things off dark steel. Look for leftovers by listing every picture that is NOT ours, not only the known old ones.
- **Random positions and visual hierarchy (29 Dec 2026, GYM ARC; owner on the phone lifting screen: "looks like the positions are random", then "use the visual hierarchy for the entire game").** Each piece had been moved alone to dodge an overlap, so every edge was different. Rules for every screen: (1) one biggest, brightest thing = what the player does now; (2) next, what they read or pick for it; (3) the rest smaller and calmer; one strong green button per screen, red only for stop, close and remove. One margin all round, shared left, right and bottom edges, equal gaps, things that belong together stand together. Fixing an overlap = re-lay the whole group, never nudge one piece. Check: draw the edges over a phone picture; more than two different margins = not done.
