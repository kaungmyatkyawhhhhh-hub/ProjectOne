-- POSES + CALENDAR + ICON ANSWERS check (25 Dec, owner "Yes, build it"). Run in a Play (Client) through MCP execute_luau, on temporary data, no window open. Must FAIL on v4884.
local player = game.Players.LocalPlayer
local UI, Shared = player.PlayerGui, game.ReplicatedStorage.Shared
local Art, ShowOff = require(Shared.Config.IconArt), require(Shared.Config.ShowOff)
local out, bad = {}, 0
local function say(ok, text) if not ok then bad += 1 end table.insert(out, (if ok then "PASS " else "FAIL ") .. text) end
local function shown(d) while d and not d:IsA("LayerCollector") do if d:IsA("GuiObject") and not d.Visible then return false end d = d.Parent end return d ~= nil and d.Enabled end
local function open(name) workspace:SetAttribute("TestOpenWindow", "") task.wait(0.8) workspace:SetAttribute("TestOpenWindow", name) task.wait(2) end
local camera = workspace.CurrentCamera
local typeBefore, fov = camera.CameraType, camera.FieldOfView
open("Emotes")
local bodies, views, cards, left = 0, 0, 0, math.huge
local BODY = {}
for _, icon in ShowOff.EmoteIcons or {} do BODY[tostring(icon)] = true end
for _, e in ShowOff.Emotes do if e.icon then BODY[tostring(e.icon)] = true end end
for _, d in UI.Emotes:GetDescendants() do
	if d:IsA("ViewportFrame") and shown(d) then views += 1 end
	if d:IsA("ImageLabel") and shown(d) and BODY[d.Image] then bodies += 1 end
	if d:IsA("GuiButton") and shown(d) then for _, e in ShowOff.Emotes do if d.Name == e.id then cards += 1 left = math.min(left, d.AbsolutePosition.X) end end end
end
say(bodies == 0 and views == 0, "Poses: body pictures " .. bodies .. ", viewports " .. views)
say(cards == 8, "Poses: cards " .. cards)
local screen = require(Shared.UI.Layout).Screen()
say(left > screen.X * 0.42, "Poses: the cards start at " .. math.floor(left / screen.X * 100) .. "% of the screen")
local root = player.Character.HumanoidRootPart
local at = camera:WorldToViewportPoint(root.Position)
say(camera.CameraType == Enum.CameraType.Scriptable and at.Z > 0 and at.X > 20 and at.X < camera.ViewportSize.X * 0.45, "Poses: you stand at " .. math.floor(at.X / camera.ViewportSize.X * 100) .. "% of the screen, camera " .. camera.CameraType.Name)
say(root.CFrame.LookVector:Dot((camera.CFrame.Position - root.Position).Unit) > 0.6, "Poses: you look at the camera")
workspace:SetAttribute("TestOpenWindow", "")
task.wait(0.8)
say(camera.CameraType == typeBefore and camera.CameraType ~= Enum.CameraType.Scriptable and math.abs(camera.FieldOfView - fov) < 0.6, "Poses closed: camera " .. camera.CameraType.Name .. " " .. camera.FieldOfView)
-- the calendar
open("Christmas")
local OLD = { "115503819756030", "127790606265344", "107760269443097", "140107938364528" }
local old, days, clash, notLoaded = 0, 0, 0, 0
for _, d in UI:GetDescendants() do
	if d:IsA("ImageLabel") and shown(d) then
		for _, id in OLD do if d.Image:find(id, 1, true) then old += 1 end end
		local day = d:FindFirstAncestorWhichIsA("GuiButton")
		if day and day.Name:match("^Day%d+$") and d.Name ~= "Light" then
			for _, n in { "gift_red", "gift_green", "gift_purple" } do if Art.Get(n) == d.Image then days += 1 if not d.IsLoaded then notLoaded += 1 end end end
		end
	end
end
say(old == 0, "Calendar: old presents on screen " .. old)
say(days == 23 and notLoaded == 0, "Calendar: new presents " .. days .. ", not loaded " .. notLoaded)
workspace:SetAttribute("TestOpenWindow", "")
-- the icon answers
say(Art.Store.PremiumPack ~= Art.Store.StarterPack and Art.Store.PremiumPack == "chest_shut" and Art.Store.StarterPack == "gifts", "Shop packs: Starter " .. Art.Store.StarterPack .. ", Premium " .. Art.Store.PremiumPack)
say(require(Shared.UI.IconMenus.Shop).Tab.Bundles[2] == "gifts", "Shop: Packs tab " .. require(Shared.UI.IconMenus.Shop).Tab.Bundles[2])
say(require(Shared.UI.IconMenus.Dress).Look.Profile[2] == "star_blue", "Stats title bar: " .. require(Shared.UI.IconMenus.Dress).Look.Profile[2])
return (if bad == 0 then "ALL PASS\n" else bad .. " FAIL\n") .. table.concat(out, "\n")
