-- test_places.lua: server/Places.lua: the price, the distance, a player without cash, a quick second tap (python tools/jobs/test_client.py)
local P, got = require("PlaceUses"), 0
local cash = { Cash = 500 }
stubs.PlayerData = { get = function() return cash end, addCash = function(_, n) cash.Cash = cash.Cash + n end }
local root = { Position = P.ById.kfc.pos }
stubs.Who = { walking = function() return root end }
local S = require("Places")
local Luxe = { fire = function() got = got + 1 end }
local me = Instance.new("Folder")
local function ok(w, v) print((v and "ok   " or "FAIL ") .. w) if not v then bad = bad + 1 end end
ok("the gem shop from the third floor: no", not S.use(me, "gems", Luxe).ok)
ok("chicken: paid", S.use(me, "kfc", Luxe).ok and cash.Cash == 310)
ok("a second at once: no", not S.use(me, "kfc", Luxe).ok and cash.Cash == 310)
R.run(5) cash.Cash = 100
ok("too little cash: no, and nothing taken", S.use(me, "kfc", Luxe).poor and cash.Cash == 100)
root.Position = P.ById.gems.pos
ok("the gems' page", S.use(me, "gems", Luxe).ok and got == 1)
ok("rubbish", not S.use(me, {}, Luxe).ok and not S.use(me, "nowhere", Luxe).ok)
local seen = {}
for _, p in ipairs(P.List) do
	if p.label then ok(p.name .. " sells something of its own: " .. p.label, not seen[p.label]) seen[p.label] = true end
end
