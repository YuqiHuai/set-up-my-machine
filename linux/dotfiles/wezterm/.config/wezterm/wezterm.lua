local wezterm = require("wezterm")
local config = wezterm.config_builder()

require("appearance").apply(config)
require("fonts").apply(config)
require("statusbar").apply(config)
require("keys").apply(config)
require("shell").apply(config)
require("multiplexer").apply(config)

return config
