--[[ KitToneApply.luau (Studio, Edit; 2026-12-26): puts kit_tone.py's meshes (calmer nets and awnings) into
ReplicatedStorage.YgnKit.Templates, sets the thin-detail classes to RenderFidelity Precise (Automatic drops the bars,
frames and arches of the merged panels, worst on phones) and stops the railings' tiny shadows (-34% shadow draws,
measured in Ngu Wa Street). Also the lighter mould picture and the shells' colours. Undo: attribute Before26Dec. ]]
local IDS = { 85465111048442, 140662527556219, 109395729075829 }
local T = game.ReplicatedStorage.YgnKit.Templates
local swapped, missing = 0, {}
for _, id in IDS do
	local model = game:GetService("InsertService"):LoadAsset(id)
	for _, d in model:GetDescendants() do
		if d:IsA("MeshPart") then
			local n = if d.Name:find("^KGR_") then d.Name else (d.Parent :: Instance).Name
			local pid, box = n:match("^(KGR_%w-)_(.+)$")
			local old = pid and T:FindFirstChild(pid)
			if old then
				local q = d:Clone()
				q:ClearAllChildren()
				q.Name = pid
				-- (the glb keeps the generator's box; the old template's box is the same: same generator, only colours changed)
				if (old.Size - q.Size).Magnitude > 0.2 then table.insert(missing, pid .. " size " .. tostring(q.Size) .. " was " .. tostring(old.Size)) end
				q.Size = old.Size
				q.TextureID = ""
				q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.Massless = true, false, false, false, true
				q.Material, q.MaterialVariant, q.Color = old.Material, old.MaterialVariant, old.Color
				q.DoubleSided = old.DoubleSided
				for k, v in old:GetAttributes() do q:SetAttribute(k, v) end
				q.CollisionFidelity = Enum.CollisionFidelity.Box
				q.CFrame = old.CFrame
				old:Destroy()
				q.Parent = T
				swapped += 1
			else
				table.insert(missing, d.Name)
			end
		end
	end
	model:Destroy()
	task.wait()
end
local precise = 0
for _, p in T:GetDescendants() do
	if p:IsA("MeshPart") and (p.Name:find("^KGR_") or p.Name:find("^KGG_") or p.Name:find("^KWX_")) then
		p.RenderFidelity = Enum.RenderFidelity.Precise
		if p.Name:find("^KGR_") then p.CastShadow = false end
		precise += 1
	end
end
local mv = game:GetService("MaterialService"):FindFirstChild("YgnRenderStained", true)
if mv and not mv:GetAttribute("Before26Dec") then
	mv:SetAttribute("Before26Dec", mv.ColorMap)
	mv.ColorMap = "rbxassetid://116977025174804"
end
local MAP = { a2a096 = Color3.fromRGB(190, 186, 174), ["909188"] = Color3.fromRGB(170, 168, 156), b5aca2 = Color3.fromRGB(196, 186, 172) }
local shells, k = 0, 0
for _, p in workspace.Yangon1to1.Buildings.Shell:GetDescendants() do
	if p:IsA("BasePart") then
		local c = MAP[p.Color:ToHex()]
		if c then p.Color = c shells += 1 end
	end
	k += 1
	if k % 5000 == 0 then task.wait() end
end
return ("swapped %d, precise %d, shells recoloured %d, not matched %d: %s"):format(swapped, precise, shells, #missing, table.concat(missing, "; "):sub(1, 600))
