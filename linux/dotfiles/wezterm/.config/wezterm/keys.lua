local wezterm = require("wezterm")
local act = wezterm.action

local M = {}

local is_macos = wezterm.target_triple:find("apple") ~= nil

-- WezTerm maps CMD, WIN and SUPER to the same modifier bit, so SUPER is
-- Command on macOS and the Windows key on Linux. That keeps pane and tab
-- management identical across platforms and clear of plain CTRL, which on
-- Linux belongs to the shell and to TUI programs; font sizing takes CTRL
-- there instead, per the usual Linux terminal convention.
--
-- GNOME leaves SUPER+{-, |, w, ,} unbound, so these do not collide with the
-- desktop. NAV deliberately stays on CTRL|ALT: SUPER|ALT would clash with
-- GNOME's workspace switching and with magnifier on <Alt><Super>8.
local PANE = "SUPER"
local PANE_SHIFT = "SUPER|SHIFT"
local FONT = is_macos and "CMD|SHIFT" or "CTRL"
local FONT_INCREASE = is_macos and "+" or "="
local NAV = is_macos and "CMD|ALT" or "CTRL|ALT"

function M.apply(config)
  config.keys = {
    {
      key = FONT_INCREASE,
      mods = FONT,
      action = act.IncreaseFontSize,
    },
    {
      key = "-",
      mods = FONT,
      action = act.DecreaseFontSize,
    },
    {
      key = "0",
      mods = FONT,
      action = act.ResetFontSize,
    },
    {
      key = "-",
      mods = PANE,
      action = act.SplitPane {
        direction = "Down",
        size = { Percent = 50 },
      },
    },
    {
      key = "|",
      mods = PANE_SHIFT,
      action = act.SplitPane {
        direction = "Right",
      },
    },
    {
      key = "w",
      mods = PANE,
      action = act.CloseCurrentPane { confirm = true },
    },

    -- Pane navigation
    {
      key = "h",
      mods = NAV,
      action = act.ActivatePaneDirection("Left"),
    },
    {
      key = "j",
      mods = NAV,
      action = act.ActivatePaneDirection("Down"),
    },
    {
      key = "k",
      mods = NAV,
      action = act.ActivatePaneDirection("Up"),
    },
    {
      key = "l",
      mods = NAV,
      action = act.ActivatePaneDirection("Right"),
    },
  }

  -- Reorder the current tab.
  for i = 1, 8 do
    table.insert(config.keys, {
      key = tostring(i),
      mods = NAV,
      action = act.MoveTab(i - 1),
    })
  end

  -- Switch tabs on plain CTRL, which is easier to reach than a two-key
  -- modifier. CTRL plus a digit is otherwise unused by the shell, but it does
  -- claim the legacy control-code aliases: notably CTRL-6, which nvim reads as
  -- C-^ (alternate file), plus CTRL-3 (ESC) and CTRL-8 (DEL).
  for i = 1, 9 do
    -- 9 jumps to the last tab regardless of count, as in browsers.
    local action = i == 9 and act.ActivateTab(-1) or act.ActivateTab(i - 1)
    table.insert(config.keys, {
      key = tostring(i),
      mods = "CTRL",
      action = action,
    })
  end

  -- Rename tab. "," and "<" share a physical key, so some layouts report the
  -- shifted form; bind both so the shortcut fires either way.
  local rename_tab = act.PromptInputLine {
    description = "Rename tab",
    action = wezterm.action_callback(function(window, pane, line)
      if line then
        window:active_tab():set_title(line)
      end
    end),
  }

  for _, key in ipairs({ ",", "<" }) do
    table.insert(config.keys, {
      key = key,
      mods = PANE,
      action = rename_tab,
    })
  end
end

return M
