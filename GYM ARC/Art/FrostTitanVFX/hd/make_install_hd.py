"""Writes hd/install_hd.luau: one execute_luau run (Edit) for the Frost Titan HD ice. Before it: insert_asset 112560832872234
(Model) into ServerStorage as "FrostTitanHD_raw". Adds the 9 HD meshes (HDS_/HDT_/HDC_ Shell/Core/Crack, Blender layout kept)
to GymAssets.FrostTitanVFX and refreshes FrostTitanFX + FrostTitanClient. Idempotent."""
import os
H = os.path.dirname(os.path.abspath(__file__)); P = os.path.dirname(H)
rd = lambda p: open(p, encoding="utf-8").read().replace("\r\n", "\n")
L = lambda s: "[=====[" + ("\n" if s.startswith("\n") else "") + s + "]=====]"
out = f'''-- FROST TITAN HD install (worker lift-fx, 7 Dec 2026). Idempotent.
local RS, SS, SP = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("StarterPlayer")
local log = {{}}
local lib = RS.GymAssets:FindFirstChild("FrostTitanVFX")
local raw = SS:FindFirstChild("FrostTitanHD_raw") or workspace:FindFirstChild("FrostTitanHD_raw")
if raw and lib then
	local n = 0
	for _, d in raw:GetDescendants() do
		if d:IsA("MeshPart") then
			local name = d.Name:gsub("_Node$", "")
			if not name:match("^HD%u_") and d.Parent and d.Parent:IsA("Model") then name = d.Parent.Name:gsub("_Node$", "") end
			if name:match("^HD%u_%a+$") then
				local old = lib:FindFirstChild(name); if old then old:Destroy() end
				local p = d:Clone()
				for _, c in p:GetChildren() do c:Destroy() end
				p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = name, true, false, false, false, false
				p.Parent = lib; n += 1
			end
		end
	end
	raw:Destroy()
	table.insert(log, "hd meshes:" .. n)
end
local vfx = RS.Shared.VFX
local m = vfx:FindFirstChild("FrostTitanFX") or Instance.new("ModuleScript")
m.Name = "FrostTitanFX"; m.Source = {L(rd(os.path.join(P, "FrostTitanFX.luau")))}; m.Parent = vfx
local sps = SP.StarterPlayerScripts
local c = sps:FindFirstChild("FrostTitanClient") or Instance.new("LocalScript")
c.Name = "FrostTitanClient"; c.Source = {L(rd(os.path.join(P, "FrostTitanClient.client.luau")))}; c.Parent = sps
table.insert(log, "scripts ok")
return table.concat(log, " | ")
'''
open(os.path.join(H, "install_hd.luau"), "w", encoding="utf-8", newline="\n").write(out)
print(len(out))
