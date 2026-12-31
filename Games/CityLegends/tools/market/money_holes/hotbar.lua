-- hotbar.lua (1 Jan 2027): Roblox's side of the item bar for t11, t12 and t13: a body, its Backpack, a Tool that goes from the one into the
-- other. body(p, pos) = LoadCharacter (a new, empty Backpack) or a walk; noBody(p) = into a car; press(p, id) = his own game equips it
local G = require("GunData")
local function class(ch) return function(_, c) if c == "Humanoid" then return ch.hum end return nil end end
function noBody(p)
	local ch = p.Character
	p.p.Character = false
	if ch then for _, t in ipairs({ table.unpack(ch.p._kids) }) do t:Destroy() ch.ChildRemoved:Fire(t) end end
end
function body(p, pos, extra)
	local ch = p.Character
	if ch then ch.root.Position = pos return ch end
	local root = extra and extra(pos) or { Position = pos }
	ch = { root = root, ChildAdded = R.signal(), ChildRemoved = R.signal() }
	ch.p = { _kids = {}, ChildAdded = ch.ChildAdded }
	local function pack() return p:FindFirstChild("Backpack") end
	ch.hum = { Health = 100, Died = R.signal() }
	function ch.hum:UnequipTools() for _, t in ipairs({ table.unpack(ch.p._kids) }) do t.Parent = pack() ch.ChildRemoved:Fire(t) end end
	function ch.hum:EquipTool(t) ch.hum:UnequipTools() t.Parent = ch end
	ch.FindFirstChildOfClass = class(ch)
	ch.FindFirstChild = function() return root end
	ch.WaitForChild = function() return ch.hum end
	ch.PivotTo = function(_, cf) root.Position = cf.Position ch.back = (ch.back or 0) + 1 end
	if pack() then pack():Destroy() end
	local b = Instance.new("Backpack") b.p.Name = "Backpack" b.Parent = p
	p.p.Character = ch
	p.CharacterAdded:Fire(ch)
	return ch
end
function bagOf(p) local n = {} local b = p:FindFirstChild("Backpack") for _, t in ipairs(b and b:GetChildren() or {}) do n[#n + 1] = t end return n end
function inBag(p, id) for _, t in ipairs(bagOf(p)) do if t.ToolTip == G.Guns[id].name then return t end end end
-- a kit's Tool
function kitTool(id) local t = Instance.new("Tool") t.p._loose = true t.p.Name = id return t end
-- the key 1 to 9 of that one: true, "none" (not in his bag), or why the server took it back
function press(p, id, got)
	id = id or "kite"
	if p:GetAttribute("Gun") == id then return true end
	local t = G.Guns[id] and inBag(p, id)
	if not t then return "none" end
	got[p] = got[p] or {} got[p].holy, got[p].no = nil, nil
	p.Character.hum:EquipTool(t)
	R.run(0.02)
	return p:GetAttribute("Gun") == id and t.Parent == p.Character or got[p].holy and "holy" or "no"
end
-- he owns these and takes them all in the gun store; then he stands where he was, or sits in his car again
function carry(p, PD, ids)
	local mine, was = {}, p.Character and p.Character.root.Position
	for _, id in ipairs(ids) do mine[id] = true end
	PD.get(p).Guns = mine
	body(p, G.Store)
	assert(remotes.GunCall.OnServerInvoke(p, "all").ok, "the store said no")
	if was then body(p, was) else noBody(p) end
end
