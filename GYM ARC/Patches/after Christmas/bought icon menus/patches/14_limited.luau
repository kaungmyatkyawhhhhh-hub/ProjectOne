-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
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
local bad, ready = {}, {}
for _, item in ipairs(PATCH) do
	local where, src = item[1], item[1].Source
	for i, p in ipairs(item[2]) do
		local a, b = string.find(src, p[1], 1, true)
		if not a then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": not found")
		elseif string.find(src, p[2], 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": already in")
		elseif string.find(src, p[1], b + 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": found twice")
		else src = string.sub(src, 1, a - 1) .. p[2] .. string.sub(src, b + 1) end
	end
	local ok, err = loadstring(src)
	if not ok then table.insert(bad, where:GetFullName() .. ": " .. tostring(err)) end
	table.insert(ready, { where, src })
end
if #bad > 0 then return "NOTHING WRITTEN\n" .. table.concat(bad, "\n") end
for _, r in ipairs(ready) do
	-- (a script over 200,000 letters cannot be set through .Source)
	if #r[2] >= 200000 then game:GetService("ScriptEditorService"):UpdateSourceAsync(r[1], function() return r[2] end) else r[1].Source = r[2] end
end
return "patched " .. #ready .. " scripts"
