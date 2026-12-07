-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

local omarchy_gdk_scale = 2
local omarchy_monitor_scale = "auto"

hl.env("GDK_SCALE", tostring(omarchy_gdk_scale))
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = omarchy_monitor_scale })

-- Main monitor (ASUS PG27UCDM), on the left. 3840x2160 @ 1.5 scale = 2560x1440 logical.
-- "preferred" picks 60Hz; pin 240Hz. vrr = 2: adaptive sync for fullscreen only (avoids OLED desktop flicker).
-- HDR always on (cm = "hdr", 10-bit). SDR apps are mapped into HDR: sdr_max_luminance is the SDR
-- white level in nits (default 80 is too dim for this OLED); tune it / sdrbrightness if SDR looks off.
hl.monitor({
  output = "DP-3",
  mode = "3840x2160@240",
  position = "0x0",
  scale = 1.5,
  vrr = 2,
  bitdepth = 10,
  cm = "hdr",
  sdr_max_luminance = 250,
})

-- Portrait secondary (LG UltraFine), to the right of the main monitor.
-- transform: 1 = 90°, 3 = 270° (swap if the image is upside down).
hl.monitor({ output = "DP-2", mode = "preferred", position = "2560x0", scale = 1.5, transform = 1 })

-- Workspaces 1-3 on the main monitor, 4-5 on the portrait secondary.
hl.workspace_rule({ workspace = "1", monitor = "DP-3", default = true })
hl.workspace_rule({ workspace = "2", monitor = "DP-3" })
hl.workspace_rule({ workspace = "3", monitor = "DP-3" })
hl.workspace_rule({ workspace = "4", monitor = "DP-2", default = true })
hl.workspace_rule({ workspace = "5", monitor = "DP-2" })
