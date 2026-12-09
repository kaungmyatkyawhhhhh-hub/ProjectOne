# Store art round 3: plan (9 Dec 2026, store-pass-hero)

Owner (9 Dec, via the founder): the painted ChatGPT/Gemini pictures are why nobody buys. Swap them for REAL in-game renders; the guy on the aura and skin cards is too small; Frost Titan / Gingerbread / Zombie skins must say EXCLUSIVE, not COMING SOON.

## Done offline (no Studio)
- `cards_v10.py`: aura cards cropped around each body (square 560 raw px, top 40 px over the head, centre x = the body's own centre). The body now fills ~75% of the card width (v8: ~50%). Out: `out7/card10_aura_<n>.png`. Same raws as round 2, so the auras and poses don't change.
- `pass_aurapack_v1.py`: AURA PACK fallback from the 5 real aura shots (soft-edged cut-outs, the middle one biggest). Out: `out7/pass_AuraPack.png`. Better: a real group shot of 5 avatars (see below).

## Where the text comes from (read-only grep, 9 Dec)
- COMING SOON = `ReplicatedStorage.Shared.UI.SkinsPanel` `ruleOf` ("Coming soon" when the skin has no product) + `whereOf` ("This skin isn't on sale yet."). The Store's own skin card foot says SOON (`StoreClient` setFoot `words = "SOON"`, l.~897) and its panel button `Kit.SetButton(buy, "Disabled", "Soon")` (l.~1356).
- Fix: an unsold skin is EXCLUSIVE (it is earned: Gingerbread + Frost Titan with Candy Canes / the Xmas pass, Zombie its own way), as plain outlined text in the existing label, never a new pill. The tap note says where to get it (Gingerbread/Frost Titan: "Earn it in the Christmas event: Candy Cane Shop."; else "Exclusive: not sold in the store.").

## Studio shots (rig `_G.StoreRender7`, frame `full34`, transparent cut-outs: _b/_bb/_bw)
| Card | Shot |
|---|---|
| AUTO + 2X EXP (feature) | avatar on the real bench/press mid-rep, auto-rep ring on, the real +EXP pop-ups in frame |
| AUTO REP | same machine, hands-free: the rep loop running with the auto-rep VFX, camera 3/4 |
| 2X EXP | avatar mid-curl with the EXP number VFX, blue tint (the pass colour) |
| 2X COINS | avatar flexing beside the game's coin mesh piled up (clone the pickup coin 30-60x) |
| PUMPED | the Pumped body stage, FrontDoubleBiceps, close |
| AURA PACK | 5 avatars side by side, each in one pack aura (Inferno middle, front) |
| 2X CANES | avatar with the Santa hat + the event candy cane model |
| VIP | avatar with the Royal aura + the VIP name tag |
| STARTER / PREMIUM | the real items laid out: shake cup(s), coin pile, DNA token if a model exists; else the avatar holding the shake |
| DNA TOKEN | the in-game token model if any (else keep the icon) |
| SERVER BOOST | avatar flexing with the server-boost VFX/rocket model if one exists |
| COINS tab | the coin mesh in 4 pile sizes (small/medium/large/huge) |
| SKINS grid + panel | each skin re-shot full34 (pose per skin), cropped like cards_v10, so the guy fills the card |

Pass cards: the art is a square Fit ImageLabel on the tinted face (dressPass12): renders go in as transparent PNGs, and `Name12` (hidden today because the painted art had the title baked in) is shown again as outlined kit text for every card that gets a render.
Old ids stay in `ids.md` for revert. Check: phone 844x390 + PC, before/after sheet.
