# Christmas reward overlap (10 Dec 2026)

**Owner bug:** "some items in christmas rewards, climb, present, saturday are same as the ones in pass"

**Source:** the place's `Config.XmasPass` and `Config.Advent`, read in Edit on 10 Dec.

**Rule (founder):**
- Every item has ONE home.
- The Pass keeps its items.
- A duplicate somewhere else is swapped for something of the same value; nothing is removed without a replacement.
- Players who already own a duplicate keep it.

## Every Christmas reward, by source

**"Value"** = its cane price in the Christmas shop (an unlock you already own pays this back, AdventService.PayReward).

### Christmas Pass (40 levels: a free row and a premium row)
- **Cosmetics:**
  - Santa Hat (premium, level 10) ⚠ DUP
  - Frost Scarf (premium, level 15) ⚠ DUP
  - Gingerbread skin (free, level 20) ⚠ DUP
  - Candy Cane Aura (premium, level 25) ⚠ DUP
  - FROST GRIP and CHRISTMAS CROWN capstones (level 40): only in the Pass
- **Consumables:**
  - coins, canes, DNA;
  - Gains/Stamina Supp, Shake;
  - Titan Serum, Monster Mix, Beast Formula.

### Advent calendar (24 days, free)
- **Cosmetics:**
  - day 14 Gingerbread skin ⚠ DUP (Pass + Shop)
  - day 21 Santa Hat ⚠ DUP (Pass + Shop)
  - day 24 Frost Titan skin: also in the Shop (750). Not a Pass item; it pays 750 canes back if you already own it.
- **Consumables:**
  - coins, canes, DNA;
  - Protein Powder, Shake, Pre-Workout;
  - Beast Formula, Monster Mix, Creatine, Titan Serum, Elite Pre-Workout.

### Candy Cane Shop
- Santa Hat (40) ⚠ DUP (Pass + Advent)
- Gingerbread (200) ⚠ DUP (Pass + Advent)
- Frost Titan (750): see Advent day 24

### Blizzard Climb
- step 1: Frost Scarf (400) ⚠ DUP (Pass)
- step 2: Blizzard Aura (1,500): only here
- step 3: Blizzard Crown (5,000): only here

### Frost Present (100 canes, random)
- coins, Pre-Workout, Beast Formula, DNA, Titan Serum, Elite Pre-Workout + coins
- No cosmetics, so no dup.

### Saturday drops
- 12 Dec: Candy Cane Aura (800) ⚠ DUP (Pass)
- 19 Dec, 26 Dec and 2 Jan: no item yet

**Consumables** (coins, canes, DNA, supplements, shakes, serums) are currencies that stack. Being in several sources is how they're meant to work, so they're not counted as duplicates.

**The 4 duplicated cosmetics** (Santa Hat, Frost Scarf, Gingerbread, Candy Cane Aura) appear in 7 places outside the Pass.

## Swaps (the Pass keeps all 4)

| Where | Was | Becomes | Value | Status |
|---|---|---|---|---|
| Advent day 14 | Gingerbread skin + 50 canes | **250 CANDY CANES** (big day) | 50 + 200 = 250 | done v3601 |
| Advent day 21 | Santa Hat + 60 canes | **2 DNA + 60 CANDY CANES** (big day) | hat 40 ≈ 1 DNA* | done v3601 |
| Shop | Santa Hat (40) | out of the Shop (Advent.Retired; owners keep, not buyable) | | done v3601 |
| Shop | Gingerbread (200) | out of the Shop (Advent.Retired) | | done v3601 |
| Climb step 1 | Frost Scarf (400) | **Blizzard Board** (back item, +4% EXP) | 400 | done v3604 |
| Saturday 12 Dec | Candy Cane Aura (800) | **Fairy Lights Aura** (+5% EXP) | 800 | done v3604 |

\* **DNA vs canes:** in the Frost Present (100 canes), DNA comes 1 time in 10. A hat worth 40 canes is less than 1 DNA token, so 2 DNA is generous; that's fine for a "big" day.

**Every Christmas cosmetic in the game is already used.** These are:
- the Santa Hat, Frost Scarf and Blizzard Crown accessories;
- the Gingerbread and Frost Titan skins;
- the Blizzard and Candy Cane auras.

So a buy slot can't be swapped for "another item" without new art. A buy slot also can't take canes back (it's a cane spend). The options are in the report to the founder.

## Applied (v3601, founder picked (b))
- Advent days 14 and 21 swapped as in the table.
- Santa Hat and Gingerbread moved to `Advent.Retired`. They stay in ShopById, so owners keep and wear them, the Pass refund still works, and `buy()` refuses them.
- The Shop now has Frost Titan only. A single card is a centred 46% card; no divide by 0.
- Texts: the Gingerbread skin card says "Christmas Pass"; the update notes no longer list the Santa hat or Gingerbread as shop items.
- Not changed: Frost Titan is still in both the Shop (750) and Advent day 24. It's not a Pass item, and anyone who already owns it gets the 750 canes back on day 24 (by design).
- v3605: the 'how to get' texts for the Santa Hat, Frost Scarf and Candy Cane Aura now say Christmas Pass (premium level 10 / 15 / 25). **Every overlap is closed.**
