# Store AURAS paintover: build recipe (ChatGPT, 7 Dec 2026)

Target image: `store_auras_target_chatgpt.png` (our v3 AURAS tab + Gym League, Anime Vanguards, PS99 and TDS shops as references).
Owner, 7 Dec: "it looks like it could be way better in comparison to other games. our shop look too basic".
Prompt: the founder's list (flat dark box, same-looking cards, quiet North Star, duplicate detail panel, cut-off row, plain tabs).

## What the target does (the build list, worst problem first)
1. **Window:** a forged steel frame (outer #353C49, inner #1B202C, bevel light #A7B0C2, shadow #080B12), gold trim at the corners (#D99A24, edge #FFE7A0), bolts and chamfered corners. Interior #10131D. Baked as a 9-slice image, not code rectangles.
2. **Header:** a STORE plaque with a barbell (plates on both ends), silver-white italic heavy text, overhanging the frame top. About 52% of the window wide. Baked art.
3. **Tabs:** an icon on each tab (ticket, flame, dumbbell, coins); the selected tab gold (#FFE977 to #EFA600, text #352000); the others steel (#343C4D to #171B27, rim #69758B); a red dot on AURAS (#FF5545, white outline).
4. **North Star card (about 33% of the content width, full height):**
   - gold frame (#E9A323 / #FFDA61, rim 4-5 px, glow #FFB000);
   - a LIMITED laurel plaque;
   - the art at 48% of the height, with a slow rotating energy ring and sparkles;
   - NORTH STAR in big italic, a REAL stock bar (fill = left / total, gold #FFE05C to #B87509 on #24190B), and "ON SALE UNTIL 7 JAN" in #FFE16A;
   - 2x2 perk tiles (#37313A to #17161C, rim #B68739) with an icon and big numbers;
   - a big green 799 button.
5. **Small aura cards:**
   - a per-rarity back gradient and rim:
     | Rarity | Back | Rim |
     |---|---|---|
     | Limited | #382039 → #392605 | #FFD15A |
     | Mythic | #4B101C → #19090E | #FF495A |
     | Epic | #35145D → #140C29 | #BB65FF |
     | Rare | #123B76 → #0A122B | #419FFF |
   - the art edge to edge in the upper 65%, the name over a dark fade;
   - a gold perk pill (#FFF18A to #E5A000, text #291800);
   - a green price button (16% of the card height, 88% wide).
6. **Left panel:** no longer a copy of the hero. "AURA INFO" (equip for perks, buff nearby, limited = numbered) plus a RARITY KEY. Quiet, no glow. On a phone: collapses into an info button.
7. **Footer:** small. "OTHER SHOPS:" + two small steel pills (COACH DEX, PUMP SHOP).
8. **Fonts:** GothamBlack (italic for the titles), white with dark outlines; perk pills dark text, no outline.
9. **Motion:**
   - North Star: frame pulse 2.8 s, ring rotation 12 s, a shine every 5 s, star twinkles.
   - Small cards: rim pulse ±8%, offsets randomised, never in sync.
   - Selected tab: breathes on 3 s.
   - The motion stops when the Store closes.

## Honesty corrections (ours, applied)
- The stock bar is the real LimitedService value (500/500 means full). The end date is the real one.
- A NEW ribbon only on an aura that is really new; none for now. The rarity is each aura's real rarity.
- Perk words come from Config (aura.bonus / the north-star worker's words), never hardcoded.
