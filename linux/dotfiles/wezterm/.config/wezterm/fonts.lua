local wezterm = require("wezterm")

local M = {}

function M.apply(config)
  config.font = wezterm.font_with_fallback({
    "JetBrainsMono Nerd Font",
    "Symbols Nerd Font Mono",
    "Noto Color Emoji",
    -- Last-resort coverage for plain Unicode symbol blocks (e.g. Miscellaneous
    -- Technical, U+23xx) that Nerd Font patching does not touch.
    "Unifont",
  })

  config.font_size = 12
  config.line_height = 1.1
end

return M
