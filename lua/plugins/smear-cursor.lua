return {
  "sphamba/smear-cursor.nvim",
  event = "VeryLazy",
  cond = vim.g.neovide == nil,
  opts = {
    hide_target_hack = true,
    cursor_color = "#CC338B",
  },
  specs = {
    -- Disables mini.animate's cursor so the two animations don't conflict
    {
      "nvim-mini/mini.animate",
      opts = {
        cursor = { enable = false },
      },
    },
  },
}

