-- car_tour.luau (27 Dec 2026): films every car from the same six places, to lay next to real photos of that car.
-- Client, after photo_set, HUD hidden with _G.gui(false) (film at most 3 cars per clip: the recorder keeps 30 s). Every shot carries its number as 12 black/white squares in the
-- bottom left corner (tools/cars/tour_frames.py reads them and saves one picture per shot).
--   require(RS._T27.car_tour)(_G)   _G.tour({ "bnw_m4_f82", ... }, firstNumber)   _G.tourLog = "number id shot" lines
return function(G)
	local p = game.Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "TourCode"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 9999
	gui.ResetOnSpawn = false
	local bits = {}
	for i = 1, 12 do
		local f = Instance.new("Frame")
		f.Size = UDim2.fromOffset(16, 16)
		f.Position = UDim2.new(0, (i - 1) * 16, 1, -16)
		f.BorderSizePixel = 0
		f.BackgroundColor3 = Color3.new()
		f.Parent = gui
		bits[i] = f
	end
	gui.Parent = p.PlayerGui
	local function code(n)
		-- bit 1 is always white and bit 12 always black: "a code is showing"
		bits[1].BackgroundColor3 = if n > 0 then Color3.new(1, 1, 1) else Color3.new()
		for i = 0, 9 do
			bits[i + 2].BackgroundColor3 = if n > 0 and bit32.btest(n, bit32.lshift(1, i)) then Color3.new(1, 1, 1) else Color3.new()
		end
	end
	G.tourLog = {}
	G.tourOn = false
	local function wheel(car, name)
		local root = car.PrimaryPart.CFrame
		for _, d in car:GetDescendants() do
			if d:IsA("BasePart") and tostring(d:GetAttribute("SrcName")):find("^" .. name .. "_RimFace") then
				return root:PointToObjectSpace(d.Position), d.Size.Y
			end
		end
		for _, d in car:GetDescendants() do
			if d:IsA("BasePart") and tostring(d:GetAttribute("SrcName")):find("^" .. name .. "_") then
				return root:PointToObjectSpace(d.Position), d.Size.Y
			end
		end
		return Vector3.new(-2.6, -1, if name == "FL" then -4.2 else 4.2), 1.5
	end
	G.tour = function(ids, first)
		G.tourOn = true
		local n = first
		for _, id in ids do
			code(0)
			G.eyeAt = nil
			G.spawn:FireServer(id)
			local t0 = os.clock()
			repeat
				task.wait(0.1)
				local c = G.car()
			until (c and c:GetAttribute("CarId") == id and c:GetAttribute("Skinned") and c:GetAttribute("Eye") and os.clock() - t0 > 1.5) or os.clock() - t0 > 9
			G.put(G.spot[1], G.spot[2])
			task.wait(1.6)
			local car = G.car()
			if car and car:GetAttribute("CarId") == id then
				local _, size = car:GetBoundingBox()
				local L = car:GetAttribute("Length") or size.Z
				local k = L / 13.5
				local FL, RL = wheel(car, "FL"), wheel(car, "RL")
				local shots = {
					{ "front", function() G.near(-9.5 * k, 1.5, -13.5 * k, 0, -0.3, 0, 38) end },
					{ "rear", function() G.near(-9.5 * k, 1.9, 13.5 * k, 0, -0.3, 0, 38) end },
					{ "side", function() G.near(-19 * k, 0.6, 0, 0, -0.2, 0, 40) end },
					{ "wheelF", function() G.near(FL.X - 5, FL.Y + 0.35, FL.Z - 0.8, FL.X, FL.Y, FL.Z, 26) end },
					{ "wheelR", function() G.near(RL.X - 5, RL.Y + 0.35, RL.Z - 0.8, RL.X, RL.Y, RL.Z, 26) end },
					{ "seat", function() G.seat(0, 12, 60) end },
				}
				for _, s in shots do
					-- (the driver's view hides or shows cabin parts: only for the picture from the seat)
					p:SetAttribute("DriverView", if s[1] == "seat" then true else nil)
					s[2]()
					task.wait(if s[1] == "seat" then 1.2 else 0.35)
					code(n)
					task.wait(0.4)
					code(0)
					table.insert(G.tourLog, n .. " " .. id .. " " .. s[1])
					n += 1
				end
			else
				table.insert(G.tourLog, "- " .. id .. " did not come")
				n += 6
			end
		end
		G.tourOn = false
		return n
	end
	return "tour ready"
end
