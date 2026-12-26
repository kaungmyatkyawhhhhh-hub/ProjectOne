# Held items v3 (27 Dec 2026, gym-arc-older-look): offline, not uploaded
Shake, Titan, Auto Mix, Beast in the shapes of their approved menu pictures (`sheet_products_approved.png`, owner: "YES, those are so good"). They replace the gold lantern, horned globe, reactor and black-lid shaker of v2.
- Build: `build_items_v3.py`, check + pictures: `views_v3.py -- <item>` (closed, faces outward, 4 views from the exported file). `model_gate.py *.glb --max-tris 4000`: no FAIL.
- Triangles: Shake 3,648, Titan 3,172, Auto Mix 3,268, Beast 3,364. Shadows are in the corner colours; the label is its own piece with its picture (`labels/`).
- Same contract as v2 (`ItemService.buildHeld`): bottom centre at the pivot, front -Z, `<Item>__<Piece>`, `<Item>__Org`. No piece is called Glass or Liquid. Item ids stay (`MonsterMix` = Auto Mix).
- To put in with the new menus: upload after the owner's yes; `HeldItemAnimClient` TUBS gets `TitanSerum` and `BeastFormula` (they are powder tubs now: a scoop, not a chug); swap the old ones in Coach Dex's fridge (`Art/CoachDexShop/stock_dexshop.luau`, `detail/place_dexdetail.luau`); look at the grip in the hand.
