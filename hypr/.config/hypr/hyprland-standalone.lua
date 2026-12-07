local config_home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
local here = debug.getinfo(1, "S").source:sub(2):match("^(.*)/")
local dir = here .. "/standalone"
local profile = ... == "desktop" and "desktop" or "generic"

dofile(dir .. "/appearance.lua")
dofile(dir .. "/input.lua")
dofile(dir .. "/monitors.lua")
dofile(dir .. "/windows.lua")

local blocks = profile == "desktop" and dofile(dir .. "/profiles/desktop.lua") or {}
local function numbered_workspace(slot)
  local monitor = hl.get_active_monitor()
  local block = monitor and blocks[monitor.name] or 0
  return tostring(block * 10 + slot)
end
assert(loadfile(dir .. "/bindings.lua"))(numbered_workspace)

local function load_optional(path)
  local file = io.open(path, "r")
  if file then
    file:close()
    dofile(path)
  end
end

load_optional(config_home .. "/dotfiles/theme/hyprland.lua")
load_optional(config_home .. "/dotfiles-theme-active/hyprland.lua")
assert(loadfile(dir .. "/monitor-positions.lua"))(profile, blocks)
load_optional(here .. "/bindings-local.lua")
load_optional(config_home .. "/hypr/standalone-local.lua")

hl.on("hyprland.start", function()
  hl.exec_cmd('"$HOME/.local/bin/dotfiles-desktop-start" ' .. profile)
end)
