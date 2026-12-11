# Fix hold #8b (ui-polish, 10 Dec): prepared offline, apply after progress-bars passes the lock

1. **Spin (kid-sim HARD FAIL):** GeneticsClient_v2.lua (vault) is already patched.
   - Names change in one steady white on a steady card.
   - ONE colour bloom (Theme.SetGlow in the rarity colour), on the final gene only.
   - Spin 1 = 2.5 s, spins 2+ = 1.0 s. A tick at most every 0.15 s. Tap / Space skips.
2. **Moment:** UIBus.MomentOn already returns true while the camera is Scriptable, and the open screen sets it Scriptable. MomentBusy calls MomentOn. So MiniOffer / Blizzard wait. Nothing extra is needed; I'm not touching WindowOpen, because Kit counts it.
3. **Monetization ids** (`id = nil` → number):
   - XPass_Premium 3742206912
   - XPass_Skip1 3742207148
   - XPass_Skip5 3742207297
   - DnaTokenPack10 3742207451
4. **STARTER DNA hook** (playtime): StarterDnaClient's ROLL! sets the attribute `StarterDnaRolls` and fires UIBus.OpenGenetics.
   - The first roll spins by itself 0.6 s after open (not during the tutorial).
   - Each landed roll lowers the attribute by 1.
   - While it's above 0: ROLL N MORE / LATER.
   - Close clears the attribute.
