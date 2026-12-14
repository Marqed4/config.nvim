return {
  {
    "andweeb/presence.nvim",
    event = "VeryLazy", -- Loads after startup so it doesn't slow down Neovim
    opts = {
      -- Optional: customize your settings here, or leave empty for defaults
      auto_update = true,
      neovim_image_text = "Birds of a feather should stick together.",
      main_image = "neovim",
    },
  },
}

