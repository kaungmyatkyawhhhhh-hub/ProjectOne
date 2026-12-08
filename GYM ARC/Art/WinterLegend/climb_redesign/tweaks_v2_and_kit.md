# Climb redesign: applied in Studio v3140 (8 Dec 2026)
climb_patch.lua was applied first; then these edits after the first 1080 check (now live in AdventClient):
- Stage: BackgroundColor3 = bg:Lerp(color, 0.3); Glow transparency 0, size (1.5, 1.35), pos y 0.55; a second "Core" glow
  (color lerp white 0.45, transparency 0.25, size (0.85, 0.7), y 0.6).
- Pedestal = snow mound: AnchorPoint (0.5, 0.5) at (0.5, 0, 1, -6), size (0.9, 0, 0, 34), white UIStroke 0.35, 3-key gradient
  white -> #E4F4FF -> #6FA9D0. Picture at (0.5, 0, 1, -12), size (1, -14, 1, -20).
- Dim on later steps: transparency 0.72 (light; the lock + dark Flat button carry the state).
- Name: TextSize 24 at (0.5, 0, 1, -134), box 30 tall, fitText 24/12.
Kit (ReplicatedStorage.Shared.UI.Kit), Kit.HudAside: sets Kit.HudIsAside; each HUD part hides outright (root.Visible = false)
after its fade, and shows again before fading in. The fade alone left the Hotbar slots' strokes and cooldown discs under
every window (owner's Climb shot, bottom edge).
NOTE: legend_client_patch.lua (parked) anchors on the old Climb code: re-anchor it to the new altitude track before use.
