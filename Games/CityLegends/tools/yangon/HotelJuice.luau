--[[
	HotelJuice (2026-12-26, owner: "Yes, swap them"): no alcohol in the game. The bottles in the hotel bars go, juice and coffee
	come in their place. Run in Edit, after Novotel.luau / MCInteriors2026.luau when a hotel was built again:
	  local M = <this file as a module>
	  M.keep()       the five props are in ServerStorage.JuiceKit (loaded from Roblox when one is missing)
	  M.novotel()    the pool bar: 18 bottles out; jars, fruit, cups and a coffee machine in; the two signs
	  M.melia(from)  the lobby bar: the meshes without the 14 bottles (from = LoadAsset(70541544577060), made by
	                 city/mc_int26_nobottles.py) and a coffee corner on the back counter
	  M.house()      White Palace: the 19 wine bottles in the rack go
	  M.left()       reads only: everything in the place whose name still says bottle, beer, wine ...
	Every new piece carries the attribute Juice. Running a function twice gives the same result.
]]
local ServerStorage = game:GetService("ServerStorage")
local M = {}

-- name = the wanted height in studs
local HEIGHT = { CoffeeMachine = 1.5, OrangeJar = 1.45, FruitTray = 1.0, MugTray = 0.33, Cup = 0.36 }
-- made with Studio's own generator, 26 Dec 2026 (the model on Roblox each one can be loaded from again)
M.MODELS = { CoffeeMachine = 90752158591966, OrangeJar = 86355193195745, FruitTray = 104493838206017, MugTray = 135980977929280, Cup = 120800956270485 }

local function mesh(model: Instance): MeshPart?
	return if model:IsA("MeshPart") then model else model:FindFirstChildWhichIsA("MeshPart", true)
end

function M.keep(): string
	local kit = ServerStorage:FindFirstChild("JuiceKit") or Instance.new("Folder")
	kit.Name = "JuiceKit"
	kit.Parent = ServerStorage
	local n = 0
	for name, id in M.MODELS do
		if not kit:FindFirstChild(name) then
			local from = game:GetService("InsertService"):LoadAsset(id)
			local part = assert(mesh(from), "no mesh in " .. id)
			part.Name = name
			part.Anchored = true
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			part.CastShadow = false
			part.CollisionFidelity = Enum.CollisionFidelity.Box
			part.CFrame = CFrame.new()
			part.Parent = kit
			from:Destroy()
			n += 1
		end
	end
	return n .. " props loaded"
end

local function clear(root: Instance)
	for _, d in root:GetChildren() do
		if d:GetAttribute("Juice") then
			d:Destroy()
		end
	end
end

