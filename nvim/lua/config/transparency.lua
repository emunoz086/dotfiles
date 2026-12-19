-- ============================================================
-- TRANSPARENT BACKGROUND TOGGLE
-- <leader>tt turns the editor background on/off so the terminal's
-- background (blur, wallpaper, etc.) shows through. Works with any theme.
--
-- The on/off state is saved per machine in Neovim's data folder
-- (not in this repo), so it's remembered across restarts.
--
-- In WezTerm the toggle also switches the terminal's own background
-- opacity: WezTerm reads the same state file (see wezterm/wezterm.lua).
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

-- Tell WezTerm the state changed by setting the NVIM_TRANSPARENT user
-- variable (escape sequence OSC 1337 SetUserVar). WezTerm then reloads its
-- config, which reads the state file saved above. Other terminals ignore this.
local function notify_terminal()
  if vim.env.TERM_PROGRAM ~= 'WezTerm' then return end
  local seq = string.format('\027]1337;SetUserVar=%s=%s\007', 'NVIM_TRANSPARENT', vim.base64.encode(M.enabled and '1' or '0'))
  if vim.api.nvim_ui_send then
    vim.api.nvim_ui_send(seq) -- Neovim 0.12+: writes straight to the terminal
  else
    io.stdout:write(seq)
  end
end

function M.toggle()
  M.enabled = not M.enabled
  save()
  notify_terminal()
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
