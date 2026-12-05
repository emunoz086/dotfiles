local gh = require('config.util').gh
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
-- ============================================================
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
-- guess-indent, gitsigns, which-key, colorscheme, todo-comments, mini modules
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
do
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  --
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  -- This will download the default branch of the plugin, which will usually be `main` or `master`
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  --
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  --
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  -- automatically detecting and setting the indentation.
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  -- We first install it from https://github.com/NMAC427/guess-indent.nvim
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  vim.pack.add { gh 'NMAC427/guess-indent.nvim' }
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree

-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  --
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  -- Adds git related signs to the gutter, as well as utilities for managing changes
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  local gitsigns = require 'gitsigns'
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
    signs = {
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      change = { text = '~' }, ---@diagnostic disable-line: missing-fields
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      topdelete = { text = '‾' }, ---@diagnostic disable-line: missing-fields
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
    },
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
    on_attach = function(bufnr)
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      vim.keymap.set('n', ']c', function()
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
          vim.cmd.normal { ']c', bang = true }
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
          gitsigns.nav_hunk 'next'
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      end, { desc = 'Jump to next git [c]hange', buf = bufnr })
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      vim.keymap.set('n', '[c', function()
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
          vim.cmd.normal { '[c', bang = true }
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
          gitsigns.nav_hunk 'prev'
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      end, { desc = 'Jump to previous git [c]hange', buf = bufnr })
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      -- Visual mode actions
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      vim.keymap.set('v', '<leader>hr', function() gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' } end, { desc = 'git [r]eset hunk', buf = bufnr })
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      vim.keymap.set('n', '<leader>hs', gitsigns.stage_hunk, { desc = 'git [s]tage hunk', buf = bufnr })
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      vim.keymap.set('n', '<leader>hS', gitsigns.stage_buffer, { desc = 'git [S]tage buffer', buf = bufnr })
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      vim.keymap.set('n', '<leader>hp', gitsigns.preview_hunk, { desc = 'git [p]review hunk', buf = bufnr })
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      vim.keymap.set('n', '<leader>hb', function() gitsigns.blame_line { full = true } end, { desc = 'git [b]lame line', buf = bufnr })
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      vim.keymap.set('n', '<leader>hD', function() gitsigns.diffthis '~' end, { desc = 'git [D]iff against last commit', buf = bufnr })
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      vim.keymap.set('n', '<leader>hq', gitsigns.setqflist, { desc = 'git hunk [q]uickfix list (all changes in this file)', buf = bufnr })
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      vim.keymap.set('n', '<leader>tb', gitsigns.toggle_current_line_blame, { desc = '[T]oggle git show [b]lame line', buf = bufnr })
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      -- Text object
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
    end,
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree

-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  vim.pack.add { gh 'folke/which-key.nvim' }
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
    -- Delay between pressing a key and opening which-key (milliseconds)
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
    icons = { mappings = vim.g.have_nerd_font },
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
    spec = {
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      { '<leader>t', group = '[T]oggle' },
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      { 'gr', group = 'LSP Actions', mode = { 'n' } },
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  }
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree

-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  vim.pack.add { gh 'folke/todo-comments.nvim' }
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree

-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  --  A collection of various small independent plugins/modules
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree

-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  if vim.g.have_nerd_font then
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
    -- Used for backwards compatibility with plugins that require `nvim-web-devicons` (e.g. telescope.nvim)
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  end
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  -- Better Around/Inside textobjects
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  -- Examples:
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  --  - yiiq - [Y]ank [I]nside [I]+1 [Q]uote
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  require('mini.ai').setup {
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
    mappings = {
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
      inside_next = 'ii',
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
    n_lines = 500,
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree

-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  --
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  -- - sd'   - [S]urround [D]elete [']quotes
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  require('mini.surround').setup()
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  -- Neotree Plugin
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  {
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
    version = vim.version.range('3')
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  -- dependencies
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  "https://github.com/MunifTanjim/nui.nvim",
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  "https://github.com/nvim-tree/nvim-web-devicons",
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree

-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree

-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  -- Simple and easy statusline.
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  --  and try some other statusline plugin
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  -- Set `use_icons` to true if you have a Nerd Font
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree

-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  -- default behavior. For example, here we set the section for
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  ---@diagnostic disable-next-line: duplicate-set-field
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree

-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
  --  Check out: https://github.com/nvim-mini/mini.nvim
-- guess-indent, gitsigns, which-key, todo-comments, mini modules, neo-tree
