# LimitedShop safe exit (10 Dec 2026, north-star): prepared offline, apply after v3552 is published

**Why:** the owner on v3551 said "im stuck as this guy". The North Star preview stage holds the camera (Scriptable, plus a BindToRenderStep "LimitedShopCam" every frame) and the dark studio lighting. Today that hold ends only through `LimitedShop.Close()`. Ways it got stuck:
- an error in `showOnStage` / `frameCamera` while opening: `Open` had already set `open = true` and saved the camera;
- the window hidden from outside (`gui.Enabled` false) while the camera hold kept running;
- Esc did nothing: the Roblox menu marks it processed, and the old check needed `not processed`.

**Patch:** `make_patch.py` builds `edits.json`, 11 multi_edit edits on `ReplicatedStorage.Shared.UI.LimitedShop`. It was checked on the live source of 10 Dec (1,073 lines): every old string matches once.
1. **Exit keys:** Esc always closes, plus Backspace, gamepad B, and the Roblox menu opening (`GuiService.MenuOpened`).
2. **`releaseStage()`:** stops the stage and gives back the camera type, subject, FOV and lighting, each step in a pcall, with a hard fallback (Custom camera, own Humanoid).
3. **Camera hold:** lets go when the window is closed or hidden, or the body is gone.
4. **Pose loop:** an error stops only the pose; the body stands still.
5. **`restoreCamera`:** with nothing saved it never leaves a Scriptable camera.
6. **Preview error:** closes the window.
7. **Paint error in `Open`:** closes the window, returns false.
8. **`Close`:** every step protected; an old hold left over is released even when the window is already closed.
9. **Every second:** a window hidden from outside is closed, and a hold left after closing is released.

**Apply:** take the lock, then `multi_edit` with `edits.json`, a loadstring compile check, save, and pass the lock on. No Play test (owner rule).
**Owner checks:** open the North Star Store from the stand, then close it with X, then Esc, then gamepad B; each time he is himself with the normal camera. Opening the Roblox menu while the Store is open closes it.
