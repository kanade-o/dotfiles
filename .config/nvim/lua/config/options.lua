-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- PHP の LSP は phpactor ではなく intelephense を使う (Laravel 向け)
vim.g.lazyvim_php_lsp = "intelephense"
