-- Laravel / Blade 向けの設定
-- 参考: https://github.com/kauffinger/lazyvim
-- 既存構成 (nvim-treesitter main / blink.cmp / nvim-lint) に合わせて移植している。
return {
  -- Blade のパーサを追加 (php / html などは LazyVim の extra が入れる)
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "blade", "php_only" } },
  },

  -- Blade のコメント文字列
  {
    "folke/ts-comments.nvim",
    opts = {
      lang = {
        blade = "{{-- %s --}}",
      },
    },
  },

  -- Laravel 開発で使うツール一式
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "intelephense",
        "blade-formatter",
        "pint",
        "phpstan",
        "rustywind",
        "php-debug-adapter",
      },
    },
  },

  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- Blade ファイルでも intelephense を効かせる
        intelephense = {
          filetypes = { "php", "blade" },
        },
        -- Blade / PHP の class 指定を Tailwind LSP に認識させる
        tailwindcss = {
          filetypes_include = { "blade", "php" },
          settings = {
            tailwindCSS = {
              includeLanguages = {
                blade = "html",
              },
              experimental = {
                classRegex = {
                  -- @class([...]) / Blade コンポーネント属性
                  "@?class\\(([^]*)\\)",
                  "'([^']*)'",
                },
              },
            },
          },
        },
      },
    },
  },

  -- フォーマッタ: Laravel プロジェクトなら pint、それ以外は php-cs-fixer
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      opts.formatters_by_ft.php = function(bufnr)
        local name = vim.api.nvim_buf_get_name(bufnr)
        local path = name ~= "" and name or vim.fn.getcwd()
        local marker = vim.fs.find({ "pint.json", "artisan", "composer.json" }, { path = path, upward = true })[1]
        if marker then
          local root = vim.fs.dirname(marker)
          if
            vim.fn.filereadable(root .. "/pint.json") == 1
            or vim.fn.filereadable(root .. "/artisan") == 1
            or vim.fn.executable(root .. "/vendor/bin/pint") == 1
          then
            return { "pint" }
          end
        end
        return { "php_cs_fixer" }
      end
      opts.formatters_by_ft.blade = { "blade-formatter", "rustywind" }

      opts.formatters = opts.formatters or {}
      -- vendor/bin/pint が無ければ mason 版にフォールバック
      opts.formatters.pint = {
        command = require("conform.util").find_executable({
          "vendor/bin/pint",
          vim.fn.stdpath("data") .. "/mason/bin/pint",
        }, "pint"),
      }
      -- pint が使えない素の PHP プロジェクト向け
      opts.formatters.php_cs_fixer = {
        args = {
          "fix",
          "--quiet",
          '--rules={"@PSR12":true,"no_extra_blank_lines":true,"braces_position":{"functions_opening_brace":"same_line","classes_opening_brace":"same_line"}}',
          "--using-cache=no",
          "$FILENAME",
        },
      }
      -- Blade の整形は少し時間がかかるので余裕をもたせる
      opts.default_format_opts = vim.tbl_extend("force", opts.default_format_opts or {}, {
        timeout_ms = 3000,
      })
    end,
  },

  -- Linter: LazyVim php extra の phpcs を外し、phpstan (Larastan) を使う
  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      opts.linters_by_ft = opts.linters_by_ft or {}
      opts.linters_by_ft.php = { "phpstan" }

      opts.linters = opts.linters or {}
      opts.linters.phpstan = {
        -- phpstan.neon が無いプロジェクトでは走らせない
        condition = function(ctx)
          return vim.fs.find({ "phpstan.neon", "phpstan.neon.dist" }, { path = ctx.filename, upward = true })[1]
        end,
        args = { "analyze", "--error-format=json", "--no-progress", "--memory-limit=2G", "--" },
      }
    end,
  },

  -- XDebug (Laravel Sail 対応、LazyVim の dap.core extra を有効化した場合のみ)
  {
    "mfussenegger/nvim-dap",
    optional = true,
    opts = function()
      local dap = require("dap")
      dap.configurations.php = {
        {
          type = "php",
          request = "launch",
          name = "Listen for XDebug",
          port = 9003,
        },
        {
          type = "php",
          request = "launch",
          name = "Listen for XDebug (Sail)",
          port = 9003,
          pathMappings = {
            ["/var/www/html"] = "${workspaceFolder}",
          },
        },
      }
    end,
  },
}