-- at = a frame on the surface the piece stands on (Y up, -Z = the piece's front)
local function put(root: Instance, name: string, at: CFrame, k: number?)
	local from = (ServerStorage :: any).JuiceKit:FindFirstChild(name) :: MeshPart?
	assert(from, "not in JuiceKit: " .. name)
	local p = from:Clone()
	p.Size = from.Size * (HEIGHT[name] * (k or 1) / from.Size.Y)
	p.CFrame = at * CFrame.new(0, p.Size.Y / 2 + 0.02, 0)
	p:SetAttribute("Juice", true)
	p.Parent = root
end

local function say(board: Instance, words: string)
	for _, d in board:GetDescendants() do
		if d:IsA("TextLabel") then
			d.Text = words
		end
	end
end

function M.novotel(): string
	local N = (workspace :: any).Yangon1to1.Landmarks.NovotelYangonMax
	local deck = N.PoolDeck
	clear(deck)
	local gone, shelves = 0, {}
	for _, d in deck:GetChildren() do
		if d.Name == "Bottle" then
			d:Destroy()
			gone += 1
		elseif d.Name == "BarShelf" then
			table.insert(shelves, d)
		end
	end
	table.sort(shelves, function(a, b)
		return a.Position.Y < b.Position.Y
	end)
	-- the bar's own frame: +X = to the guests, Z = along the shelves
	local out = CFrame.Angles(0, math.rad(-90), 0) -- a piece's front looks to the guests
	for i, row in {
		{ { "MugTray", -7.4 }, { "OrangeJar", -4.6 }, { "MugTray", -1.8 }, { "FruitTray", 1.4 }, { "MugTray", 4.4 }, { "OrangeJar", 7.2 } },
		{ { "OrangeJar", -7.2 }, { "OrangeJar", -5.9 }, { "FruitTray", -2.6 }, { "MugTray", 0.6 }, { "OrangeJar", 3.4 }, { "FruitTray", 6.8 } },
	} do
		local top = shelves[i].CFrame * CFrame.new(0, shelves[i].Size.Y / 2, 0)
		for _, w in row do
			put(deck, w[1], top * CFrame.new(0, 0, w[2]) * out, if w[1] == "MugTray" then 1 else 0.95)
		end
	end
	local c = deck.BarCounterTop
	local top = c.CFrame * CFrame.new(0, c.Size.Y / 2, 0)
	for _, w in { { "CoffeeMachine", -10.4, -0.2 }, { "MugTray", -8, -0.3 }, { "Cup", -5.6, 0.7 }, { "Cup", -0.9, 0.8 }, { "FruitTray", 1.6, -0.2 }, { "Cup", 4.1, 0.7 }, { "OrangeJar", 9, -0.3 }, { "OrangeJar", 10.7, -0.3 } } do
		put(deck, w[1], top * CFrame.new(w[3], 0, w[2]) * out, if w[1] == "OrangeJar" then 1.15 elseif w[1] == "FruitTray" then 1.3 else 1)
	end
	say(deck.PoolSign, "JUICE & COFFEE")
	say(N.Lobby.DeliBoard, "COFFEE & PASTRIES")
	return gone .. " bottles out"
end

-- mesh name in the file = { where it stands, size } (printed by mc_int26_nobottles.py)
local MELIA = {
	["GLC_i26h0"] = { Vector3.new(34747.924, 48.280, 27748.010), Vector3.new(63.660, 9.250, 114.480), "rbxassetid://103476142665953" },
	["MIX_i26h1"] = { Vector3.new(34728.420, 57.140, 27772.930), Vector3.new(92.266, 27.440, 129.517), "rbxassetid://113187368056502" },
	["MIX_i26h2"] = { Vector3.new(34730.190, 57.140, 27764.210), Vector3.new(125.129, 27.440, 147.901), "rbxassetid://114571542546590" },
	["MIX_i26h3"] = { Vector3.new(34775.631, 48.760, 27770.060), Vector3.new(31.290, 10.690, 131.850), "rbxassetid://75608948413939" },
}
local BOTTLES_ONLY = "rbxassetid://119340661651491"

function M.melia(from: Instance): string
	local folder = (workspace :: any).Yangon1to1.Landmarks.MyanmarCentre.Meshes.Interior2026
	local new, old = {}, {}
	for _, d in from:GetDescendants() do
		if d:IsA("MeshPart") then
			for key in MELIA do
				if string.find(d.Name, key, 1, true) then
					new[key] = d
				end
			end
		end
	end
	for _, d in folder:GetChildren() do
		if d:IsA("MeshPart") then
			for key, m in MELIA do
				if d.MeshId == m[3] then
					old[key] = d
				end
			end
		end
	end
	local swapped = 0
	for key, m in MELIA do
		assert(new[key], "not in the file: " .. key)
		if (new[key].Size - m[2]).Magnitude > 0.2 then
			error(key .. " came in at another size: " .. tostring(new[key].Size))
		end
	end
	for key, m in MELIA do
		local a, b = old[key], new[key]
		if a then
			-- the old part stays (material, colour, everything): only its shape is changed
			a:ApplyMesh(b)
			a.CollisionFidelity = Enum.CollisionFidelity.Box -- ApplyMesh sets it back to Default, which makes the place bigger
			a.Size = m[2]
			a.CFrame = CFrame.new(m[1]) * a.CFrame.Rotation
			swapped += 1
		end
	end
	local gone = 0
	for _, d in folder:GetChildren() do
		if d:IsA("MeshPart") and d.MeshId == BOTTLES_ONLY then
			d:Destroy()
			gone += 1
		end
	end
	clear(folder)
	-- the back counter: top at 46.33, 19 studs along X, the guests on the +Z side
	local top = CFrame.new(34724.05, 46.33, 27731.62) * CFrame.Angles(0, math.rad(180), 0)
	for _, w in { { "CoffeeMachine", 1.2 }, { "CoffeeMachine", -0.6 }, { "MugTray", 3.6 }, { "MugTray", -3 }, { "OrangeJar", 6 }, { "OrangeJar", 7.4 }, { "FruitTray", -5.6 }, { "Cup", -7.4 }, { "Cup", -8.5 } } do
		put(folder, w[1], top * CFrame.new(w[2], 0, 0), if w[1] == "CoffeeMachine" then 0.95 else 1)
	end
	return swapped .. " meshes swapped, " .. gone .. " taken out"
end

function M.house(): string
	local H = (game:GetService("ReplicatedStorage") :: any).HouseBodies.WhitePalace["GEOHOMES Mansion"]
	local n = 0
	for _, d in H:GetChildren() do
		if d.Name == "Meshes/bottle" then
			d:Destroy()
			n += 1
		end
	end
	return n .. " wine bottles out of the house"
end

function M.left(): string
	local out, seen = {}, 0
	for _, root in { workspace, game:GetService("ReplicatedStorage"), ServerStorage } do
		for _, d in root:GetDescendants() do
			seen += 1
			if seen % 40000 == 0 then
				task.wait()
			end
			local low = string.lower(d.Name)
			if d:IsA("TextLabel") then
				low ..= " " .. string.lower(d.Text)
			end
			for _, w in { "bottle", "beer", "wine", "whisk", "vodka", "liquor", "cocktail", "champagne", "pool bar", "gourmet bar", "alcohol" } do
				if string.find(low, w, 1, true) then
					table.insert(out, string.sub(d:GetFullName(), -90))
					break
				end
			end
		end
	end
	return #out .. " names\n" .. table.concat(out, "\n")
end

return M
