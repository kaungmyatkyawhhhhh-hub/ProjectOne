"""Writes install.luau: one execute_luau run (Edit) that installs the LIFT EFFECT KITS for limited auras.
Owner correction 7 Dec: no sold LIFT FX sets (no passes, no Store tab, no crit change). The worn aura's kit plays.
Before it: insert_asset 98001459720976 as ServerStorage.LiftFXSets_v4_raw (the v4 meshes); the install swaps them in."""
import os
H = os.path.dirname(os.path.abspath(__file__))
rd = lambda f: open(os.path.join(H, f), encoding="utf-8").read()
L = lambda s: "[=====[" + ("\n" if s.startswith("\n") else "") + s + "]=====]"
swap = rd("swap_v4.luau").replace("return \"swapped v4: \" .. n .. \" pieces\"", "table.insert(log, \"meshes v4:\" .. n)")
out = f'''-- LIFT EFFECT KITS install (worker lift-fx, 7 Dec 2026). Idempotent.
local RS, SS, SSS, SP = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService"), game:GetService("StarterPlayer")
local log = {{}}
local fx = RS.Shared.VFX.LiftFX
if not SS:FindFirstChild("LiftFX_Before7Dec") then local b = fx:Clone(); b.Name = "LiftFX_Before7Dec"; b.Parent = SS; table.insert(log, "backup") end
local cfg = RS.Shared.Config:FindFirstChild("LiftFX") or Instance.new("ModuleScript")
cfg.Name = "LiftFX"; cfg.Source = {L(rd("Config_LiftFX.luau"))}; cfg.Parent = RS.Shared.Config
fx.Source = {L(rd("LiftFX_v3.luau"))}
-- the cancelled sold-sets service, if an earlier install put it in
local svc = SSS:FindFirstChild("LiftFXService"); if svc then svc:Destroy(); table.insert(log, "old service removed") end
-- client: the kit's rep pop on your own normal reps (LiftFX.Rep is a no-op without a kit)
local mc = SP.StarterPlayerScripts.MachineClient
local a = "if state.big or state.testBig then require(Shared.VFX.LiftFX).Critical(character, model, mine) end"
local b2 = "if state.big or state.testBig then require(Shared.VFX.LiftFX).Critical(character, model, mine) elseif mine then require(Shared.VFX.LiftFX).Rep(character) end -- (7 Dec) limited aura lift kit: rep pop"
-- (north-star 7 Dec) MachineClient is over the 200K `.Source =` limit: write it through ScriptEditorService
if mc.Source:find(a, 1, true) then
	local src = mc.Source:gsub(a:gsub("%p", "%%%0"), (b2:gsub("%%", "%%%%")))
	game:GetService("ScriptEditorService"):UpdateSourceAsync(mc, function() return src end)
	table.insert(log, "client rep")
end
if SS:FindFirstChild("LiftFXSets_v4_raw") or workspace:FindFirstChild("LiftFXSets_v4_raw") then
do
{swap}
end
end
local sets = RS:FindFirstChild("GymAssets") and RS.GymAssets:FindFirstChild("LiftFXSets")
table.insert(log, "sets:" .. (sets and #sets:GetChildren() or -1))
return table.concat(log, ", ")
'''
open(os.path.join(H, "install.luau"), "w", encoding="utf-8").write(out); print(len(out))
