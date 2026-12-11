# Loader 01 — Measurement check

The [Gemini conversation](https://gemini.google.com/app/bfb56f82c84a3c30) contains the turnaround, exploded assembly with battery cutaway, and correction sheet. The Studio installer supplies the following dimensions in studs.

| Component | Verified dimensions |
|---|---|
| Chassis, excluding wheels and fork | 2.45 wide × 1.42 high × 2.50 deep |
| Battery pack, seated | 0.95 across the robot × 0.60 high × 1.50 front-to-rear |
| Side wheels | Two total. Each is 1.03 diameter × 0.47 thick. Overall width at the wheels is 2.83. |
| Fork crossbar | 1.90 wide × 0.30 high × 0.25 deep |
| Each fork tine | 0.23 wide × 0.22 high × 1.25 long. Center spacing is 1.24. |
| Fork travel | 1.00 vertically on a successful lift |
| Test parcel | 1.26 wide × 0.90 high × 1.05 deep |

## Conflicts to resolve before modeling

1. **Turnaround:** It depicts four wheels. Its width callout spans the outside of the wheels, although 2.45 studs is the chassis width and 2.83 is the wheel-to-wheel width. The parcel height is labeled 0.30 in the small detail. Use 0.90. The fork callouts also mix tine length and parcel width.
2. **Exploded view:** Most numbers in the table match, but the four-wheel layout and the proposed 1.32 wheelbase do not match the single-axle greybox. The side cutaway is useful for the latch and rail concept. Use a transverse insertion path from the robot's left.
3. **Correction sheet:** It shows two wheels and a left-to-right insertion arrow in plan view. The battery label says the 1.50 dimension runs front-to-rear, but the drawn pack spans more across the chassis than along it. Use the numerical envelope and direction above. Keep the pack's front-to-rear long axis perpendicular to its slide direction.
4. **Pocket fit:** The Studio slot is a snap target at X = -1.20 from the chassis center. With a 0.95-wide seated pack, it leaves 0.45 protruding past the 2.45-wide body's left face. A 0.09 inset is a proposed art adjustment. It implies a pocket center at X = -0.66 from the chassis center, or 0.54 deeper than the current target. Check hatch clearance, rail clearance, and grip before updating the Studio snap target. The hatch and mast dimensions remain open.

Use Gemini's sheets as design references. Build to the verified numeric dimensions, then inspect orthographic views and the actual moving clearances before import. Blender was not modified.

## Saved sheets

![[Fix a Bot - Loader 01 turnaround.jpeg]]

![[Fix a Bot - Loader 01 exploded view and cutaway.jpeg]]

![[Fix a Bot - Loader 01 correction sheet.jpeg]]
