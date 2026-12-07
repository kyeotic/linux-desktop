-- Extra autostart processes.
-- Machine-local: this file is intentionally NOT in ~/dotfiles (not stowed).
-- o.launch_on_start("my-service")

-- Startup apps pinned to workspaces, launched as chains: each step pins its
-- class to a workspace, launches, and once that window opens it unpins and
-- starts the next step. Ordering matters because dwindle on the portrait
-- monitor stacks the second window underneath the first, and because the two
-- Firefox windows share a class but go to different workspaces.
--
-- Step fields:
--   class     exact window class to wait for
--   workspace workspace to place it on (silently)
--   command   full launch command
--   hold_ms   keep the rule for this long instead of dropping it on first open
--   title     only a window with this exact title completes the step; earlier
--             windows of the class (e.g. updater splashes) still get the rule
local step_timeout_ms = 60000

local function launch_chain(steps, i)
  i = i or 1
  local step = steps[i]
  if not step then return end

  local pattern = "^" .. step.class:gsub("%.", "\\.") .. "$"
  local rule = hl.window_rule({ match = { class = pattern }, workspace = step.workspace .. " silent" })

  local done = false
  local sub
  local function advance()
    if done then return end
    done = true
    sub:remove()
    if step.hold_ms then
      hl.timer(function() rule:set_enabled(false) end, { timeout = step.hold_ms, type = "oneshot" })
    else
      rule:set_enabled(false)
    end
    launch_chain(steps, i + 1)
  end

  sub = hl.on("window.open", function(window)
    if window and window.class == step.class and (not step.title or window.title == step.title) then
      advance()
    end
  end)
  -- Don't stall the chain if the app never shows a window.
  hl.timer(advance, { timeout = step_timeout_ms, type = "oneshot" })

  hl.exec_cmd(step.command)
end

hl.on("hyprland.start", function()
  launch_chain({
    { class = "steam", workspace = "2", command = o.launch("steam"), hold_ms = 120000 },
  })

  launch_chain({
    -- discord.desktop (dotfiles) forces XWayland so push-to-talk works. Its
    -- "Discord Updater" splash shares the class, so wait for the main window.
    { class = "discord", workspace = "4", command = o.launch("discord.desktop"), title = "Discord" },
    { class = "signal", workspace = "4", command = o.launch("signal-desktop") },
  })

  launch_chain({
    { class = "firefox", workspace = "1", command = o.launch("firefox") },
    { class = "org.mozilla.Thunderbird", workspace = "5", command = o.launch("thunderbird") },
    { class = "firefox", workspace = "5", command = o.launch("firefox --new-window") },
  })
end)

-- Make the main monitor the XWayland primary. Without it XWayland has no
-- primary and lists the portrait DP-2 first at 0,0, so Proton/Wine games read
-- its portrait size and render squished on DP-3. Retries until XWayland is up.
hl.on("hyprland.start", function()
  hl.exec_cmd("sh -c 'for i in $(seq 30); do xrandr --output DP-3 --primary 2>/dev/null && exit 0; sleep 1; done'")
end)
