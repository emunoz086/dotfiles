-- ============================================================
-- SMEAR CURSOR
-- The cursor stretches into a trail as it jumps around.
-- Runs in any terminal (Windows Terminal, WezTerm, Kitty, GNOME Terminal...).
-- Options: https://github.com/sphamba/smear-cursor.nvim#configuration
-- ============================================================
local gh = require('config.util').gh

vim.pack.add { gh 'sphamba/smear-cursor.nvim' }

require('smear_cursor').setup {
  -- Smear when switching buffers/windows and when jumping to the command line
  smear_between_buffers = true,
  smear_between_neighbor_lines = true,
  smear_to_cmd = true,
  -- Also smear the thin insert-mode bar cursor
  smear_insert_mode = true,
  -- Draws smoother shapes; set to false if you see odd block characters
  legacy_computing_symbols_support = false,
  -- Used when the background is transparent (<leader>tt), since there is
  -- then no background color for the plugin to blend against
  transparent_bg_fallback_color = '#303030',
}

-- Toggle it if it ever gets in the way
vim.keymap.set('n', '<leader>tc', '<cmd>SmearCursorToggle<CR>', { desc = '[T]oggle smear [C]ursor' })
