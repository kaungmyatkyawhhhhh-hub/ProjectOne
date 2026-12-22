local fs, luau = require("@lune/fs"), require("@lune/luau")
for _, f in {"HeavyLift.luau","patches.luau"} do local ok, e = pcall(luau.compile, fs.readFile(f)) print(f, ok, ok or e) end
