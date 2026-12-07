-- One shared set of workspaces, 1-10: Super+N shows workspace N wherever it is, and a
-- new one opens on the focused monitor unless a workspace rule in monitors.lua pins it.
-- (Omarchy 4.5 gives every monitor its own 1-10; this replaces that module.)
--
-- The functions live on o.workspaces because the bar's workspace buttons run
-- `o.workspaces.focus(slot, monitor)` through `hyprctl dispatch`.

local paths = require("hypr.lib.paths")

local M = { slots = 10 }

-- monitor is accepted for the bar's calls and ignored: workspaces are global.
function M.focus(slot)
  return hl.dsp.focus({ workspace = tostring(slot) })
end

function M.move_window(slot, follow)
  return hl.dsp.window.move({ workspace = tostring(slot), follow = follow ~= false })
end

function M.move_to_monitor(direction)
  return hl.dsp.workspace.move({ monitor = direction })
end

-- Move the focused window onto the workspace the monitor in that direction shows.
-- Hyprland reports a move toward no monitor as an error on screen, hence the check.
function M.move_window_to_monitor(direction)
  local function move()
    local target = hl.get_monitor(direction)
    if target then
      hl.dispatch(hl.dsp.window.move({ monitor = target.name }))
    end
  end
  o.bind_expressions[move] = "o.workspaces.move_window_to_monitor(\"" .. direction .. "\")"
  return move
end

o.workspaces = M

-- The bar reads each monitor's block of per-monitor workspaces from this file. Without
-- it every bar lists workspaces 1-5 and any others up to 10.
os.remove(paths.state_home .. "/omarchy/monitor-workspaces")

for workspace = 1, 10 do
  local key = "code:" .. tostring(workspace + 9)
  o.bind("SUPER + " .. key, "Switch to workspace " .. workspace, M.focus(workspace))
  o.bind("SUPER + SHIFT + " .. key, "Move window to workspace " .. workspace, M.move_window(workspace))
  o.bind("SUPER + SHIFT + ALT + " .. key, "Move window silently to workspace " .. workspace, M.move_window(workspace, false))
end

o.bind("SUPER + TAB", "Next workspace", hl.dsp.focus({ workspace = "e+1" }))
o.bind("SUPER + SHIFT + TAB", "Previous workspace", hl.dsp.focus({ workspace = "e-1" }))
o.bind("SUPER + CTRL + TAB", "Former workspace", hl.dsp.focus({ workspace = "previous" }))
o.bind("SUPER + mouse_down", "Scroll active workspace forward", hl.dsp.focus({ workspace = "e+1" }))
o.bind("SUPER + mouse_up", "Scroll active workspace backward", hl.dsp.focus({ workspace = "e-1" }))

for key, direction in pairs({ LEFT = "l", RIGHT = "r", UP = "u", DOWN = "d" }) do
  local name = key:lower()
  o.bind("SUPER + SHIFT + ALT + " .. key, "Move workspace to " .. name .. " monitor", M.move_to_monitor(direction))
  o.bind("SUPER + SHIFT + CTRL + " .. key, "Move window to " .. name .. " monitor", M.move_window_to_monitor(direction))
end
