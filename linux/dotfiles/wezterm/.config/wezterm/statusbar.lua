local wezterm = require("wezterm")

local M = {}

function M.apply(config)
  local scheme = wezterm.color.get_builtin_schemes()[config.color_scheme]
  local home = os.getenv("HOME")

  wezterm.on("update-status", function(window, pane)
    local status = {}

    local cwd_uri = pane:get_current_working_dir()
    if cwd_uri then
      local cwd = cwd_uri.file_path or tostring(cwd_uri)
      if home then
        cwd = cwd:gsub("^" .. home, "~")
      end

      table.insert(status, { Foreground = { Color = scheme.ansi[4] } })
      table.insert(status, { Text = cwd .. "   " })
    end

    -- Desktops and servers report no batteries; only laptops get this segment.
    for _, b in ipairs(wezterm.battery_info()) do
      table.insert(status, { Foreground = { Color = scheme.ansi[3] } })
      table.insert(status, { Text = string.format("%.0f%%   ", b.state_of_charge * 100) })
    end

    table.insert(status, { Foreground = { Color = scheme.ansi[5] } })
    table.insert(status, { Text = wezterm.strftime("%Y-%m-%d %H:%M") .. "  " })

    window:set_right_status(wezterm.format(status))
  end)
end

return M
