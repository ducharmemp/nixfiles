{ inputs, ... }:
{
  flake.homeModules.nvim-straps =
    { config, lib, ... }:
    {
      imports = [ inputs.agenix.homeManagerModules.default ];

      age.identityPaths = [ "${config.home.homeDirectory}/.ssh/id_ed25519" ];

      programs.nixvim = {
        imports = [ inputs.straps-suite.nixvimModules.default ];
        plugins.straps-suite = {
          enable = true;
          settings.browser = { headless = false; timeout = 10000; };
          settings.core = {
            model = "claude-opus-5-5";
          } // lib.optionalAttrs (config.age.secrets ? llamacpp-url) {
            llamacpp_base_url = lib.generators.mkLuaInline ''vim.trim(table.concat(vim.fn.readfile(vim.fn.expandcmd(${builtins.toJSON config.age.secrets.llamacpp-url.path})), "\n"))'';
          };
        };

        plugins.mini-statusline.settings.content.active.__raw = ''
          function()
            local ms = MiniStatusline
            local mode, mode_hl = ms.section_mode({ trunc_width = 120 })
            local git = ms.section_git({ trunc_width = 40 })
            local diff = ms.section_diff({ trunc_width = 75 })
            local diagnostics = ms.section_diagnostics({ trunc_width = 75 })
            local lsp = ms.section_lsp({ trunc_width = 75 })
            local filename = ms.section_filename({ trunc_width = 140 })
            local fileinfo = ms.section_fileinfo({ trunc_width = 120 })
            local location = ms.section_location({ trunc_width = 75 })
            local search = ms.section_searchcount({ trunc_width = 75 })
            local ok, attention = pcall(require, "straps_suite.attention")
            local ui_ok, straps_ui = pcall(require, "straps.ui")
            return ms.combine_groups({
              { hl = mode_hl, strings = { mode } },
              { hl = "MiniStatuslineDevinfo", strings = { git, diff, diagnostics, lsp } },
              "%<",
              { hl = "MiniStatuslineFilename", strings = { filename } },
              "%=",
              { hl = "MiniStatuslineFilename", strings = { ui_ok and straps_ui.ratchet_status() or "" } },
              { hl = "DiagnosticWarn", strings = { ok and attention.status() or "" } },
              { hl = "MiniStatuslineFileinfo", strings = { fileinfo } },
              { hl = mode_hl, strings = { search, location } },
            })
          end
        '';
      };
    };
}
