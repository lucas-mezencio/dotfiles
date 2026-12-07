local d = hl.dsp
local numbered_workspace = ...
local bin = '"$HOME/.local/bin/dotfiles-desktop"'

local function bind(keys, description, action, flags)
  flags = flags or {}
  flags.description = description
  hl.bind(keys, action, flags)
end

local function command(keys, description, action, flags)
  bind(keys, description, d.exec_cmd(action), flags)
end

for _, direction in ipairs({
  { key = "H", arrow = "Left", id = "l", x = -25, y = 0 },
  { key = "J", arrow = "Down", id = "d", x = 0, y = 25 },
  { key = "K", arrow = "Up", id = "u", x = 0, y = -25 },
  { key = "L", arrow = "Right", id = "r", x = 25, y = 0 },
}) do
  local focus = d.focus({ direction = direction.id })
  bind("SUPER + " .. direction.key, "Focar janela", focus)
  bind("SUPER + " .. direction.arrow, "Focar janela", focus)
  bind("SUPER + CTRL + " .. direction.key, "Trocar janela", d.window.swap({ direction = direction.id }))
  bind("SUPER + ALT + " .. direction.key, "Redimensionar janela",
    d.window.resize({ x = direction.x, y = direction.y, relative = true }), { repeating = true })
end

for _, movement in ipairs({
  { key = "comma", workspace = "r-1", monitor = "-1" },
  { key = "period", workspace = "r+1", monitor = "+1" },
}) do
  bind("SUPER + " .. movement.key, "Trocar workspace", d.focus({ workspace = movement.workspace }))
  bind("SUPER + CTRL + " .. movement.key, "Mover janela para workspace", d.window.move({ workspace = movement.workspace }))
  bind("SUPER + SHIFT + " .. movement.key, "Trocar monitor", d.focus({ monitor = movement.monitor }))
  bind("SUPER + CTRL + SHIFT + " .. movement.key, "Mover janela para monitor", d.window.move({ monitor = movement.monitor }))
  bind("SUPER + ALT + SHIFT + " .. movement.key, "Mover workspace para monitor", d.workspace.move({ monitor = movement.monitor }))
end

for key, monitor in pairs({ H = "l", L = "r" }) do
  bind("SUPER + SHIFT + " .. key, "Focar monitor", d.focus({ monitor = monitor }))
  bind("SUPER + CTRL + SHIFT + " .. key, "Mover janela para monitor", d.window.move({ monitor = monitor }))
end

for workspace = 1, 10 do
  local key = "code:" .. (workspace + 9)
  bind("SUPER + " .. key, "Focar workspace " .. workspace, function()
    hl.dispatch(d.focus({ workspace = numbered_workspace(workspace) }))
  end)
  bind("SUPER + SHIFT + " .. key, "Mover janela para workspace " .. workspace, function()
    hl.dispatch(d.window.move({ workspace = numbered_workspace(workspace) }))
  end)
  bind("SUPER + ALT + SHIFT + " .. key, "Mover janela em segundo plano para workspace " .. workspace, function()
    hl.dispatch(d.window.move({ workspace = numbered_workspace(workspace), follow = false }))
  end)
end

bind("SUPER + C", "Fechar janela", d.window.close())
bind("SUPER + T", "Alternar janela flutuante", d.window.float({ action = "toggle" }))
bind("SUPER + P", "Alternar pseudotile", d.window.pseudo())
bind("SUPER + F", "Tela cheia", d.window.fullscreen({ mode = "fullscreen" }))
bind("SUPER + ALT + F", "Maximizar", d.window.fullscreen({ mode = "maximized" }))
bind("SUPER + SHIFT + J", "Alternar divisão", d.layout("togglesplit"))
bind("SUPER + G", "Agrupar janela", d.group.toggle())
bind("SUPER + ALT + G", "Tirar janela do grupo", d.window.move({ out_of_group = true }))
bind("SUPER + ALT + Tab", "Próxima janela do grupo", d.group.next())
bind("SUPER + ALT + SHIFT + Tab", "Janela anterior do grupo", d.group.prev())
bind("SUPER + S", "Abrir scratchpad", d.workspace.toggle_special("scratchpad"))
bind("SUPER + SHIFT + S", "Mover janela para scratchpad", d.window.move({ workspace = "special:scratchpad" }))
bind("SUPER + ALT + S", "Mover janela para scratchpad em segundo plano",
  d.window.move({ workspace = "special:scratchpad", follow = false }))
bind("SUPER + Tab", "Próximo workspace do monitor", d.focus({ workspace = "m+1" }))
bind("SUPER + SHIFT + Tab", "Workspace anterior do monitor", d.focus({ workspace = "m-1" }))
bind("SUPER + CTRL + Tab", "Último workspace do monitor", d.focus({ workspace = "previous_per_monitor" }))
bind("ALT + Tab", "Próxima janela", d.window.cycle_next())
bind("ALT + SHIFT + Tab", "Janela anterior", d.window.cycle_next({ next = false }))
bind("SUPER + mouse_down", "Próximo workspace", d.focus({ workspace = "m+1" }))
bind("SUPER + mouse_up", "Workspace anterior", d.focus({ workspace = "m-1" }))
bind("SUPER + mouse:272", "Arrastar janela", d.window.drag(), { mouse = true })
bind("SUPER + mouse:273", "Redimensionar com mouse", d.window.resize(), { mouse = true })

