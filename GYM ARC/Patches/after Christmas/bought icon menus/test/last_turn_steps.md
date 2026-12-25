# Last short turn: steps (menus)
Order: failing check, stop, patches 18 and 19, one Play on phone and PC, save, hand over to onboarding. A part not clean in 20 minutes stays out.
1. Loop, FAIL first: Shop open, switch TestPhoneSize (667,375) / (375,667) / nil six times, 1 s apart, count "re-entrancy" in LogService. Same after. Must be 0. Then count TextSize and Size changes for 5 s at rest: must be quiet.
2. Christmas Pass open: server fires OfferRefused, reason "gift", then an unknown one. Before: nothing in the window. After: one line, fits, gone after 3 s, no second card after closing.
3. Starter Pack: tap Buy with the item off (Live_Offers_Off), a real refusal. Before: nothing. After: the small card once the window has closed.
4. Tabs: Shop BOOSTS open, Items all four tabs, phone and PC: no word on an edge, words 12 px or more, the title still there.
Way back: RefusedBuy = false for 2 and 3; patches 18 and the Dress part of 19 have no switch, so put the old lines back.
