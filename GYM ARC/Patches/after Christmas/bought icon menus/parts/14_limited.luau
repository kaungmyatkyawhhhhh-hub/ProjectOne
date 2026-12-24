-- NORTH STAR PAGE (25 Dec, owner on the drawing: "Yes, build it"; switch IconLimited, needs IconSkin): IconMenus.Limited draws the page of a limited set; Shared/UI/LimitedLive (lifting) puts you in its frame.
-- LimitedShop keeps what is sold, the prices and the one buy path. Off = the old screen with its booth, untouched.
local PATCH = {
	{ S.Config.GlowUI, {
		{ "	IconShop = ", "	IconLimited = false, -- (25 Dec) the North Star page: you, what it gives, three things to buy (Shared/UI/IconMenus/Limited)\n	IconShop = " },
	} },
	-- names and the title's picture for the page: a next set gives its own here
	{ S.Config.Limiteds, {
		{ 'aura = "NorthStar", name = "North Star", kind = "Aura", drop = "NorthStar",', 'aura = "NorthStar", name = "North Star", kind = "Aura", drop = "NorthStar", page = { name = "Dragon", title = { 330, 250, 380 }, snow = true }, -- (page: its name on the limited page, the part of its picture that is the title\'s icon)' },
		{ 'name = "North Star Gauntlets", kind = "Gauntlets", drop = "NorthStar",', 'name = "North Star Gauntlets", kind = "Gauntlets", drop = "NorthStar", page = { name = "Fists", snow = true },' },
	} },
	{ S.UI.LimitedShop, {
		{ "modalHandle.close = LimitedShop.Close\n", [[
-- (25 Dec, switch IconLimited) the new page. It draws and closes itself (Kit.Modal); from here it gets what is sold, the prices and the buying. The old screen above is then never built
local GlowUI = require(Shared.Config.GlowUI)
if GlowUI.On("IconLimited") and GlowUI.On("IconSkin") then
	local page, set = nil, {}
	local ctx = {
		items = function() return set end, art = artOf, left = left, saving = ShopPrices.Saving,
		state = function(it) if attr(it.key, "State") == nil then return nil end return stateOf(it) end,
		serial = function(it) return player:GetAttribute("Limited_" .. it.key) end,
		live = function(it) return ShopPrices.Live(it.product) end,
		buy = function(it)
			local action = ReplicatedStorage.Remotes.PlayerAction
			action:FireServer("ShopEvent", { event = "LimitedShopPrompt" })
			action:FireServer("LimitedBuy", it.key)
		end,
	}
	function LimitedShop.IsOpen(): boolean return page ~= nil and page.modal.isOpen() end
	function LimitedShop.Close() if page then page.modal.close() end end
	function LimitedShop.Open(key: string?, pickKey: string?)
		local drop = dropOf(key)
		local list = drop and itemsOf(drop) or {}
		if #list == 0 then return false end
		local function rank(it) return (if it.includes then 1000 else 0) + (table.find(Limiteds.List, it) or 0) end
		table.sort(list, function(a, b) return rank(a) < rank(b) end)
		set = list
		if not page then
			page = require(Shared.UI.IconMenus.Limited).Start(ctx)
			local function changed(name: string) if string.sub(name, 1, 8) == "Limited_" then page.paint() end end
			ReplicatedStorage.AttributeChanged:Connect(changed)
			player.AttributeChanged:Connect(changed)
			ShopPrices.Changed:Connect(page.paint)
			player.CharacterAdded:Connect(LimitedShop.Close)
			game:GetService("GuiService").MenuOpened:Connect(LimitedShop.Close)
		end
		ShopPrices.LoadExtra()
		page.open(pickKey or key)
		return true
	end
	return LimitedShop
end
modalHandle.close = LimitedShop.Close
]] },
	} },
}
