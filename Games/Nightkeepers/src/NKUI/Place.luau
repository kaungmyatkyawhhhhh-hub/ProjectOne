--!nonstrict
-- NKUI.Place: taps on the world, the spot of the see-through Hunter, and which placed Hunter a tap means.
-- World draws the ghost: Bus ("Preview", kind or nil, spot or nil). The spot is always legal (Config.nearestSpot).
local UserInputService = game:GetService("UserInputService")
local Place = {}

local TAP_TIME, TAP_MOVE = 0.35, 14 -- longer or further than this is a camera drag or a walk
local AHEAD = 15 -- studs in front of the player, where the ghost waits until a tap moves it
local FORGET = 75 -- a tapped spot this far behind the player is given up

-- onTap(position, touch): a short press that stayed still and was on no button.
-- blocked(position) = one of our buttons is there. A thumb already walking or turning does not matter: every finger is followed alone.
function Place.taps(blocked: (Vector2) -> boolean, onTap: (Vector2, boolean) -> ())
	local down: { [InputObject]: { at: Vector2, t: number } } = {}
	UserInputService.InputBegan:Connect(function(i, processed)
		local touch = i.UserInputType == Enum.UserInputType.Touch
		if not touch and i.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		local at = Vector2.new(i.Position.X, i.Position.Y)
		if processed then
			-- the walking thumbstick claims every touch in its corner, also a plain tap on the ground there
			local view = workspace.CurrentCamera.ViewportSize
			if not (touch and at.X < view.X * 0.45 and at.Y > view.Y * 0.25) then
				return
			end
		end
		if not blocked(at) then
			down[i] = { at = at, t = os.clock() }
		end
	end)
	UserInputService.InputEnded:Connect(function(i)
		local d = down[i]
		if d then
			down[i] = nil
			local at = Vector2.new(i.Position.X, i.Position.Y)
			if os.clock() - d.t <= TAP_TIME and (at - d.at).Magnitude <= TAP_MOVE then
				onTap(at, i.UserInputType == Enum.UserInputType.Touch)
			end
		end
	end)
end

-- deps: others() = positions of the placed Hunters, list() = { { id, pos } }, root() = the player's root part or nil, mode() = "mouse" | "touch" | "pad", blocked
function Place.new(Config: any, Bus: any, deps: any)
	local self: any = { kind = nil, spot = nil, first = false }
	local tapped: Vector3? = nil
	local wait = 0

	-- what a screen position points at; the sky counts as far away
	function self.world(at: Vector2): Vector3
		local cam = workspace.CurrentCamera
		local ray = cam:ScreenPointToRay(at.X, at.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local map, root = workspace:FindFirstChild("Map"), deps.root()
		local skip = { workspace:FindFirstChild("NKWorldLocal"), root and root.Parent, map and map:FindFirstChild("Bounds") }
		local list = {}
		for _, o in pairs(skip) do
			table.insert(list, o)
		end
		params.FilterDescendantsInstances = list
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 400, params)
		if hit then
			return hit.Position
		end
		local down = ray.Direction.Y < -0.02 and ray.Origin.Y / -ray.Direction.Y or 150
		return ray.Origin + ray.Direction * math.clamp(down, 0, 300)
	end
	-- screen position of a world point, nil when it is not in view
	function self.screen(pos: Vector3): Vector2?
		local p, seen = workspace.CurrentCamera:WorldToScreenPoint(pos)
		return if seen then Vector2.new(p.X, p.Y) else nil
	end
	-- how many pixels some studs are at that place
	local function pixels(pos: Vector3, studs: number): number
		local cam = workspace.CurrentCamera
		local depth = math.max(1, -cam.CFrame:PointToObjectSpace(pos).Z)
		return studs * cam.ViewportSize.Y / (2 * math.tan(math.rad(cam.FieldOfView) / 2) * depth)
	end
	-- a tap counts from the feet to the hat; 0 = right on it, 1 = the edge
	local function near(at: Vector2, pos: Vector3, touch: boolean): number
		local low, high = self.screen(pos + Vector3.yAxis), self.screen(pos + Vector3.yAxis * 6)
		if not low or not high then
			return math.huge
		end
		local line = high - low
		local along = math.clamp((at - low):Dot(line) / math.max(1, line:Dot(line)), 0, 1)
		return (at - low - line * along).Magnitude / math.max(touch and 40 or 22, pixels(pos, 3))
	end
	function self.hunterAt(at: Vector2, touch: boolean): number?
		local best, id = math.huge, nil
		local eye = workspace.CurrentCamera.CFrame.Position
		for _, h in deps.list() do
			local d = near(at, h.pos, touch)
			-- two overlap on the screen: the one in front wins
			local score = d + (h.pos - eye).Magnitude * 0.02
			if d < 1 and score < best then
				best, id = score, h.id
			end
		end
		return id
	end
	function self.onGhost(at: Vector2): boolean
		return self.spot ~= nil and near(at, self.spot, true) < 1
	end

	local function show(kind: string?, spot: Vector3?)
		if kind ~= self.sentKind or spot ~= self.sentSpot then
			self.sentKind, self.sentSpot = kind, spot
			Bus:Fire("Preview", kind, spot)
		end
	end
	function self.open(kind: string, first: boolean)
		if not self.kind then
			tapped = nil
			self.first = first
		end
		self.kind = kind
		wait = 0
		self.step(0)
	end
	function self.close()
		self.kind, self.spot, self.first, tapped = nil, nil, false, nil
		show(nil, nil)
	end
	-- where the player wants it, before it snaps
	local function want(): Vector3?
		local root, mode = deps.root(), deps.mode()
		if tapped and root and (tapped - root.Position).Magnitude > FORGET then
			tapped = nil
		end
		if tapped then
			return tapped
		end
		if mode == "mouse" and not self.first then -- the free one waits on its spot; a click on the ground puts it there instead
			local mouse = UserInputService:GetMouseLocation()
			local at = mouse - game:GetService("GuiService"):GetGuiInset()
			if deps.blocked(at) then
				return self.spot
			end
			return self.world(at)
		end
		if self.first then
			return Config.FirstSpot
		end
		if not root then
			return self.spot
		end
		local look = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
		return root.Position + (if look.Magnitude > 0.01 then look.Unit else Vector3.zAxis) * AHEAD
	end
	function self.step(dt: number)
		if not self.kind then
			return
		end
		wait -= dt
		if wait <= 0 then
			wait = 0.05
			local at = want()
			self.spot = at and Config.nearestSpot(at, deps.others())
			show(self.kind, self.spot or at)
		end
	end
	-- a tap on the ground; keep = the ghost stays there (touch)
	function self.aim(at: Vector2, keep: boolean)
		local pos = self.world(at)
		tapped = keep and pos or nil
		self.spot = Config.nearestSpot(pos, deps.others())
		show(self.kind, self.spot or pos)
	end
	return self
end

return Place
