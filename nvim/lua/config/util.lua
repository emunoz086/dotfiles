local M = {}

--- Most plugins live on GitHub, so this saves repeating the URL prefix.
---@param repo string e.g. 'folke/tokyonight.nvim'
---@return string
function M.gh(repo) return 'https://github.com/' .. repo end

return M
