# Season titles patch (8 Dec 2026, christmas-saturday)

Owner: "and also snow plow badge too. and rn people still getting the pumpkin spice badge".

## Why Pumpkin Spice was still awarded
Not a date bug: `Seasons.Active` is correct and Halloween reps stopped counting on 2 Nov.
The badge (1516847836228515) was made on 4 Nov, after Halloween. `TitleService.BackfillBadges` gives every owned
title's badge on join ("retroactive"), and `Titles.Check` grants the season title to any save with 200+ Halloween
reps. So every October lifter who comes back gets the badge now, out of season. Same for Beach Ready / Snow Plow.

## Fix
- `Config.Seasons`: `Seasons.TitleOpen(id, who)` = is this season's title earnable right now.
  Winter gets `event = "Christmas"`: its title window = `Config.Advent.Active` (5 Dec 15:00 UTC to 7 Jan 00:00 UTC).
  The others use their own date window. Studio tests: Workspace `TestSeasonDate` = "MM-DD" fakes the date.
- `Titles.Check` (season): also needs `TitleOpen`.
- `TitleService.badgesOf` (join backfill): skips a season badge unless its window is open. Badges already given stay.
- `SeasonService.OnRep`: counts reps for every season whose title window is open (not only the decor season), so
  Snow Plow counts during the Christmas event now. Decor + coin bonus still follow the old dates (Winter from 10 Dec).
