# 2026-11-30 Roblox UI designers on YouTube: what finished buttons look like

Watched 30 Nov 2026 (frames + transcript; sound was transcribed, not heard). Why: the owner said the rebuilt GYM ARC UI "still looks placeholder GUI, especially the buttons" and pointed at Roblox UI designers on YouTube. Files: `C:\Users\kaung\Downloads\ClipsToStudy\ui_designers_2026-11-30\`. Key frames are in this folder.

## Videos
| Video | Channel | Length | Views | What it gave |
|---|---|---|---|---|
| [Ranking Your Roblox UI Designs! Rookie or Grandmaster?](https://www.youtube.com/watch?v=zqNxVsTYCJ0) (the owner's link) | gfxcomet | 6:16 | 30.7K | What a designer marks down and praises. |
| [The Greatest Cartoony UI Tutorial on Roblox (w/ Figma)](https://www.youtube.com/watch?v=z16zs2v-FNI) | Kek (taught by Hamori) | 41:53 | 102K | The step-by-step recipe for panels, cards and buttons. |
| [How to make Clean HUD Buttons on Figma](https://www.youtube.com/watch?v=Pq5SDrDsAq8) | RoXplode | 12:50 | 20.7K | HUD tile recipe (no speech; read from frames). |
| [Roblox UI Design Basics for Beginners](https://www.youtube.com/watch?v=FK3kBKCn6s8) | gfxcomet | 6:09 | 15.9K | Studio basics only (anchor point, scale, corner, stroke). Nothing new for us. |
| [How to Make Professional Roblox UI under 3 minutes (Photopea)](https://www.youtube.com/watch?v=9yonlMFBd3k) | Jumpin | 3:00 | 1.2K | A skewed two-tone frame with an outer glow. Minor. |

Already studied earlier: Develuper, "Make Your Roblox UI Look 10x Better" (the roblox-ui-pro skill's house style).

## What the ranking video marks down (novice)
- A full neon background and a pattern at full strength ("the opacity has to be decreased").
- Item frames that are pure black.
- A giant scrollbar.
- No backdrop behind the UI, so it doesn't stand out from the world.
- Weak text.

## What it praises ("experienced")
- A HUD where every tile is its own saturated colour with a gradient, an icon and a stroked label; currency in white pills with a green plus.
- A store where each card fades from its item's colour to white, the text is a darker shade of the card's colour, there are sparkles and the header is large.
- A list window with a title plate that overlaps the top edge, thick dark outlines on every piece, and green / red buttons.

## The button recipe (Kek / Hamori, said out loud step by step)
1. A rounded shape with a vertical gradient: bright colour on top, darker at the bottom.
2. Duplicate it, drag the copy slightly down and make it a solid darker colour. That is the lip: "now we have a 3D looking button".
3. Select both layers and add one outline outside them, 3 to 4 px, black or very dark.
4. Add a lighter inner stroke.
5. Add highlights: duplicate the top layer, mask diagonal shine stripes or a pattern into it, blend as overlay.
6. Words in a rounded bold font, white, with a dark stroke.
7. The panel: a white base, a coloured (dashed) inner stroke, a white outline outside it, a drop shadow.
8. The same button is reused in other colours by changing only the gradient (green Equip Best, red Delete Mode, grey Filter, red X).

## The HUD tile recipe (RoXplode, from frames)
- A dark face tinted with the tile's colour, a bright outline in that colour, a thinner inner frame, corner sparkles, a faint dot pattern and diagonal gloss stripes.
- A flat pale icon with a soft glow; the label in bold with a stroke, overlapping the bottom edge.
- Six tiles, six colours.

## What we changed in GYM ARC from this (place v2311)
- `Theme` button gradient: a hard lighter band across the top 44% of the face, then the face colour, then the lip. Every kit button gets it.
- The green `Go` button is a main button now: 3 px dark outline (it had a thin grey one).
- Quiet buttons are a clear blue with a 2.5 px dark outline; the hairline frame and the thin gold inner line are gone.
- Inactive tabs have a dark outline.
- White button words carry a thicker dark stroke.
- Store cards: the price is a green tag with a lighter band and a dark outline.
- Old Theme: `ServerStorage.Theme_BeforeButtons30Nov`.

## Still different from the designers' work
- Their panels are light or brightly coloured with a white outer outline (a sticker look); ours are dark navy with one outline. Roblox allows one UIStroke per object, so a second outline needs a wrapper frame or drawn 9-slice art.
- Their words use a rounded cartoon font. The owner removed our cartoon font on 5 Nov, so ours stay Montserrat and Builder Sans.
- Their icons are drawn 2D art with outlines; ours are 3D renders.
- They draw pieces in Figma or Photoshop and import images. Ours are still built from frames and gradients, which caps how finished they can look.
