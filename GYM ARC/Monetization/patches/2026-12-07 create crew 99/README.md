---
tags: [gymarc, monetization, patch]
date: 2026-12-07
---
# Create Crew = 99 Robux (owner, 7 Dec: "lets make create crew cost 99 robux")

Dev product **Create Crew** 3741042787 (99 R$, managed pricing OFF). JOIN stays free. Existing crews stay.

## How it works
1. CREATE (Crew window): the server checks the name and tag (length, Roblox text filter), then claims both (unique)
   BEFORE the purchase prompt, so a paid create can't fail on a bad or taken name.
2. With a create credit (`data.crewCredits` > 0) the crew is made at once and one credit is used. Otherwise the server
   keeps `pending[player]` and opens `PromptProductPurchase(CreateCrew)`.
3. Prompt closed without buying (`PromptProductPurchaseFinished`, not purchased) or the player leaves: the claims are let go.
4. ProcessReceipt -> `grantProduct` -> `product.crewCreate` -> `CrewService.GrantCreate(player)`: makes the pending crew.
   If there is no pending create or the write fails, the player gets +1 `crewCredits` ("Your crew create is saved: your
   next CREATE is free."). Always returns granted: the Robux are never lost.
5. Button: kit green button "CREATE  [robux] 99" (label + Robux icon + price clone of the label, live price from
   GetProductInfo, fallback Config price); with a credit "CREATE · FREE". Under it: "Joining a crew is free: find one in TOP CREWS."
6. Tutorial: the Crew tour points at the TOP CREWS tab ("Join a crew for free in TOP CREWS."), the Crew tile tease says join.

## Files
- `Config.Monetization`: product `CreateCrew` (store = false, crewCreate = true).
- `Server.CrewService`: `finishCreate`, paid path in `actions.Create`, `CrewService.GrantCreate`, prompt-closed and leave
  cleanup, `info.createCredit`.
- `Server.MonetizationService.grantProduct`: one line for `crewCreate`.
- `CrewClient`: the price button and the free-join line.
- `Config.Guides`: Crew tour step + tease.
