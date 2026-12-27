--!nocheck
--[[
	GlassBack (Studio, Edit; 27 Dec 2026). Many imported cars had no glass at all: their window and lens meshes carry corner
	colours with alpha 0. Roblox ignores that alpha on a solid part and multiplies it into a see-through one, so the glass was
	never drawn (the Lamborghini, Chiron, Veyrons, LFAs, Revuelto ...). This sets the alpha to 1 and puts the mesh back on.
	    local GB = loadstring(source)()
	    GB.scan()                 -> looks through every see-through piece of CarModels in the background; GB.say()
	    GB.fix({ "lambrini_lp750" }?) -> repairs what the scan found (all of it without a list); GB.say()
	The old mesh id stays in attribute MeshNoGlass. Same triangles, no new part.
]]
local AS = game:GetService("AssetService")
local GB = { GROUP = 33151111, bad = {}, failed = {}, log = {}, left = 0, total = 0, what = "nothing yet" }

local function pool(list, n, f)
	GB.total, GB.left = #list, #list
	local at = 0
	for _ = 1, n do
		task.spawn(function()
			while at < #list do
				at += 1
				local ok, why = pcall(f, list[at])
				if not ok then table.insert(GB.failed, tostring(why)) end
				GB.left -= 1
				task.wait()
			end
		end)
	end
end

function GB.scan()
	GB.what, GB.bad, GB.failed = "scan", {}, {}
	local list = {}
	for _, m in game.ReplicatedStorage.CarModels:GetChildren() do
		for _, d in m:GetDescendants() do
			local l = d.Name:lower()
			if d:IsA("MeshPart") and (l:find("seethrough") or l:find("lampfx") or l:find("glass") or l:find("window") or d.Transparency > 0.02) then
				table.insert(list, { car = m.Name, d = d })
			end
		end
	end
	pool(list, 12, function(e)
		local em = AS:CreateEditableMeshAsync(e.d.MeshContent, { FixedSize = true })
		local cs, sum = em:GetColors(), 0
		for i, c in cs do
			sum += em:GetColorAlpha(c) or 1
			if i % 4000 == 0 then task.wait() end
		end
		em:Destroy()
		if #cs > 0 and sum / #cs < 0.98 then table.insert(GB.bad, e) end
	end)
end

function GB.fix(only)
	GB.what, GB.failed, GB.log = "fix", {}, {}
	local list = {}
	for _, e in GB.bad do
		if not only or table.find(only, (e.car:gsub("@doors", ""))) then table.insert(list, e) end
	end
	pool(list, 4, function(e)
		local d = e.d
		local em = AS:CreateEditableMeshAsync(d.MeshContent)
		for i, c in em:GetColors() do
			em:SetColorAlpha(c, 1)
			if i % 4000 == 0 then task.wait() end
		end
		local why
		for try = 1, 5 do
			local ok, res, id = pcall(function()
				return AS:CreateAssetAsync(em, Enum.AssetType.Mesh, { Name = "CarGlass", Description = "car glass", CreatorId = GB.GROUP, CreatorType = Enum.AssetCreatorType.Group })
			end)
			if ok and res == Enum.CreateAssetResult.Success then
				local size, cf = d.Size, d.CFrame
				d:SetAttribute("MeshNoGlass", d:GetAttribute("MeshNoGlass") or d.MeshId)
				local new = AS:CreateMeshPartAsync(Content.fromAssetId(id), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = d.RenderFidelity })
				d:ApplyMesh(new)
				d.Size, d.CFrame = size, cf
				table.insert(GB.log, e.car .. " " .. d.Name .. " " .. id)
				em:Destroy()
				return
			end
			why = tostring(res)
			task.wait(3 * try)
		end
		error(e.car .. " " .. d.Name .. " upload: " .. why)
	end)
end

function GB.say()
	return GB.what .. ": left " .. GB.left .. " of " .. GB.total .. ", without glass " .. #GB.bad .. ", done " .. #GB.log .. "\n" .. table.concat(GB.log, "\n") .. "\nFAILED " .. #GB.failed .. " " .. table.concat(GB.failed, " | "):sub(1, 1500)
end

return GB
