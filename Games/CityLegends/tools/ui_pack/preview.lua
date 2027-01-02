-- preview.lua: runs the REAL client modules (turned into plain Lua by luau.py) and saves what they built, one JSON per
-- screen. arg: 1 = folder of converted modules, 2 = out folder, 3 = screens to draw ("" = all). Started by preview.py
local DIR, OUT, ONLY = arg[1], arg[2], arg[3] or ""
package.path = DIR .. "/?.lua;" .. package.path
local R = dofile((arg[0]:gsub("preview%.lua$", "roblox.lua")))
dofile((arg[0]:gsub("ui_pack[/\\]preview%.lua$", "map/buffer.lua"))) -- (RouteFinder)
local me = R.player

local silent = setmetatable({}, { __index = function(t, k) if type(k) == "string" and k:sub(1, 2) == "on" then return nil end return function() return nil end end })
local stubs = {
	Audio = setmetatable({ stationName = function() return "City FM" end, click = function() end, ui = function() end }, getmetatable(silent)), CarSkin = silent, CarBuilder = silent, WorldFx = setmetatable({ qualityScale = function() return 1 end }, getmetatable(silent)),
	Driving = setmetatable({ isDriving = function() return R.driving end, camFx = { shake = 1, head = 1, blur = true, fov = 80, speed = true }, keys = {} }, getmetatable(silent)),
	Minimap = silent, Activities = silent, ActivityData = { dispatch = {}, races = {} },
	CameraLook = silent, Police = silent, HousingClient = silent, DayCycle = silent, PhotoMode = silent, Traffic = silent, Pedestrians = silent,
}
R.stubs = stubs
R.expose = {}
function require(name)
	if stubs[name] ~= nil then return stubs[name] end
	local f = io.open(DIR .. "/" .. name .. ".lua")
	if not f then stubs[name] = silent print("   stub " .. tostring(name)) return silent end
	local text = f:read("a")
	f:close()
	local more = R.expose and R.expose[name] -- (scenes.lua: test doors into a module's locals, put before its last "return")
	if more then
		local at = select(2, text:find(".*\nreturn "))
		text = text:sub(1, at - 7) .. more .. "\n" .. text:sub(at - 6)
	end
	local keep = script
	script = { Parent = keep.Parent, Name = name, WaitForChild = keep.WaitForChild, FindFirstChild = keep.FindFirstChild }
	stubs[name] = assert(load(text, "@" .. name .. ".lua"))()
	script = keep
	return stubs[name]
end

local PHONE = os.getenv("PHONE") == "1"
R.width, R.height, R.inset = tonumber(os.getenv("W")), tonumber(os.getenv("H")), tonumber(os.getenv("INSET"))
R.cam.p.ViewportSize = Vector2.new(R.width, R.height)
R.services.UserInputService.TouchEnabled = PHONE
R.services.UserInputService.KeyboardEnabled = not PHONE
workspace.p._loose = true
local Strings = require("Strings")
local tag = os.getenv("TAG")
local LANG = os.getenv("GAMELANG") or "en"
Strings.setLang(LANG)
local function page(name)
	if ONLY ~= "" and not name:find(ONLY) then return end
	local f = assert(io.open(OUT .. "/" .. tag .. "_" .. LANG .. "_" .. name .. ".json", "w"))
	f:write(R.json(R.gui, LANG == "my" and Strings.tr or nil))
	f:close()
end
R.page = page

local Pack = require("PackKit")
Pack.flat = true -- (no camera here: the windows lie flat)
if os.getenv("NOART") ~= "1" then
	for k, v in pairs({ sheet = "ui_glass", icons = "ui_glyphs1", icons2 = "ui_glyphs2", icons3 = "ui_glyphs3", icons4 = "ui_glyphs4", mat = "ui_mat", window = "ui_window", dots = "ui_dots", dialFace = "ui_dial_face", dialGold = "ui_dial_gold", dialRed = "ui_dial_red", x = "ui_x_quiet" }) do Pack.IDS[k] = v end
end
dofile((arg[0]:gsub("preview%.lua$", "scenes.lua")))(R, page, PHONE)
print("ok " .. tag .. " " .. LANG)
