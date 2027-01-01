# Neovim with LazyVim (https://github.com/LazyVim/starter) and a few of its extras.
# Nixvim provides Neovim and lazy.nvim; plugins, parsers and tools come from
# nixpkgs, so nothing has to be downloaded or compiled on first start.
{ inputs, ... }:

{
  # Shared by all users instead of imported below, so that nixd finds its options.
  flake.modules.nixos.neovim = {
    home-manager.sharedModules = [ inputs.nixvim.homeModules.nixvim ];
    persist.home = [
      ".local/share/nvim"
      ".local/state/nvim"
    ];
  };

  flake.modules.homeManager.neovim =
    {
      config,
      lib,
      pkgs,
      ...
    }:

    let
      # Plugins of LazyVim and its extras, under the names lazy.nvim expects.
      plugins = pkgs.linkFarm "lazyvim-plugins" (
        with pkgs.vimPlugins;
        {
          "LazyVim" = LazyVim;
          "blink.cmp" = blink-cmp;
          "bufferline.nvim" = bufferline-nvim;
          "catppuccin" = catppuccin-nvim;
          "conform.nvim" = conform-nvim;
          "flash.nvim" = flash-nvim;
          "friendly-snippets" = friendly-snippets;
          "gitsigns.nvim" = gitsigns-nvim;
          "grug-far.nvim" = grug-far-nvim;
          "lazy.nvim" = lazy-nvim;
          "lazydev.nvim" = lazydev-nvim;
          "lualine.nvim" = lualine-nvim;
          "markdown-preview.nvim" = markdown-preview-nvim;
          "mini.ai" = mini-ai;
          "mini.icons" = mini-icons;
          "mini.pairs" = mini-pairs;
          "noice.nvim" = noice-nvim;
          "nui.nvim" = nui-nvim;
          "nvim-lint" = nvim-lint;
          "nvim-lspconfig" = nvim-lspconfig;
          "nvim-treesitter" = nvim-treesitter;
          "nvim-treesitter-textobjects" = nvim-treesitter-textobjects;
          "nvim-ts-autotag" = nvim-ts-autotag;
          "persistence.nvim" = persistence-nvim;
          "plenary.nvim" = plenary-nvim;
          "render-markdown.nvim" = render-markdown-nvim;
          "snacks.nvim" = snacks-nvim;
          "todo-comments.nvim" = todo-comments-nvim;
          "tokyonight.nvim" = tokyonight-nvim;
          "trouble.nvim" = trouble-nvim;
          "ts-comments.nvim" = ts-comments-nvim;
          "which-key.nvim" = which-key-nvim;
        }
      );

      # LazyVim's default parsers and those of the extras, plus the queries they
      # depend on.
      treesitter = pkgs.vimPlugins.nvim-treesitter.withPlugins (
        p: with p; [
          bash
          c
          diff
          git_config
          html
          javascript
          jsdoc
          json
          lua
          luadoc
          luap
          markdown
          markdown_inline
          nix
          printf
          python
          query
          regex
          toml
          tsx
          typescript
          vim
          vimdoc
          xml
          yaml
        ]
      );
      withDependencies =
        plugin: [ plugin ] ++ lib.concatMap withDependencies (plugin.dependencies or [ ]);
      parsers = pkgs.symlinkJoin {
        name = "lazyvim-treesitter-parsers";
        paths = lib.unique (lib.concatMap withDependencies treesitter.dependencies);
      };
    in
    {
      home.sessionVariables.EDITOR = "nvim";

      # Neovim recompiles a Lua file only if its size or date changes. Files from the Nix
      # store all have the same date, and a new store path in them has the same length, so
      # the old version would stay in use, with paths that may have been deleted.
      home.activation.clearNeovimLuaCache = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        run rm -rf ${lib.escapeShellArg "${config.xdg.cacheHome}/nvim/luac"}
      '';

      programs.nixvim = {
        enable = true;
        # Use the system's nixpkgs, so Neovim and the plugins match.
        nixpkgs.useGlobalPackages = true;

        # Mason's prebuilt binaries don't run on NixOS, so tools come from here.
        extraPackages = with pkgs; [
          bash-language-server
          fd
          gcc
          lazygit
          lua-language-server
          markdown-toc
          markdownlint-cli2
          marksman
          nixd
          nixfmt
          nodejs-slim # runs the server of markdown-preview.nvim
          ripgrep
          shellcheck
          shfmt
          statix
          stylua
          tree-sitter
        ];

        plugins.lazy = {
          enable = true;
          settings = {
            spec = [
              {
                __unkeyed-1 = "LazyVim/LazyVim";
                import = "lazyvim.plugins";
              }
              { import = "lazyvim.plugins.extras.lang.markdown"; }
              { import = "lazyvim.plugins.extras.lang.nix"; }
              { import = "lazyvim.plugins.extras.util.dot"; }
              # Your own specs: ~/.config/nvim/lua/plugins/
              { import = "plugins"; }
            ];
            # Use the plugins from nixpkgs. Anything else you add is downloaded.
            dev = {
              path = "${plugins}";
              patterns = [ "" ];
              fallback = true;
            };
            defaults = {
              lazy = false;
              version = false;
            };
            install.colorscheme = [
              "tokyonight"
              "habamax"
            ];
            # Plugins are updated with `nix flake update`.
            checker.enabled = false;
            rocks.enabled = false;
            performance.rtp.disabled_plugins = [
              "gzip"
              "tarPlugin"
              "tohtml"
              "tutor"
              "zipPlugin"
            ];
          };
        };

        extraFiles."lua/plugins/nix.lua".text = ''
          -- Adjustments needed on NixOS. Generated by modules/base/neovim.nix.
          -- The options come from the copy of this repository in the Nix store, so they
          -- work in any project and even while the repository doesn't evaluate.
          local function nixd_options(name)
            return { expr = '(import ${./_nixd-options.nix} (builtins.getFlake "path:${inputs.self}")).' .. name }
          end

          return {
            { "mason-org/mason.nvim", enabled = false },
            { "mason-org/mason-lspconfig.nvim", enabled = false },
            { "nvim-treesitter/nvim-treesitter", opts = { install_dir = "${parsers}" } },
            -- The build step downloads a server into the plugin, which is read-only here.
            -- Without it, the plugin runs its own with node, from extraPackages.
            { "iamcco/markdown-preview.nvim", build = false },
            -- nixd instead of LazyVim's nil: it also completes packages and options.
            {
              "neovim/nvim-lspconfig",
              opts = {
                servers = {
                  nil_ls = { enabled = false },
                  nixd = {
                    settings = {
                      nixd = {
                        options = {
                          nixos = nixd_options("nixos"),
                          homeManager = nixd_options("homeManager"),
                          dendritic = nixd_options("dendritic"),
                        },
                      },
                    },
                  },
                },
              },
            },
          }
        '';

        # Give the terminal Neovim's background color, so no border shows around it.
        extraFiles."lua/config/autocmds.lua".text = ''
          -- Generated by modules/base/neovim.nix.
          local group = vim.api.nvim_create_augroup("sync_term_bg", { clear = true })

          local function set_bg()
            local bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg
            if bg then
              io.write(string.format("\027]11;#%06x\027\\", bg))
            end
          end

          local function reset_bg()
            io.write("\027]111\027\\")
          end

          vim.api.nvim_create_autocmd({ "ColorScheme", "VimResume" }, {
            group = group,
            callback = set_bg,
          })

          vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
            group = group,
            callback = reset_bg,
          })

          vim.schedule(set_bg)
        '';
      };
    };
}
