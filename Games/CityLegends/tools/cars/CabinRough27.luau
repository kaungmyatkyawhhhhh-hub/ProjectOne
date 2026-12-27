-- CabinRough27 (27 Dec 2026). Inside parts of the cars had a colour picture but no roughness one: Roblox then takes them for
-- smooth plastic and the steering wheel mirrors the blue sky. Gives each its own roughness (cloth, leather, hard parts).
-- Edit: _G.run("CabinRough27", "do" | "undo")
local MODE = ...
local R = { soft = "rbxassetid://124520579962048", mid = "rbxassetid://85527799959709", hard = "rbxassetid://86510053406253" }
local SOFT = { "suede", "cloth", "carpet", "roof", "pillar" }
local HARD = { "metal", "carbon", "screen", "tile", "detail" }
local n, skip = 0, {}
for _, m in game.ReplicatedStorage.CarModels:GetChildren() do
	for _, p in m:GetDescendants() do
		local s = p:IsA("MeshPart") and p:FindFirstChildWhichIsA("SurfaceAppearance")
		if s then
			if MODE == "undo" then
				if s:GetAttribute("Rough27") then s.RoughnessMap = "" s:SetAttribute("Rough27", nil) n += 1 end
			elseif s.RoughnessMap == "" and s.MetalnessMap == "" then
				local name = p.Name:lower()
				if name:find("cabin") or name:find("steering") or name:find("leather") or name:find("carpet") or name:find("interior") or name:find("^body_base") then
					local k = "mid"
					for _, w in SOFT do if name:find(w) then k = "soft" end end
					for _, w in HARD do if name:find(w) then k = "hard" end end
					s.RoughnessMap = R[k]
					s:SetAttribute("Rough27", k)
					n += 1
				else
					skip[p.Name] = (skip[p.Name] or 0) + 1
				end
			end
		end
	end
end
local l = {} for a, b in skip do table.insert(l, a .. "=" .. b) end
return n .. " parts; left: " .. table.concat(l, " ")
