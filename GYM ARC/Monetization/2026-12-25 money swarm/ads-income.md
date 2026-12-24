# Ads income: rewarded video, billboards, pre-roll (25 Dec 2026)

## Short answer
Ads are a small side income, not a route to 1M Robux a month. At 20K daily players the base estimate for rewarded video is about 16K Robux a month (1.6% of the goal). Our players are mostly under 13, and they may never be offered a reward for an ad.

## The three kinds of ads
| | Rewarded video | Billboards / portals | Pre-roll |
|---|---|---|---|
| What | Player taps a button, watches 6-30 s, gets an item | Ad screens or doors in the map | Video while the game loads, skip after 5 s |
| Who sees it | 13+ only | Eligible users of all ages (age-appropriate ads) | Small % of mobile players so far; age rule not found |
| Our work | Button + reward code | Place AdGui parts | None; cannot be switched off |
| Pay | Per impression, rate changes | Per view / impression / teleport | 70% revenue share |

## Under-13 rules (strict)
- Rewarded video: 13+ only. [Advertising Standards](https://en.help.roblox.com/hc/en-us/articles/13722260778260-Advertising-Standards) (official, updated 18 Dec 2026).
- **Do not use:** any reward that gets an under-13 to engage with any ad. "Engaging" includes standing near or looking at it, visiting a branded space, joining a group for a brand. So no "stand by the billboard for coins" and no sponsor quest for U13.
- Also banned at every age: random rewards and misleading offers. Same source.
- Show the button only when `AdService:GetAdAvailabilityNowAsync` says available. For billboards, `PolicyService` `AreAdsAllowed` must be respected.
- Since May 2026, "All age segments" get age-appropriate formats, but not rewarded for U13 ([policy announcement](https://devforum.roblox.com/t/new-advertising-policies-standards/4527365), official).

## Eligibility (official: [rewarded](https://create.roblox.com/docs/production/promotion/rewarded-video-ads), [immersive](https://create.roblox.com/docs/production/monetization/immersive-ads))
- Owner 13+, good standing, 2-step verification, ID verified.
- Game public, maturity questionnaire approved, 2,000 unique visitors a month.
- Rewarded also: no free-form user creation, strong language, romance, or private hangout spaces.
- The old 100K daily player bar (2025) is gone.

## Rewarded video reward rules
Reward must be a developer product normally sold for Robux, fixed (not random), given at once, not inflating currency, never a progress gate, clearly described before the tap. So **no aura rolls**. A short 2x EXP boost fits best (our suggestion).

## Pay per view (developer reports, not official; Roblox publishes no rate)
| Report | Robux per view |
|---|---|
| [MasterDaniel, Dec 2025](https://devforum.roblox.com/t/rewarded-video-ads-are-now-available-to-all-ads-eligible-creators/4063278): 161 R$ from 384 views | 0.42 |
| Same thread, dmnksz: EPM 410 | 0.41 |
| [royee354, May 2026](https://devforum.roblox.com/t/boost-your-game-earnings-with-rewarded-video-enhancements/4645335): 171 R$ from 600 rewards | 0.29 |
| MasterDaniel, May 2026, same link: "roughly R$1" | 1.0 |

dmnksz also says to expect **at most 0.2 views per user per day**, with ads at 0-1% of their revenue. Roblox hoped for about 3% of earnings at first, 5-10% long term ([2025 announcement](https://devforum.roblox.com/t/more-creators-can-now-use-rewarded-video-ads/3838678)).

## Realistic monthly income, rewarded video
Formula: daily players x share eligible x views per eligible player x Robux per view x 30. The eligible share and view rates are my assumptions.

| Case | Eligible | Views/day | R$/view | 3K daily | 20K daily |
|---|---|---|---|---|---|
| Low | 20% | 0.1 | 0.3 | **540** | **3,600** |
| Base | 30% | 0.2 | 0.45 | **2,400** | **16,200** |
| Good | 45% | 0.4 | 0.8 | **13,000** | **86,000** |

The good case needs everything to go right; plan on base. For scale, Roblox-wide 34% of age-checked users are under 13 ([Q3 2026 letter](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068235/ex991-q32026earningsshar.htm), official); our share is much higher by the owner's description.

## Billboards
| Report | Result |
|---|---|
| [br_cks, Sep 2025](https://devforum.roblox.com/t/ads-for-creators-rdc-recap-and-what%E2%80%99s-next/3929106): 1.54M visits | 23,613 R$, about 15 R$ per 1,000 visits |
| Same thread, 1-3K concurrent players | about 20 R$ in a week |
| [sombolian, Jan 2026](https://devforum.roblox.com/t/immersive-ads-revenue-is-almost-0-while-having-100k-mau/4203403): 100K monthly users | 893 R$ in a year |

My estimate, assuming about 1.7 visits per daily player: **3K daily: 100-2,500 R$ a month. 20K daily: 500-15,000.** These reports are mostly from before under-13s could be served, so it may be better now. Not found: any measured post-May-2026 rate. Also costs map looks (ad screens in a premium gym), and portals send players away.

## Pre-roll (new this month)
[Announcement, 14 Dec 2026](https://devforum.roblox.com/t/pre-roll-ads-a-new-way-to-earn-on-roblox/5032249) (official):
- Rollout from 15 Dec, mobile, free games; Roblox Plus subscribers excluded. No opt-out. Free income, 70% share, DevEx $0.0038 per earned Robux.
- Games that need join changes get ads from 15 Feb 2027. **Action:** playtest with PlayerEmulator; use `Player.Presence` so our tutorial, timers and welcome popups wait until the ad ends. Our short first session and low D1 make this the most important ad task.
- Reporting from mid-January. Pay per pre-roll: **not found**, so no estimate.

## How players react
- Roblox's own claims: over 4 in 5 creators saw neutral or positive engagement; 1,200+ games use rewarded video (May 2026). A Roblox-cited survey: 87% favourable.
- Developers and forum users: some players hate ads and leave obnoxious games; pre-roll announcement drew heavy complaints (opinion).
- One developer replaced a R$19 product with an ad and says revenue on it fell 95%. Another added ads for a free *temporary* version of a paid unlock, earned a few hundred R$ a day and saw paid unlocks rise (single claims).
- Roblox's [playbook](https://create.roblox.com/docs/production/promotion/rewarded-video-playbook): opt-in, offer at natural breaks, consumable rewards; its advice is a cap of at least 2-3 prompts a session.

## Which games use them
Only developer mentions found: Natural Disaster Survival (one-time hammer), Obby Royale (free practice stage). Not found: whether big simulators or gym games use them.

## What I would do
1. Now: playtest the join flow for pre-roll.
2. Add one rewarded button for 13+ (short 2x EXP, in the shop or boost panel, not in the first minutes of a first visit, no pop-up pressure).
3. Turn on "Exclude your most likely purchasers".
4. Run it as a Creator Experiment (new Rewarded Video metric set); watch earnings and developer product sales together.
5. Skip billboards for now; try 2-3 tasteful ones only as a later test.
6. Put real effort into passes and products instead: one sale at our 105 R$ average is worth roughly 160-230 ad views at 0.45 (after or before the Roblox fee).
