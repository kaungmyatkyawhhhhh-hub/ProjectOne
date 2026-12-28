-- Server datamodel, in a Play (FreshPlayer on): a full-size player with everything owned, long name, big numbers.
-- execute_luau does not share the game's modules, so this plants a real Script.
local s = Instance.new("Script") s.Name = "ZZ_Setup"
s.Source = [==[
local p = game.Players:GetPlayers()[1]
local PD = require(game.ServerScriptService.Server.PlayerData)
assert(not PD.IsPersistent(p), "REAL save")
local C = game.ReplicatedStorage.Shared.Config
PD.AddCoins(p, 987654321) PD.BuyBar(p, "Iron") PD.SetStat(p, "beatNed", 1)
task.wait(1)
game.ServerStorage:WaitForChild("Admin"):Invoke("spurts", p.Name, 25)
task.wait(2)
local function fill(key, change) local t = table.clone(PD.Get(p)[key] or {}) change(t) PD.SetTable(p, key, t) end
fill("cosmetics", function(t) t.owned = table.clone(t.owned or {})
	for _, item in ipairs(require(C.Cosmetics).Items) do t.owned[item.id] = t.owned[item.id] or true end
	for _, x in ipairs(require(C.Body).ShortsColors) do t.owned["Shorts_" .. x.id] = true end
	for _, x in ipairs(require(C.Body).Tops) do t.owned["Top_" .. x.id] = true end end)
fill("xmas", function(t) t.unlocks = table.clone(t.unlocks or {}) for _, item in ipairs(require(C.Seasonal).Items) do t.unlocks[item.id] = true end t.unlocks.Gingerbread, t.unlocks.FrostTitan = true, true end)
fill("alter", function(t) t.highest, t.variants = 30, {} for _, v in ipairs(require(C.Alters).Variants) do t.variants[v.id] = true end end)
fill("olympian", function(t) t.earned = true end)
fill("items", function(t) for _, item in ipairs(require(C.Boosts).Items) do t[item.id] = 999 end end)
for _, l in ipairs(require(C.Limiteds).List) do p:SetAttribute("Limited_" .. l.key, 7) end
local d = PD.Get(p)
d.onboarding.tutorialStep = require(C.Onboarding).Done
PD.SetTable(p, "onboarding", d.onboarding)
PD.SetSettings(p, { hints = "Off" })
pcall(PD.MarkOpenGuidesSeen, d)
p.Character.Humanoid.DisplayName = "WWWWWWWWWWWWWWWWWWWW"
workspace:SetAttribute("TestLiftTotal", 45000)
]==]
s.Parent = game.ServerScriptService
task.wait(14)
return "set up"
