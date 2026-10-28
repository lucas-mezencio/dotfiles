-- Steam window rules.
--
-- Omarchy's defaults (default/hypr/apps/steam.lua) float every Steam window
-- and only give sizes to the client (1100x700) and the Friends List (460x800).
-- The rules below override that: the client and the Friends List stay tiled,
-- while Steam's toasts and context menus float small so a notification can
-- never take a whole layout slot or cover the screen.
--
-- Order matters: later rules win per option, so the generic float comes first
-- and the specific tiled rules come after it.

-- Generic: every Steam window floats (toasts, context menus, ...).
o.window({ class = "^steam$" }, { float = true })

-- The Steam client.
o.window({ class = "^steam$", title = "^Steam$" }, { float = false, tile = true })

-- Friends List / social window (same title match Omarchy's own default uses).
o.window({ class = "^steam$", title = "Friends List" }, { float = false, tile = true })

-- Toasts and context menus have an empty title. The explicit size stops
-- Hyprland's 800x800 X11 fallback from turning them into huge windows, and
-- no_focus keeps them from stealing focus from whatever you're running.
o.window({ class = "^steam$", title = "^$" }, {
  float = true,
  size = { 400, 150 },
  no_focus = true,
  center = true,
})
