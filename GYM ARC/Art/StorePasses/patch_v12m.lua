-- v12m (8 Dec, store-design; owner: "everything always change when my resolution change"; stripes tilt the wrong way)
local SES = game:GetService("ScriptEditorService")
local function patcher(scr)
	local src = scr.Source
	local P = {}
	function P.once(a, b)
		local i, j = src:find(a, 1, true)
		assert(i, scr.Name .. " nf: " .. a:sub(1, 60))
		assert(not src:find(a, j + 1, true), scr.Name .. " twice: " .. a:sub(1, 60))
		src = src:sub(1, i - 1) .. b .. src:sub(j + 1)
	end
	function P.all(a, b)
		local n = 0
		while true do
			local i, j = src:find(a, 1, true)
			if not i then break end
			src = src:sub(1, i - 1) .. b .. src:sub(j + 1)
			n += 1
		end
		return n
	end
	function P.save()
		assert(loadstring(src), scr.Name .. ": compile")
		SES:UpdateSourceAsync(scr, function() return src end)
	end
	return P
end

-- 1. the cane row: a slab's words shrink about the slab's centre (they shrank toward its top-left corner and spilled)
local A = patcher(game.StarterPlayer.StarterPlayerScripts.AdventClient)
A.once([=[					local shrink = c:FindFirstChild("Shrink12") or New("UIScale", { Name = "Shrink12", Parent = c })]=],
[=[					local shrink = c:FindFirstChild("Shrink12") or New("UIScale", { Name = "Shrink12", Parent = c })
					-- (v12m) a UIScale shrinks about the AnchorPoint: centre it, or the words slide to the top-left and spill
					if c.AnchorPoint ~= Vector2.new(0.5, 0.5) then c.AnchorPoint, c.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5) end]=])
A.save()

-- 2. the stripes lean the other way (owner: "tilt the wrong way")
local K = patcher(game.ReplicatedStorage.Shared.UI.Kit)
local n = K.all([=[opts.rotation or -30]=], [=[opts.rotation or 30]=])
assert(n == 2, "kit rotation count " .. n)
K.save()
local T = patcher(game.ReplicatedStorage.Shared.UI.NorthStarTitle)
T.once([=[NorthStarTitle.Rotation = -30]=], [=[NorthStarTitle.Rotation = 30 -- (8 Dec, owner: the other slant)]=])
T.save()
return "v12m applied"
