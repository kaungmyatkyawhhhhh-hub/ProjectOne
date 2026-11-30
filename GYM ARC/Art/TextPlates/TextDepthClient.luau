-- TextDepthClient (30 Nov): a sign title's depth copy (a darker copy of the words just under them, tagged "TextDepth",
-- attribute DepthOf = the title's name) keeps the title's words and visibility when a script changes them.
local CollectionService = game:GetService("CollectionService")

local function strip(text: string, rich: boolean): string
	return if rich then (text:gsub("<[^>]->", "")) else text
end
local function bind(depth: Instance)
	if not depth:IsA("TextLabel") then return end
	local source = depth.Parent and depth.Parent:FindFirstChild(depth:GetAttribute("DepthOf") or "")
	if not (source and source:IsA("TextLabel")) then return end
	local function sync()
		depth.Text = strip(source.Text, source.RichText)
		depth.Visible = source.Visible
		depth.TextTransparency = source.TextTransparency
	end
	sync()
	for _, prop in ipairs({ "Text", "Visible", "TextTransparency" }) do source:GetPropertyChangedSignal(prop):Connect(sync) end
end
for _, depth in ipairs(CollectionService:GetTagged("TextDepth")) do bind(depth) end
CollectionService:GetInstanceAddedSignal("TextDepth"):Connect(bind)
