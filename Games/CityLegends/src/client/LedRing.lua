--[[
	LedRing (client, 31 Dec 2026): the picture on The Central's round LED screen moves along (parts with the tag LedRing31, put in
	by tools/yangon/Central31.luau). Only near the player, 15 times a second. LedRing.start() once.
]]

local CollectionService = game:GetService("CollectionService")

local SPEED, NEAR = 26, 420 -- pixels a second, studs

local LedRing = {}

function LedRing.start()
	local t0 = os.clock()
	task.spawn(function()
		while true do
			task.wait(1 / 15)
			local cam = workspace.CurrentCamera
			local panels = CollectionService:GetTagged("LedRing31")
			local first = panels[1]
			if cam and first and first:IsA("BasePart") and (first.Position - cam.CFrame.Position).Magnitude < NEAR then
				local move = (os.clock() - t0) * SPEED
				for _, p in panels do
					local film = p:FindFirstChild("Film", true)
					local tile = p:GetAttribute("Tile")
					if film and film:IsA("ImageLabel") and type(tile) == "number" then
						film.Position = UDim2.fromOffset(-(((p:GetAttribute("Shift") or 0) + move) % tile), 0)
					end
				end
			else
				task.wait(1)
			end
		end
	end)
end

return LedRing
