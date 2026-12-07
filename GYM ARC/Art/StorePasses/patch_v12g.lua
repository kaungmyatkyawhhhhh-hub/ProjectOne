-- 8 Dec 2026, store-design worker, v12g: the NORTH STAR LIMITED screen (Shared.UI.LimitedShop, source in
-- vault Art/LimitedShop/LimitedShop.luau) + the Kit hook for full-screen screens + the Store card opens it.
-- Run with LS_SOURCE set to the module source (the install call pastes it in).
local SES = game:GetService("ScriptEditorService")
local function patch(scr, pairs_)
	local src = scr.Source
	for _, p in ipairs(pairs_) do
		local a, b = string.find(src, p[1], 1, true)
		assert(a and not string.find(src, p[1], b + 1, true), scr.Name .. " not once: " .. p[1]:sub(1, 60))
		src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1)
	end
	local f, e = loadstring(src)
	assert(f, scr.Name .. ": " .. tostring(e))
	return function() SES:UpdateSourceAsync(scr, function() return src end) end
end
local w = {}
table.insert(w, patch(game.ReplicatedStorage.Shared.UI.Kit, {
	{ [[local function setBlur(on: boolean)]], [[local screenHolds = 0 -- (v12g) full-screen screens (LimitedShop) hold the HUD aside like a window, without the blur
local function setBlur(on: boolean)]] },
	{ [[Theme.Tween(blur, { Size = openModals > 0 and Kit.BlurSize or 0 }]], [[Theme.Tween(blur, { Size = (openModals - screenHolds) > 0 and Kit.BlurSize or 0 }]] },
	{ [[function Kit.ModalOpen(): boolean
	return activeModal ~= nil and activeModal.isOpen()
end]], [[function Kit.ModalOpen(): boolean
	return activeModal ~= nil and activeModal.isOpen()
end
-- (v12g) a full-screen screen that is not a Kit.Modal (LimitedShop: the live 3D preview must stay sharp) takes the "one
-- menu at a time" slot: the open window closes, the HUD steps aside, world prompts hide; no blur. m = { close, isOpen }
function Kit.TakeScreen(m)
	if activeModal and activeModal ~= m then activeModal.close() end
	activeModal = m
	screenHolds += 1
	setBlur(true)
end
function Kit.FreeScreen(m)
	if activeModal == m then activeModal = nil end
	screenHolds = math.max(0, screenHolds - 1)
	setBlur(false)
end]] },
}))
table.insert(w, patch(game.StarterPlayer.StarterPlayerScripts.StoreClient, {
	{ [[			-- (7 Dec, owner: "we should remove TRY") no TRY slab any more
]], [[			-- (7 Dec, owner: "we should remove TRY") no TRY slab any more
			-- (v12g, owner 8 Dec: "do it like blade ball") tapping the card opens the NORTH STAR LIMITED screen
			tile.Activated:Connect(function()
				local okLS, LS = pcall(require, Shared.UI.LimitedShop)
				if okLS and type(LS) == "table" then LS.Open(lim.key) end
			end)
]] },
}))
local ui = game.ReplicatedStorage.Shared.UI
local mod = ui:FindFirstChild("LimitedShop") or Instance.new("ModuleScript")
mod.Name = "LimitedShop"
assert(loadstring(LS_SOURCE), "LimitedShop compile")
for _, f in ipairs(w) do f() end
mod.Parent = ui
SES:UpdateSourceAsync(mod, function() return LS_SOURCE end)
return "v12g applied"
