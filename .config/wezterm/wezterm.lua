local wezterm = require 'wezterm'
local config = {}

config.font_size = 14.0

-- Colors
config.colors = {
  ansi = {
    '#333333',
    '#ff3333',
    '#00ee00',
    '#eeee00',
    '#33aaff',
    '#cc44ff',
    '#66dddd',
    '#666666',
  },
  brights = {
    '#ffffff',
    '#ff7777',
    '#88ff88',
    '#ffff99',
    '#77ccff',
    '#dd88ff',
    '#aaffff',
    '#999999',
  },
}

-- Background
config.window_background_opacity = 0.8
config.macos_window_background_blur = 10

-- Font
-- config.font = wezterm.font { family = 'FiraCode Nerd Font Mono', weight = 'Regular' }
-- config.font = wezterm.font { family = 'Iosevka Term SS04', weight = 'Regular' }
config.font = wezterm.font { family = 'IosevkaTerm Nerd Font', weight = 'Regular' }
config.warn_about_missing_glyphs = true

-- Tabs
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = true

config.keys = {
  {
    key = 'LeftArrow',
    mods = 'CMD',
    action = wezterm.action.SendKey {
      key = 'Home',
    },
  },
  {
    key = 'RightArrow',
    mods = 'CMD',
    action = wezterm.action.SendKey {
      key = 'End',
    },
  },
  {
    key = 'n',
    mods = 'SUPER',
    action = wezterm.action.SpawnCommandInNewWindow {
        cwd = wezterm.home_dir,
    },
  },
}

config.mouse_bindings = {
  {
    event = { Down = { streak = 1, button = "Middle" } },
    mods = "NONE",
    action = wezterm.action.Nop,
  },
}

-- config.enable_kitty_keyboard = true

-- -- For recording
-- config.font_size = 28.0
-- config.window_background_opacity = 1.0
-- config.window_padding = {
--   left = 360,
--   right = 360,
--   top = 240,
--   bottom = 240,
-- }

return config
