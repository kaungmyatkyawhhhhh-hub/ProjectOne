-- GlowUI: the look E GUI (owner approved 23 Dec 2026). THE OFF SWITCH and EVERY image id: swap a picture here, nowhere else.
-- Old GUI = both false. In Studio the Workspace attribute TestGlow = true turns both on for one Play (set it before Play).
local GlowUI = {}
GlowUI.Switch = {
	MyBody = false,
	Hud = false, -- walking and lifting (they share scripts, so one switch)
	Windows = false, -- every other window: Shared/UI/GlowSkin (turn on together with the two above)
}
-- a window that looks broken in the new frame keeps its old frame: { [ScreenGui name] = true }
GlowUI.OldFrame = {}
function GlowUI.On(screen: string): boolean
	if GlowUI.Switch[screen] == true then return true end
	return game:GetService("RunService"):IsStudio() and workspace:GetAttribute("TestGlow") == true
end
GlowUI.Colors = {
	Chest = Color3.fromHex("#FF5A4A"), Legs = Color3.fromHex("#4AA3FF"), Back = Color3.fromHex("#A878FF"),
	Core = Color3.fromHex("#FFC23D"), Shoulders = Color3.fromHex("#FF8A3A"), Arms = Color3.fromHex("#3DDC97"),
}
GlowUI.Art = {
	-- stretchy pieces
	panel = "rbxassetid://96309654817637", ring = "rbxassetid://114963642228082", halo = "rbxassetid://82203238847205",
	green = "rbxassetid://96870819168004", red = "rbxassetid://112360277302025", ember = "rbxassetid://99598413770828",
	solid = "rbxassetid://139939217092641", pill = "rbxassetid://110247602687185",
	-- light, plate, ruler
	soft = "rbxassetid://136793610153952", vignette = "rbxassetid://112212630250460", plate = "rbxassetid://119401037751227",
	plateglow = "rbxassetid://126722980891069", ruler = "rbxassetid://71933765372145", x = "rbxassetid://78547129415464",
	-- the six muscles
	chest = "rbxassetid://91488519350913", legs = "rbxassetid://138766666969188", back = "rbxassetid://83110094189751",
	core = "rbxassetid://124571942065403", shoulders = "rbxassetid://89346916429167", arms = "rbxassetid://99776551765860",
	-- icons
	i_body = "rbxassetid://77045138690681", i_coin = "rbxassetid://110633922126617", i_exp = "rbxassetid://139769332184137",
	i_flame = "rbxassetid://94753019407403", i_gift = "rbxassetid://83899058891393", i_items = "rbxassetid://78382358844085",
	i_more = "rbxassetid://125997150552477", i_shop = "rbxassetid://78950154282920", i_timer = "rbxassetid://139443038812927",
	i_zap = "rbxassetid://118110229941728",
}
-- each muscle picture's width / height (change it with the picture)
GlowUI.Aspect = { chest = 1.8286, legs = 0.9127, back = 1.7655, core = 1.8295, shoulders = 2.107, arms = 1.5851, body = 1.3543 }
return GlowUI
