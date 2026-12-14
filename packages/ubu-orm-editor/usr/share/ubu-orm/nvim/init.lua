-- Ubu-Orm Neovim Defaults (synced with active ubu-orm theme)
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = true
vim.opt.clipboard = "unnamedplus"
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = "yes"

local ok, theme = pcall(dofile, vim.fn.expand("~/.config/ubu-orm/current/neovim.lua"))
if ok and theme and theme.appearance then
  vim.opt.background = theme.appearance
end
