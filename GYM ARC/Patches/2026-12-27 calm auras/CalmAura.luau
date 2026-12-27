-- CalmAura (27 Dec 2026, owner on the pictures: "Yes, build them"): NORTH STAR, ABSOLUTE ZERO and WHITEOUT as light only. Light close to
-- the body, drawn behind it: no solid thing, no floor light, no wings, nothing in the player's own way.
--   the big moments (a record, the pump at 100%, a CRITICAL, the end of a set): one burst; ABSOLUTE ZERO first stands still for 0.45 s
--   while lifting: half as much light. Lying on a bench: no licks going up. First person and hidden bodies: none.
-- Recipe, numbers and tests: vault GYM ARC/Art/NorthStar/light_27dec. Same handle as AuraVFX: SetPower, SetLOD, Burst, Destroy.
--   CalmAura.Has(preset)   CalmAura.Build(character, preset, { others = bool })   CalmAura.Of(character)   CalmAura.Moment(character)
--   CalmAura.Picture(frame, preset, few) -> { step(dt), Destroy() }   the light behind a body in a menu picture (a ViewportFrame draws no particles)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local CalmAura = {}
CalmAura.__index = CalmAura

local WISP, GLINT, BOLT = "rbxassetid://12585595946", "rbxassetid://13768810492", "rbxassetid://18833071284" -- (WISP and BOLT: 4 x 4 moving pictures)
local ALL = { "UpperTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftUpperLeg", "RightUpperLeg" }
local ARMS = { "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm" }
-- on = body parts, or box = a room round the body (its middle y over the feet); up < 0 = the mist falls; z = nearer (+) or further behind the back
CalmAura.Looks = {
	absolute_zero = { freeze = 0.45, layers = {
		{ on = ALL, tex = WISP, grid = true, rate = 14, life = 1.5, size = { { 0, 1.6 }, { 0.4, 3.4 }, { 1, 2.6 } }, a = 0.15, le = 0.35, br = 1.3, color = { { 60, 140, 255, 0 }, { 20, 70, 255, 0.4 }, { 25, 30, 190, 1 } }, up = -1, rot = 180, z = -0.5 },
		{ on = ALL, tex = WISP, grid = true, rate = 12, life = 0.9, size = { { 0, 1 }, { 0.4, 2 }, { 1, 1.2 } }, a = 0.2, le = 1, br = 2.6, color = { { 235, 250, 255, 0 }, { 130, 215, 255, 0.6 }, { 60, 140, 255, 1 } }, up = -0.8, rot = 180, z = 0.3 },
		{ on = ARMS, tex = BOLT, grid = true, rate = 1.1, life = 0.45, size = { { 0, 2.6 }, { 1, 2.8 } }, a = 0.05, le = 1, br = 4, color = { { 215, 245, 255, 0 }, { 110, 190, 255, 1 } }, rot = 180, z = 0.2 },
		{ box = Vector3.new(10, 6, 3), y = 4.2, tex = GLINT, rate = 5, life = 3.2, size = { { 0, 0 }, { 0.12, 0.9 }, { 0.5, 0.45 }, { 0.85, 0.8 }, { 1, 0 } }, a = 0, le = 1, br = 3, color = { { 235, 250, 255, 0 }, { 150, 215, 255, 1 } }, rot = 0, z = -0.6 },
	} },
	north_star = { layers = {
		{ on = ALL, tex = WISP, grid = true, rate = 13, life = 1.2, size = { { 0, 1.6 }, { 0.4, 3.1 }, { 1, 1.6 } }, a = 0.15, le = 0.3, br = 1.25, color = { { 255, 200, 40, 0 }, { 230, 155, 12, 0.45 }, { 150, 85, 0, 1 } }, up = 0.45, rot = 180, z = -0.5 },
		{ on = ALL, tex = WISP, grid = true, rate = 11, life = 0.9, size = { { 0, 1 }, { 0.4, 1.9 }, { 1, 0.9 } }, a = 0.2, le = 1, br = 2.2, color = { { 255, 252, 230, 0 }, { 255, 228, 130, 0.5 }, { 255, 190, 50, 1 } }, up = 0.4, rot = 180, z = 0.3 },
		{ box = Vector3.new(9.2, 3.6, 1.5), y = 6, tex = GLINT, rate = 2.4, life = 1.8, size = { { 0, 0 }, { 0.3, 3 }, { 0.55, 2.2 }, { 0.75, 2.9 }, { 1, 0 } }, a = 0, le = 1, br = 4, color = { { 255, 252, 235, 0 }, { 255, 225, 140, 1 } }, rot = 0, z = 0.4 },
		{ box = Vector3.new(10, 6, 2), y = 5, tex = GLINT, rate = 5, life = 2.8, size = { { 0, 0 }, { 0.2, 0.8 }, { 0.6, 0.4 }, { 1, 0 } }, a = 0, le = 1, br = 3, color = { { 255, 240, 180, 0 }, { 255, 205, 90, 1 } }, rot = 0, z = -0.6 },
	} },
	whiteout = { layers = {
		{ on = ALL, tex = WISP, grid = true, rate = 12, life = 1.2, size = { { 0, 1.2 }, { 0.4, 2.3 }, { 1, 1.8 } }, a = 0.3, le = 0.35, br = 1.1, color = { { 235, 245, 255, 0 }, { 190, 210, 235, 0.5 }, { 130, 150, 185, 1 } }, up = -0.6, rot = 180, z = -0.5 },
		{ box = Vector3.new(9, 7, 3), y = 5, tex = GLINT, rate = 6, life = 3, size = { { 0, 0 }, { 0.15, 0.7 }, { 0.5, 0.35 }, { 0.85, 0.6 }, { 1, 0 } }, a = 0, le = 1, br = 3, color = { { 255, 255, 255, 0 }, { 225, 240, 255, 1 } }, rot = 0, z = -0.6 },
	} },
}
local LIFTING, WEAK, OTHERS, MID = 0.5, 0.6, 0.6, 0.5 -- shares of the light: on a machine, on a phone or weak device, round other players, from further away
local MOMENT_GAP = 1.2

