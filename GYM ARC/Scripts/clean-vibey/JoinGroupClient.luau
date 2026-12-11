-- JoinGroupClient (9 Dec 2026, owner: "they have join group button at the top" / "just never disappears"): a small JOIN
-- GROUP button at the top centre, under Roblox's top bar, for everyone who is not in Myanmar Builders Club
-- (Config.Members.GroupId). Our kit art: the flat green Kit.Slab (the approved buy-slab piece) with the drawn gift icon, and a
-- gold Kit.SlantTag "FREE" on its top-right edge. A tap = Roblox's own join prompt, then MembersService "Recheck" (the
-- welcome gift + the Members Gym doors), then ONE toast. Never a popup by itself. Hidden only during the tutorial and for
-- members (it goes the moment GroupMember turns true). Sizes in mockup px inside a Kit.Root (one UIScale), so its shape is
-- the same on a phone, a PC and an ultrawide.
local GroupService = game:GetService("GroupService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Members = require(Shared.Config.Members)
local Kit = require(Shared.UI.Kit)
local Theme = require(Shared.UI.Theme)
local UIBus = require(Shared.UI.UIBus)
local Notify = require(Shared.UI.Notify)
local ClientData = require(Shared.ClientData)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local remote = Remotes:WaitForChild("Members", 60) :: RemoteFunction
if not remote then return end

local player = Players.LocalPlayer
local W, H = 132, 30 -- mockup px (844x390 base)

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "JoinGroup", false, true, 6
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local root = Kit.Root(gui, "Root")
local holder = Instance.new("Frame")
holder.Name, holder.BackgroundTransparency, holder.AnchorPoint = "Holder", 1, Vector2.new(0.5, 0)
holder.Size = UDim2.fromOffset(W, H)
holder.Parent = root
local button = Kit.Slab("Green", { Name = "JoinGroup", Size = UDim2.fromScale(1, 1), Parent = holder }, { icon = "gift", text = "JOIN GROUP", iconScale = 1.1 })
local free = Kit.SlantTag("FREE", "Gold", { Name = "Free", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 8, 0, 0),
	Size = UDim2.fromOffset(40, 15), ZIndex = 8, Parent = holder })
free.Rotation = 0
-- under the top bar, centred (Kit.OnTopbar re-places it when the bar or the scale changes)
Kit.OnTopbar(function()
	holder.Position = UDim2.new(0.5, 0, 0, Kit.UnderTopbar(root, 10))
end)
gui.Parent = player:WaitForChild("PlayerGui")

local function isMember(): boolean return player:GetAttribute("GroupMember") == true end
-- (never overlap) the top-centre lane is shared with the hint band and the toasts (PlayerGui.Notifications) and the top
-- cards (UIBus.TopClaim): while one of them shows where the button is, the button steps aside, then comes back
local function overlaps(a: GuiObject, b: GuiObject): boolean
	local ap, as, bp, bs = a.AbsolutePosition, a.AbsoluteSize, b.AbsolutePosition, b.AbsoluteSize
	return ap.X < bp.X + bs.X and bp.X < ap.X + as.X and ap.Y < bp.Y + bs.Y and bp.Y < ap.Y + as.Y
end
local function laneTaken(): boolean
	if UIBus.TopBusy() or UIBus.MomentOn() then return true end
	local notes = player.PlayerGui:FindFirstChild("Notifications")
	local lane = notes and notes:FindFirstChild("Root")
	if not (lane and notes.Enabled) then return false end
	-- (Root holds the hint Band and a see-through "Lane" frame that the toasts go in: look inside see-through frames)
	local function shows(parent: Instance, depth: number): boolean
		for _, c in ipairs(parent:GetChildren()) do
			if c:IsA("GuiObject") and c.Visible and c.AbsoluteSize.X > 4 then
				if c:IsA("Frame") and c.BackgroundTransparency >= 1 then
					if depth < 2 and shows(c, depth + 1) then return true end
				elseif overlaps(c, holder) then
					return true
				end
			end
		end
		return false
	end
	return shows(lane, 0)
end
local function refresh()
	holder.Visible = not isMember() and not UIBus.TutorialRunning() and player:GetAttribute("WindowOpen") ~= true
		and not laneTaken()
end

local busy = false
button.Activated:Connect(function()
	if busy or isMember() then return end
	busy = true
	-- ONE toast: a first join gets the welcome gift, and TrainerClient already toasts it ("WELCOME, CREW MEMBER!"); only a
	-- player who had the gift before (left the group and came back) gets this one
	local okData, data = pcall(ClientData.Get)
	local hadGift = okData and type(data) == "table" and type(data.groupGift) == "table" and data.groupGift.given == true
	pcall(GroupService.PromptJoinAsync, GroupService, Members.GroupId)
	local ok, yes = pcall(remote.InvokeServer, remote, "Recheck")
	busy = false
	if ok and yes and hadGift then
		Notify.Reward("WELCOME BACK TO THE GROUP!", "Members Gym open: +10% more than your best gym", "gift", Theme.Colors.Gold, "QuestClaim", "members")
	end
	refresh()
end)

player:GetAttributeChangedSignal("GroupMember"):Connect(refresh)
player:GetAttributeChangedSignal("WindowOpen"):Connect(refresh)
UIBus.TutorialChanged.Event:Connect(refresh)
refresh()
-- (the tutorial flag comes after the save loads, and toasts come and go: a cheap check 4 times a second)
while gui.Parent do task.wait(0.25) refresh() end
