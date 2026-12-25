
-- the opening, run for real: strips (what the code sets at each moment) or tests
return function(R, page, PHONE)
	local st = R.stubs
	R.step = 1 / 60
	CFrame = R.realCFrame
	workspace.CurrentCamera.p.ViewportSize = Vector2.new(R.width, R.height)
	local log, t0 = {}, 0
	st.Audio = setmetatable({}, { __index = function(_, name) return function(a, b, c) log[#log + 1] = ("%.2f %s %s"):format(R.now - t0, name, type(a) == "table" and "" or tostring(a or "")) end end })
	local builds = 0
	local DIM = { 3.9, 14.4, 6.6 } -- height, length, width of the stand-in car
	if os.getenv("DIM") then DIM = {} for n in os.getenv("DIM"):gmatch("[%d%.]+") do DIM[#DIM + 1] = tonumber(n) end end
	local slow = tonumber(os.getenv("SLOWCAR") or "0")
	-- the car: a model with a lamp of its own; the loader: a time for the container, a time for the car
	-- (kit, car, wet: seconds until they are loaded; carFails, kitFails: the download says no. carIn: the car is really there)
	T0 = { kit = 0, car = slow, wet = 0, kitFails = false, carFails = false, carIn = setmetatable({}, { __mode = "k" }), asked = {} }
	st.CarBuilder = { build = function() builds = builds + 1 local m = Instance.new("Model") m.Name = "Car" m.p.PivotTo = function(self, cf) self.p.CFrame = cf end Instance.new("SpotLight").Parent = m m:SetAttribute("Height", DIM[1]) m:SetAttribute("Length", DIM[2]) m:SetAttribute("Width", DIM[3]) return m end }
	st.CarSkin = { apply = function() end }
	local Status = Enum.AssetFetchStatus
	R.services.ContentProvider.PreloadAsync = function(_, list, back)
		local first = list[1]
		if type(first) ~= "table" then return end
		local c = first.p.ClassName
		T0.asked[#T0.asked + 1] = c
		if c == "MeshPart" then
			if T0.kit > 0 then task.wait(T0.kit) end
			for _ in ipairs(list) do back("x", T0.kitFails and Status.Failure or Status.Success) end
		elseif c == "MaterialVariant" then
			if T0.wet > 0 then task.wait(T0.wet) end
		else
			local ask = first
			if T0.car > 0 then task.wait(T0.car) end
			for i = 1, 10 do back("x", (T0.carFails or i == 1) and Status.Failure or Status.Success) end
			if not T0.carFails then T0.carIn[ask] = true end
		end
	end
	for _, n in ipairs({ "CrateWetConcrete", "YgnSteelPainted" }) do local m = Instance.new("MaterialVariant") m.Name = n m.Parent = R.services.MaterialService end
	-- the world outside: its light, its sky, a clock that writes the light four times a second, a camera somebody moves
	local L = R.services.Lighting
	L.Brightness, L.Ambient, L.OutdoorAmbient, L.EnvironmentDiffuseScale, L.EnvironmentSpecularScale, L.ExposureCompensation = 2.3, Color3.fromRGB(70, 70, 80), Color3.fromRGB(120, 120, 130), 0.3, 1, 0.4
	for _, c in ipairs({ "Sky", "Atmosphere", "BloomEffect", "BlurEffect", "ColorCorrectionEffect", "SunRaysEffect" }) do local e = Instance.new(c) e.Parent = L if c == "Atmosphere" then e.Density, e.Haze, e.Glare = 0.3, 2.3, 0.1 elseif c ~= "Sky" then e.Enabled = c ~= "BlurEffect" end end
	workspace.CurrentCamera.CFrame, workspace.CurrentCamera.Focus = CFrame.new(0, 60, 0), CFrame.new(0, 60, -20)
	workspace.CurrentCamera.CameraType, workspace.CurrentCamera.FieldOfView = Enum.CameraType.Custom, 70
	st.Driving.cameraHold, st.Driving.menuHold = false, false
	local hud = Instance.new("ScreenGui") hud.Name = "HUD" hud.DisplayOrder = 5 hud.Parent = R.gui
	local toast = Instance.new("ScreenGui") toast.Name = "Toasts" toast.DisplayOrder = 70 toast.Parent = R.gui
	local acc = 0
	R.services.RunService.Heartbeat:Connect(function() acc = acc + R.step if acc > 0.25 then acc = 0 L.Brightness = 2.3 L.ExposureCompensation = 0.4 local a = L:FindFirstChildOfClass("Atmosphere") if a then a.Density = 0.3 end end end)
	local art = require("CrateArt")
	local kit = Instance.new("Folder") kit.Name = "CrateKit" kit.Parent = R.repl
	for n in pairs(art.box) do local p = Instance.new("MeshPart") p.Name = n p.Parent = kit end
	local K, Cars, Open, UI, Logic = require("MarketKit"), require("Cars"), require("CrateOpening"), require("UI"), require("CrateLogic")
	if os.getenv("TEST") ~= "1" then Open.preload() end
	UI.setCash = UI.setCash or function() end
	local by = {}
	local ids = {}
	for id in pairs(Cars.ById or {}) do ids[#ids + 1] = id end
	if #ids == 0 then for _, c in ipairs(Cars.List) do ids[#ids + 1] = c.Id or c.id end end
	table.sort(ids)
	for _, id in ipairs(ids) do local c = Cars.get(id) local r = c.Rarity or "Common" if #c.Name > #((by[r] and Cars.get(by[r]).Name) or "") and #c.Name < 26 then by[r] = id end end
	local function listOf(rarity, many)
		local out = { { id = assert(by[rarity], "no car " .. rarity), r = rarity, new = true, waits = true } }
		if (many or 1) > 1 then
			local used = { [out[1].id] = true }
			local more = { "Rare", "Epic", "Rare", "Rare", "Epic", "Rare", "Rare", "Rare", "Epic" }
			for i = 1, many - 1 do
				local r = more[(i - 1) % #more + 1]
				for _, id in ipairs(ids) do
					local c = Cars.get(id)
					if (c.Rarity or "Common") == r and not used[id] and #c.Name > 10 and #c.Name < 24 then
						used[id] = true
						local mine = i % 3 == 1
						out[#out + 1] = { id = id, r = r, new = not mine, waits = not mine, back = mine and math.floor(c.Price * 0.3 + 0.5) or 0 }
						break
					end
				end
			end
			assert(#out == many, "only " .. #out .. " of " .. many .. " results made")
			out[1], out[3] = out[3], out[1]
		end
		return out
	end
	local seen, closed
	local function start(rarity, many, calm)
		K.calm = function() return calm == true end
		seen, closed = 0, nil

		local win = K.window({ name = "Shot", title = "IMPORT CRATES", accent = "orange", icon = "crate", foot = { "a", "b" } })
		win.newBody()
		R.run(0.6)
		if R.onOpen then R.onOpen(win) end
		log, t0 = {}, R.now
		local crate = "Premium"
		if rarity == "Common" or rarity == "Uncommon" then crate = "Basic" end
		Open.play(win, crate, type(many) == "table" and many or listOf(rarity, many), function() seen = seen + 1 end, function(map) closed = map == true and "map" or "ok" end)
		return win
	end
	local function layer() local g = R.gui:FindFirstChild("Shot") return g and g:FindFirstChild("Opening") end
	local function button(word) for _, d in ipairs(layer():GetDescendants()) do if d.ClassName == "TextLabel" and d.Text == word then return d.Parent end end end
	local function fresh() st.CrateOpening = nil Open = require("CrateOpening") return Open end
	if os.getenv("TEST") == "1" then return dofile((arg[0]:gsub("preview%.lua$", os.getenv("TESTFILE") or "strip_test.lua")))(R, { start = function(r, m, c) WHAT = r .. (type(m) == 'number' and ' x' .. m or m and ' list' or '') .. (c and ' calm' or '') return start(r, m, c) end, fresh = fresh, st = st, layer = layer, button = button, Open = Open, K = K, order = Logic.ORDER, state = function() return seen, closed, builds, log end, Cars = Cars, Logic = Logic, ids = ids }) end
	require("LowEnd").on = os.getenv("CALM") == "1"
	local rarity, many, calm = os.getenv("TIER"), tonumber(os.getenv("MANY") or "1"), os.getenv("CALM") == "1"
	local at = Open.times(rarity, many)
	local marks = {}
	if os.getenv("TIMES") then for s in os.getenv("TIMES"):gmatch("[%d%.]+") do marks[#marks + 1] = tonumber(s) end
	else
		local tier = Open.TIER[rarity]
		local function add(t) if t >= 0 and (#marks == 0 or t > marks[#marks] + 0.04) then marks[#marks + 1] = t end end
		add(0.12) if tier.drop > 0 then add(tier.lead + tier.drop * 0.8) end add(at.land + 0.12) add(at.dark + 0.15) if tier.lamps then add(at.swing - 0.12) end
		add(at.swing + tier.swing * 0.25) add(at.reveal - 0.06) add(at.reveal + 0.06) add(at.reveal + 0.3) if many > 1 then add(at.reveal + 0.75) end add(at.stop - 0.1) add(at.stop + 0.6)
	end
	print(("TIMES %s land %.2f dark %.2f swing %.2f reveal %.2f stop %.2f"):format(rarity, at.land, at.dark, at.swing, at.reveal, at.stop))
	local win = start(rarity, many, calm)
	local f = assert(io.open(os.getenv("OUTJSON"), "w"))
	f:write("[")
	local now = 0
	for i, m in ipairs(marks) do
		R.run(m - now) now = m
		if i > 1 then f:write(",") end
		R.gui.p.Name = "PlayerGui"
		local set = workspace:FindFirstChild("CrateStage")
		local world = ('"World":%s,"Cam":%s,"Night":[%s,%s],'):format(R.json(set), R.json(workspace.CurrentCamera), R.json(R.services.Lighting):match('"Ambient":(%b[])'), tostring(R.services.Lighting.EnvironmentSpecularScale))
		f:write((R.json(R.gui):gsub('^{', '{"Label":"' .. ("%.2f s"):format(m) .. '",' .. world:gsub("%%", "%%%%"), 1)))
	end
	f:write("]") f:close()
	print("SOUNDS " .. table.concat(log, " | "))
	print("frame connections left: " .. R.frameConns() .. ", shown() called " .. seen .. " time(s), cars built " .. builds)
end
