-- ============================================================
-- TRANSPARENT BACKGROUND TOGGLE
-- <leader>tt turns the editor background on/off so the terminal's
-- background (blur, wallpaper, etc.) shows through. Works with any theme.
--
-- The on/off state is saved per machine in Neovim's data folder
-- (not in this repo), so it's remembered across restarts.
-- ============================================================
local M = {}

local state_file = vim.fn.stdpath 'data' .. '/transparent'

-- Highlight groups whose background gets cleared.
-- Popup menus (completion) are left alone so they stay readable.
local groups = {
  'Normal', 'NormalNC', 'NormalFloat', 'FloatBorder', 'FloatTitle',
  'SignColumn', 'FoldColumn', 'LineNr', 'CursorLineNr', 'EndOfBuffer',
  'MsgArea', 'StatusLine', 'StatusLineNC', 'TabLine', 'TabLineFill', 'WinSeparator',
  'TelescopeNormal', 'TelescopeBorder', 'TelescopePromptNormal', 'TelescopePromptBorder',
  'TelescopeResultsNormal', 'TelescopeResultsBorder', 'TelescopePreviewNormal', 'TelescopePreviewBorder',
  'NeoTreeNormal', 'NeoTreeNormalNC', 'NeoTreeEndOfBuffer', 'NeoTreeWinSeparator',
  'WhichKeyNormal', 'WhichKeyBorder',
  'GitSignsAdd', 'GitSignsChange', 'GitSignsDelete',
  'DiagnosticSignError', 'DiagnosticSignWarn', 'DiagnosticSignInfo', 'DiagnosticSignHint',
  'MiniStatuslineFilename', 'MiniStatuslineInactive',
}

M.enabled = vim.uv.fs_stat(state_file) ~= nil

local function save()
  if M.enabled then
    local f = io.open(state_file, 'w')
    if f then f:close() end
  else
    os.remove(state_file)
  end
end

local function clear_backgrounds()
  for _, name in ipairs(groups) do
    local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
    if next(hl) ~= nil or name == 'Normal' then
      hl.bg = nil
      hl.ctermbg = nil
      vim.api.nvim_set_hl(0, name, hl)
    end
  end
end

function M.toggle()
  M.enabled = not M.enabled
  save()
  -- Reloading the theme restores its original backgrounds; the
  -- ColorScheme autocmd below then clears them again if enabled.
  if vim.g.colors_name then vim.cmd.colorscheme(vim.g.colors_name) end
  vim.notify('Transparent background ' .. (M.enabled and 'on' or 'off'))
end

function M.setup()
  vim.api.nvim_create_autocmd('ColorScheme', {
    group = vim.api.nvim_create_augroup('transparent-bg', { clear = true }),
    callback = function()
      if M.enabled then clear_backgrounds() end
    end,
  })
  vim.keymap.set('n', '<leader>tt', M.toggle, { desc = '[T]oggle [T]ransparent background' })
end

return M
