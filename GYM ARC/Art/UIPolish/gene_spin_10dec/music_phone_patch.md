# Music pill on phones (owner live bug, 10 Dec): diagnosis + patch, prepared offline

**Why it's gone:** `MusicPlayerClient.refresh` does `main:setEnabled(not narrow())` with `narrow = ViewportSize.X < 1000`. That was put in on 9 Dec (a06 sim) because even the glyph pushed the CHRISTMAS ADVENT tile out of the right row. The volume card is also off on narrow screens (`volGui.Enabled = not narrow()`). Nothing in TopbarPlus hides it; it's our own phone check.

**Smallest fix:**
- On narrow screens the pill shows glyph-only: `setLabel("")`, speaker / mute glyph, the same TopbarPlus pill look as coins.
- A tap opens the same player (BACK / PLAY / NEXT / station + the VOLUME kit card).
- Overlap is impossible: TopBar.makeRoom already shrinks the tiles to at least 85%, then steps the ranked tiles aside (TOP, XMAS, SHOW, PASS) into their MENU drawer copies. DAILY and SETTINGS never step aside.
- Cost: on the narrowest phones one ranked tile (TOP first) may sit in MENU instead of the top row.
