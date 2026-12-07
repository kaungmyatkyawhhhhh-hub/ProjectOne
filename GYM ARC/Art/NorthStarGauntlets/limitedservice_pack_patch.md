# LimitedService pack patch (north-star-pack, 8 Dec)
Applied with multi_edit in Studio. Summary of the edits:
1. `show(item, ...)` ends by repainting every PACK that holds this key (`showPacks`): Left = the smallest Left of its items,
   Stock = the smallest Stock, State = "on" only when every item is "on", else the first not-on item's state.
2. Reserve is split out: `reserveOne(item, uid)` -> result, final. `buy()` for a pack: refuse if the buyer/recipient owns
   ANY item of it ("owned"), reserve each item, and if one fails, release the ones reserved and report that reason.
3. Cancelled prompt: a pack's product releases every item's unit (and the gift recipient's).
4. `Claim` / `Grant` for a pack: claim each item with the same purchaseId (each record has its own buys/owners, so a retry
   is "again" per item); give each sold item to the save; a missing unit (exploit-only) gives the fallback once.
5. resync / poll / Start's first show skip pack items (a pack has no record of its own).
6. giveToSave: a gauntlets item refreshes MaxStamina, the "Gauntlets" boost source and the worn gear (CosmeticService).
