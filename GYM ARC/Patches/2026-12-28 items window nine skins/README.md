# 28 Dec 2026: Items window, nine real skins (v5238)

**Asked:** "Yes, build it" (Items window, 27 Dec) and "Why is there so many skins, there is suppose to be only the robux paid and limited and exclusive skins" (28 Dec).

- **Page:** Inferno, Black Marble, Frostbite, Patina, Rose Gold (Robux), Olympian (Top 3), Gingerbread, Frost Titan (Christmas), Zombie (only if owned or on sale). Big cards: picture, name, how to get it, what it gives, EXCLUSIVE tag, YOURS when owned.
- **The 25 old looks** can't be put on or seen anywhere; an old save wearing one shows the normal body. `data.alter` is never changed. One switch: `Alters.OldSkins`.
- **Nobody in the game wears an old look:** no NPC, trainer or statue. Their surfaces and pictures need not load.
- **Trying on:** close, another tab or Go to Shop puts your own look back. The normal body with its head stands there until the skin is ready.
- **Old words gone:** ALTER box in the profile, "ALTER n" on the Hall of Fame wall, alter lines in News, "Alter Effects" is "Skin Effects".
- **Part 1 (in since v5224):** Bag 30 boxes instead of 103, own picture for every card, auras as light shapes, tank tops off sale with coins back once, pages made on opening and removed on closing.

| phone mode | before (v5210) | now |
|---|---|---|
| GUI things of Items at join | 234 to 912 | 37 |
| things with the Bag open | 5,067 | 715 |
| kept after closing | 3,563 | 37 |
| worst frame, first opening | 227 to 467 ms | 94 ms (standing still: 86) |
| worst frame, later openings | 85 to 252 ms | 31 to 45 ms (standing still: 31 to 43) |

**Checks:** `skins` and `icons` fail on v5224, pass now. `patches.luau` holds every change as old text, new text.
**Known:** a new skin needs 7 to 9 s the first time (`SkinReady` waits so no bare skin shows). Bought shorts are not paid back. Real phone not tested.
