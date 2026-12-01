-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
--
-- Disable the concealing in some file formats
-- The default conceallevel is 3 in LazyVim
vim.api.nvim_create_autocmd({ "FileType" }, {
  pattern = { "json", "jsonc", "markdown" },
  callback = function()
    vim.wo.conceallevel = 0
  end,
})

-- PHP / Blade では `$` を単語の一部として扱う ($variable を一括で選択・補完できる)
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("php_iskeyword", { clear = true }),
  pattern = { "php", "blade" },
  callback = function()
    vim.opt_local.iskeyword:append("$")
  end,
})
