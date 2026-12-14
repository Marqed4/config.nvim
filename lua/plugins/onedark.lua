return {
  "navarasu/onedark.nvim",
  priority = 1000, -- Ensure it loads before other plugins
  config = function()
    require("onedark").setup({
      style = "warmer", -- Options: 'dark', 'darker', 'cool', 'deep', 'warm', 'warmer', 'light'
      highlights = {
        Normal = { bg = "#1E2127" },
        EndOfBuffer = { bg = "#1E2127" },
        SignColumn = { bg = "#1E2127" },
        Comment = { fg = "#DD54FF" },
        ["@comment"] = { fg = "#DD54FF" },
        ["@lsp.type.comment"] = { fg = "#DD54FF" },
      }
    })
    require("onedark").load()
  end,
}

