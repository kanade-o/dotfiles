return {
  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    keys = {
      { "<Tab>", "<Cmd>BufferLineCycleNext<CR>", desc = "Next tab" },
      { "<S-Tab>", "<Cmd>BufferLineCyclePrev<CR>", desc = "Prev tab" },
    },
    opts = {
      options = {
        mode = "tabs, buffers",
        show_buffer_close_icons = false,
        show_close_icon = false,
      },
      -- 選択中バッファの目印を starship のアクセント色にする
      highlights = {
        indicator_selected = { fg = "#769ff0" },
        indicator_visible = { fg = "#769ff0" },
      },
    },
  },
  -- statusline
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = function(_, opts)
      -- tokyonight のテーマを元に、starship の配色に寄せる
      local theme = vim.deepcopy(require("lualine.themes.tokyonight"))
      local is_dark = vim.o.background == "dark"
      local accent, soft, navy, ink = "#769ff0", "#a3aed2", "#394260", "#1d2230"

      if not is_dark then
        -- Day ではモード表示の文字色が #b4b5b9 で背景に潰れるので白にする
        for _, mode in pairs(theme) do
          if mode.a then
            mode.a.fg = "#ffffff"
          end
        end
      end

      theme.normal.a = { bg = accent, fg = ink, gui = "bold" }
      theme.normal.b = is_dark and { bg = navy, fg = soft } or { bg = soft, fg = ink }

      opts.options = opts.options or {}
      opts.options.theme = theme
    end,
  },
}
