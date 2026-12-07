-- v12k (8 Dec, store-design; owner: "our one needs to be taller, u see how chatgpt one is tall"): each slab gets the
-- mock's own height/width (measured on owner_cane_row_TARGET_v2_bottom), the row fills the panel's width, the words shrink
-- to fit inside their slab (one UIScale in Content) instead of making the slab wider.
local SES = game:GetService("ScriptEditorService")
local scr = game.StarterPlayer.StarterPlayerScripts.AdventClient
local src = scr.Source
local old = [=[			local total, n = 0, 0
			for _, b in ipairs(packRow:GetChildren()) do
				local c = b:IsA("GuiObject") and b.Visible and b:FindFirstChild("Content")
				if c then
					local w = 0
					for _, x in ipairs(c:GetChildren()) do if x:IsA("GuiObject") and x.Visible then w += x.AbsoluteSize.X / sc + 4 end end
					local h = b.Size.Y.Offset
					local width = math.floor(w + h * 0.42)
					b.Size = UDim2.fromOffset(width, h)
					total += width
					n += 1
				end
			end
			total += math.max(0, n - 1) * 5
			local room = packRow.Parent.AbsoluteSize.X / (sc / rowScale.Scale)
			local s = math.clamp(room / math.max(total, 1), 0.6, 1)]=]
local new = [=[			-- (v12k) the mock's height / width per slab (measured on the owner's v2 target, bottom row)
			local RATIO = { Canes150 = 0.306, Canes500 = 0.301, Canes1600 = 0.276, HolidayPass = 0.225, GiftPacks = 0.44 }
			local total, n = 0, 0
			for _, b in ipairs(packRow:GetChildren()) do
				local c = b:IsA("GuiObject") and b.Visible and b:FindFirstChild("Content")
				if c then
					local h = b.Size.Y.Offset
					local width = math.floor(h / (RATIO[b.Name] or 0.3))
					b.Size = UDim2.fromOffset(width, h)
					local shrink = c:FindFirstChild("Shrink12") or New("UIScale", { Name = "Shrink12", Parent = c })
					local w = 0
					for _, x in ipairs(c:GetChildren()) do if x:IsA("GuiObject") and x.Visible then w += x.AbsoluteSize.X / (sc * shrink.Scale) + 4 end end
					local k = math.clamp((width - h * 0.36) / math.max(w, 1), 0.55, 1)
					if math.abs(shrink.Scale - k) > 0.01 then shrink.Scale = k end
					total += width
					n += 1
				end
			end
			total += math.max(0, n - 1) * 5
			local room = packRow.Parent.AbsoluteSize.X / (sc / rowScale.Scale)
			local s = math.clamp(room / math.max(total, 1), 0.6, 1.8) -- (the row fills the panel, like the mock)]=]
local a, b = string.find(src, old, 1, true)
assert(a, "fitRow block not found")
src = src:sub(1, a - 1) .. new .. src:sub(b + 1)
assert(loadstring(src), "compile failed")
SES:UpdateSourceAsync(scr, function() return src end)
return "v12k applied"
