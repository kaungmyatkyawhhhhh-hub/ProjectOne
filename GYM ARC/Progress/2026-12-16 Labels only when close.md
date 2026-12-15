---
tags: [gymarc, ui, progress]
---
# Labels only when close (v4185, 16 Dec)

Owner: "u see every title and text is displaying even when far away. its only suppose to display when ur close to it". Saved v4185, not published. Checked in Edit only: no Play test or screenshots (owner rule).

## The rule now
- Boss tags (StoryClient bossTag) and Noodle Ned (BossGateClient):
  - sized in studs, so they don't balloon at range;
  - hidden behind walls (AlwaysOnTop off);
  - full tag (total, state, bar) within 25 studs, name only out to 45, nothing past that;
  - the gate taunt fires within 12 studs (was 14).
- NPC names: 25 studs. This covers the NpcService NameTag, the 11 static NameTags in Workspace and the 12 in ServerStorage.FutureWorlds. Also at 25:
  - story bubbles, Ned's bubble, rival bubbles and RIVAL tags (were 60 / 60 / 40 / 40);
  - the coach's speech (40, drew through walls);
  - trainer bubble and stage tag (40 / 60);
  - arm-ladder sign and plate (60 / 45).
- Other players at 40 studs:
  - name (StyleService, was 60);
  - rank wordmark (NameplateClient, was 80);
  - OLYMPIAN line (60);
  - TITAN tag (60);
  - max-out pop (was 140 and drew through walls).
- MobilePerfClient no longer pushes character tags back out to 60 on phones; they keep their own range, up to 40.
- Kept on purpose:
  - waypoints: StoryMarker, GuidePath GoToMark;
  - the KitPrompt (shows only when you're near);
  - your own rep and gain popups and the chore coin pop;
  - the posing-show judges' score cards (event stage);
  - VFX billboards (aura sparkles, Titan eyes, North Star);
  - world SurfaceGuis.
- Backups are in ServerStorage.BillboardDistance_Before16Dec. NpcService, StyleService, OlympianFX and TitanMode have no backup copy: v4181 in version history is the before.
