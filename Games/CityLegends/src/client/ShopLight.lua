--[[
	ShopLight (31 Dec 2026): at night an open shop throws its light over the pavement in front of it. In the real photos the
	shops are what lights a side street; ours shone inside their frame and the pavement stayed dark. One flat soft Beam a shop
	(no real light, no shadow): the MAX nearest open shops within NEAR studs. Off by day and in "LowEnd".
]]
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local ShopLight = {}
local NEAR, MAX, OUT = 170, 14, 13 -- studs, beams, how far the light reaches
local COLD, WARM = Color3.fromRGB(215, 230, 245), Color3.fromRGB(255, 226, 184)
-- the strip runs along the wall, so its two ends can fade; one long side is hidden in the wall, the other is the weak rim of the round glow
local FADE = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.5), NumberSequenceKeypoint.new(0.7, 0.5), NumberSequenceKeypoint.new(1, 1) })
local SOFT = "rbxassetid://83825952241880"
local shops: { [any]: boolean } = {}
local pool = {}

local function make(home)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.Transparency, p.Size = "ShopLight", true, 1, Vector3.one * 0.05
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = p, p
	local l = Instance.new("Beam")
	l.Attachment0, l.Attachment1, l.FaceCamera, l.Segments = a, b, false, 4
	l.LightEmission, l.LightInfluence, l.Transparency = 1, 0, FADE
	l.Texture, l.TextureMode, l.TextureLength, l.TextureSpeed = SOFT, Enum.TextureMode.Stretch, 1, 0
	l.Width0, l.Width1, l.ZOffset = OUT * 2, OUT * 2, 1.5 -- (ZOffset: small bumps in the ground do not bite pieces out)
	l.Parent, p.Parent = p, home
	return { part = p, beam = l, a = a, b = b }
end

-- the pavement often lies higher than the shop's foot and slopes: both ends of the light sit on what is really there
local rp = RaycastParams.new()
rp.RespectCanCollide = true
local function ground(cf: CFrame, out: number): number
	local r = workspace:Raycast(cf * Vector3.new(0, 4, -out), Vector3.new(0, -9, 0), rp)
	return if r then r.Position.Y - cf.Position.Y + 0.12 else 0.14
end

function ShopLight.near(from: Vector3, list): { any }
	local l = {}
	for p in list do
		local d = (p.Position - from).Magnitude
		if d < NEAR then
			table.insert(l, { p, d })
		end
	end
	table.sort(l, function(x, y)
		return x[2] < y[2]
	end)
	return l
end

function ShopLight.init(isNight: () -> boolean)
	local function add(p)
		if p:IsA("BasePart") and string.sub(p.Name, 1, 4) == "SHO_" then
			shops[p] = true
		end
	end
	CollectionService:GetInstanceAddedSignal("FacadeNight"):Connect(add)
	CollectionService:GetInstanceRemovedSignal("FacadeNight"):Connect(function(p)
		shops[p] = nil
	end)
	for _, p in CollectionService:GetTagged("FacadeNight") do
		add(p)
	end
	local home = Instance.new("Folder")
	home.Name, home.Parent = "ShopLight", workspace.CurrentCamera
	local me = Players.LocalPlayer
	task.spawn(function()
		while true do
			local cam = workspace.CurrentCamera
			local on = isNight() and me:GetAttribute("LowEnd") ~= true
			local l = if on then ShopLight.near(cam.CFrame.Position, shops) else {}
			for i = 1, MAX do
				local s, u = l[i], pool[i]
				if s and not u then
					u = make(home)
					pool[i] = u
				end
				if u then
					local p = s and s[1]
					u.beam.Enabled = p ~= nil
					if p and u.of ~= p then
						u.of = p
						local foot = p.CFrame * CFrame.new(0, -p.Size.Y / 2, 0)
						u.part.CFrame = foot
						local y0, y1 = ground(foot, 1.5), ground(foot, OUT * 0.75)
						local along = Vector3.new(0, (y1 - y0) / (OUT * 0.75 - 1.5), -1).Unit
						local mid, half = Vector3.new(0, y0, -0.6), p.Size.X * 0.5 + 9
						u.a.CFrame = CFrame.fromMatrix(mid - Vector3.xAxis * half, Vector3.xAxis, along)
						u.b.CFrame = CFrame.fromMatrix(mid + Vector3.xAxis * half, Vector3.xAxis, along)
						local k = math.floor(p.Position.X * 3 + p.Position.Z) % 10
						u.beam.Color = ColorSequence.new(if k < 6 then COLD else WARM)
					end
				end
			end
			task.wait(if on then 0.7 else 3)
		end
	end)
end

return ShopLight
