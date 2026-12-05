-- ============================================================
-- COLORSCHEMES
-- Pick the active one with `vim.g.theme` at the top of init.lua.
-- ============================================================
local gh = require('config.util').gh

-- `name` is set for repos whose folder would otherwise be called "neovim"/"nvim"
vim.pack.add {
  gh 'folke/tokyonight.nvim',
  { src = gh 'rose-pine/neovim', name = 'rose-pine' },
  { src = gh 'catppuccin/nvim', name = 'catppuccin' },
  gh 'rebelot/kanagawa.nvim',
}

---@diagnostic disable-next-line: missing-fields
require('tokyonight').setup {
  styles = {
    comments = { italic = false }, -- Disable italics in comments
  },
}
require('rose-pine').setup {}
require('catppuccin').setup {}
require('kanagawa').setup {}

-- Transparency toggle must be wired up before the colorscheme loads,
-- so its ColorScheme autocmd catches the first load too.
require('config.transparency').setup()

local fallback = 'tokyonight-night'
local ok = pcall(vim.cmd.colorscheme, vim.g.theme or fallback)
if not ok then
  vim.notify(('Colorscheme "%s" not found, using %s'):format(vim.g.theme, fallback), vim.log.levels.WARN)
  vim.cmd.colorscheme(fallback)
end
