# Amendment 2 (2026-12-17): CL-002 rulings on three gaps (cross-session message; not yet in the assignment, CL-004 to fold in)

1. **Clearance:** 2.0-stud floor stays; 0.022 margin accepted. Any Config change to tilt per M, spring, wobble, bob, L, pivot height or clamp must re-run AT31 before handover. AT31 is a gate in tuning builds. (No test change; AT31 already fails below 2.0.)
2. **Hoist ease:** theta driven linearly to 0 over 0.2 s (not integrated), theta' = 0 at the end. New test AT29-e (endpoints, monotone, linear midpoint, theta' = 0).
3. **Clamp:** inelastic stop. When |theta| would pass 0.6: theta = +-0.6, zero only the outward part of theta', keep inward. New test AT28-e (theta'*sign(theta) <= 0 on the clamping step, inward theta' kept, sustained push never keeps pushing outward). Replaces my plan §6 item 7 "accept either".

Status: 23 tests pass on the oracle; 12 wrong variants (incl. two new: clamp keeps velocity, ease misses endpoint) are each caught. Source of these rulings is CL-002's message; I have not seen them in the decision log yet, so the tests follow the message until CL-004 records them.
