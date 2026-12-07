"""Writes install_ft.luau: one execute_luau run (Edit) for the FROST TITAN VFX. Before it: insert_asset 135789803341988
(Model) into ServerStorage as "FrostTitanVFX_raw". Idempotent. Also refreshes Config.LiftFX + Shared.VFX.LiftFX (the
FrostTitan kit, chosen by the worn skin)."""
import os
H = os.path.dirname(os.path.abspath(__file__))
LF = os.path.join(H, "..", "LiftFX")
rd = lambda p: open(p, encoding="utf-8").read()
L = lambda s: "[=====[" + ("\n" if s.startswith("\n") else "") + s + "]=====]"
out = f'''-- FROST TITAN VFX install (worker lift-fx, 7 Dec 2026). Idempotent.
local RS, SS, SP = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("StarterPlayer")
local log = {{}}
-- 1. meshes: flatten the imported model into GymAssets.FrostTitanVFX (6 MeshParts FT_*)
local raw = SS:FindFirstChild("FrostTitanVFX_raw") or workspace:FindFirstChild("FrostTitanVFX_raw")
if raw then
	local lib = Instance.new("Folder"); lib.Name = "FrostTitanVFX"
	local n = 0
	for _, d in raw:GetDescendants() do
		if d:IsA("MeshPart") then
			local name = d.Name:gsub("_Node$", "")
			if not name:match("^FT_") and d.Parent and d.Parent:IsA("Model") then name = d.Parent.Name:gsub("_Node$", "") end
			if name:match("^FT_%a+$") and not lib:FindFirstChild(name) then
				local p = d:Clone()
				for _, c in p:GetChildren() do c:Destroy() end
				p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = name, true, false, false, false, false
				p.Parent = lib; n += 1
			end
		end
	end
	local old = RS.GymAssets:FindFirstChild("FrostTitanVFX"); if old then old:Destroy() end
	lib.Parent = RS.GymAssets
	raw:Destroy()
	table.insert(log, "meshes:" .. n)
end
-- 2. the client module + the LocalScript
local vfx = RS.Shared.VFX
local m = vfx:FindFirstChild("FrostTitanFX") or Instance.new("ModuleScript")
m.Name = "FrostTitanFX"; m.Source = {L(rd(os.path.join(H, "FrostTitanFX.luau")))}; m.Parent = vfx
local sps = SP.StarterPlayerScripts
local c = sps:FindFirstChild("FrostTitanClient") or Instance.new("LocalScript")
c.Name = "FrostTitanClient"; c.Source = {L(rd(os.path.join(H, "FrostTitanClient.client.luau")))}; c.Parent = sps
table.insert(log, "fx+client")
-- 3. the lift kit by skin (Config.LiftFX FrostTitan + BySkin, LiftFX.ForPlayer)
RS.Shared.Config.LiftFX.Source = {L(rd(os.path.join(LF, "Config_LiftFX.luau")))}
RS.Shared.VFX.LiftFX.Source = {L(rd(os.path.join(LF, "LiftFX_v3.luau")))}
table.insert(log, "liftkit")
local lib = RS.GymAssets:FindFirstChild("FrostTitanVFX")
table.insert(log, "lib:" .. (lib and #lib:GetChildren() or -1))
return table.concat(log, ", ")
'''
open(os.path.join(H, "install_ft.luau"), "w", encoding="utf-8").write(out); print(len(out))
