-- ============================================================
-- WezTerm config (shared between Windows and Ubuntu)
-- Linked to ~/.config/wezterm by the install scripts.
--
--   Colors       follow themes/current (set by themes/set-theme.ps1)
--   Transparency follows Neovim's <leader>tt toggle (see below)
--   Shell        PowerShell without the startup banner on Windows
--
-- WezTerm reloads this file automatically when you save it.
-- ============================================================
local wezterm = require 'wezterm'
local config = wezterm.config_builder()

local is_windows = wezterm.target_triple:find 'windows' ~= nil

local function file_exists(path)
  local f = io.open(path, 'r')
  if f then f:close() end
  return f ~= nil
end

local function read_first_line(path)
  local f = io.open(path, 'r')
  if not f then return nil end
  local line = f:read 'l'
  f:close()
  return line and line:match '^%s*(.-)%s*$'
end

-- [[ Shell ]]
-- WezTerm's default on Windows is cmd.exe, which prints the
-- "Microsoft Windows [Version ...]" banner. Use PowerShell with -NoLogo
-- instead (PowerShell 7 if it's installed, else Windows PowerShell).
if is_windows then
  local pwsh = 'C:\\Program Files\\PowerShell\\7\\pwsh.exe'
  if file_exists(pwsh) then
    config.default_prog = { pwsh, '-NoLogo' }
  else
    config.default_prog = { 'powershell.exe', '-NoLogo' }
  end
end

-- [[ Colors ]]
-- themes/current holds the theme name picked with themes/set-theme.ps1.
-- This file lives in <dotfiles>/wezterm/, so the repo root is one level up.
-- Watching themes/current means switching themes recolors open windows too.
local function find_theme_file()
  local candidates = {
    wezterm.config_dir .. '/../themes/current',
    wezterm.home_dir .. '/dotfiles/themes/current',
  }
  for _, path in ipairs(candidates) do
    if file_exists(path) then return path end
  end
end

-- themes/palettes.json name -> WezTerm built-in color scheme
local schemes = {
  ['tokyonight-night'] = 'Tokyo Night',
  ['tokyonight-storm'] = 'Tokyo Night Storm',
  ['tokyonight-moon'] = 'Tokyo Night Moon',
  ['rose-pine'] = 'rose-pine',
  ['rose-pine-moon'] = 'rose-pine-moon',
  ['catppuccin-mocha'] = 'Catppuccin Mocha',
  ['catppuccin-macchiato'] = 'Catppuccin Macchiato',
  ['kanagawa-wave'] = 'Kanagawa (Gogh)',
}

local theme_file = find_theme_file()
local theme = theme_file and read_first_line(theme_file) or 'tokyonight-night'
config.color_scheme = schemes[theme] or 'Tokyo Night'
if theme_file then wezterm.add_to_config_reload_watch_list(theme_file) end

-- [[ Transparency ]]
-- Neovim's <leader>tt saves its on/off state to a file in Neovim's data
-- folder and then sends WezTerm the NVIM_TRANSPARENT user variable. WezTerm
-- reloads this config, which reads that same file. So one toggle controls
-- the editor and the terminal, and the setting is remembered across restarts.
local nvim_state_file
if is_windows then
  nvim_state_file = os.getenv 'LOCALAPPDATA' .. '\\nvim-data\\transparent'
else
  local data = os.getenv 'XDG_DATA_HOME' or (wezterm.home_dir .. '/.local/share')
  nvim_state_file = data .. '/nvim/transparent'
end

-- How see-through the background is when transparency is on:
-- 0.0 = invisible background (text only), 1.0 = solid. Lower = more see-through.
local transparent_opacity = 0.85

local transparent = file_exists(nvim_state_file)
config.window_background_opacity = transparent and transparent_opacity or 1.0
if is_windows then
  -- No blur/tint behind the window, so other windows show through clearly.
  -- For a frosted look instead, use 'Acrylic' (blurs heavily) and close and
  -- reopen WezTerm: the backdrop is only applied when a window opens.
  config.win32_system_backdrop = 'Disable'
end

wezterm.on('user-var-changed', function(_, _, name, _)
  if name == 'NVIM_TRANSPARENT' then wezterm.reload_configuration() end
end)

-- [[ Font ]]
config.font = wezterm.font_with_fallback { 'JetBrainsMono Nerd Font', 'JetBrains Mono' }
config.font_size = 11

-- [[ Window ]]
-- No title bar (GlazeWM tiles the window anyway); edges stay resizable.
config.window_decorations = 'RESIZE'
config.window_padding = { left = 6, right = 6, top = 4, bottom = 0 }
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true
config.window_close_confirmation = 'NeverPrompt'
config.audible_bell = 'Disabled'

return config
