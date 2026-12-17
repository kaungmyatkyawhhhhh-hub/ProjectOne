---
tags: [gymarc, lifting, map, progress]
---
# Lifters face the room (17 Dec 2026), saved v4360, not published

Owner, on a screenshot of the pit squat racks: "in this exercise, the player is facing the wall".

**Check:** for every machine with a standing or seated pose, I worked out where the lifter stands and which way they face (the model pivot × pose position × pose yaw) and cast a ray each way at chest height. A station is flagged when a wall is less than 8 studs in front and the room behind is at least 6 studs more open.
- The live map was checked in place.
- The stored worlds were cloned into a private WorldModel and checked there.
- Non-collide parts were checked too: none of these walls has a mirror.

**Fix:** each flagged machine model is turned 180° about its own bounding-box centre. The footprint stays the same, the bar stays on its J-hooks, and the stand spot moves under 0.5 studs (2.3 for the stone rear fly).

| Where | Turned |
|---|---|
| Pit (Gym.Machines + ProGym, placed by the map session in v4109) | SquatRack ×2, ProSquatRack ×2 |
| Members Gym, back brick wall | Deadlift, SquatRack, OverheadPress, BarbellRow |
| Golden Era Gym (stored world) | PLSquat, PLRow (1 each) |
| Powerlifting Gym, Strongman Yard (stored world) | StoneCalfRaise ×2, StoneRearFly ×2 (two copies stacked on the same spot) |

- **After:** the scan finds 0 wall-facing stations on the live map. The shot shows a test rig in a pit rack, facing the gym, with the bar behind its head.
- **Not changed:** benches and other lying poses. False positives from stored worlds raycast at live-map coordinates were dropped.
- **Follow-up for the map session:** the two Strongman stone stations are duplicated on the same spot.
