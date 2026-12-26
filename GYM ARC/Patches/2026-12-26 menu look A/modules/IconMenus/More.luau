-- IconMenus.More: the More screen (was the small MORE drawer and the row of tiles at the top right). A card does exactly what its old button did.
-- ctx (UI/SideMenu): entries, footers, taps (LikeReward, Admin), look (Config/HudIcons Tiles), invitePercent(), pinned(entry) = it stands on the walking screen
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Shared = script.Parent.Parent.Parent
local UI = script.Parent.Parent
local M = require(script.Parent)
local IconArt = require(game:GetService("ReplicatedStorage").Shared.Config.IconArt)
local UIBus = require(UI.UIBus)
local Kit = require(UI.Kit)
local C = M.Color

local More = {}
-- pill = a tile of the top right row (TopBar), tile = a tile of the old drawer (SideMenu), foot = a row under it
More.Cards = {
	{ word = "Daily", art = "gifts", color = M.Of("Daily"), pill = "Daily", also = "Quests" },
	{ word = "Xmas", art = "calendar", color = M.Of("Xmas"), pill = "Advent", aside = true }, -- (only when its tile has no room on the walking screen)
	{ word = "Pass", art = "starwings", color = M.Of("Pass"), pill = "XPass" },
	{ word = "Top", art = "trophy", color = M.Of("Top"), pill = "Players" },
	{ word = "Trainers", art = "whistle", color = M.Of("Trainers"), tile = "Trainers", footDot = "RollReady" },
	{ word = "Genes", art = "dna", color = M.Of("Genes"), tile = "Genetics" },
	{ word = "Crew", art = "flag", color = M.Of("Crew"), tile = "Crew" },
	{ word = "Stats", art = IconArt.For("more:Stats", "star_blue"), color = M.Of("Stats"), tile = "Stats" },
	{ word = "Poses", art = "screen", color = M.Of("Poses"), tile = "Emotes" },
	{ word = "Codes", art = "scroll", color = M.Of("Codes"), pill = "Home", straight = "OpenCodes" }, -- (IconRest: the Codes window itself; the old HOME board in the world had words too small for a phone)
	{ word = "Sound", art = "sound", color = M.Of("Sound"), own = "Sound" },
	{ word = "Settings", art = "gear", color = M.Of("Settings"), pill = "Settings" },
	{ word = "Free 1K", art = "coins", color = M.Of("Free 1K"), foot = "LikeReward", tap = "LikeReward" },
	{ word = "Admin", art = "gear", color = M.Of("Admin"), foot = "Admin", tap = "Admin" }, -- (only the owner's row shows)
}

function More.Start(ctx)
	local modal = Kit.Modal({ name = "MoreMenu", title = "More", width = 600, height = 290, displayOrder = 26 })
	table.insert(UIBus.CoverGuis, "MoreMenu")
	UIBus.RegisterPanel("MoreMenu", function() if modal.isOpen() then modal.close() end end)
	local Audio = require(Shared.Audio)
	local rest = require(Shared.Config.GlowUI).On("IconRest")
	local lastOn, lastEffects = 1, 1

	local function tileOf(id)
		for _, entry in ipairs(ctx.entries) do if entry.id == id and not entry.placeholder then return entry end end
		return nil
	end
	local function footOf(name)
		for _, f in ipairs(ctx.footers) do if f.frame.Name == name then return f.frame end end
		return nil
	end
	-- after the window has closed: the next one opens on a free screen
	local function go(fn)
		return function()
			Audio.PlayUI("Click")
			modal.close()
			task.defer(fn)
		end
	end
	-- the cards to show now: { word, art, color, dot, count, fn }
	local function list()
		local TopBar = require(UI.TopBar)
		local pills = TopBar.Entries or {}
		local out, used = {}, {}
		for _, card in ipairs(More.Cards) do
			local item = nil
			if card.pill then
				local entry = pills[card.pill]
				local hidden = UIBus.HudHidden and UIBus.HudHidden[card.pill]
				local away = entry and (entry.button:GetAttribute("SteppedAside") or (entry.button.Parent and entry.button.Parent.Name == "IconAway"))
				if entry and not hidden and (away or not card.aside) and (entry.button.Visible or entry.button:GetAttribute("SteppedAside")) then
					local other = card.also and tileOf(card.also)
					local n = (entry.count or 0) + (other and other.count or 0)
					item = { dot = entry.dot or n > 0, count = n, fn = go(if card.straight and rest then function() UIBus[card.straight]:Fire() end else TopBar.Taps[card.pill]) }
				end
			elseif card.tile then
				local entry = tileOf(card.tile)
				used[card.tile] = true
				if entry and not entry.hidden and not entry.locked and not ctx.pinned(entry) then
					local foot = card.footDot and footOf(card.footDot)
					item = { dot = entry.dot or entry.isNew or (foot ~= nil and foot.Visible), count = entry.count or 0, fn = go(if foot and foot.Visible and ctx.taps[card.footDot] then ctx.taps[card.footDot] else entry.tap) }
				end
			elseif card.foot then
				local frame = footOf(card.foot)
				if frame and frame.Visible and ctx.taps[card.tap] then item = { dot = card.tap == "LikeReward", count = 0, fn = go(ctx.taps[card.tap]) } end
			else
				local music, effects = Audio.GetVolumes()
				local on = music > 0 or effects > 0
				item = { off = not on, fn = function()
					if on then lastOn, lastEffects = music, effects end
					local m, e = if on then 0 else lastOn, if on then 0 else lastEffects
					Audio.SetVolumes(m, e)
					ReplicatedStorage.Remotes.PlayerAction:FireServer("SetSettings", { music = m, effects = e })
					Audio.PlayUI("Click")
				end }
			end
			if item then
				item.id = card.word
				item.word, item.art, item.color = if item.off then "Muted" else card.word, card.art, card.color
				table.insert(out, item)
			end
		end
		-- anything else the old drawer had (a new tile nobody told this list about): never lost
		for _, entry in ipairs(ctx.entries) do
			if not entry.placeholder and not entry.hidden and not entry.locked and not ctx.pinned(entry) and not used[entry.id] and string.sub(entry.id, 1, 4) ~= "More" and entry.id ~= "Quests" then
				table.insert(out, { id = entry.id, word = (ctx.look[entry.id] or {}).label or entry.id, art = (ctx.look[entry.id] or {}).image or "star_blue", color = M.Of("Other"), dot = entry.dot or entry.isNew, count = entry.count or 0, fn = go(entry.tap) })
			end
		end
		return out
	end

	local api
	api = M.Window(modal, { name = "More", title = "More", art = require(Shared.Config.IconArt).Button.More,
		key = function()
			local out = {}
			for _, item in ipairs(list()) do table.insert(out, item.word .. tostring(item.dot) .. tostring(item.count)) end
			local invite = footOf("InviteFriends")
			return table.concat(out, ",") .. tostring(invite ~= nil and invite.Visible)
		end,
		draw = function(stage)
			local cards = list()
			local cols = if #cards > 12 then 7 else 6
			local w = if cols == 7 then 105 else 123
			for i, item in ipairs(cards) do
				local x, y = 28 + (i - 1) % cols * (w + 10), 80 + (i - 1) // cols * 122
				local _, face = M.Tap(stage, "Card" .. item.id, x, y, w, 108, function()
					item.fn()
					api.refresh()
				end)
				M.Tint(face, item.color, nil, w, 108)
				M.Icon(face, item.art, w / 2 - 42, -12, 84, { ImageTransparency = if item.off then 0.55 else 0 })
				M.Text(face, item.word, if cols == 7 then 19 else 22, if M.Skin() then 9 else 4, 80, if M.Skin() then w - 18 else w - 8)
				if item.dot then M.Dot(face, w - 17, -8, if (item.count or 0) > 0 then tostring(math.min(item.count, 99)) else nil) end
			end
			local invite = footOf("InviteFriends")
			if invite and invite.Visible then
				M.Button(stage, "Main", "green", "Invite a friend +" .. ctx.invitePercent() .. "%", 22, 262, 326, 320, 48, go(function() UIBus.InviteFriends:Fire() end))
			end
		end })
	Players.LocalPlayer:GetAttributeChangedSignal("OnMachine"):Connect(function() if modal.isOpen() then modal.close() end end)
	Audio.VolumesChanged.Event:Connect(api.refresh)
	return { open = function()
		Audio.PlayUI("Click")
		UIBus.PanelOpened("MoreMenu")
		modal.open()
	end, close = function() if modal.isOpen() then modal.close() end end, modal = modal }
end
return More
