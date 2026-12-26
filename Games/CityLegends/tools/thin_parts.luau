--[[ Thin parts (26 Dec 2026). Studio, Edit, only reads. One hidden setting caused three complaints of the owner in three days: with
	RenderFidelity Automatic Roblox throws thin triangles away from afar, so road lines vanish, railings and window bars go, car bodies crumple.
	And a car paint with a ColorMap turns dull. Paste into execute_luau: OK, or one line for each kind of fault with the first places.
	Automatic ON PURPOSE, so never counted: traffic cars (TrafficModels), kerbs, pavements, medians and bridge rails (S.AUTO in RoadSwap26.luau),
	cabins, engines, wheels and brakes of the cars, landmarks.
	thin() stands in leave_studio.luau too: change both. ]]
local function thin()
	local RS, out, seen, n = game.ReplicatedStorage, {}, {}, 0
	local function look(what, root, must, bad)
		local c, names = 0, {}
		seen[what] = 0
		for _, p in root and root:GetDescendants() or {} do
			n += 1
			if n % 20000 == 0 then task.wait() end
			if must(p) then
				seen[what] += 1
				if bad(p) then
					c += 1
					if c <= 3 then table.insert(names, p:GetFullName()) end
				end
			end
		end
		if seen[what] == 0 then table.insert(out, what .. ": none found, so not checked (moved or renamed?)") end
		if c > 0 then table.insert(out, c .. " " .. what .. ", first " .. table.concat(names, ", ")) end
	end
	local function rough(p) return p.RenderFidelity ~= Enum.RenderFidelity.Precise end
	local city, kit = workspace:FindFirstChild("Yangon1to1"), RS:FindFirstChild("YgnKit")
	local roads = city and city:FindFirstChild("Roads")
	local ROAD = { R = true, RC = true, RA = true, RU = true, L = true, LY = true, LZ = true, W = true, B = true }
	look("road meshes not Precise", roads and roads:FindFirstChild("Meshes"), function(p)
		return p:IsA("MeshPart") and ROAD[string.match(p.Name, "^RMesh(%u+)") or ""] == true
	end, rough)
	look("window and railing templates not Precise", kit and kit:FindFirstChild("Templates"), function(p)
		return p:IsA("MeshPart") and (string.find(p.Name, "^KG[RG]_") or string.find(p.Name, "^KWX_")) ~= nil
	end, rough)
	-- the list of 24 Dec: what it does not name was made Precise on all 107 car models
	local INSIDE = { "^Body_Cabin", "^Cabin", "^SteeringWheel", "^Body_Leather", "^Body_Suede", "^Body_Engine", "^Body_Screen", "^Needle", "^Body_Belt",
		"^Body_Carpet", "^Body_JambCover", "Tyre", "Disc", "Brake", "Caliper", "^Body_CUERO", "^Body_Rubber", "Rim", "Hub", "Shield", "Under", "Cap", "^[FR][LR]_" }
	look("outside car parts not Precise", RS:FindFirstChild("CarModels"), function(p)
		if not p:IsA("MeshPart") then return false end
		for _, w in INSIDE do if string.find(p.Name, w) then return false end end
		return true
	end, rough)
	look("car paints with a ColorMap", game:GetService("MaterialService"), function(p)
		return p:IsA("MaterialVariant") and (string.find(p.Name, "^CL_Paint") ~= nil or p.Name == "CL_GlassGloss")
	end, function(p) return p.ColorMap ~= "" end)
	return out, seen
end

if game:GetService("RunService"):IsRunning() then return "a Play is running: run this in Edit" end
local t0 = os.clock()
local out, seen = thin()
local l = {}
for what, c in seen do table.insert(l, c .. " looked at for: " .. what) end
table.sort(l)
return (if #out == 0 then "OK" else "FAULTS\n  " .. table.concat(out, "\n  ")) .. "\n" .. table.concat(l, "\n") .. string.format("\n%.1f s", os.clock() - t0)
