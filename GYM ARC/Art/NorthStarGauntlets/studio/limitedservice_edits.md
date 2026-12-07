# LimitedService edits (north-star-pack, 8 Dec): apply with multi_edit in this order

## 1. show(): packs paint from their items
OLD:
```
-- what every client sees
local function show(item, sold: number, stock: number)
```
NEW:
```
-- (8 Dec) a pack (`includes`, Config/Limiteds): no record of its own. Left = the smaller left of its items, Stock = the
-- smaller stock, State = "on" only while every item is on (else the worst: ended > soldout > off), its own window too
local RANK = { on = 0, off = 1, soldout = 2, ended = 3 }
local function showPack(pack)
	local left, stock, state = math.huge, math.huge, "on"
	for _, part in ipairs(Limiteds.PartsOf(pack)) do
		left = math.min(left, tonumber(ReplicatedStorage:GetAttribute(Limiteds.Attr(part.key, "Left"))) or 0)
		stock = math.min(stock, tonumber(ReplicatedStorage:GetAttribute(Limiteds.Attr(part.key, "Stock"))) or part.stock or 0)
		local s = ReplicatedStorage:GetAttribute(Limiteds.Attr(part.key, "State")) or "off"
		if (RANK[s] or 1) > (RANK[state] or 0) then state = s end
	end
	if not onSale(pack) then state = if now() >= (pack.endsAt or math.huge) then "ended" else "off" end
	ReplicatedStorage:SetAttribute(Limiteds.Attr(pack.key, "Left"), if left == math.huge then 0 else left)
	ReplicatedStorage:SetAttribute(Limiteds.Attr(pack.key, "Stock"), if stock == math.huge then 0 else stock)
	ReplicatedStorage:SetAttribute(Limiteds.Attr(pack.key, "State"), state)
end
-- what every client sees
local function show(item, sold: number, stock: number)
	if item.includes then showPack(item) return end
```
OLD:
```
	ReplicatedStorage:SetAttribute(Limiteds.Attr(item.key, "State"), state)
end
local function publish(item, rec)
```
NEW:
```
	ReplicatedStorage:SetAttribute(Limiteds.Attr(item.key, "State"), state)
	for _, pack in ipairs(Limiteds.List) do -- (8 Dec) a pack holding this item shows again
		if pack.includes and table.find(pack.includes, item.key) then showPack(pack) end
	end
end
local function publish(item, rec)
```

## 2. giveToSave: the gauntlets' perks
OLD:
```
	player:SetAttribute("Limited_" .. item.key, serial)
	return true
end
```
NEW:
```
	player:SetAttribute("Limited_" .. item.key, serial)
	if Limiteds.Perks[item.key] then LimitedService.ApplyPerks(player) end
	return true
end
```
and BEFORE `-- the player's own save:` insert:
```
-- (8 Dec) an OWNED limited's perks (Config/Limiteds.Perks: the North Star Gauntlets): auto rep speed as the "LimitedGear"
-- boost source; max stamina (PlayerData adds Limiteds.Perk) refreshed; boost time is read where a boost starts
function LimitedService.ApplyPerks(player)
	local exp, coins, rep = Limiteds.Perk(player, "exp"), Limiteds.Perk(player, "coins"), Limiteds.Perk(player, "autoRep")
	local any = exp > 0 or coins > 0 or rep > 0
	pcall(function()
		require(script.Parent.BoostService).SetPlayer(player, "LimitedGear",
			if any then { gains = 1 + exp, coins = 1 + coins, repSpeed = 1 + rep } else nil)
	end)
	pcall(PlayerData.RefreshMaxStamina, player)
end

```

## 3. buy(): reserveOne + packs all-or-nothing; release before buy
Replace from `local giftFor = {}` ... through the end of `local function release ... end` + `LimitedService.Release = release` with the new block (see limitedservice_buy_new.lua).

## 4. Claim / Grant: packs claim each item with the same purchaseId
(see limitedservice_grant_new.lua)

## 5. heal(): ApplyPerks at the end; resync/poll skip packs
- heal: after the loop `pcall(LimitedService.ApplyPerks, player)`
- resync: first line `if item.includes then return end`
- poll: `for _, item in ipairs(Limiteds.List) do if not item.includes then ... end end`
