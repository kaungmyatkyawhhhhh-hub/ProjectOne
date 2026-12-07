"""Writes install.luau: one execute_luau run that installs LIFT FX sets in the GYM ARC place (Edit mode).
Run insert_asset 95654349504519 first (-> ReplicatedStorage.GymAssets.LiftFXSets)."""
import os
H = os.path.dirname(os.path.abspath(__file__))
rd = lambda f: open(os.path.join(H, f), encoding="utf-8").read()
L = lambda s: "[=====[" + ("\n" if s.startswith("\n") else "") + s + "]=====]"
SETS = [("Frost", "Frost Shatter", 149, "Ice spikes burst from the floor on every CRITICAL", "5"),
    ("Inferno", "Inferno Stomp", 299, "Flames erupt and lava cracks the floor", "9"),
    ("Thunder", "Thunder Slam", 449, "Lightning strikes down on your lift", "13"),
    ("Galaxy", "Galaxy Rift", 699, "A star rift opens under your feet", "16"),
    ("Gold", "Gold Titan", 999, "Gold pillars and a crown for the strongest lifts", "20")]
TAB, NL = chr(9), chr(10)
PASSLINES = (TAB + "-- (7 Dec, worker lift-fx) LIFT FX sets: Blender lift effects + CRITICAL chance while equipped (Config.LiftFX, LiftFXService)." + NL
    + TAB + "-- liftfx = the set key (the Store's LIFT FX tab shows these, not the normal pass grid). Id from the Creator Hub (nil = hidden)." + NL
    + "".join(TAB + '{ key = "LiftFX_%s", id = nil, liftfx = "%s", name = "%s", text = "LIFT FX: %s. +%s%% EXP on average while equipped (more CRITICAL reps).", price = %d },' % (k, k, n, l, c, pr) + NL
              for k, n, pr, l, c in SETS))
out = f'''-- LIFT FX install (worker lift-fx, 7 Dec 2026). Idempotent.
local RS, SS, SSS, SP = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService"), game:GetService("StarterPlayer")
local log = {{}}
local fx = RS.Shared.VFX.LiftFX
if not SS:FindFirstChild("LiftFX_Before7Dec") then local b = fx:Clone(); b.Name = "LiftFX_Before7Dec"; b.Parent = SS; table.insert(log, "backup") end
local cfg = RS.Shared.Config:FindFirstChild("LiftFX") or Instance.new("ModuleScript")
cfg.Name = "LiftFX"; cfg.Source = {L(rd("Config_LiftFX.luau"))}; cfg.Parent = RS.Shared.Config
fx.Source = {L(rd("LiftFX_v3.luau"))}
local svc = SSS:FindFirstChild("LiftFXService") or Instance.new("Script")
svc.Name = "LiftFXService"; svc.Source = {L(rd("LiftFXService.server.luau"))}; svc.Parent = SSS
-- server: CRITICAL chance comes from the equipped set
local ms = SSS.Server.MachineService
local old = "session.nextBig = math.random() < Gains.BigRep.Chance"
local new = "session.nextBig = math.random() < require(game:GetService(\\"ReplicatedStorage\\").Shared.Config.LiftFX).CritFor(player:GetAttribute(\\"LiftFX\\")) -- (7 Dec) LIFT FX set crit"
if ms.Source:find(old, 1, true) then ms.Source = ms.Source:gsub(old:gsub("%p", "%%%0"), (new:gsub("%%", "%%%%"))); table.insert(log, "server crit") end
-- client: rep pop on your own normal reps (LiftFX.Rep is a no-op with no set)
local mc = SP.StarterPlayerScripts.MachineClient
local a = "if state.big or state.testBig then require(Shared.VFX.LiftFX).Critical(character, model, mine) end"
local b2 = "if state.big or state.testBig then require(Shared.VFX.LiftFX).Critical(character, model, mine) elseif mine then require(Shared.VFX.LiftFX).Rep(character) end -- (7 Dec) LIFT FX rep pop"
if mc.Source:find(a, 1, true) then mc.Source = mc.Source:gsub(a:gsub("%p", "%%%0"), (b2:gsub("%%", "%%%%"))); table.insert(log, "client rep") end

-- Monetization.Passes: the 5 LIFT FX passes (hidden until they get ids)
local mon = RS.Shared.Config.Monetization
if not mon.Source:find("LiftFX_Frost", 1, true) then
	local i = mon.Source:find('{{ key = "HolidayPass"', 1, true)
	local ls = i and mon.Source:sub(1, i - 1):match(".*()" .. string.char(10))
	if ls then
		mon.Source = mon.Source:sub(1, ls) .. [=[{PASSLINES}]=] .. mon.Source:sub(ls + 1)
		table.insert(log, "passes")
	else table.insert(log, "PASSES ANCHOR MISSING") end
end
local sets = RS:FindFirstChild("GymAssets") and RS.GymAssets:FindFirstChild("LiftFXSets")
table.insert(log, "sets:" .. (sets and #sets:GetChildren() or -1))
return table.concat(log, ", ")
'''
open(os.path.join(H, "install.luau"), "w", encoding="utf-8").write(out); print(len(out))