local next_layout = { dwindle = "scrolling", scrolling = "master", master = "dwindle" }
bind("SUPER + SHIFT + Z", "Trocar layout do workspace", function()
  local workspace = hl.get_active_workspace()
  if workspace then
    local layout = next_layout[workspace.tiled_layout] or "dwindle"
    hl.workspace_rule({ workspace = workspace.config_name, layout = layout })
    hl.notification.create({ text = "Layout: " .. layout, timeout = 1800, icon = "info" })
  end
end)

local function send_control_key(mods, key)
  hl.dispatch(d.send_key_state({ mods = mods, key = key, state = "down" }))
  hl.timer(function()
    hl.dispatch(d.send_key_state({ mods = mods, key = key, state = "up" }))
  end, { timeout = 50, type = "oneshot" })
end

bind("SUPER + A", "Selecionar tudo", function() send_control_key("CTRL", "A") end)
bind("SUPER + X", "Recortar", function() send_control_key("CTRL", "X") end)
bind("SUPER + V", "Colar", function()
  local window = hl.get_active_window()
  for _, tag in ipairs(window and window.tags or {}) do
    if tag:gsub("%*$", "") == "terminal" then
      send_control_key("CTRL SHIFT", "V")
      return
    end
  end
  send_control_key("CTRL", "V")
end)

command("SUPER + Space", "Menu do desktop", bin .. " menu")
command("SUPER + ALT + Space", "Aplicativos", bin .. " menu apps")
command("SUPER + CTRL + T", "Temas", bin .. " menu appearance.themes")
command("SUPER + Return", "Terminal", "uwsm app -- xdg-terminal-exec")
command("SUPER + B", "Navegador", bin .. " browser")
command("SUPER + SHIFT + B", "Navegador", bin .. " browser")
command("SUPER + SHIFT + Return", "Navegador", bin .. " browser")
command("SUPER + E", "Arquivos", 'uwsm app -- xdg-open "$HOME"')
command("SUPER + SHIFT + F", "Arquivos", 'uwsm app -- xdg-open "$HOME"')
command("SUPER + SHIFT + N", "Editor", 'uwsm app -- xdg-terminal-exec -- "${EDITOR:-nvim}"')
command("XF86Calculator", "Calculadora", "uwsm app -- gnome-calculator")
command("SUPER + slash", "Menu do desktop", bin .. " menu")
command("SUPER + M", "Menu do sistema", bin .. " menu system")
command("SUPER + SHIFT + Space", "Alternar barra", bin .. " toggle-bar")
command("SUPER + CTRL + ALT + K", "Atalhos", bin .. " bindings")
command("SUPER + CTRL + ALT + L", "Bloquear sessão", bin .. " lock")
command("SUPER + CTRL + V", "Histórico da área de transferência", bin .. " clipboard")
command("SUPER + CTRL + E", "Emojis", bin .. " emoji")
command("SUPER + CTRL + R", "Lembretes", bin .. " panel reminders")
command("Print", "Capturar região, janela ou monitor", bin .. " screenshot smart")
command("SHIFT + Print", "Capturar monitores", bin .. " screenshot fullscreen")
command("SUPER + CTRL + ALT + C", "Capturar região, janela ou monitor", bin .. " screenshot smart")
command("SUPER + ALT + Print", "Iniciar ou parar gravação", bin .. " record")
command("SUPER + Print", "Copiar a cor sob o cursor", "hyprpicker -a")

command("XF86AudioRaiseVolume", "Aumentar volume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+",
  { locked = true, repeating = true })
command("XF86AudioLowerVolume", "Abaixar volume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-",
  { locked = true, repeating = true })
command("XF86AudioMute", "Alternar mudo", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", { locked = true })
command("XF86AudioMicMute", "Alternar microfone", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", { locked = true })
command("XF86AudioPlay", "Reproduzir ou pausar", "playerctl play-pause", { locked = true })
command("XF86AudioNext", "Próxima faixa", "playerctl next", { locked = true })
command("XF86AudioPrev", "Faixa anterior", "playerctl previous", { locked = true })
command("XF86MonBrightnessUp", "Aumentar brilho", bin .. " brightness up", { locked = true })
command("XF86MonBrightnessDown", "Abaixar brilho", bin .. " brightness down", { locked = true })

for key, panel in pairs({ A = "audio", B = "bluetooth", D = "monitors", N = "network", P = "power" }) do
  command("SUPER + CTRL + " .. key, "Abrir controle " .. panel, bin .. " panel " .. panel)
end
