hl.monitor({ output = "DP-3", mode = "1920x1080@180", position = "0x0", scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "1920x0", scale = 1 })
hl.workspace_rule({ workspace = "1", monitor = "DP-3", default = true })
hl.workspace_rule({ workspace = "11", monitor = "HDMI-A-1", default = true })

return { ["DP-3"] = 0, ["HDMI-A-1"] = 1 }
