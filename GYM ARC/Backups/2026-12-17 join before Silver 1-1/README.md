# Backup: join sequence before the Silver 1:1 redo (17 Dec, tutorial-audit)
Place state at v4311 (+ my unsaved v2-logo edits that were live in Team Create).
- `Config.TitleFly.lua`: ReplicatedStorage.Shared.Config.TitleFly, whole file.
- `UI.TitleFly.lua`: ReplicatedStorage.Shared.UI.TitleFly, whole file.
- `LoadingScreen regions.lua`: ReplicatedFirst.LoadingScreen, the exact regions that the redo replaced (the rest of the 51K file was not touched). To roll back: put each region back in place of its replacement.
