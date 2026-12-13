-- Debugger setup on top of LazyVim's extras (dap.core, lang.python, lang.clangd, lang.java, lang.typescript)
-- Windows note: Mason installs debuggers as .cmd files, and nvim-dap cannot start a .cmd file,
-- so every adapter below points at the real .exe or at node instead.
local mason = vim.fn.stdpath("data") .. "/mason/packages"

return {
  -- Python: start debugpy with its own venv python instead of the debugpy-adapter.cmd file
  {
    "mfussenegger/nvim-dap-python",
    config = function()
      require("dap-python").setup(mason .. "/debugpy/venv/Scripts/python.exe")
    end,
  },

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
