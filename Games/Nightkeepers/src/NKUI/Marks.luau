--!nonstrict
-- NKUI.Marks: "it shakes, so touch it". A bubble over every shaking bush and the boss's tree, one arrow at the
-- screen edge for the most important one out of view, and the big BOO! button when one is near.
local Kit = require(script.Parent.Kit)
local C = Kit.C
local Marks = {}
local BUBBLES = 3 -- two bushes and the boss's tree
local SIZE = 62

local function bubble(root: any, name: string, onTap: () -> ()): any
	local b = Kit.button(root, { Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(SIZE, SIZE), Visible = false, ZIndex = -1 }, { Color = C.Yellow, Corner = SIZE / 2, Lip = 4 }, onTap)
	local at = { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }
	b.boss, b.bush = Kit.icon(b.face, "boss", 44, at), Kit.icon(b.face, "bush", 44, at)
	function b.set(kind: string)
		b.boss.Visible, b.bush.Visible = kind == "Tree", kind == "Bush"
		b.paint(kind == "Tree" and C.Red or C.Yellow)
	end
	return b
end

-- onBoo(target): the player tapped a bubble, the arrow or BOO!
function Marks.new(root: any, onBoo: (any, any) -> ())
	local self: any = { edgeOn = false, near = nil }
	local pool = {}
	for i = 1, BUBBLES do
		local b
		b = bubble(root, "Shake" .. i, function()
			if b.target then
				onBoo(b.target, b)
			end
		end)
		-- the little tail that points at the bush
		local tail = Kit.make("Frame", b.body, { Name = "Tail", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -1), Size = UDim2.fromOffset(16, 16), Rotation = 45, BackgroundColor3 = Kit.Ink, ZIndex = 0 })
		Kit.make("UICorner", tail, { CornerRadius = UDim.new(0, 3) })
		pool[i] = b
	end
	local edge
	edge = bubble(root, "Edge", function()
		if edge.target then
			onBoo(edge.target, edge)
		end
	end)
	local turn = Kit.frame(edge.root, { Name = "Turn", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(SIZE, SIZE), ZIndex = 0 })
	Kit.icon(turn, "arrow", 40, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -4) })
	local far = Kit.text(edge.root, "", 20, { Name = "Far", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.fromOffset(60, 24), ZIndex = 6 })

	local boo = Kit.button(root, { Name = "Boo", AnchorPoint = Vector2.new(1, 1), Size = UDim2.fromOffset(112, 94), Visible = false }, { Color = C.Green, Corner = 30, Lip = 7 }, function()
		if self.near then
			onBoo(self.near, self.booButton)
		end
	end)
	self.booButton = boo
	local pic = { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4) }
	local booBush, booBoss = Kit.icon(boo.face, "bush", 42, pic), Kit.icon(boo.face, "boss", 42, pic)
	Kit.text(boo.face, "BOO!", 34, { Size = UDim2.new(1, -12, 0, 38), Position = UDim2.new(0, 6, 1, -42), ZIndex = 5 })
	local key = Kit.panel(boo.body, { Name = "Key", Position = UDim2.fromOffset(-6, -6), Size = UDim2.fromOffset(30, 28), ZIndex = 6, Visible = false }, nil, 7, 3)
	local keyT = Kit.text(key.face, "E", 17, { ZIndex = 3 })
	function self.key(s: string?)
		key.root.Visible = s ~= nil
		keyT.Text = s or ""
	end
	-- up = points between the screen's bottom and the button
	function self.layout(up: number)
		boo.root.Position = UDim2.new(1, -120, 1, -up)
	end
	self.layout(110)

	-- every frame. targets = { { what = "Tree" | "Bush", n, pos } }, the boss first; me = the player's position; reach = studs BOO! works from;
	-- top = where the goal line, boss bar and message end: no bubble behind them
	function self.follow(targets: { any }, me: Vector3?, reach: number, top: number)
		local cam = workspace.CurrentCamera
		local k = root:FindFirstChildOfClass("UIScale").Scale
		local size = root.AbsoluteSize / k
		local bob = Kit.still() and 0 or math.sin(os.clock() * 7) * 5
		local out, best, bestDist = nil, nil, reach
		for i, b in pool do
			local t = targets[i]
			b.target = t
			local at = nil
			if t then
				local away = me and ((me - t.pos) * Vector3.new(1, 0, 1)).Magnitude or math.huge
				t.away = away
				if away <= bestDist then
					best, bestDist = t, away
				end
				local p, seen = cam:WorldToScreenPoint(t.pos + Vector3.yAxis * (t.what == "Tree" and 11 or 7))
				local s = (Vector2.new(p.X, p.Y) - root.AbsolutePosition) / k
				-- close to a tall tree the top is above the screen: keep the bubble in view as long as it is ahead
				if seen or (p.Z > 0 and s.X > 30 and s.X < size.X - 30 and s.Y < 0) then
					local under = if math.abs(s.X - size.X / 2) < 185 then math.max(40, top + 40) else 60
					at = Vector2.new(math.clamp(s.X, 36, size.X - 36), math.clamp(s.Y, under, size.Y - 40))
				end
				out = out or (not at and t or nil)
			end
			b.root.Visible = at ~= nil
			if at then
				b.set(t.what)
				b.root.Position = UDim2.fromOffset(at.X, at.Y + bob)
			end
		end
		edge.target = out
		edge.root.Visible = out ~= nil
		self.edgeOn = out ~= nil
		if out then
			edge.set(out.what)
			-- like a compass: up = straight ahead
			local p = out.pos - (me or cam.CFrame.Position) -- from the player, not from the camera behind them
			local side = cam.CFrame.RightVector
			local dir = Vector2.new(p.X * side.X + p.Z * side.Z, p.Z * side.X - p.X * side.Z)
			dir = dir.Magnitude > 0.01 and dir.Unit or Vector2.yAxis
			-- a box free of the hearts, the cards, BOO! and FLARE; mostly it sits at the left or right side
			local low, high = Vector2.new(60, math.max(156, top + 50)), Vector2.new(size.X - 290, size.Y - 210)
			local mid, half = (low + high) / 2, (high - low) / 2
			edge.root.Position = UDim2.fromOffset(mid.X + math.clamp(dir.X * 2.5, -1, 1) * half.X + dir.X * bob, mid.Y + dir.Y * math.max(half.Y, 0) + dir.Y * bob)
			turn.Rotation = math.deg(math.atan2(dir.Y, dir.X)) - 90
			far.Text = out.away < 1e4 and tostring(math.round(out.away)) or ""
			-- the number sits on the side away from the pointer
			far.Position = UDim2.new(0.5, 0, dir.Y > 0.3 and 0 or 1, dir.Y > 0.3 and -8 or 6)
		end
		self.near = best
		if best then
			booBush.Visible, booBoss.Visible = best.what == "Bush", best.what == "Tree"
		end
		if boo.root.Visible ~= (best ~= nil) then
			boo.root.Visible = best ~= nil
			Kit.pulse(boo, best ~= nil)
		end
	end
	return self
end

return Marks
