# 2026-12-18 Stamina: no refill mid-set, cost by load, catch your breath (v4409)

Owner: "my stamina is recovering too fast, im spam clicking ... my rep is heavy so it takes a while and then during while im lifting, its already recovering".

**Cause:** the server started the refill timer when a rep STARTED (RegenDelay 2 s). A 2.5 s heavy rep was already refilling before it ended.

**Changes (server-authoritative):**
- `PlayerData.HoldStaminaRegen(player, untilClock)`. MachineService calls it on every paid rep (tap and AUTO REP) with now + the rep's length (client lockAt clamped 0.3–4 s + 0.35 s). The refill waits until the rep ENDS + `Stamina.RegenDelay` (2 → 1.2 s).
- `Stamina.RegenPerSecond` 10 → 7.
- Intensity stamina: Heavy 1.45 → 2.6, PR 2.0 → 3.4 (Light 0.5 and Working 1.0 unchanged).
- Recovering (can't afford the next rep): refills at `RestRegenRate`, ends at `Stamina.RecoverTo` = 25% (was: full, over 6–10 s).
- HudBottom title "CATCH YOUR BREATH Ns" (was "RECOVERING Ns"); bar red; the existing tap flash and breath sound stay.
- Spam: the client already queues at most one tap (`current.queued`), and the server pays once per Lift.

**Measured (Play, temporary data, squat rack, phone a06 + PC):**
- Heavy ≈ 9.5 stamina/rep → 11 heavy reps from 108; stamina flat during the whole set (no mid-set refill).
- Before the tuning: Heavy ≈ 5.2/rep (~21 reps); refill ≈ 11/s 1.2 s after the last rep.
- At empty: CATCH YOUR BREATH 4s → 1s, refills to ~27 (25%) in ~3 s, then reps resume; Working ≈ 3.6/rep.

**Backups:** ServerStorage.StaminaRegen_Before18Dec (Stamina, PlayerData, MachineService, HudBottom, Intensity).
