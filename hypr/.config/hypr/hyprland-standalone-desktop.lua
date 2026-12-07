local here = debug.getinfo(1, "S").source:sub(2):match("^(.*)/")
assert(loadfile(here .. "/hyprland-standalone.lua"))("desktop")