local function lookOf(preset: any): any
	return type(preset) == "string" and CalmAura.Looks[string.match(preset, "^(.-)@") or preset] or nil
end
function CalmAura.Has(preset: any): boolean return lookOf(preset) ~= nil end

local function numbers(list, k: number): NumberSequence
	local keys = {}
	for i, p in ipairs(list) do keys[i] = NumberSequenceKeypoint.new(p[1], p[2] * k) end
	return NumberSequence.new(keys)
end
local function colours(list): ColorSequence
	local keys = {}
	for i, c in ipairs(list) do keys[i] = ColorSequenceKeypoint.new(c[4], Color3.fromRGB(c[1], c[2], c[3])) end
	return ColorSequence.new(keys)
end
local function still(): boolean
	local ok, Theme = pcall(require, Shared.UI.Theme)
	return ok and Theme.ReducedMotion ~= nil and Theme.ReducedMotion() == true
end
local function weak(): boolean
	if UserInputService.TouchEnabled then return true end
	local ok, LowEnd = pcall(require, Shared.LowEnd)
	return ok and LowEnd.IsLowEnd()
end

local live = {} -- [character] = handle
local watching, wait = nil, 0
local function look(self): (boolean, boolean, boolean)
	local torso, head = self._torso, self._head
	local hidden = torso.LocalTransparencyModifier > 0.5
	if self._mine and not hidden then
		local camera = workspace.CurrentCamera
		hidden = camera ~= nil and (camera.CFrame.Position - head.Position).Magnitude < head.Size.Y * 1.3
	end
	return hidden, self._player ~= nil and (self._player:GetAttribute("OnMachine") or self._player:GetAttribute("PumpMeter")) ~= nil, torso.CFrame.UpVector.Y < 0.6
end
local function step(dt: number)
	wait += dt
	if wait < 0.15 then return end
	wait = 0
	for _, self in pairs(live) do
		local hidden, lifting, flat = look(self)
		if hidden ~= self._hidden or lifting ~= self._lifting or flat ~= self._flat then
			local gone = hidden and not self._hidden
			self._hidden, self._lifting, self._flat = hidden, lifting, flat
			self:_apply()
			if gone then for _, L in ipairs(self._layers) do L.e:Clear() end end
		end
	end
end

