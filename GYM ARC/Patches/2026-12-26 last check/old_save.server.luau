-- An old player's save, for the last check. Temporary data only: it refuses a real save.
-- BEFORE Play, in Edit: FreshPlayer, TestHallOfFame, TestQuiet = true; TestStars = 2; TestDataVersion = 0.
--   (the game then loads it through its own path: stars, alters -> Legend, Growth Spurt 25 (rules of 25 Dec), save version 0 -> 3)
--   Clear the four Test ones in Edit right after Play starts.
-- THEN plant this as a Script in the Server's ServerScriptService (it shares the game's modules; gone after Stop).
-- It adds what the load path can't make: skins, a saved gift, the limited copies. It writes no DataStore.
-- NOT used on purpose: TestGiftInbox (writes the real gift inbox; temporary data never empties it) and TestReceipt.
local Players = game:GetService("Players")
local Server = game:GetService("ServerScriptService").Server
local PlayerData = require(Server.PlayerData)
local Alters = require(game:GetService("ReplicatedStorage").Shared.Config.Alters)
local player = Players:GetPlayers()[1] or Players.PlayerAdded:Wait()
while not player:GetAttribute("DataLoaded") do task.wait(0.5) end
assert(not PlayerData.IsPersistent(player), "real save: not touched")
local data = PlayerData.Get(player)

local function put(key, value) PlayerData.SetTable(player, key, value) end
PlayerData.GrantVariant(player, "Zombie")
PlayerData.GrantVariant(player, "Inferno") -- worn
local xmas = type(data.xmas) == "table" and table.clone(data.xmas) or {}
xmas.unlocks = type(xmas.unlocks) == "table" and table.clone(xmas.unlocks) or {}
xmas.unlocks.FrostTitan = true
put("xmas", xmas)
put("giftCredits", { VIP = 1 }) -- paid earlier, not sent yet
player:SetAttribute("GiftCredit_VIP", 1)
local hook = game:GetService("ServerStorage"):WaitForChild("LimitedTest", 20)
for _, key in { "NorthStar", "NorthStarGauntlets" } do print("[OLD SAVE] limited", key, hook:Invoke("grant", player, key)) end

-- run again after a respawn, a skin change or a shop visit: _G is per script, so it is an attribute switch
local function check()
	local d = PlayerData.Get(player)
	local want = {
		{ "save version 3", d.dataVersion == 3 },
		{ "2 earned stars kept (4 shown)", type(d.fame) == "table" and d.fame.baseStars == 2 },
		{ "Growth Spurt 25 (a Legend)", d.growthSpurts == 25 },
		{ "waiting picks paid in coins", type(d.runCards) == "table" and d.runCards.sunset == true },
		{ "skin Zombie", Alters.OwnsVariant(d, "Zombie") },
		{ "skin Inferno", Alters.OwnsVariant(d, "Inferno") },
		{ "skin Frost Titan", Alters.OwnsVariant(d, "FrostTitan") },
		{ "saved VIP gift", type(d.giftCredits) == "table" and d.giftCredits.VIP == 1 },
		{ "North Star copy 7", type(d.limiteds) == "table" and type(d.limiteds.NorthStar) == "table" and d.limiteds.NorthStar.serial == 7 },
		{ "Gauntlets copy 7", type(d.limiteds) == "table" and type(d.limiteds.NorthStarGauntlets) == "table" and d.limiteds.NorthStarGauntlets.serial == 7 },
		{ "North Star aura owned", type(d.auras.owned) == "table" and d.auras.owned.NorthStar ~= nil },
		{ "475,000 coins or more", (d.coins or 0) >= 475000 },
	}
	for _, w in want do print("[OLD SAVE]", if w[2] then "PASS" else "FAIL", w[1]) end
end
task.wait(1)
check()
workspace:GetAttributeChangedSignal("OldSaveCheck"):Connect(check)
