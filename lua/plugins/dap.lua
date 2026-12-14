-- Debugger setup on top of LazyVim's extras (dap.core, lang.python, lang.clangd, lang.java, lang.typescript)
-- Windows note: Mason installs debuggers as .cmd files, and nvim-dap cannot start a .cmd file,
-- so every adapter below points at the real .exe or at node instead.
local mason = vim.fn.stdpath("data") .. "/mason/packages"

-- Neovim splits the height evenly when the second panel row opens, so set the sizes afterwards.
-- Shrinking the bottom row hands its spare lines to the row above, which then gives them to the code.
local function fix_panel_sizes()
  local wins = {}
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(w)
    wins[vim.bo[buf].filetype] = w
  end
  local scopes, console = wins.dapui_scopes, wins.dapui_console
  if not (scopes and console) then
    return
  end
  vim.api.nvim_win_set_height(scopes, 12)
  local above = vim.api.nvim_win_call(console, function()
    return vim.fn.win_getid(vim.fn.winnr("k"))
  end)
  if above ~= console then
    local spare = vim.api.nvim_win_get_height(console) - 10
    vim.api.nvim_win_set_height(above, vim.api.nvim_win_get_height(above) + spare)
  end
end

return {
  -- C and C++: point clangd at the MSYS2 g++ so it finds the standard headers
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      local clangd = opts.servers and opts.servers.clangd
      if clangd and clangd.cmd then
        table.insert(clangd.cmd, "--query-driver=C:/msys64/ucrt64/bin/*")
      end
    end,
  },

  -- Debug panels at the bottom: terminal/REPL above, variables/watches at the very bottom
  {
    "rcarriga/nvim-dap-ui",
    opts = {
      layouts = {
        {
          elements = {
            { id = "scopes", size = 0.70 },
            { id = "watches", size = 0.30 },
          },
          size = 12,
          position = "bottom",
        },
        {
          elements = {
            { id = "console", size = 0.65 },
            { id = "repl", size = 0.35 },
          },
          size = 10,
          position = "bottom",
        },
      },
    },
  },

  -- Python: replace LazyVim's setup("debugpy-adapter"), which is a .cmd file on Windows.
  -- Doing it here covers every way of starting a session (F5, <leader>dc, test debugging).
  {
    "mfussenegger/nvim-dap-python",
    config = function()
      require("dap-python").setup(mason .. "/debugpy/venv/Scripts/python.exe")
    end,
  },

  {
    "mfussenegger/nvim-dap",
    keys = {
      { "<F5>", function() require("dap").continue() end, desc = "Debug: start/continue" },
      { "<F9>", function() require("dap").toggle_breakpoint() end, desc = "Debug: toggle breakpoint" },
      { "<F10>", function() require("dap").step_over() end, desc = "Debug: step over" },
      { "<F8>", function() require("dap").step_into() end, desc = "Debug: step into" },
      { "<F12>", function() require("dap").step_out() end, desc = "Debug: step out" },
    },
    opts = function()
      local dap = require("dap")

      -- Runs after dap.core has opened the panels
      dap.listeners.after.event_initialized["fix_panel_sizes"] = function()
        vim.schedule(fix_panel_sizes)
      end

      -- C and C++ with codelldb (the .exe, not the .cmd)
      dap.adapters.codelldb = {
        type = "server",
        host = "127.0.0.1",
        port = "${port}",
        executable = {
          command = mason .. "/codelldb/extension/adapter/codelldb.exe",
          args = { "--port", "${port}" },
        },
      }

      -- C and C++ with gdb from MSYS2 (gdb 14+ speaks the debug protocol itself).
      -- Best match for programs built with g++.
      dap.adapters.gdb = {
        type = "executable",
        command = "C:/msys64/ucrt64/bin/gdb.exe",
        args = { "--interpreter=dap", "--eval-command", "set print pretty on" },
      }

      -- Ask for the program, defaulting to the current file's name with .exe
      local function pick_exe()
        local guess = vim.fn.expand("%:p:r") .. ".exe"
        return vim.fn.input("Executable: ", guess, "file")
      end

      for _, lang in ipairs({ "c", "cpp" }) do
        dap.configurations[lang] = dap.configurations[lang] or {}
        table.insert(dap.configurations[lang], 1, {
          name = "g++ program (gdb)",
          type = "gdb",
          request = "launch",
          program = pick_exe,
          cwd = "${workspaceFolder}",
          stopAtBeginningOfMainSubprogram = false,
        })
      end

      -- JavaScript, TypeScript and React: js-debug runs under node, so start it with node directly
      for _, t in ipairs({ "pwa-node", "pwa-chrome", "pwa-msedge" }) do
        dap.adapters[t] = {
          type = "server",
          host = "localhost",
          port = "${port}",
          executable = {
            command = "node",
            args = { mason .. "/js-debug-adapter/js-debug/src/dapDebugServer.js", "${port}" },
          },
        }
      end
      -- React (or any web page): opens Chrome on your dev server so breakpoints in .jsx/.tsx work.
      -- Start the dev server first (npm run dev / npm start), then press F5.
      local react = {
        type = "pwa-chrome",
        request = "launch",
        name = "React in Chrome",
        url = function()
          return vim.fn.input("Dev server URL: ", "http://localhost:5173")
        end,
        webRoot = "${workspaceFolder}",
        sourceMaps = true,
      }
      for _, ft in ipairs({ "javascript", "javascriptreact", "typescript", "typescriptreact" }) do
        dap.configurations[ft] = dap.configurations[ft] or {}
        table.insert(dap.configurations[ft], react)
      end

      -- LazyVim launches TypeScript with tsx or ts-node. With neither installed, let node run it
      -- (Node 22.18+ runs .ts files itself; enums and namespaces still need tsx: npm i -g tsx).
      for _, ft in ipairs({ "typescript", "typescriptreact" }) do
        for _, config in ipairs(dap.configurations[ft] or {}) do
          if config.runtimeExecutable == "ts-node" and vim.fn.executable("ts-node") == 0 then
            config.runtimeExecutable = "node"
          end
        end
      end

      -- Flask: runs "flask run" under the debugger. Flask must be installed in the project's python (.venv).
      dap.configurations.python = dap.configurations.python or {}
      table.insert(dap.configurations.python, {
        type = "python",
        request = "launch",
        name = "Flask app",
        module = "flask",
        args = { "run", "--no-debugger", "--no-reload" },
        jinja = true,
        cwd = "${workspaceFolder}",
      })
    end,
  },
}
