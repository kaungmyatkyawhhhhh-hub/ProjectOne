"""Fix a Bot - big timer job (overhaul) session model, 14 Dec 2026.
Kids who reach the repair line play an active bout (median 4.3 min at patience 11 s, from kidsim v59
tired kids). With a big job running, a bored kid may leave the game open (AFK) and come back when it
finishes; the payoff (test, grade, big cash, next bigger job) starts a new, slightly shorter bout.
p_afk / p_return are GUESSES: sweep them. Session = until the kid really leaves."""
import math, random, statistics

def session(rng, reach_t, bout_med, ladder, p_afk, p_return, max_wait=15 * 60, fade=0.85, first_job_at=0):
    t = reach_t
    bout = bout_med
    job_end = t + first_job_at + ladder[0] if ladder else None
    job_i = 0
    while True:
        b = math.exp(rng.gauss(math.log(bout), 0.35))
        # payoffs that land during active play reset the bout (they're rewards too)
        while job_end is not None and job_end <= t + b:
            used = job_end - t
            t = job_end
            job_i += 1
            job_end = t + ladder[min(job_i, len(ladder) - 1)]
            b = math.exp(rng.gauss(math.log(bout), 0.35))
            bout *= fade
        t += b
        if job_end is None:
            return t
        wait = job_end - t
        if wait > max_wait or rng.random() > p_afk:
            return t
        t = job_end  # AFK until the ding
        if rng.random() > p_return:
            return t + rng.uniform(0, 600)  # left it open, never came back before the server dropped it
        job_i += 1
        job_end = t + ladder[min(job_i, len(ladder) - 1)]
        bout *= fade

LADDERS = {
    "none": [],
    "short 1-5 min": [60, 120, 180, 300, 300],
    "mixed 2-30 min": [120, 240, 360, 600, 900, 1200, 1800],
    "long 10-30 min": [600, 900, 1200, 1800],
}

if __name__ == "__main__":
    rng = random.Random(7)
    REACH, REACH_T, BOUT = 0.35, 1.9 * 60, 4.3 * 60  # kidsim v59, patience 11 s, tired kids
    print("average session (min) over ALL kids, and share still in game at 30 / 60 min")
    for name, lad in LADDERS.items():
        for p_afk, p_ret in ((0.3, 0.5), (0.5, 0.7), (0.7, 0.9)):
            ses = []
            for _ in range(20000):
                if rng.random() > REACH:
                    ses.append(rng.uniform(0.2, 1.9) * 60)  # quit before the repair line
                else:
                    ses.append(session(rng, REACH_T, BOUT, lad, p_afk, p_ret))
                if not lad: pass
            m = statistics.mean(ses) / 60
            s30 = sum(x >= 1800 for x in ses) / len(ses)
            s60 = sum(x >= 3600 for x in ses) / len(ses)
            print(f"{name:16} afk {p_afk:.1f} return {p_ret:.1f}:  avg {m:5.1f} min   30 min {s30*100:4.0f}%   60 min {s60*100:4.0f}%")
            if not lad: break
