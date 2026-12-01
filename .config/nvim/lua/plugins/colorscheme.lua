return {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = function()
      return {
        transparent = true,
        -- lualine.themes.tokyonight は background ではなく style を見るので、
        -- ここで外観に合わせておかないとライト時に lualine だけ Moon 配色になる
        style = vim.o.background == "light" and "day" or "moon",
        light_style = "day",
        on_highlights = function(hl, colors)
          local is_dark = vim.o.background == "dark"
          hl.Comment = {
            -- Day 標準の comment(#848cb5) は背景とのコントラストが 2.5 と薄いので濃くする
            fg = is_dark and "#b8bccb" or "#5a6590",
            italic = true,
          }
          hl.CursorLine = {
            bg = colors.none,
          }
          -- 今いる行の番号は背景なし、オレンジの太字
          hl.CursorLineNr = {
            fg = colors.orange,
            bold = true,
          }
          if not is_dark then
            -- Day 標準の LineNr は薄すぎるので dark5 相当まで濃くする
            hl.LineNr = { fg = "#68709a" }
            -- カーソル下の単語ハイライトが濃いので、背景に水色を少し混ぜた程度に薄める
            for _, name in ipairs({ "LspReferenceText", "LspReferenceRead", "LspReferenceWrite" }) do
              hl[name] = { bg = "#d1d8e8" }
            end
          end
        end,
      }
    end,
  },
}
