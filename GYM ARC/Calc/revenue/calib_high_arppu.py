"""7 Dec: owner says payers spend 500-600 R$ on average; only 0.24% pay. Re-calibrate: lower reach, higher wtp. Then re-run the build what-ifs."""
import copy, sys
sys.argv = ["x"]
import payer_conv_sim as S
def q(v, p): return S.q(v, p)
for pp, wm, ws in [(0.0045, 700, 1.0), (0.004, 900, 0.9), (0.0042, 800, 1.0)]:
    m = copy.deepcopy(S.BASE); m["payer_potential"], m["wtp_median"], m["wtp_sigma"], m["runs"] = pp, wm, ws, 60
    rs = S.run(m)
    print(f"pp {pp} wtp {wm} sig {ws}: conv {q([r['conv'] for r in rs],.5):.2%} ARPPU {q([r['arppu'] for r in rs],.5):.0f} earned {q([r['earned'] for r in rs],.5):,.0f} starter {q([r['sales']['Starter Pack 29'] for r in rs],.5)} autorep {q([r['sales']['Auto Rep 249'] for r in rs],.5)}")

# re-run all what-ifs on the high-ARPPU calibration (low reach, high wtp)
S.BASE.update({"payer_potential": 0.0045, "wtp_median": 700, "wtp_sigma": 1.0})
print("\n=== WHAT-IFS on the high-ARPPU calibration (pp 0.0045, wtp 700) ===")
S.whatifs()
