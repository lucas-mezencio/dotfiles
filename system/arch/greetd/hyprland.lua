hl.config({
  input = { kb_layout = os.getenv("DOTFILES_GREETER_LAYOUT") or "us" },
  animations = { enabled = false },
  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    disable_watchdog_warning = true,
    force_default_wallpaper = 0,
    background_color = "rgb(1a1b26)",
  },
  ecosystem = { no_update_news = true, no_donation_nag = true },
})

hl.on("hyprland.start", function()
  hl.exec_cmd("quickshell --path /usr/local/share/dotfiles-greeter/shell.qml; hyprctl dispatch 'hl.dsp.exit()'")
end)
