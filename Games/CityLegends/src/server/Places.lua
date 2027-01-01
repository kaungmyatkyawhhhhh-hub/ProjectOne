--!strict
--[[
	Places (server, 1 Jan 2027): the shop fronts of the malls that do something (shared/PlaceUses): a drink or a meal for cash,
	the gem shop's page. The player's game draws the prompts and asks here; the price, the cash and the distance count here.
	A meal gives nothing but the thing in your hand: cash out of the game, never into it.
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local P = require(Shared:WaitForChild("PlaceUses"))
local Who = require(Shared:WaitForChild("Who"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData")) :: any

local Places = {}
local last: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any

function Places.use(player: Player, id: any, Luxe: any): any
	local place = if type(id) == "string" then P.ById[id] else nil
	local root = Who.walking(player)
	if not place or not root or (root.Position - place.pos).Magnitude > P.Reach then
		return { ok = false }
	end
	if os.clock() - (last[player] or -math.huge) < P.Every then
		return { ok = false, wait = true }
	end
	if place.use == "gems" then
		last[player] = os.clock()
		Luxe.fire(player, { kind = "openShop" })
		return { ok = true }
	elseif place.use ~= "eat" then
		return { ok = false }
	end
	local data = PlayerData.get(player)
	if not data then
		return { ok = false }
	end
	local price = place.price :: number
	if data.Cash < price then
		return { ok = false, poor = true }
	end
	last[player] = os.clock()
	PlayerData.addCash(player, -price, "Shop", "food")
	if player:GetAttribute("Holds") == nil then -- (1 Jan 2027: the others see it in his hand too, client/Poses)
		player:SetAttribute("Holds", place.look)
		task.delay(6.2, function()
			if player:GetAttribute("Holds") == place.look then
				player:SetAttribute("Holds", nil)
			end
		end)
	end
	return { ok = true, price = price }
end

function Places.init(ctx: any, Luxe: any)
	if not P.On then
		return
	end
	local call: RemoteFunction = ctx.remote("RemoteFunction", "PlaceCall")
	call.OnServerInvoke = function(player: Player, id: any): any
		return Places.use(player, id, Luxe)
	end
end

return Places
