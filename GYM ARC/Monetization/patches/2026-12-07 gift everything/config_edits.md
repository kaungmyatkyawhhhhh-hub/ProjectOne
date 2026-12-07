## Config.Monetization
after Gift_VIP line add:
	-- (owner, 7 Dec: "GIFT option for every gamepass and product") the other passes' gift twins (Creator Hub 7 Dec, managed
	-- pricing off = the pass's own price everywhere)
	{ key = "Gift_AuraPack", id = 3741175863, store = false, gift = "AuraPack", name = "Gift: Aura Pack", price = 199 },
	{ key = "Gift_HolidayPass", id = 3741176287, store = false, gift = "HolidayPass", name = "Gift: Holiday Pass", price = 399 },
	{ key = "Gift_ExtraTrainer", id = 3741176505, store = false, gift = "ExtraTrainer", name = "Gift: Extra Trainer", price = 99 },
	{ key = "Gift_ExtraTrainer2", id = 3741176711, store = false, gift = "ExtraTrainer2", name = "Gift: 4th Trainer", price = 149 },
	{ key = "Gift_AutoGainsPack", id = 3741177032, store = false, gift = "AutoGainsPack", name = "Gift: Auto + 2X EXP", price = 349 },
	{ key = "Gift_VipCoinsPack", id = 3741177258, store = false, gift = "VipCoinsPack", name = "Gift: VIP + 2X Coins", price = 329 },

after GiftProduct function add Giftable.
