# Copying src\ into Studio exactly (HTTP is off in the place, and stays off)
Read the disk file, then write the same text into the script (`multi_edit` with an empty old_string for a new script; for a script that exists and is mostly the same, edits of the changed parts; or `script.Source = [==[ ... ]==]` in execute_luau on Edit). Copy character for character: tabs, blank lines, comments, no "improvements". LF endings.
Check, in execute_luau (Edit), against `python ..\nk_sums.py <file>`:
```lua
local function sum(s) local a,b=1,0 for i=1,#s do a=(a+s:byte(i))%65521 b=(b+a)%65521 end return #s, b*65536+a end
```
Both numbers must match and `loadstring(source)` must compile. A long file may be sent in parts: build it in a StringValue-free way by appending to `script.Source` in 2-4 calls.
