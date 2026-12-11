# Builds apply_xpass.lua: one Studio (Edit) script that installs the Christmas Pass. Every anchor must match exactly once;
# re-running is safe (each edit checks its marker first). DRY = true only checks.
import pathlib
here = pathlib.Path(__file__).parent
def lb(name):
    s = (here / name).read_text(encoding="utf-8")
    assert "]==]" not in s
    return "[==[" + s + "]==]"
lua = r'''
local DRY = true
local log = {}
local function run()
local RS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService")
local Shared, Server = RS.Shared, SSS.Server
-- (log is outside run)
local function patch(inst, marker, anchor, text, where)
	local src = inst.Source
	if src:find(marker, 1, true) then table.insert(log, "skip (done) " .. inst.Name .. ": " .. marker) return end
	local a, b = src:find(anchor, 1, true)
	assert(a, inst.Name .. ": anchor missing: " .. anchor)
	assert(not src:find(anchor, b + 1, true), inst.Name .. ": anchor twice: " .. anchor)
	local new = if where == "before" then src:sub(1, a - 1) .. text .. src:sub(a) else src:sub(1, b) .. text .. src:sub(b + 1)
	if not DRY then inst.Source = new end
	table.insert(log, (DRY and "ok (dry) " or "patched ") .. inst.Name .. ": " .. marker)
end
local function module(parent, name, class, src)
	local m = parent:FindFirstChild(name)
	if not m then m = Instance.new(class) m.Name = name if not DRY then m.Parent = parent end end
	if not DRY then m.Source = src end
	table.insert(log, (DRY and "ok (dry) " or "wrote ") .. parent.Name .. "." .. name)
end
-- 1-2, 9: the three new scripts
module(Shared.Config, "XmasPass", "ModuleScript", Cfg)
module(Server, "XmasPassService", "ModuleScript", Svc)
module(game.StarterPlayer.StarterPlayerScripts, "XmasPassClient", "LocalScript", Cli)
-- 3: Main starts it
patch(SSS.Main, '"XmasPassService"', 'table.insert(OPTIONAL_SERVICES, "PassSocialService")',
	'\ntable.insert(OPTIONAL_SERVICES, "XmasPassService") -- (9 Dec, payer-conversion: CHRISTMAS PASS, Config/XmasPass)', "after")
-- 4: the products (ids drop in later; nil = hidden)
patch(Shared.Config.Monetization, 'key = "XPass_Premium"', '{ key = "Gift_Pumped",',
	'-- (9 Dec, owner "Yes, build it") CHRISTMAS PASS: premium row (Holiday Pass owners have it free) and level skips\n'
	.. '\t{ key = "XPass_Premium", id = nil, store = false, xpass = "premium", name = "Christmas Pass Premium", price = 399 },\n'
	.. '\t{ key = "XPass_Skip1", id = nil, store = false, xpass = "skip", levels = 1, name = "Christmas Pass +1 Level", price = 49 },\n'
	.. '\t{ key = "XPass_Skip5", id = nil, store = false, xpass = "skip", levels = 5, name = "Christmas Pass +5 Levels", price = 199 },\n\t', "before")
-- 5: receipts
patch(Server.MonetizationService, "XmasPassService", "\tif product.gift then return require(script.Parent.PassSocialService)",
	"\tif product.xpass then return require(script.Parent.XmasPassService).Grant(player, product) end -- (9 Dec, CHRISTMAS PASS)\n", "before")
-- 6: Advent hooks: canes earned -> pass points, a present opened -> the daily challenge, pay() shared for pass rewards
patch(Server.AdventService, 'Fire("Canes"', "\tx.canes = math.floor(x.canes + amount + 0.5)\n\tsave(player, x)",
	'\tpcall(function() require(script.Parent.GameEvents).Fire("Canes", player, amount, { source = source }) end) -- (9 Dec, CHRISTMAS PASS points)\n', "before")
patch(Server.AdventService, "AdventService.PayReward", "local function claimDay(player: Player, day: number, restored: boolean): boolean",
	"AdventService.PayReward = pay -- (9 Dec) the Christmas Pass pays its levels the same way\n\n", "before")
-- 6b: an opened present counts for the daily challenge (added during the 9 Dec apply)
patch(Server.AdventService, 'Fire("AdventOpened"', 'pcall(function() require(script.Parent.Analytics).SessionStep(player, "Advent", 2) end) -- (6 Dec: Advent funnel)
',
	'	if not restored then pcall(function() require(script.Parent.GameEvents).Fire("AdventOpened", player, 1, { day = day }) end) end -- (9 Dec, CHRISTMAS PASS daily challenge)
', "after")
-- 7: LIFT-OFF places
patch(Server.MaxOutService, '"LiftOffPlaced"', "for place, entry in ipairs(podium) do -- (4 Dec) analytics: who lifted in each LIFT-OFF and where they placed",
	'\n\t\t\t\tpcall(function() require(script.Parent.GameEvents).Fire("LiftOffPlaced", entry.player, 1, { place = place }) end) -- (9 Dec, CHRISTMAS PASS quests)', "after")
-- 8: the top tile
patch(Shared.UI.TopBar, "XPass =", 'Advent = { order = 1, text = "XMAS", icon = "gift", face = "#A32633", edge = "#FF6F7D" },',
	'\n\tXPass = { order = 1.5, text = "PASS", icon = "star", face = "#1E7A3C", edge = "#5BE38A" }, -- (9 Dec, CHRISTMAS PASS)', "after")
end
for _, src in ipairs({ Cfg, Svc, Cli }) do local f, err = loadstring(src) assert(f, err) end
run() -- every anchor checked, nothing written yet
if not %APPLY% then return "CHECK ONLY:\n" .. table.concat(log, "\n") end
DRY, log = false, {}
run()
return table.concat(log, "\n")
'''

head = "local Cfg = " + lb("Config_XmasPass.lua") + "\nlocal Svc = " + lb("XmasPassService.lua") + "\nlocal Cli = " + lb("XmasPassClient.lua") + "\n"
for name, apply in (("apply_xpass_check.lua", "false"), ("apply_xpass.lua", "true")):
    (here / name).write_text(head + lua.replace("%APPLY%", apply), encoding="utf-8")
print("ok", len(head) + len(lua))
