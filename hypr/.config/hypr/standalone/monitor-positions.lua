local profile, workspace_blocks = ...
local state_home = os.getenv("XDG_STATE_HOME")
if not state_home or state_home == "" then
  state_home = os.getenv("HOME") .. "/.local/state"
end

local file
local runtime = os.getenv("XDG_RUNTIME_DIR")
local instance = os.getenv("HYPRLAND_INSTANCE_SIGNATURE")
if runtime and instance and instance:match("^[%w._%-]+$") then
  file = io.open(runtime .. "/dotfiles-monitor-" .. instance .. "-" .. profile .. ".tsv", "r")
end
file = file or io.open(state_home .. "/dotfiles-monitors/" .. profile .. ".tsv", "r")
if not file then return end

for line in file:lines() do
  local output, position, extra = line:match("^([%w._%-]+)\t(%-?%d+x%-?%d+)(.*)$")
  if output then
    local rule = { output = output, position = position }
    if workspace_blocks[output] == nil then
      -- An explicit rule takes over from the generic fallback for this output.
      rule.mode = "preferred"
      rule.scale = 1
    end
    local mode, scale, transform = extra:match("^\t(%d+x%d+@[%d.]+)\t([%d.]+)\t([0-7])$")
    scale = tonumber(scale)
    if mode and scale and scale >= 0.5 and scale <= 5 then
      rule.mode = mode
      rule.scale = scale
      rule.transform = tonumber(transform)
    end
    hl.monitor(rule)
  end
end
file:close()
