return {
  -- Configure conform.nvim for C/C++ formatting with 4 spaces default
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        c = { "clang_format" },
        cpp = { "clang_format" },
      },
      formatters = {
        clang_format = {
          prepend_args = function(self, ctx)
            local root = vim.fs.find(".clang-format", { upward = true, path = ctx.dirname })[1]
            if root then
              return {}
            else
              return { "--style={BasedOnStyle: LLVM, IndentWidth: 4, ColumnLimit: 120, ReflowComments: false}" }
            end
          end,
        },
      },
    },
  },

  -- Prevent clangd from falling back to 2-space LLVM formatting when .clang-format is absent
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        clangd = {
          cmd = {
            "clangd",
            "--background-index",
            "--clang-tidy",
            "--header-insertion=iwyu",
            "--completion-style=detailed",
            "--function-arg-placeholders",
            "--fallback-style=none",
          },
        },
      },
    },
  },
}
