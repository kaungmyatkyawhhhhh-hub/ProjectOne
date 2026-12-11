-- (9 Dec, slot 12) on a 667 px phone TOP/PASS drew under the EXP pill: makeRoom let only 2 tiles step aside, and PASS
-- made the row 5-6 tiles. Now every tile left of DAILY may step aside (leftmost first). Run in Edit; asserts its anchor.
local s = game.ReplicatedStorage.Shared.UI.TopBar
local src = s.Source
local old = "\t-- at most the first two (TOP, XMAS): DAILY and SETTINGS always stay\n\twhile hide < math.min(2, #tiles - 2) and"
local a, b = src:find(old, 1, true)
assert(a and not src:find(old, b, true), "anchor")
local new = "\t-- (9 Dec, slot 12: on a 667 px phone TOP/PASS drew under the EXP pill once PASS joined the row and only two could\n\t-- step aside) any tile left of DAILY may step aside, leftmost first (TOP, XMAS, PASS, SHOW); DAILY and SETTINGS always stay\n\twhile hide < #tiles - 2 and"
s.Source = src:sub(1, a - 1) .. new .. src:sub(b + 1)

-- PASS's order 1.5 was cut to LayoutOrder 1 and tied with XMAS (random order, random which steps aside first)
src = s.Source
old = "\tentry.button.LayoutOrder = cfg.order\n"
a, b = src:find(old, 1, true)
assert(a and not src:find(old, b, true), "anchor 2")
new = "\tentry.button.LayoutOrder = math.round(cfg.order * 10) -- (9 Dec) x10: PASS's 1.5 was cut to 1 and tied with XMAS\n"
s.Source = src:sub(1, a - 1) .. new .. src:sub(b + 1)
