--!strict
-- Store: what this player may buy (Config.Shop) and inviting friends. Only the asking: the server gives.
-- Nothing is shown before your first win, and nothing that is not made on Roblox yet.
local Market, Social, Run = game:GetService("MarketplaceService"), game:GetService("SocialService"), game:GetService("RunService")
local LTD = script.Parent
local Cfg, Act = require(LTD:WaitForChild("Config")) :: any, LTD:WaitForChild("Act") :: RemoteEvent
local me = game:GetService("Players").LocalPlayer
local Store = { PlayOn = false, CanInvite = false } -- PlayOn: he pressed KEEP PLAYING and is paying right now
local cost = {} :: any
function Store.list(): { any }
	local won = false
	for _, l in Cfg.LegendOrder do
		won = won or (me:GetAttribute("W_" .. l) or 0) > 0
	end
	return if won then Cfg.selling(Run:IsStudio() and workspace:GetAttribute("LTD_Shop") == true) else {}
end
task.spawn(function() -- the real prices
	for _, q in Cfg.selling(false) do
		for _ = 1, 3 do
			local ok, i = pcall(Market.GetProductInfo, Market, q.Id, if q.Pass then Enum.InfoType.GamePass else Enum.InfoType.Product)
			if ok then
				cost[q.Key] = i.PriceInRobux
				break
			end
			task.wait(3)
		end
	end
end)
function Store.price(q: any): string
	return `{utf8.char(0xE002)} {cost[q.Key] or (if q.Id == 0 then q.Want else "...")}`
end
function Store.buy(q: any)
	if q.Id == 0 then
		Act:FireServer("Buy", q.Key)
	elseif q.Pass then
		Market:PromptGamePassPurchase(me, q.Id)
	else
		Market:PromptProductPurchase(me, q.Id)
	end
end
-- INVITE: only from the lobby, a match server is closed for others
task.spawn(function()
	local ok, yes = pcall(Social.CanSendGameInviteAsync, Social, me)
	Store.CanInvite = ok and yes or Run:IsStudio()
end)
function Store.invite()
	local o = Instance.new("ExperienceInviteOptions")
	o.PromptMessage = `Bring somebody new: {Cfg.Guest.Host} gold for you, {Cfg.Guest.New} for them after their first match!`
	pcall(Social.PromptGameInvite, Social, me, o)
end
return Store
