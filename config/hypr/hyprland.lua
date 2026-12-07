-- Hyprland config for the Linux desktop (linux-desktop repo, config/hypr; per-host files
-- come from hosts/<hostname>/config/hypr). Nothing here reads Omarchy's default/hypr.
-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Hyprland keeps one Lua state across reloads, so forget the modules a reload must run
-- again. omarchy.current.theme is the theme's generated state (gum colors).
local reload_prefixes = { "hypr", "omarchy.current.theme" }
local stale = {}
for module in pairs(package.loaded) do
  for _, prefix in ipairs(reload_prefixes) do
    if module == prefix or module:sub(1, #prefix + 1) == prefix .. "." then
      table.insert(stale, module)
      break
    end
  end
end
for _, module in ipairs(stale) do
  package.loaded[module] = nil
end

-- Modules: generated state from ~/.local/state, config from ~/.config (hypr.* is this
-- directory).
local home = os.getenv("HOME")
local search = home .. "/.local/state/?.lua;" .. home .. "/.config/?.lua;"
if package.path:sub(1, #search) ~= search then
  package.path = search .. package.path
end

require("hypr.lib.helpers")

require("hypr.session")
require("hypr.envs")
require("hypr.looknfeel")
require("hypr.input")
require("hypr.windows")
require("hypr.pop")
require("hypr.screensaver")
require("hypr.workspaces")
require("hypr.bindings")

-- This machine's monitors and startup apps (hosts/<hostname>/config/hypr).
o.require_optional("hypr.monitors")
o.require_optional("hypr.autostart")

-- Flags toggled at runtime, input devices turned off, and saved workspace layouts.
require("hypr.toggles")

-- Hyprdrive (overview + dock), only on machines where it's installed (see omarchy.md).
-- Its installer skips appending its own require because this line already contains one.
if package.searchpath("hypr.hyprdrive", package.path) then
  require("hypr.hyprdrive")
end
