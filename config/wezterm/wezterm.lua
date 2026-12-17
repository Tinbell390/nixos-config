-- WezTerm: white x #00ffd5, mirroring the Alacritty/foot palette
local wezterm = require 'wezterm'
local config = wezterm.config_builder()

config.font = wezterm.font 'Ubuntu Sans Mono'
config.font_size = 11.5
config.scrollback_lines = 10000
config.window_padding = { left = 8, right = 8, top = 8, bottom = 8 }
config.hide_tab_bar_if_only_one_tab = false
config.use_fancy_tab_bar = false
config.tab_max_width = 32
config.window_decorations = 'NONE'

config.colors = {
  foreground = '#0a1f1a',
  background = '#FFFFFF',
  cursor_bg = '#00ffd5',
  cursor_fg = '#FFFFFF',
  cursor_border = '#00ffd5',
  selection_fg = '#0a1f1a',
  selection_bg = '#99ffe6',
  ansi = {
    '#0a1f1a', '#C0392B', '#00806b', '#9A6B00',
    '#1D6FA5', '#8E44AD', '#0E7C86', '#e0fbf3',
  },
  brights = {
    '#3d5a52', '#D64545', '#00c9a7', '#B8860B',
    '#2E86C1', '#A569BD', '#17A2B8', '#FFFFFF',
  },
  tab_bar = {
    background = '#e0fbf3',
    active_tab = {
      bg_color = '#00ffd5',
      fg_color = '#00332B',
      intensity = 'Bold',
    },
    inactive_tab = {
      bg_color = '#e0fbf3',
      fg_color = '#3d5a52',
    },
    inactive_tab_hover = {
      bg_color = '#ccfff2',
      fg_color = '#00332b',
    },
    new_tab = {
      bg_color = '#e0fbf3',
      fg_color = '#00806b',
    },
    new_tab_hover = {
      bg_color = '#00ffd5',
      fg_color = '#00332B',
    },
  },
}

return config
