# GUI applications: browser and notes
{
  pkgs,
  lib,
  inputs,
  ...
}: {
  imports = [inputs.zen-browser.homeModules.beta];
  programs = {
    zen-browser = {
      enable = true;
      profiles = {
        default = {
          settings = {
          };
        };
      };
    };

    obsidian = {
      enable = true;

      defaultSettings = {
        app = {
          alwaysUpdateLinks = true;
          spellcheck = true;
          vimMode = false;
          readableLineLength = true;
        };

        cssSnippets = [
          {
            name = "Line width";
            text = ''
              body {
                --file-line-width: 100ch;
              }
            '';
          }
        ];

        appearance = {
          showViewHeader = false;
        };

        corePlugins = [
          "backlink"
          "command-palette"
          "file-explorer"
          "global-search"
          "graph"
          "outline"
          "page-preview"
          "properties"
          "tag-pane"
          {
            name = "templates";
            settings = {
              folder = "Templates";
              dateFormat = "DD-MMM-YYY";
              timeFormat = "HH:mm";
            };
          }
          "word-count"
          "workspaces"
          "slides"
          "switcher"
          "slash-command"
          "sync"
        ];
        communityPlugins = with pkgs.obsidianPlugins; [
          vim-motions
          {
            pkg = obsidian-hider;
            settings = {
              hideStatus = false;
              hideTabs = true;
              hideScroll = false;
              hideSidebarButtons = true;
              hideTooltips = true;
              hideFileNavButtons = true;
              hideSearchSuggestions = true;
              hideSearchCounts = true;
              hideInstructions = true;
              hidePropertiesReading = true;
              hideVault = true;
            };
          }
        ];
      };

      vaults."Obsidian" = {
        enable = true;
        target = "Obsidian";
        settings = {
          appearance = {
            baseFontSize = 20;
          };
        };
      };
    };

    imv.enable = true;
    imv.settings = {
      options = {
        overlay = true;
        overlay_text = "[\${imv_current_index}/\${imv_file_count}] \${imv_current_file##*/}";
      };
    };
  };

  stylix.targets.zen-browser.profileNames = ["default"];

  # Zotero doesn't support a declarative extension install, so drop the
  # (hand-modified) zotero-vim-plus xpi straight into the active profile's
  # extensions dir, same way Zotero loads any manually-placed xpi.
  home.activation.installZoteroVimPlus = lib.hm.dag.entryAfter ["writeBoundary"] ''
    profilesIni="$HOME/.zotero/zotero/profiles.ini"
    if [ -f "$profilesIni" ]; then
      profilePath=$(${pkgs.gawk}/bin/awk -F= '/^Path=/{print $2; exit}' "$profilesIni")
      if [ -n "$profilePath" ]; then
        extDir="$HOME/.zotero/zotero/$profilePath/extensions"
        $DRY_RUN_CMD mkdir -p "$extDir"
        $DRY_RUN_CMD cp -f ${./files/zotero-vim-plus.xpi} "$extDir/zotero-vim-plus@zotero-vim.xpi"
      else
        echo "zotero-vim-plus: profiles.ini has no Path=, skipping install" >&2
      fi
    else
      echo "zotero-vim-plus: no Zotero profile yet ($profilesIni missing) - launch Zotero once, then rebuild again to install the plugin" >&2
    fi
  '';

  home = {
    file = {
      "Obsidian/.obsidian.init.lua".text = ''
        vim.g.mapleader = " "
        vim.opt.number = true
        vim.opt.relativenumber = true
        vim.opt.textwidth = 100
        vim.opt.clipboard = "unnamedplus"
        vim.keymap.set('n', '-', ':Oil<CR>')
        vim.opt.whichkey = "all"

        vim.keymap.set("n", "j", function()
            if vim.v.count == 0 then
                return "gj"
            else
                return vim.v.count1 .. "j"
            end
        end, { expr = true, silent = true })

        vim.keymap.set("n", "k", function()
            if vim.v.count == 0 then
                return "gk"
            else
                return vim.v.count1 .. "k"
            end
        end, { expr = true, silent = true })
      '';
      "Obsidian/prettierrc.json".source = (pkgs.formats.json {}).generate "prettierrc.json" {
        proseWrap = "always";
        printWidth = 120;
        tabWidth = 4;
        useTabs = true;
      };
    };
  };
}
