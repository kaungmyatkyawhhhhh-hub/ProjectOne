# Shops sell from anywhere (owner, 10 Dec): batch-3 #2 add-on, prepared offline

**Owner decision:** "let those shops sell from anywhere".

## Server: `ServerScriptService.Server.PumpShopService`
The only caller of `atShop` is `buy()`. `shopParts` is also used by the forge teleport, so leave it alone.
- **Plates (line ~233):** remove the `atShop(Coach) or atShop(Forge)` refusal.
  - Kept: the shop id must be Coach or Forge, the tier must exist, and `PlayerData.BuyPlateTier` does the coins and order checks.
- **Other sections (line ~255):** skip `atShop` when `shopId` is `"Pump"`, `"Coach"` or `"Forge"`.
  - Kept: `IsOpen` (the lesson lock), `sectionOpen` (the spurt gates), the price, coins and carry checks in `buySupplement` / `buyGear` / `StyleService`, and `Guard.Remote`'s rate limit (6/10).
  - Coconut keeps its stand check.

## Client: `PumpShopClient` drawer tiles
- **PLATE SHOP:** `openOn("Plates", "Coach", "Menu")` opens Coach Dex's shop on PLATES in place.
- **PUMP SHOP:** `openOn("Supplements", "Pump", "Menu")`. It stays locked, with its toast, until the `PumpShop` attribute is set.
- **World counters:** their prompts still call `OpenFor`, so they still work.
- **Teleports:** the GoPumpShop / GoCoach links stay for the Store's links.
