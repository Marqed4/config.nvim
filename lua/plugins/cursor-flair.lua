return {
  dir = "C:/Projects/cursor-flair",
  dependencies = { "sphamba/smear-cursor.nvim" },
  event = "VeryLazy",
  -- Loaded from a local folder, so skip it on machines that do not have it
  cond = vim.g.neovide == nil and vim.fn.isdirectory("C:/Projects/cursor-flair") == 1,
  opts = {
    -- Your typing speed in words per minute. Take a test at
    -- https://www.typingtest.com/ or any test using the standard formula:
    -- WPM = (characters typed / 5) / minutes
    wpm = 40,
    -- Speed at which sparks start. Leave out for 65% of wpm.
    -- spark_wpm = 30,
  },
}
