# Store in look E: how it went into the place (in since v4727, latest v4731)
1. `GlowStore.luau` -> ReplicatedStorage.Shared.UI.GlowStore (ModuleScript).
2. Config/GlowUI: `GlowUI.StorePictures = { [item key or skin id] = "rbxassetid://..." }`, one see-through picture per card. **The new set drops in here, nowhere else.** An item without one shows its old picture in a circle on a soft light. Now: only `SuppLink` (116352481754144, checked see-through).
3. StoreClient (over 200k: multi_edit only): `local STORE_ACT = {}` after `local sealLogged = false`; the three handlers (first-buy tag, tryOn, coinBuy) get a name in STORE_ACT, same code; `StoreClient_hook.luau` at the end of the file.

Play-tested 23 Dec on PC and phone size; Buy, Gift and Try on were not pressed.
Off = Config/GlowUI Switch.Windows false, or `GlowUI.OldFrame.Store = true` for this window only.
