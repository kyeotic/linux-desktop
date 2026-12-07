-- Input (from Omarchy's default/hypr/input.lua, with the user's own settings folded in).
-- https://wiki.hypr.land/Configuring/Basics/Variables/#input

hl.config({
  input = {
    kb_layout = "us",
    kb_variant = "",
    kb_model = "",
    -- Caps Lock is Caps Lock, and Shift + Caps Lock is the compose key. Stock XKB has no
    -- such option; it's defined in /etc/xkb (system/etc/xkb in this repo).
    kb_options = "omarchy:shift_caps_compose",
    kb_rules = "",
    -- Focus follows the mouse: hovering a window focuses it, no click needed. The user
    -- wants this kept. workspace-modes.lua turns it off (click to focus) on floating
    -- workspaces only, where overlapping windows would steal focus; that's wanted too.
    follow_mouse = 1,

    -- Lower mouse sensitivity (range -1.0 to 1.0, default 0), no acceleration.
    sensitivity = -0.08,
    accel_profile = "flat",

    repeat_rate = 40,
    repeat_delay = 250,
    numlock_by_default = true,

    touchpad = {
      natural_scroll = false,
      clickfinger_behavior = true,
      scroll_factor = 0.4,
    },
  },

  misc = {
    key_press_enables_dpms = true,
    mouse_move_enables_dpms = true,
  },
})

-- Scroll nicely in the terminal. TUIs launched under their own app-id
-- (org.omarchy.btop, TUI.float, ...) no longer carry the terminal's class, but their
-- initial title is still the terminal's name, so they are matched by that to scroll at
-- the same rate.
local function terminal_scroll(class, title, factor)
  o.window(class, { scroll_touchpad = factor })
  o.window({ class = "(org\\.omarchy\\..*|TUI\\..*)", initial_title = title }, { scroll_touchpad = factor })
end

terminal_scroll("(Alacritty|kitty)", "(Alacritty|kitty)", 1.5)
-- foot only applies its scrollback multiplier to wheel clicks, not precise touchpad scrolling.
terminal_scroll("foot", "foot", 2.0)
terminal_scroll("com.mitchellh.ghostty", "Ghostty", 0.2)
