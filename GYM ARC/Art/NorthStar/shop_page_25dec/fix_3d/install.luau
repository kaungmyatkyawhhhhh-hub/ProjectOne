-- Edit, execute_luau. Paste order (make_check.py install): PORTRAIT, EDITS, this file. Only on lifting's Studio turn.
-- WRITE = false: a dry run (anchors found once, everything compiles). UNDO = true: takes it all out again.
local WRITE, UNDO = false, false
local RS, SES = game:GetService("ReplicatedStorage"), game:GetService("ScriptEditorService")
local out, todo = {}, {}
for _, m in EDITS do
	local at = game
	for _, n in string.split(m[1], ".") do at = at[n] end
	local src = at.Source
	for k, e in m[2] do
		local p = string.split(src, UNDO and e[2] or e[1])
		if #p ~= 2 then return at.Name .. " edit " .. k .. ": anchor found " .. #p - 1 .. " times. Nothing written." end
		src = p[1] .. (UNDO and e[1] or e[2]) .. p[2]
	end
	local f, err = loadstring(src)
	if not f then return at.Name .. " does not compile: " .. tostring(err) end
	table.insert(todo, { at, src })
end
local f, err = loadstring(PORTRAIT)
if not f then return "LimitedLive does not compile: " .. tostring(err) end
if not WRITE then return "dry run fine: " .. #todo .. " script(s) + LimitedLive" end
for _, t in todo do SES:UpdateSourceAsync(t[1], function() return t[2] end) table.insert(out, t[1].Name .. " " .. #t[1].Source) end
local m = RS.Shared.UI:FindFirstChild("LimitedLive")
if UNDO then if m then m:Destroy() end
else
	if not m then m = Instance.new("ModuleScript") m.Name = "LimitedLive" m.Parent = RS.Shared.UI end
	SES:UpdateSourceAsync(m, function() return PORTRAIT end)
end
return "written: " .. table.concat(out, ", ")
