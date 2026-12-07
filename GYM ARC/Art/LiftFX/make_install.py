"""Writes install.luau: one execute_luau run that installs LIFT FX sets in the GYM ARC place (Edit mode).
Run insert_asset 95654349504519 first (-> ReplicatedStorage.GymAssets.LiftFXSets)."""
import os
H = os.path.dirname(os.path.abspath(__file__))
rd = lambda f: open(os.path.join(H, f), encoding="utf-8").read()
L = lambda s: "[=====[" + ("\n" if s.startswith("\n") else "") + s + "]=====]"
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
local sets = RS:FindFirstChild("GymAssets") and RS.GymAssets:FindFirstChild("LiftFXSets")
table.insert(log, "sets:" .. (sets and #sets:GetChildren() or -1))
return table.concat(log, ", ")
'''
open(os.path.join(H, "install.luau"), "w", encoding="utf-8").write(out); print(len(out))
