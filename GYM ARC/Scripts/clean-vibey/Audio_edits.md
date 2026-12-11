# Audio module edits (ReplicatedStorage.Shared.Audio), clean-vibey music player, 9 Dec

1. After `local Audio = {}`:
```lua
-- (9 Dec, clean-vibey music player) the player's station: "Phonk" (Config.Sounds.Radio, everywhere) or "Area" (each area's
-- own list, as before). TrackChanged fires with the new SoundId; VolumesChanged when the music/effects volume changes.
local station = "Phonk"
Audio.TrackChanged = Instance.new("BindableEvent")
Audio.VolumesChanged = Instance.new("BindableEvent")
```
2. `Audio.SetVolumes`: fire `Audio.VolumesChanged:Fire()` after applyVolumes().
3. `tracksFor`: first line `if station == "Phonk" and Sounds.Radio and #Sounds.Radio.ids > 0 then return Sounds.Radio.ids end`.
4. `volumeFor`: `if station == "Phonk" and Sounds.Radio then return Sounds.Music.volume * (Sounds.Radio.volume or 0.5) end`.
5. `nextTrack` (StartMusic) and SetArea's fade-completed: `Audio.TrackChanged:Fire(musicPlayer.SoundId)` after Play.
6. New functions before `applyVolumes()` at the end:
```lua
function Audio.NowPlaying(): string? return musicPlayer and musicPlayer.SoundId end
function Audio.GetStation(): string return station end
function Audio.SetStation(name: string)
	name = if name == "Area" then "Area" else "Phonk"
	if name == station then return end
	station = name
	local here = area
	area = {} -- (a value SetArea never matches, so it re-reads the list)
	Audio.SetArea(here)
end
function Audio.Skip(dir: number)
	if not (musicPlayer and playlist and #playlist > 0) then return end
	trackIndex = (trackIndex - 1 + dir) % #playlist + 1
	musicPlayer.SoundId = "rbxassetid://" .. playlist[trackIndex]
	musicPlayer.TimePosition = 0
	musicPlayer.Volume = volumeFor(area) * gainFor(musicPlayer.SoundId)
	musicPlayer:Play()
	Audio.TrackChanged:Fire(musicPlayer.SoundId)
end
```
