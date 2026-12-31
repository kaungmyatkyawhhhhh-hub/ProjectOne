--!strict
--[[
	Who (shared, 31 Dec 2026): where a player is. Three meanings, on purpose not one: pick the one the rule needs.
	It only looks. Not here because their rule is another one: Rob.rootOf (his parked car counts too) and Crime's own.
]]
local Who = {}

-- his body: alive, sitting down is fine
function Who.foot(player: Player): BasePart?
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not hum or hum.Health <= 0 then
		return nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- his body: alive and not sitting (guns, the fist)
function Who.walking(player: Player): BasePart?
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not hum or hum.Health <= 0 or hum.SeatPart then
		return nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- the place: his body, alive or not; without one (he drives) his car
function Who.at(player: Player, getCar: (Player) -> Model?): Vector3?
	local character = player.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	if hrp then
		return hrp.Position
	end
	local car = getCar(player)
	return if car and car.PrimaryPart then car.PrimaryPart.Position else nil
end

return Who
