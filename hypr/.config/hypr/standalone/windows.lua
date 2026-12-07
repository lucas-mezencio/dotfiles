hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })

-- Evita que superfícies vazias de arraste X11 recebam foco.
hl.window_rule({
  match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
  no_focus = true,
})

hl.window_rule({
  match = { class = [[(Alacritty|kitty|foot|org\.codeberg\.dnkl\.foot|com\.mitchellh\.ghostty|org\.wezfurlong\.wezterm)]] },
  tag = "+terminal",
  opacity = "0.98 0.94",
})

hl.window_rule({ match = { class = [[org\.gnome\.Calculator]] }, float = true, center = true })
hl.window_rule({ match = { class = [[xdg-desktop-portal-gtk|hyprland-share-picker]] }, float = true, center = true })
hl.window_rule({ match = { class = [[jetbrains-.*]] }, no_follow_mouse = true })
hl.window_rule({
  match = { title = "(Picture.?in.?[Pp]icture)" },
  float = true,
  pin = true,
  size = { 600, 338 },
  keep_aspect_ratio = true,
  border_size = 0,
  move = { "(monitor_w-window_w-40)", "(monitor_h*0.04)" },
})

-- O cliente e a lista de amigos usam o tiling. Um toast vazio não ocupa um
-- espaço de tiling nem rouba o foco de um jogo.
hl.window_rule({ match = { class = "^steam$" }, float = true, idle_inhibit = "fullscreen" })
hl.window_rule({ match = { class = "^steam$", title = "^(Steam|Friends List)$" }, float = false, tile = true })
hl.window_rule({
  match = { class = "^steam$", title = "^$" },
  float = true,
  size = { 400, 150 },
  no_initial_focus = true,
  no_focus = true,
  center = true,
})

hl.layer_rule({
  match = { namespace = "dotfiles-(bar|osd|dock)" },
  no_anim = true,
})
