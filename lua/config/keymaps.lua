-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- https://rigomoran.com/move-lines-in-nvim/ (The Primeagein)
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- Terminal + run, all under <leader>r
-- Space r r : save and run the current Python file in a terminal split under your code
vim.keymap.set("n", "<leader>rr", function()
  vim.cmd("write")
  local file = vim.fn.shellescape(vim.fn.expand("%:p"))
  vim.cmd("botright 15split | terminal python " .. file)
end, { desc = "Run Python file" })

-- Space r t : open a PowerShell terminal split under your code
vim.keymap.set("n", "<leader>rt", function()
  vim.cmd("botright 15split | terminal powershell")
  vim.cmd("startinsert")
end, { desc = "Open terminal" })

-- Double Esc leaves terminal mode so you can use vim keys again
vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Leave terminal mode" })

-- Move between code and terminal windows with Ctrl-h/j/k/l
-- (works from terminal mode too). Also giving credit to ThePrimeagen.
vim.keymap.set("t", "<C-h>", [[<C-\><C-n><C-w>h]])
vim.keymap.set("t", "<C-j>", [[<C-\><C-n><C-w>j]])
vim.keymap.set("t", "<C-k>", [[<C-\><C-n><C-w>k]])
vim.keymap.set("t", "<C-l>", [[<C-\><C-n><C-w>l]])