function CalmAura.Build(character: Model, preset: string, opts): any
	local looks = lookOf(preset)
	local root, head, torso = character:FindFirstChild("HumanoidRootPart") :: BasePart?, character:FindFirstChild("Head") :: BasePart?, character:FindFirstChild("UpperTorso") :: BasePart?
	local human = character:FindFirstChildOfClass("Humanoid")
	if not (looks and root and head and torso and human) then return nil end
	if live[character] then live[character]:Destroy() end
	-- sizes from the parts themselves, never from the pose (it may be built while you lie on a bench)
	local tall, arm = 0, character:FindFirstChild("LeftUpperArm") :: BasePart?
	for _, name in ipairs({ "LeftFoot", "LeftLowerLeg", "LeftUpperLeg", "LowerTorso", "UpperTorso", "Head" }) do
		local p = character:FindFirstChild(name) :: BasePart?
		tall += if p then p.Size.Y else 1
	end
	tall *= 0.81 -- (the parts overlap: measured at Growth Spurt 0, 12 and 25)
	local wide = torso.Size.X + (if arm then arm.Size.X * 2 else 0)
	local sy = tall / 8
	local sx = math.max(wide / 8.3, sy * 0.8)
	local size, behind = (sx + sy) / 2, -(torso.Size.Z / 2 + 2.2 * sx)
	local feet = -(root.Size.Y / 2 + human.HipHeight)

	local player = Players:GetPlayerFromCharacter(character)
	local others = opts ~= nil and opts.others == true
	local self = setmetatable({ _layers = {}, _owned = {}, _torso = torso, _head = head, _character = character, _player = player, _mine = player ~= nil and player == Players.LocalPlayer,
		_share = (if others then OTHERS else 1) * (if weak() then WEAK else 1), _lod = 0, _hidden = false, _lifting = false, _flat = false, _freeze = looks.freeze, _last = -10, moments = 0 }, CalmAura)
	for _, D in ipairs(looks.layers) do
		local hosts = {}
		if D.box then
			local room = Instance.new("Part")
			room.Name, room.Transparency, room.Size = "CalmRoom", 1, D.box * Vector3.new(sx, sy, sx)
			room.CanCollide, room.CanQuery, room.CanTouch, room.CastShadow, room.Massless, room.Archivable = false, false, false, false, true, false
			local at = CFrame.new(0, feet + D.y * sy, 0)
			room.CFrame = root.CFrame * at
			local weld = Instance.new("Weld")
			weld.Part0, weld.Part1, weld.C0, weld.Parent = root, room, at, room
			local folder = workspace:FindFirstChild("AuraLocal")
			if not folder then
				folder = Instance.new("Folder")
				folder.Name = "AuraLocal"
				folder.Parent = workspace
			end
			room.Parent = folder
			table.insert(self._owned, room)
			hosts = { room }
		else
			for _, name in ipairs(D.on) do table.insert(hosts, character:FindFirstChild(name)) end
		end
		for _, host in hosts do
			local e = Instance.new("ParticleEmitter")
			e.Name, e.Texture, e.Archivable = "CalmLight", D.tex, false -- (a copy of you in a menu or on the stand must not carry it along)
			e.LightInfluence, e.LightEmission, e.Brightness, e.LockedToPart = 0, D.le, D.br, true
			e.Shape, e.ShapeStyle, e.Speed = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume, NumberRange.new(0.01)
			e.Lifetime, e.Size = NumberRange.new(D.life * 0.7, D.life), numbers(D.size, size)
			e.Transparency = numbers({ { 0, 1 }, { 0.25, D.a }, { 0.7, D.a + 0.15 }, { 1, 1 } }, 1)
			e.Color, e.Rotation, e.ZOffset = colours(D.color), NumberRange.new(-D.rot, D.rot), behind + D.z
			if D.grid then e.FlipbookLayout, e.FlipbookMode = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot end
			e.Rate = 0
			e.Parent = host
			table.insert(self._owned, e)
			table.insert(self._layers, { e = e, rate = D.rate * (if host == torso then 1.6 else 1), up = (D.up or 0) * sy * 2, hands = D.on == ALL and D.le == 1 and string.find(host.Name, "LowerArm") ~= nil })
		end
	end
	self._hidden, self._lifting, self._flat = look(self)
	self:_apply()
	live[character] = self
	if not watching then watching = RunService.Heartbeat:Connect(step) end
	return self
end

function CalmAura:_apply()
	local k = if self._hidden or self._lod >= 2 then 0 else self._share * (if self._lod == 1 then MID else 1) * (if self._lifting then LIFTING else 1)
	for _, L in ipairs(self._layers) do
		L.e.Rate = L.rate * k
		L.e.Acceleration = Vector3.new(0, if self._flat then 0 else L.up, 0)
	end
end
function CalmAura:SetPower(_power: number) end -- (the pump no longer makes it bigger: more light while you lift was the annoying part)
function CalmAura:SetLOD(level: number)
	if level == self._lod then return end
	self._lod = level
	self:_apply()
	if level >= 2 then for _, L in ipairs(self._layers) do L.e:Clear() end end
