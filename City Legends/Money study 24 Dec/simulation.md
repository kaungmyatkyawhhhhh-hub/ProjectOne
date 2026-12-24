# Simulation: old shop against new shop (24 Dec 2026)

Made with the skill `robux-revenue-sim` from `make.py`, `old.json` and `new.json` (in `Games/CityLegends/build/swarm/money/sim/`, only on the owner's PC). **Every habit in it is a guess. It can compare two shops, it can't promise an income.** p10 / p50 / p90 = a bad, a middle and a good month out of 200 runs.

## What was assumed
- 30 days, 2,000 new players a day, coming back after 1 day 18%, 7 days 5%, 30 days 1.5%: about 3,570 players on an average day.
- 5% of players could ever pay, middle budget 90 Robux. We keep 70%, DevEx $0.0038.
- "value" = how much a player gets for the price, "impulse" = how easily it is bought at first sight. Both are my guesses.

## Result
| | Old shop | New shop |
|---|---|---|
| Robux for us in 30 days, p10 / p50 / p90 | 34,720 / **47,201** / 58,548 | 92,379 / **117,817** / 142,884 |
| Players who pay in the month | 1.23% | 2.02% |
| Spent per player and day (before Roblox's 30%) | 0.63 | 1.57 |

About 2.5 times as much. At 1.57 a day, 1,000,000 a month for us needs about 30,000 players a day.

## Offers in the old shop
| Offer | Kind | Price | Value | Impulse | From day |
|---|---|---|---|---|---|
| Starter 49 | product_once | 49 | 2.0 | 0.15 | 0 |
| 2x Cash 499 | pass | 499 | 2.0 | 0.04 | 0 |
| Double Pay 499 | pass | 499 | 1.6 | 0.03 | 0 |
| VIP 399 | pass | 399 | 0.7 | 0.03 | 0 |
| Garage 49 | product_repeat | 49 | 0.6 | 0.01 | 2 |
| Spin 25 | product_repeat | 25 | 0.3 | 0.02 | 0 |

## Offers in the new shop
| Offer | Kind | Price | Value | Impulse | From day |
|---|---|---|---|---|---|
| Starter 49 | product_once | 49 | 2.0 | 0.15 | 0 |
| 2x Cash 399 | pass | 399 | 2.0 | 0.05 | 0 |
| Double Pay 199 | pass | 199 | 1.4 | 0.05 | 0 |
| VIP 249 | pass | 249 | 1.5 | 0.04 | 0 |
| Bundle 699 | pass | 699 | 2.6 | 0.03 | 0 |
| Cash 49 | product_repeat | 49 | 0.9 | 0.05 | 0 |
| Cash 149 | product_repeat | 149 | 1.0 | 0.04 | 0 |
| Cash 399 | product_repeat | 399 | 1.1 | 0.03 | 0 |
| Cash 799 | product_repeat | 799 | 1.2 | 0.02 | 0 |
| Cash 1699 | product_repeat | 1699 | 1.3 | 0.01 | 0 |
| Boost 25 | product_repeat | 25 | 0.9 | 0.08 | 0 |
| Launch car 399 | product_once | 399 | 1.8 | 0.05 | 0 |
| Garage 49 | product_repeat | 49 | 0.6 | 0.01 | 2 |
| Spins 25 | product_repeat | 25 | 0.6 | 0.02 | 0 |
| Gifts 199 | product_repeat | 199 | 0.7 | 0.008 | 1 |

## Raw output, old shop
```
30-day forecast, 200 runs
players        p10       60,000  p50       60,000  p90       60,000
dau_avg        p10        3,545  p50        3,573  p90        3,603
spend_robux    p10       49,600  p50       67,430  p90       83,640
earned_robux   p10       34,720  p50       47,201  p90       58,548
premium_robux  p10            0  p50            0  p90            0
usd            p10          135  p50          183  p90          227
payer_rate     p10        1.05%  p50        1.23%  p90        1.42%
arppu          p10           70  p50           90  p90          113
arpdau_robux   p10         0.46  p50         0.63  p90         0.78

spend by offer (p50 Robux):
  Starter 49                 31,850
  2x Cash 499                19,960
  Double Pay 499              9,980
  VIP 399                     3,990
  Garage 49                     490
  Spin 25                     1,250
```

## Raw output, new shop
```
30-day forecast, 200 runs
players        p10       60,000  p50       60,000  p90       60,000
dau_avg        p10        3,544  p50        3,566  p90        3,597
spend_robux    p10      131,970  p50      168,310  p90      204,120
earned_robux   p10       92,379  p50      117,817  p90      142,884
premium_robux  p10            0  p50            0  p90            0
usd            p10          358  p50          457  p90          554
payer_rate     p10        1.77%  p50        2.02%  p90        2.23%
arppu          p10          115  p50          137  p90          162
arpdau_robux   p10         1.24  p50         1.57  p90         1.90

spend by offer (p50 Robux):
  Starter 49                 31,850
  2x Cash 399                23,940
  Double Pay 199             17,910
  VIP 249                    14,940
  Bundle 699                 13,980
  Cash 49                     8,330
  Cash 149                    8,940
  Cash 399                    3,990
  Cash 799                        0
  Cash 1699                       0
  Boost 25                    9,000
  Launch car 399             19,950
  Garage 49                     490
  Spins 25                    2,000
  Gifts 199                       0
```

## One price changed at a time
The lines go up and down by luck (about 5%), so they only say: **between about 200 and 600 the price hardly matters in this model.** Real players decide.
```
price sweep: 2x Cash 399 (value 2.0, impulse 0.05)
     100 R$  ->  total USD p50        464
     200 R$  ->  total USD p50        486
     299 R$  ->  total USD p50        479
     399 R$  ->  total USD p50        466
     499 R$  ->  total USD p50        452
     598 R$  ->  total USD p50        468
     798 R$  ->  total USD p50        424
    1197 R$  ->  total USD p50        451
best: 200 R$ (only as good as the wtp/value inputs: confirm with a Roblox price test)

price sweep: Double Pay 199 (value 1.4, impulse 0.05)
      50 R$  ->  total USD p50        450
     100 R$  ->  total USD p50        471
     149 R$  ->  total USD p50        472
     199 R$  ->  total USD p50        466
     249 R$  ->  total USD p50        464
     298 R$  ->  total USD p50        481
     398 R$  ->  total USD p50        474
     597 R$  ->  total USD p50        447
best: 298 R$ (only as good as the wtp/value inputs: confirm with a Roblox price test)

price sweep: VIP 249 (value 1.5, impulse 0.04)
      62 R$  ->  total USD p50        434
     124 R$  ->  total USD p50        431
     187 R$  ->  total USD p50        465
     249 R$  ->  total USD p50        466
     311 R$  ->  total USD p50        475
     374 R$  ->  total USD p50        463
     498 R$  ->  total USD p50        449
     747 R$  ->  total USD p50        450
best: 311 R$ (only as good as the wtp/value inputs: confirm with a Roblox price test)
```
