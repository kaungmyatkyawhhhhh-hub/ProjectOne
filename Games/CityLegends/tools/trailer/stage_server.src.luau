--!nocheck
-- stage_server.luau: the server side of the trailer's filming. Made by make_trailer.py, change stage_server.src.luau instead.
-- Server of a Studio test Play, pasted into execute_luau BEFORE film_client.luau. MODE = "off" takes everything away again.
-- It puts three cars far up in the air (the client moves them) and keeps the places loaded where the camera is, not the player.
local MODE = "on"
local DATA = --[[DATA]] {}

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
assert(RunService:IsStudio() and RunService:IsServer(), "stage_server: only in a test Play in Studio, on the server")

local folder = workspace:WaitForChild("PlayerCars", 10)
assert(folder, "stage_server: workspace.PlayerCars is not there, is this Myanmar City?")

---------------------------------------------------------------------
-- away with an older stage
---------------------------------------------------------------------
if _G.FILM_STAGE then
	pcall(_G.FILM_STAGE.clean)
end
for _, c in folder:GetChildren() do
	if string.match(c.Name, "^Film_") then
		c:Destroy()
	end
end
local old = ReplicatedStorage:FindFirstChild("FilmStage")
if old then
	old:Destroy()
end
if MODE == "off" then
	return "the film stage is gone"
end

---------------------------------------------------------------------
-- the cars: the game's own builder, as Main.spawnFor does it, without an owner and without the drive forces
---------------------------------------------------------------------
local Shared = ReplicatedStorage:WaitForChild("Shared", 10)
local CarBuilder = require(Shared:WaitForChild("CarBuilder", 10))
local Cars = require(Shared:WaitForChild("Cars", 10))
local Plates = require(Shared:WaitForChild("Plates", 10))
local rng = Random.new(27)
local made, out, i = {}, {}, 0
for who, c in DATA.cars do
	i += 1
	local spec = Cars.get(c.id)
	local ok, model = pcall(CarBuilder.build, spec, { interior = true, lights = true, anchored = true })
	if ok and model then
		model.Name = "Film_" .. who
		model:SetAttribute("Electric", spec.Electric == true)
		model:SetAttribute("PlateKind", if c.job == "taxi" then "taxi" else "private")
		model:SetAttribute("Plate", if c.job == "taxi" then Plates.taxi(rng) elseif c.job == "police" then "POLICE" else Plates.roll(rng))
		if c.look then
			model:SetAttribute("Custom", HttpService:JSONEncode(c.look))
			model:SetAttribute("JobCar", c.job)
		end
		model:SetAttribute("EngOn", false)
		model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		model:PivotTo(CFrame.new(34700 + i * 60, 20000, 27000))
		model:SetAttribute("Pieces", #model:GetDescendants())
		model.Parent = folder
		table.insert(made, model)
		table.insert(out, who .. " " .. tostring(model:GetAttribute("Pieces")) .. " pieces")
	else
		table.insert(out, who .. " FAILED: " .. tostring(model))
	end
end

---------------------------------------------------------------------
-- the places: the client says where it films next
---------------------------------------------------------------------
local before = {} -- player -> the focus it had
local parts = {} -- player -> { our focus parts }
local function back(player)
	for _, p in parts[player] or {} do
		pcall(player.RemoveReplicationFocus, player, p)
		p:Destroy()
	end
	if before[player] then
		pcall(function()
			player.ReplicationFocus = before[player].was
		end)
	end
	parts[player], before[player] = nil, nil
	return true
end
-- list[1] = where it films now, the others = where it goes next (they load in the meantime)
local function go(player, list)
	local was = before[player] or { was = player.ReplicationFocus }
	local gone = parts[player] or {}
	before[player], parts[player] = was, {}
	for n, at in list do
		local p = Instance.new("Part")
		p.Name = "FilmFocus"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.Transparency, p.Size, p.CFrame = 1, Vector3.one, CFrame.new(at)
		p.Parent = workspace
		table.insert(parts[player], p)
		if n == 1 then
			player.ReplicationFocus = p
		else
			pcall(player.AddReplicationFocus, player, p)
		end
	end
	for _, p in gone do
		pcall(player.RemoveReplicationFocus, player, p)
		p:Destroy()
	end
	return pcall(player.RequestStreamAroundAsync, player, list[1], 12)
end

local remote = Instance.new("RemoteFunction")
remote.Name = "FilmStage"
local stage = {}
function stage.clean()
	for player in table.clone(before) do
		back(player)
	end
	for _, m in made do
		m:Destroy()
	end
	remote:Destroy()
	_G.FILM_STAGE = nil
end
remote.OnServerInvoke = function(player, what, list)
	if what == "go" and type(list) == "table" and typeof(list[1]) == "Vector3" then
		return go(player, list)
	elseif what == "back" then
		return back(player)
	elseif what == "clean" then
		back(player)
		task.defer(stage.clean)
		return true
	end
	return false
end
remote.Parent = ReplicatedStorage
_G.FILM_STAGE = stage
return "film stage: " .. table.concat(out, ", ") .. ". Now film_client.luau on the client"
