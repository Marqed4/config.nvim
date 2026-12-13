-- Java language server (jdtls) installed by hand in %LOCALAPPDATA%\jdtls, because Mason's
-- download link for it was dead (404) on 2026-12-12. To update: download a newer
-- jdt-language-server-*.tar.gz from https://download.eclipse.org/jdtls/milestones/
-- and unpack it over that folder.
local home = vim.env.LOCALAPPDATA .. "/jdtls"

return {
  {
    "mfussenegger/nvim-jdtls",
    opts = function(_, opts)
      local launcher = vim.fn.glob(home .. "/plugins/org.eclipse.equinox.launcher_*.jar", false, true)[1]
      if not launcher then
        return
      end
      -- Same java command the official jdtls wrapper script builds.
      -- LazyVim adds -configuration and -data per project after these.
      opts.cmd = {
        "java",
        "-Declipse.application=org.eclipse.jdt.ls.core.id1",
        "-Dosgi.bundles.defaultStartLevel=4",
        "-Declipse.product=org.eclipse.jdt.ls.core.product",
        "-Dosgi.checkConfiguration=true",
        "-Dosgi.sharedConfiguration.area=" .. home .. "/config_win",
        "-Dosgi.sharedConfiguration.area.readOnly=true",
        "-Dosgi.configuration.cascaded=true",
        "-Xms1G",
        "--add-modules=ALL-SYSTEM",
        "--add-opens", "java.base/java.util=ALL-UNNAMED",
        "--add-opens", "java.base/java.lang=ALL-UNNAMED",
        "-jar", launcher,
      }
    end,
  },
}
