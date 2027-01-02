--!strict
--[[
	WorkTools (server, 2 Jan 2027, owner: "as a firefighter ... u should make it in their itembar with the items and u can use the
	items when u hold / click them"): a job's own things as Tools in Roblox's item bar. Only the slot and the picture: what he
	holds is drawn by client/WorkWorld and Poses, what it does is decided in the job (server/WorkFire). The attribute WorkTool
	keeps them apart from the handcuffs and guns (server/Guns). Every new body gets them again (Roblox empties the bag).
	give(player, list) five times a second while he is at work; take(player) when he goes; inHand(player) = the id, or nil.
]]
local WorkTools = {}

local function each(player: Player, fn: (Tool, boolean) -> ())
	for i, at in { player:FindFirstChildOfClass("Backpack") :: any, player.Character :: any } do
		if at then
			for _, t in at:GetChildren() do
				if t:IsA("Tool") and t:GetAttribute("WorkTool") then
					fn(t, i == 2)
				end
			end
		end
	end
end

function WorkTools.give(player: Player, list: { any })
	local pack = player:FindFirstChildOfClass("Backpack")
	local there = false
	each(player, function()
		there = true
	end)
	if there or not pack or not player.Character then
		return
	end
	for _, one in list do
		local t = Instance.new("Tool")
		t.Name, t.ToolTip, t.TextureId = one.name, one.name, one.icon
		t.RequiresHandle, t.CanBeDropped = false, false
		t:SetAttribute("WorkTool", one.id)
		t.Parent = pack
	end
end

function WorkTools.take(player: Player)
	each(player, function(t)
		t:Destroy()
	end)
end

function WorkTools.inHand(player: Player): string?
	local id: string? = nil
	each(player, function(t, held)
		if held then
			id = t:GetAttribute("WorkTool") :: string
		end
	end)
	return id
end

return WorkTools
