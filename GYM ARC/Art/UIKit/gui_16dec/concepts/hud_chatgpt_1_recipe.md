# HUD concept 1 (ChatGPT, 16 Dec): build recipe at 844x390

Image: `hud_chatgpt_1.png`. Blind baseline scores of the current HUD: ChatGPT 5.4/10, Gemini 4.2/10 (both: the plain boost text line is weakness #1).

**Shared plate**
- Face top→bottom: 0% #393D41, 25% #272A2E, 65% #191B1E, 100% #101214.
- Carbon texture: 45°, 2 px pitch, 6% opacity.
- Top bevel: 2 px #666A70 at 65%.
- Bottom lip: 3 px #08090B.
- Bottom-right chamfer: 15% of height. ChatGPT also drew a 10% top-left one; NOT used, since ours has ONE clipped corner.
- Outlines: outer 1 px #51545A, inner 1 px #08090B.
- Ember edge: #F17852, 1.5 px, on the top-right 35%, the bottom-centre 45% and the whole chamfer. Hot core #FFC49A 0.75 px. Outer glow #FF6428, 5 px, 30%.
- Shadow: black, 0/3 offset, 6 blur, 65%.
- Text: Montserrat ExtraBold, #F5F5F5, outline #08090B 1.2 px.

**Pieces**
- Currency plate 286x30: coins 112 (coin 19, text 15 px #FFD36C), EXP 174 (icon 18, number 14 px #FFAF72, rest white), a 25° separator. Audio 34x30.
- Tiles: left 60x46 (icon 32, label 11), top 48x36 (icon 23, label 9), gap 4. Icon well #15171A. Alert dot 12 px #F04444.
- Growth spurt card 188x48, padding 9, heading 12 px. Gauge housing 170x17 (#46494D→#17191C), track 162x11 #090B0D, 11 segments, 2 px gaps. Empty segment #303338→#191B1E. Fill #8CFFE4→#36D9B5→#129D83, outline #0D7564, glow 3 px #36D9B5 25%. Chevron/minus 28x23.
- Boost badges 26 tall (cash 118, stamina 150, legs 148), gap 7, icon 19, text 12 px white, chamfer 4, bottom ember 1.5 px at 85%, glow 4 px 25%. Icon tints: cash #FFD36C, stamina #39BFFF, legs #FFA05B.

**Motion**
- Press: 1 → 0.94 → 1 (65 + 110 ms).
- Growth fill: tween 300 ms Quart Out, glow pulsing 25 → 65 → 25%.
