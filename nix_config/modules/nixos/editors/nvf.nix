{ ... }:
{
  flake.modules.nixos.nvf =
    { pkgs, lib, ... }:
    let
      # Define a Ruby environment with the ruby-lsp gem.
      # ruby_4_0 on purpose: nixpkgs `ruby` is still on the 3.4 series, and the
      # same version is used by the dev shells and the rails MCP server.
      rubyWithLsp = pkgs.ruby_4_0.withPackages (
        rbPkgs: with rbPkgs; [
          ruby-lsp
        ]
      );

      # Map Neovim filetypes to the language IDs used by LTeX+.
      ltexLanguageIds = {
        bib = "bibtex";
        context = "context";
        gitcommit = "gitcommit";
        html = "html";
        mail = "mail";
        markdown = "markdown";
        mdx = "mdx";
        org = "org";
        pandoc = "markdown";
        plaintex = "latex";
        quarto = "quarto";
        rmd = "rmd";
        rnoweb = "rsweave";
        rst = "restructuredtext";
        ruby = "ruby";
        tex = "latex";
        text = "plaintext";
        typst = "typst";
        xhtml = "html";
      };
    in
    {
      programs.nvf = {
        enable = true;
        defaultEditor = true;

        # your settings need to go into the settings attribute set
        # most settings are documented in the appendix
        settings = {
          vim = {
            viAlias = true;
            vimAlias = true;

            options = {
              expandtab = true;
              shiftwidth = 2;
              tabstop = 2;
            };

            theme = {
              enable = true;
              name = "catppuccin";
              style = "mocha";
              transparent = true;
            };

            lsp = {
              enable = true;
              formatOnSave = false;

              lspconfig.enable = true;
              trouble.enable = true;
              lspSignature.enable = true;
              lightbulb.enable = true;

              # New LSP configuration for Ruby LSP
              servers.ruby_lsp.cmd = lib.mkForce [ "${rubyWithLsp}/bin/ruby-lsp" ];

              servers.ltex-plus = {
                cmd = [ (lib.getExe' pkgs.ltex-ls-plus "ltex-ls-plus") ];
                filetypes = builtins.attrNames ltexLanguageIds;
                get_language_id = lib.generators.mkLuaInline ''
                  function(_, filetype)
                    return (${lib.generators.toLua { multiline = false; } ltexLanguageIds})[filetype]
                  end
                '';
                settings.ltex = {
                  enabled = lib.unique (builtins.attrValues ltexLanguageIds);
                  language = "en-US";
                  additionalRules.enablePickyRules = true;
                };
              };
            };

            languages = {
              nix.enable = true;
              yaml.enable = true;
              html.enable = true;
              tex.enable = true;
            };

            autocomplete.nvim-cmp = {
              enable = true;
              sources = lib.mkForce {
                nvim_lsp = null;
                path = null;
                buffer = null;
              };
              setupOpts = {
                experimental.ghost_text = true;
                matching = {
                  disallow_fuzzy_matching = false;
                  disallow_fullfuzzy_matching = false;
                  disallow_partial_fuzzy_matching = false;
                  disallow_prefix_unmatching = false;
                };
              };
            };
            snippets.luasnip.enable = false;

            luaConfigPre = ''
              vim.g['test#strategy'] = 'vimux'
            '';

            keymaps = [
              # oil
              {
                key = "-";
                mode = "n";
                action = "<CMD>Oil<CR>";
                desc = "Open parent directory";
              }
              # vim-test
              {
                key = "<leader>s";
                mode = "n";
                silent = true;
                noremap = true;
                action = ":TestNearest<CR>";
              }
              {
                key = "<leader>t";
                mode = "n";
                silent = true;
                noremap = true;
                action = ":TestFile<CR>";
              }
              # vimux
              {
                key = "<leader>sl";
                mode = "n";
                silent = true;
                noremap = true;
                action = ":call VimuxRunCommand(getline('.'))<CR>";
              }
              {
                key = "<leader>sl";
                mode = "v";
                silent = true;
                noremap = true;
                action = ":<C-u>call VimuxRunCommand(join(getline(\"'<\", \"'>\"), \"\\n\"))<CR>";
              }
              # telescope
              {
                key = "<leader><leader>";
                mode = "n";
                action = "require(\"telescope.builtin\").oldfiles";
                lua = true;
              }
            ];

            extraPlugins = with pkgs.vimPlugins; {
              vim-test = {
                package = vim-test;
              };

              vimux = {
                package = vimux;
              };
            };

            telescope = {
              enable = true;
              setupOpts.defaults.file_ignore_patterns = [
                "node_modules"
                "%.git/"
                "%.direnv"
                "dist/"
                "build/"
                "target/"
                "result/"
                "log/"
                "coverage/"
                "examples.txt"
                "%.bundle/"
                "public/packs-test"
                "public/packs"
                "public/assets"
                "app/assets/builds/"
              ];
            };

            utility = {
              oil-nvim.enable = true;
            };
          };
        };
      };
    };
}
