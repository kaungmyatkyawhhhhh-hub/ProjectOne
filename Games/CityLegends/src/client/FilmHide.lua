--[[
	FilmHide (2 Jan 2027, owner: "our cinematic mode sometimes bugs and all the guis disappear even after exiting"): the only owner
	of "hidden for the film".
	The old way wrote down which screens were on, once, and put exactly that back. A screen that another window had put away at that
	moment was written down as "off"; the window then gave it back during the film, and leaving the film switched it off for good.
	Now every screen is listened to while the film runs: if somebody switches one on, it stays hidden, but it is on again after the
	film. FilmHide.off() can be called at any time and as often as you like.
]]
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local FilmHide = {}

local on = false
local want: { [any]: boolean } = {} -- every screen we hide -> is it on without the film?
local conns: { RBXScriptConnection } = {}
local CORE = { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Health, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.Chat, Enum.CoreGuiType.EmotesMenu }
local core: { [any]: boolean } = {}

local function hide(g: any)
	-- (the film's own screens carry the attribute Film. SurfaceGuis stay: the car's dials stand in PlayerGui too)
	if want[g] ~= nil or not (g:IsA("ScreenGui") or g:IsA("BillboardGui")) or g:GetAttribute("Film") then
		return
	end
	want[g] = g.Enabled
	g.Enabled = false
	table.insert(conns, g:GetPropertyChangedSignal("Enabled"):Connect(function()
		if on and g.Enabled then
			want[g] = true
			g.Enabled = false
		end
	end))
end

-- Roblox's own screens tell nobody when they come back: looked at now and then (PhotoMode, 4 times a second)
function FilmHide.look()
	if not on then
		return
	end
	for _, t in CORE do
		pcall(function()
			local shown = StarterGui:GetCoreGuiEnabled(t)
			if core[t] == nil then
				core[t] = shown
			elseif shown then
				core[t] = true
			end
			if shown then
				StarterGui:SetCoreGuiEnabled(t, false)
			end
		end)
	end
end

function FilmHide.on()
	if on then
		return
	end
	on = true
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
	for _, g in pg:GetChildren() do
		hide(g)
	end
	table.insert(conns, pg.ChildAdded:Connect(hide))
	FilmHide.look()
end

function FilmHide.off()
	if not on then
		return
	end
	on = false
	for _, c in conns do
		c:Disconnect()
	end
	table.clear(conns)
	local screens, roblox = want, core
	want, core = {}, {}
	for g, was in screens do
		pcall(function() -- (one that is gone must not keep the others away)
			if g.Parent then
				g.Enabled = was
			end
		end)
	end
	for t, was in roblox do
		pcall(function()
			StarterGui:SetCoreGuiEnabled(t, was)
		end)
	end
end

function FilmHide.isOn(): boolean
	return on
end

return FilmHide
