# Store UI v12 pieces (ChatGPT sheet, 7 Dec 2026)
Prompt: chat "Create Roblox UI Pieces" (ChatGPT), owner target `Research/shop_buttons_2026-12-07/owner_northstar_card_TARGET.png` attached. Cut with `cut.py` (magenta border flood + soft global pass). Lime = hue shift of buy.

| piece | id | size | SliceCenter (stored px) | use |
|---|---|---|---|---|
| buy (gold) | 124080787163124 | 1000x293 | Rect(110,140,890,150), SliceScale=H/293 | feature card Buy |
| buy_lime | 81810380973843 | 1000x293 | same | Buy on normal cards |
| buy_grey (sold out / ended) | 130655415693716 | 1000x293 | same | sold-out Buy |
| gifttile | 110341662259556 | 323x316 | none (keep square) | Gift tile |
| limited (red slant) | 99187856891855 | 537x182 | Rect(70,85,467,95) | LIMITED tag |
| timer (navy slant) | 117860845653276 | 520x182 | Rect(70,85,450,95) | timer tag |
| gifticon | 109046595084063 | 272x271 | none | gift icon |
| NorthStar card art (re-graded) | 108171720782839 | - | - | replaces 131576084462750 |

Slants: never stretch vertically (keep height = art height x SliceScale), only widen.
| half_blue (cane packs) | 88787690136424 | 1000x293 | Rect(95,140,905,150) | Kit style BlueHalf |
| half_gold (Holiday Pass) | 88004561154309 | 1000x293 | Rect(95,140,905,150) | Kit style GoldHalf |
