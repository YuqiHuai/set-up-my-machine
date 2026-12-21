local M = {}

function M.apply(config)
  config.color_scheme = "Apple Classic"

  config.window_background_opacity = 1.0

  config.hide_tab_bar_if_only_one_tab = true
  config.use_fancy_tab_bar = false

  config.window_padding = {
    left = 8,
    right = 8,
    top = 8,
    bottom = 8,
  }
end

return M
