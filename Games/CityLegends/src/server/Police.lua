--[[
	Police (server)
	Wanted level (0-5 stars, the player's "Wanted" attribute), fines, bounties and speed cameras.
	  * only police PLAYERS chase and catch (owner, 24 Dec 2026: "In jailbreak, theres no AI police. AI police is annoying
	    too"): server/Crime.lua decides an arrest and calls Police.bust; caught = the lockup (Police.lock)
	  * the stars run out after P.WantedSeconds (attribute WantedLeft, seconds); the clock stands still while a police
	    player is near. Someone did chase you: ESCAPED, a bounty and XP
	  * robberies raise the level with Police.setWanted, which starts the clock again
	  * speed cameras (Config.Police.SpeedCameras, off): passing one above the limit flashes you, fines you, 1 star
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CityLayout = require(Shared:WaitForChild("CityLayout"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local P = Config.Police
local C = Config.City

local Police = {}

export type Camera = { pos: Vector3, face: Vector3, id: number }
Police.cameras = {} :: { Camera }

type Track = { left: number, saw: number, chased: boolean, lastFlash: { [number]: number }, warned: number }
local tracks: { [Player]: Track } = {}
local ctx: any
local PoliceEvent: RemoteEvent
-- called when a player is busted (the bank takes back the loot)
Police.onBusted = {} :: { (player: Player) -> () }
-- (24 Dec, set by server/Crime.lua) puts a caught player in the lockup; tells the officers about a robbery
Police.lock = nil :: ((player: Player) -> ())?
Police.robbed = function(_id: string, _who: Player) end

local WARN_SECONDS = 20
local function track(player: Player): Track
	local t = tracks[player]
	if not t then
		t = { left = 0, saw = -math.huge, chased = false, lastFlash = {}, warned = -math.huge }
		tracks[player] = t
	end
	return t
end

function Police.getWanted(player: Player): number
	return (player:GetAttribute("Wanted") :: number?) or 0
end

function Police.setWanted(player: Player, level: number, reason: string?)
	level = math.clamp(math.floor(level), 0, 5)
	if level > 0 and player:GetAttribute("Officer") then
		return -- (the police aren't wanted)
	end
	local old = Police.getWanted(player)
	local t = track(player)
	if level > 0 then
		t.left = P.WantedSeconds[level] -- (another robbery at the same stars starts the clock again)
		player:SetAttribute("WantedLeft", t.left)
	end
	if level == old then
		return
	end
	if old == 0 or level == 0 then
		t.chased = false
	end
	if level > 0 and reason ~= "camera" then
		player:SetAttribute("Criminal", true) -- (1 Jan 2027) he stays one when the stars are gone: Round
	end
	player:SetAttribute("Wanted", level)
	if level == 0 then
		player:SetAttribute("WantedLeft", nil)
	end
	PoliceEvent:FireClient(player, { kind = "wanted", level = level, old = old, reason = reason })
end

-- somebody tries a robbery or a parked car. Not from the lockup. A police player is only warned the first time; doing it
-- again costs him the job (27 Dec, owner: "criminal is later when civilians or police do something bad")
function Police.mayRob(player: Player): boolean
	if player:GetAttribute("Officer") then
		local t = track(player)
		local since = os.clock() - t.warned
		if since > WARN_SECONDS then
			t.warned = os.clock()
			PoliceEvent:FireClient(player, { kind = "norob" })
			return false
		elseif since < 1 then
			return false -- (the same press)
		end
		ctx.jobs.leave(player)
		PoliceEvent:FireClient(player, { kind = "turned" })
	end
	return player:GetAttribute("Lockup") == nil
end

-- (1 Jan 2027, server/Heat) clean past a street camera: the stars run out so many seconds sooner
function Police.cool(player: Player, seconds: number)
	local t = tracks[player]
	if t and Police.getWanted(player) > 0 then
		t.left = math.max(0.5, t.left - seconds)
	end
end

-- a police player is close enough to see this wanted player: no getting away now (server/Crime.lua)
function Police.officerSaw(player: Player)
	local t = track(player)
	t.saw, t.chased = os.clock(), true
end

local function kmhOf(part: BasePart): number
	local v = part.AssemblyLinearVelocity
	return Config.spsToMph(Vector3.new(v.X, 0, v.Z).Magnitude) * 1.609
end

---------------------------------------------------------------------
-- Speed cameras: where they stand (deterministic) and how they look
---------------------------------------------------------------------
local function cameraSpots(): { Camera }
	local spots: { Camera } = {}
	-- Monaco only: along its three long roads, about every 700 studs, on the pavement at the right
	if Config.monacoOnly() then
		local ok, riv = pcall(function()
			return require(Shared:WaitForChild("RivieraTraffic")).build()
		end)
		if ok and riv then
			local acc: { [string]: number } = {}
			for _, seg in riv.lanes do
				local road = (seg :: any).road
				if seg.lane == 2 and (road == "Coast Road" or road == "Town Road" or road == "Mountain Road") then
					local key = road .. (if seg.p2.X > seg.p0.X then "+" else "-")
					acc[key] = (acc[key] or 0) + seg.length
					if acc[key] >= 700 then
						acc[key] = 0
						local pos, dir = CityLayout.sample(seg, seg.length * 0.5)
						local right = dir:Cross(Vector3.yAxis)
						table.insert(spots, { pos = pos + right * 11.5 + Vector3.new(0, 0.35, 0), face = -dir, id = #spots + 1 })
					end
				end
			end
		end
		return spots
	end
	local graph = CityLayout.buildGraph()
	local halfRoad = C.RoadWidth / 2
	-- city: every few long straight lanes, on the sidewalk at the right of the travel direction
	local k = 0
	for _, seg in graph.lanes do
		if seg.kind == "lane" and seg.signal and seg.i >= 0 and seg.length > 180 and seg.lane == C.LanesPerSide then
			k += 1
			if k % P.CityCameraEvery == 0 then
				local pos, dir = CityLayout.sample(seg, seg.length * 0.45)
				local right = dir:Cross(Vector3.yAxis)
				local edge = halfRoad - CityLayout.laneOffset(seg.lane)
				table.insert(spots, { pos = pos + right * (edge + 3.5), face = -dir, id = #spots + 1 })
			end
		end
	end
	-- the Legends Loop: both shoulders at even steps round the ring
	local L = CityLayout.loopLength()
	local half = C.HighwayWidth / 2
	for i = 0, P.LoopCameras - 1 do
		local s = (i + 0.3) * L / P.LoopCameras
		local outer, dir = CityLayout.loopSample(s, half + 6)
		local inner = CityLayout.loopSample(s + 40, -(half + 6))
		table.insert(spots, { pos = outer, face = -dir, id = #spots + 1 })
		table.insert(spots, { pos = inner, face = dir, id = #spots + 1 })
	end
	return spots
end

local function buildCamera(parent: Instance, cam: Camera)
	local model = Instance.new("Model")
	model.Name = "SpeedCamera" .. cam.id
	local base = CFrame.lookAt(cam.pos, cam.pos + cam.face)
	local function part(size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, shape: Enum.PartType?): Part
		local p = Instance.new("Part")
		p.Anchored = true
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = material
		if shape then
			p.Shape = shape
		end
		p.CastShadow = false
		p.Parent = model
		return p
	end
	local poleColor = Color3.fromRGB(70, 72, 78)
	local pole = part(Vector3.new(14, 0.9, 0.9), base * CFrame.new(0, 7, 0) * CFrame.Angles(0, 0, math.rad(90)), poleColor, Enum.Material.Metal, Enum.PartType.Cylinder)
	pole.Name = "Pole"
	-- the housing: a yellow box with a dark lens facing the traffic coming at it
	local housing = part(Vector3.new(2.4, 2.2, 3.2), base * CFrame.new(0, 13.2, 0), Color3.fromRGB(235, 190, 30), Enum.Material.SmoothPlastic)
	housing.Name = "Housing"
	part(Vector3.new(2.6, 0.25, 3.6), base * CFrame.new(0, 14.4, 0.2), Color3.fromRGB(40, 40, 44), Enum.Material.Metal)
	local lens = part(Vector3.new(1.3, 1.3, 0.3), base * CFrame.new(0, 13.2, -1.65), Color3.fromRGB(15, 15, 20), Enum.Material.Glass)
	lens.Name = "Lens"
	local led = part(Vector3.new(0.3, 0.3, 0.1), base * CFrame.new(0.8, 14, -1.62), Color3.fromRGB(255, 40, 40), Enum.Material.Neon)
	led.Name = "Led"
	local flash = Instance.new("PointLight")
	flash.Name = "Flash"
	flash.Color = Color3.fromRGB(255, 250, 235)
	flash.Range = 40
	flash.Brightness = 0
	flash.Shadows = false
	flash.Enabled = false -- on only for the flash itself (60 dark lights still cost frames)
	flash.Parent = lens
	-- the limit sign below it: a white disc with a red ring and "120"
	local sign = part(Vector3.new(0.2, 3.4, 3.4), base * CFrame.new(0, 9.2, -0.6) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	sign.Name = "LimitSign"
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Right -- the disc's face towards the oncoming traffic
	gui.CanvasSize = Vector2.new(200, 200)
	gui.LightInfluence = 0.4
	gui.Parent = sign
	local ring = Instance.new("Frame")
	ring.Size = UDim2.fromScale(1, 1)
	ring.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
	ring.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = ring
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(210, 20, 20)
	stroke.Thickness = 22
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = ring
	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.fromScale(1, 1)
	txt.BackgroundTransparency = 1
	txt.Text = tostring(P.SpeedLimitKmh)
	txt.Font = Enum.Font.GothamBlack
	txt.TextScaled = true
	txt.TextColor3 = Color3.fromRGB(15, 15, 15)
	txt.Parent = ring
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.22, 0)
	pad.PaddingBottom = UDim.new(0.22, 0)
	pad.PaddingLeft = UDim.new(0.16, 0)
	pad.PaddingRight = UDim.new(0.16, 0)
	pad.Parent = txt
	model:SetAttribute("CameraId", cam.id)
	model.Parent = parent
end

---------------------------------------------------------------------
-- Busted / escaped
---------------------------------------------------------------------
-- why = "shutter": nobody caught him, the robbed building closed on him (server/Rob)
function Police.bust(player: Player, officer: Player?, why: string?)
	if Police.getWanted(player) <= 0 then
		return
	end
	-- (24 Dec) the lockup's bail is the player's own choice; the old automatic fine only where there is no lockup
	local fine = 0
	if not Police.lock then
		local profile = PlayerData.get(player)
		local cash = if profile then profile.Cash else 0
		fine = math.min(cash, math.clamp(math.floor(cash * P.BustedFineFrac), P.BustedFineMin, P.BustedFineMax))
		PlayerData.addCash(player, -fine)
	end
	Police.setWanted(player, 0, "busted")
	for _, f in Police.onBusted do
		task.spawn(f, player)
	end
	PoliceEvent:FireClient(player, { kind = "busted", fine = fine, by = officer and officer.DisplayName, why = why })
	if Police.lock then
		task.spawn(Police.lock, player)
	end
end

-- the stars ran out
local paidAt: { [number]: number } = {} -- (by UserId: coming back doesn't start it again)
local function escaped(player: Player)
	local stars = Police.getWanted(player)
	local chased = track(player).chased
	Police.setWanted(player, 0, "escaped")
	ctx.note(player, "escapes", 1)
	if chased then
		-- (26 Dec: stars are easy to get with a gun, so a friend in a patrol car can't be a cash machine)
		local pays = os.clock() - (paidAt[player.UserId] or -1e9) > P.EscapeEvery
		local reward = if pays then P.EscapeBounty[stars] or 0 else 0
		if pays then
			paidAt[player.UserId] = os.clock()
			PlayerData.addCash(player, reward)
			ctx.grantXp(player, P.EscapeXp * stars, "escape")
		end
		PoliceEvent:FireClient(player, { kind = "escaped", reward = reward, stars = stars })
	end
end

function Police.init(c: any)
	ctx = c
	PoliceEvent = ctx.remote("RemoteEvent", "PoliceEvent")

	-- the cameras
	Police.cameras = if P.SpeedCameras then cameraSpots() else {} -- (off for now: Config.Police.SpeedCameras)
	local folder = Instance.new("Folder")
	folder.Name = "SpeedCameras"
	for _, cam in Police.cameras do
		buildCamera(folder, cam)
	end
	folder.Parent = workspace

	-- cameras + the wanted clock
	task.spawn(function()
		while true do
			task.wait(0.1)
			local now = os.clock()
			for _, player in Players:GetPlayers() do
				local car = ctx.getCar(player)
				local root = if car and not car:GetAttribute("Parked") then car.PrimaryPart else nil
				local t = track(player)
				if root then
					local pos = root.Position
					for _, cam in Police.cameras do
						local d = Vector3.new(pos.X - cam.pos.X, 0, pos.Z - cam.pos.Z).Magnitude
						if d < P.CameraRange and now - (t.lastFlash[cam.id] or -1e9) > P.CameraCooldown then
							local kmh = kmhOf(root)
							if kmh > P.SpeedLimitKmh + P.CameraGraceKmh then
								t.lastFlash[cam.id] = now
								local fine = P.CameraFine + math.floor((kmh - P.SpeedLimitKmh) * P.FinePerKmh)
								local profile = PlayerData.get(player)
								fine = math.min(fine, if profile then profile.Cash else 0)
								PlayerData.addCash(player, -fine)
								local stars = Police.getWanted(player)
								if stars < P.CameraStars then
									Police.setWanted(player, P.CameraStars, "camera")
								end
								PoliceEvent:FireAllClients({ kind = "flash", id = cam.id, pos = cam.pos })
								PoliceEvent:FireClient(player, { kind = "camera", kmh = math.floor(kmh), fine = fine, limit = P.SpeedLimitKmh })
							end
						end
					end
				end
				if Police.getWanted(player) > 0 and now - t.saw > 1 and not player:GetAttribute("Lockup") then
					local safe = player:GetAttribute("BaseSafe") -- (server/CriminalBase: hidden = the stars go 4x faster, police at the door = they wait)
					t.left -= 0.1 * (if safe == "cool" then 4 elseif safe == "wait" then 0 else 1)
					local shown = math.ceil(t.left)
					if t.left <= 0 then
						escaped(player)
					elseif player:GetAttribute("WantedLeft") ~= shown then
						player:SetAttribute("WantedLeft", shown)
					end
				end
			end
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		tracks[player] = nil
	end)
end

return Police
