-- Session environment (from Omarchy's default/hypr/envs.lua and nvidia.lua).
local paths = require("hypr.lib.paths")

-- Gum styling for the omarchy-* scripts' prompts, from the current theme.
o.require_optional("omarchy.current.theme.gum_env")

-- Cursor size.
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Force all apps to use Wayland.
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("OZONE_PLATFORM", "wayland")
hl.env("XDG_SESSION_TYPE", "wayland")

-- Allow better support for screen sharing (Google Meet, Discord, etc).
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- Use XCompose file.
hl.env("XCOMPOSEFILE", paths.home .. "/.XCompose")

-- Omarchy's scripts, which the bindings and the shell call by name, until they move
-- into this repo (CachyOS migration 4b). hyprctl setenv doesn't reach keybind
-- dispatcher env; use hl.env.
hl.env("OMARCHY_PATH", paths.omarchy_path)

local bin_dir = paths.omarchy_path .. "/bin"
local kept = {}
for entry in (os.getenv("PATH") or "/usr/local/bin:/usr/bin"):gmatch("[^:]+") do
  if entry ~= bin_dir then table.insert(kept, entry) end
end
table.insert(kept, 1, bin_dir)
hl.env("PATH", table.concat(kept, ":"))

-- NVIDIA. Reads the PCI IDs from sysfs rather than lspci, which wakes a
-- runtime-suspended GPU. GSP firmware runs on Turing (device 0x1e00) and newer.
local function read(path)
  local file = io.open(path, "r")
  if not file then return nil end
  local value = file:read("*l")
  file:close()
  return value
end

local nvidia_gpu, nvidia_gsp, nvidia_boot, other_boot = false, false, false, false
local devices = io.popen("ls -1 /sys/bus/pci/devices 2>/dev/null")
if devices then
  for device in devices:lines() do
    local dir = "/sys/bus/pci/devices/" .. device
    local class = read(dir .. "/class") or ""
    if class:match("^0x03") then
      local boot_vga = read(dir .. "/boot_vga") == "1"
      if read(dir .. "/vendor") == "0x10de" then
        nvidia_gpu = true
        nvidia_boot = nvidia_boot or boot_vga
        nvidia_gsp = nvidia_gsp or (tonumber(read(dir .. "/device") or "0") or 0) >= 0x1e00
      else
        other_boot = other_boot or boot_vga
      end
    end
  end
  devices:close()
end

if nvidia_gpu then
  -- On hybrid laptops the display is wired to the iGPU, and forcing NVIDIA's
  -- VA-API/GLX drivers globally breaks Chromium-based browsers (black video).
  local nvidia_is_display = nvidia_boot or not other_boot
  if nvidia_gsp then
    hl.env("NVD_BACKEND", "direct")
    if nvidia_is_display then
      hl.env("LIBVA_DRIVER_NAME", "nvidia")
      hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
    end
  else
    hl.env("NVD_BACKEND", "egl")
    if nvidia_is_display then
      hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
    end
  end
end

-- MangoHud on every Vulkan app (feeds the bar gamestats widget); see MangoHud/MangoHud.conf
hl.env("MANGOHUD", "1")

-- Firefox inhibits idle during video through the desktop portal, which Hyprland routes to
-- the GTK backend, where it does nothing. Make it use a Wayland idle inhibitor instead,
-- which the idle service respects. Takes effect after restarting Firefox.
hl.env("MOZ_WAKE_LOCK_TYPE", "WaylandIdleInhibit")

hl.config({
  xwayland = {
    force_zero_scaling = true,
  },

  ecosystem = {
    no_update_news = true,
    no_donation_nag = true,
  },
})
