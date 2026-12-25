-- SMALL FIXES check, part 1. Run in a Play (Server), player in the game, no window open. Then small_fixes.luau on the Client
local player = game.Players:GetPlayers()[1]
game.ReplicatedStorage.Remotes.PlayerEvent:FireClient(player, "VipGift", { rolls = 1 })
return "sent"
