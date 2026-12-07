hl.config({
  general = {
    gaps_in = 2,
    gaps_out = 2,
    border_size = 1,
    col = {
      active_border = "rgb(7aa2f7)",
      inactive_border = "rgb(414868)",
    },
    resize_on_border = true,
    layout = "dwindle",
  },
  decoration = {
    rounding = 0,
    blur = { enabled = false },
    shadow = { enabled = false },
  },
  animations = { enabled = true },
  dwindle = { preserve_split = true, force_split = 2 },
  scrolling = { column_width = 0.49 },
  master = { new_status = "master" },
  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    background_color = "rgb(1a1b26)",
    focus_on_activate = true,
    on_focus_under_fullscreen = 1,
    initial_workspace_tracking = 0,
  },
  binds = { hide_special_on_workspace_change = true },
  cursor = { hide_on_key_press = true, warp_on_change_workspace = 1 },
})

hl.curve("desktop-ease", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("desktop-fade", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

for _, animation in ipairs({
  { leaf = "border", enabled = true, speed = 5.39, bezier = "desktop-ease" },
  { leaf = "windowsIn", enabled = true, speed = 4.1, bezier = "desktop-ease", style = "popin 87%" },
  { leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" },
  { leaf = "fade", enabled = true, speed = 3.03, bezier = "desktop-fade" },
  { leaf = "fadeSwitch", enabled = false },
  { leaf = "layersIn", enabled = true, speed = 4, bezier = "desktop-ease", style = "fade" },
  { leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" },
  { leaf = "workspaces", enabled = false },
}) do
  hl.animation(animation)
end
