-- ============================================================
-- Neovim config entry point (shared between Windows and Ubuntu)
--
-- Everything lives in lua/:
--   lua/config/   options, keymaps, plugin build hooks, transparency toggle
--   lua/plugins/  one file per plugin group
-- ============================================================

-- [[ Colorscheme ]]
-- Change this one line to switch themes. Installed options:
--   tokyonight-night  tokyonight-storm  tokyonight-moon  tokyonight-day
--   rose-pine         rose-pine-main    rose-pine-moon   rose-pine-dawn
--   catppuccin-mocha  catppuccin-macchiato  catppuccin-frappe  catppuccin-latte
--   kanagawa-wave     kanagawa-dragon   kanagawa-lotus
vim.g.theme = 'catppuccin-macchiato '

-- Core settings (leader key is set in here, so it must come before plugins)
require 'config.options'
require 'config.keymaps'
require 'config.pack'

-- Plugins (order matters: theme first so everything else picks up its colors)
require 'plugins.theme'
require 'plugins.ui'
require 'plugins.search'
require 'plugins.lsp'
require 'plugins.format'
require 'plugins.completion'
require 'plugins.treesitter'
require 'plugins.cursor'

-- vim: ts=2 sts=2 sw=2 et
