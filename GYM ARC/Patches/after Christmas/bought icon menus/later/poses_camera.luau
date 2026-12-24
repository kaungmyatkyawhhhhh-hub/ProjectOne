-- POSES CAMERA check (25 Dec, onboarding's fault 1). Run in a Play (Client), returning player, no window open. Must FAIL on v4890.
local player, camera = game.Players.LocalPlayer, workspace.CurrentCamera
local out, bad = {}, 0
local function say(ok, text) if not ok then bad += 1 end table.insert(out, (if ok then "PASS " else "FAIL ") .. text) end
local function open(name) workspace:SetAttribute("TestOpenWindow", name) task.wait(1) end
open("")
camera.CameraType = Enum.CameraType.Custom
open("Emotes")
camera.CameraType = Enum.CameraType.Custom -- (another scene gives the camera back)
task.wait(0.5)
say(camera.CameraType == Enum.CameraType.Scriptable, "another scene ends while Poses is open: camera " .. camera.CameraType.Name)
open("")
say(camera.CameraType == Enum.CameraType.Custom, "closed: camera " .. camera.CameraType.Name)
camera.CameraType = Enum.CameraType.Scriptable -- (a scene still has the camera)
open("Emotes")
camera.CameraType = Enum.CameraType.Custom
task.wait(0.6)
say(camera.CameraType == Enum.CameraType.Scriptable, "Poses opened during another scene: camera " .. camera.CameraType.Name)
open("")
say(camera.CameraType == Enum.CameraType.Custom, "closed again: camera " .. camera.CameraType.Name)
return (if bad == 0 then "ALL PASS\n" else bad .. " FAIL\n") .. table.concat(out, "\n")
