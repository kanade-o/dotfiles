-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- PHP の LSP は phpactor ではなく intelephense を使う (Laravel 向け)
vim.g.lazyvim_php_lsp = "intelephense"

-- macOSの外観に合わせて起動時にbackgroundを決める
local appearance = vim.fn.system({ "defaults", "read", "-g", "AppleInterfaceStyle" })
vim.o.background = appearance:match("Dark") and "dark" or "light"