end
-- the big rep
function CalmAura:Burst()
	if self._lod > 0 or self._hidden or still() or os.clock() - self._last < MOMENT_GAP then return end
	self._last = os.clock()
	self.moments += 1
	local function flare()
		for _, L in ipairs(self._layers) do
			if L.e.Parent then L.e.TimeScale = 1 L.e:Emit(math.ceil(L.rate * self._share * 0.45)) end
		end
	end
	if not self._freeze then flare() return end
	for _, L in ipairs(self._layers) do L.e.TimeScale = 0 end
	task.delay(self._freeze, flare)
end
-- an ordinary rep with a lift kit: two small licks at the hands
function CalmAura:Pulse()
	if self._lod > 0 or self._hidden or still() then return end
	for _, L in ipairs(self._layers) do if L.hands then L.e:Emit(1) end end
end
function CalmAura:Destroy()
	if live[self._character] == self then live[self._character] = nil end
	if watching and next(live) == nil then watching:Disconnect() watching = nil end
	for _, x in ipairs(self._owned) do x:Destroy() end
	self._layers, self._owned = {}, {}
end
function CalmAura.Of(character: Model?): any return character and live[character] or nil end
function CalmAura.Moment(character: Model?) local h = CalmAura.Of(character) if h then h:Burst() end end

------------------------------------------------------------------ the same light as a picture, behind a body in a ViewportFrame
local CELL = 128 -- (the moving picture is 512 px, 4 x 4)
function CalmAura.Picture(parent: GuiObject, preset: string, few: boolean?): any
	local looks = lookOf(preset)
	if not looks then return nil end
	local holder = Instance.new("Frame")
	holder.Name, holder.BackgroundTransparency, holder.Size, holder.ZIndex, holder.ClipsDescendants = "CalmPicture", 1, UDim2.fromScale(1, 1), 2, true
	holder.Parent = parent
	local random, list = Random.new(7), {}
	local function add(D, n: number, wide: number, z: number)
		for i = 1, n do
			local l = Instance.new("ImageLabel")
			l.Name, l.BackgroundTransparency, l.Image, l.AnchorPoint, l.ZIndex, l.ImageTransparency = "Light", 1, D.tex, Vector2.new(0.5, 0.5), z, 1
			if D.grid then l.ImageRectSize = Vector2.new(CELL, CELL) end
			local ratio = Instance.new("UIAspectRatioConstraint")
			ratio.Parent = l
			l.Parent = holder
			table.insert(list, { l = l, D = D, size = numbers(D.size, wide), color = colours(D.color), t = random:NextNumber() * D.life, on = -1 })
		end
	end
	for i, D in ipairs(looks.layers) do
		if D.tex == WISP then add(D, if few then 18 else 34, 0.2, 1 + i) elseif D.tex == GLINT then add(D, if few then 5 else 9, 0.05, 5) end
	end
	local function value(sequence, t: number): any
		local keys = sequence.Keypoints
		for i = 2, #keys do
			local a, b = keys[i - 1], keys[i]
			if t <= b.Time then
				local k = (t - a.Time) / math.max(b.Time - a.Time, 0.001)
				return if typeof(a.Value) == "Color3" then a.Value:Lerp(b.Value, k) else a.Value + (b.Value - a.Value) * k
			end
		end
		return keys[#keys].Value
	end
	local out = {}
	function out.step(dt: number)
		for _, p in ipairs(list) do
			local D, l = p.D, p.l
			p.t += dt
			local n = math.floor(p.t / D.life)
			if n ~= p.on then -- a new one: along the shoulders and arms, more to the sides than above the head
				p.on = n
				local side = random:NextNumber(-1, 1)
				p.x = 0.5 + (if D.tex == GLINT then side * 0.47 else math.sign(side) * 0.12 + side * 0.28)
				p.y = random:NextNumber(if D.tex == GLINT then 0.05 else 0.3, if D.tex == GLINT then 0.95 else 0.88)
				l.Rotation = random:NextNumber(-D.rot, D.rot)
			end
			local t = p.t / D.life - n
			local s = value(p.size, t)
			l.Size, l.Position = UDim2.fromScale(s, s), UDim2.fromScale(p.x, p.y - (D.up or 0) * t * 0.06)
			l.ImageColor3 = value(p.color, t)
			l.ImageTransparency = if t < 0.25 then 1 - (1 - D.a) * t / 0.25 elseif t < 0.7 then D.a + 0.15 * (t - 0.25) / 0.45 else D.a + 0.15 + (0.85 - D.a) * (t - 0.7) / 0.3
			if D.grid then
				local cell = math.min(math.floor(t * 16), 15)
				l.ImageRectOffset = Vector2.new(cell % 4, cell // 4) * CELL
			end
		end
	end
	function out.Destroy() holder:Destroy() end
	out.step(0)
	return out
end

return CalmAura
