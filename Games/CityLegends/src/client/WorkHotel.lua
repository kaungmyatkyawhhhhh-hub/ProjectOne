--!strict
--[[
	WorkHotel (client, 1 Jan 2027): what the valet and porter of the two hotels sees on his own machine: the guest and what he says, the
	lit bay on the ground, the loaded trolley before him, the case that fell. server/WorkValet decides everything.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local Strings = require(Shared:WaitForChild("Strings")) :: any
local UI = require(script.Parent:WaitForChild("UI")) :: any
local People = require(script.Parent:WaitForChild("WorkPeople")) :: any
local Pad = require(script.Parent:WaitForChild("WorkPad")) :: any

local Hotel = {}
local things: { Instance } = {}
local shownFor: any = nil
local guest: any, guestId = nil, 0

local function hotelOf(id: string): any
	for _, h in Data.valet.Hotels do
		if h.id == id then
			return h
		end
	end
	return Data.valet.Hotels[1]
end
local function dropThings()
	for _, p in things do
		p:Destroy()
	end
	table.clear(things)
	shownFor = nil
end
-- four strips of light on the ground round the place where the car must stand
local function bay(at: CFrame)
	local W, L = 7.6, 16.5
	for _, s in { { W / 2, 0, 0.35, L }, { -W / 2, 0, 0.35, L }, { 0, L / 2 - 0.18, W - 0.75, 0.35 }, { 0, -L / 2 + 0.18, W - 0.75, 0.35 } } do
		local p = Instance.new("Part")
		p.Name, p.Material, p.Color = "WorkBay", Enum.Material.Neon, Pad.AMBER
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Size = Vector3.new(s[3], 0.06, s[4])
		p.CFrame = at * CFrame.new(s[1], 0.14, s[2])
		p.Parent = workspace
		table.insert(things, p)
	end
end

-- returns where the arrow stands, and what is in his hands
function Hotel.show(v: any): (Vector3?, string?)
	local h = hotelOf(v.hotel or "")
	if v.guest and v.guest ~= guestId then
		guestId = v.guest
		if guest then
			guest.leave(h.door)
		end
		guest = People.new(v.guest, CFrame.lookAt(h.guest + (if v.what == "out" then (h.door - h.guest) * 0.6 else Vector3.new(3, 0, 1)), h.guest))
		if guest then
			guest.look(h.porch.Position)
			if v.what == "out" then
				guest.go(h.guest)
				Pad.hit("WorkBell", 0.8)
				guest.say(Strings.get("work.valet.say.out"))
			elseif v.what == "in" then
				Pad.hit("Keys", 0.8)
				guest.act("give", "KeyTag")
				guest.say(if (v.price or 0) >= 100000 then Strings.get("work.valet.say.dear", UI.formatCash(v.price)) else Strings.get("work.valet.say.in"))
			else
				Pad.hit("WorkBell", 0.8)
				guest.say(Strings.get("work.valet.say.bag"))
			end
		end
	end
	local mark = if v.phase == "park" then v.to elseif v.phase == "fetch" and v.fell then v.pos else nil
	if shownFor ~= mark then
		dropThings()
		shownFor = mark
		if v.phase == "park" then
			bay(v.to)
			if guest and v.what == "in" then
				guest.leave(h.door)
				guest = nil
			end
		elseif mark then -- (the cases lie where they fell)
			for i, x in { -1, 1 } do
				local src = Pad.kitPart("Suitcase")
				if src then
					local p = src:Clone()
					p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
					p.CFrame = CFrame.new(v.pos.X + x * 1.3, h.door.Y + 0.55, v.pos.Z + i * 0.9 - 1) * CFrame.Angles(0, i * 1.3, 0)
					p.Parent = workspace
					table.insert(things, p)
				end
			end
		end
	end
	if v.phase == "rest" then
		if guest and not v.lost then
			guest.glad()
			if v.what == "out" then -- (to his car, and away)
				guest.leave(h.porch.Position)
				guest = nil
			end
		end
		return nil, nil
	elseif v.phase == "go" then
		return v.pos, nil
	elseif v.phase == "push" then
		if guest then
			guest.go(h.door + Vector3.new(2, 0, 2))
		end
		return v.pos, "Trolley"
	elseif v.phase == "key" then
		return v.pos, "KeyTag"
	end
	return v.pos, nil
end

function Hotel.clear()
	dropThings()
	guest, guestId = nil, 0 -- (WorkPeople clears the people)
end

return Hotel
