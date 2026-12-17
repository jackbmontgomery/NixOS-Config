# Terminal: kitty, zsh, tmux, git
{
  config,
  pkgs,
  lib,
  osConfig,
  isLaptop,
  ...
}: let
  host = osConfig.networking.hostName;
  flake = "~/NixOS-Config";
  c = config.lib.stylix.colors.withHashtag;

  # Rebuild workflow after gist.github.com/0atman/1a5133b842f929ba4c1e195ee67599d5
  nrebuild = pkgs.writeShellScriptBin "nrebuild" ''
    set -e
    cd "$HOME/NixOS-Config"

    git pull --rebase --autostash

    if git grep -qI '^<<<<<<<' -- . 2>/dev/null; then
        echo "nrebuild: unresolved conflict markers in:" >&2
        git grep -lI '^<<<<<<<' -- . >&2
        echo "Resolve by hand, then 'git stash drop', then rerun." >&2
        exit 1
    fi

    if git stash list | grep -q autostash; then
        echo "nrebuild: note: leftover autostash entry; 'git stash drop' once happy." >&2
    fi

    git add -A
    git --no-pager diff --cached --stat

    sudo nixos-rebuild switch --flake .#${host}

    if ! git diff --cached --quiet; then
        gen="$(readlink /nix/var/nix/profiles/system | grep -o '[0-9]\+')"
        git commit -m "${host}: generation $gen"
    fi
    git push || echo "nrebuild: push failed (offline?); it will go with the next rebuild"
  '';
in {
  home.packages = [nrebuild pkgs.trash-cli];
  programs = {
    kitty = {
      enable = true;

      settings = {
        confirm_os_window_close = 0;
        tab_bar_style = "fade";
        tab_fade = 1;
        active_tab_font_style = "bold";
        inactive_tab_font_style = "bold";
      };

      keybindings = {
        "ctrl+shift+h" = "no_op";
        "ctrl+shift+j" = "no_op";
        "ctrl+shift+k" = "no_op";
        "ctrl+shift+l" = "no_op";
      };

      extraConfig = lib.mkAfter ''
        color8 ${c.base04}
      '';
    };

    foot = {
      enable = true;

      server.enable = true;
      settings = {
        scrollback = {
          lines = 10000;
        };
        cursor = {
          style = "beam";
          blink = "yes";
        };
        colors = {
          alpha = "0.92";
        };
      };
    };

    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      plugins = [
        {
          name = "aphrodite";
          file = "aphrodite.zsh-theme";
          # [ssh] tag dropped
          src = pkgs.applyPatches {
            src = pkgs.fetchFromGitHub {
              owner = "win0err";
              repo = "aphrodite-terminal-theme";
              rev = "master";
              sha256 = "sha256-PN/UUvpYNxLDV8xrs4A+OILqhxokbajCMUkIRoQO0oE=";
            };
            postPatch = "sed -i '/SSH_CONNECTION/d' aphrodite.zsh-theme";
          };
        }
      ];

      oh-my-zsh = {
        enable = true;
        theme = "";
        plugins = [
          "git"
          "sudo"
          "timer"
        ];
      };

      shellAliases =
        {
          trash = "trash-put";

          nupdate = "cd ${flake} && nix flake update && nrebuild";
          ncheck = "cd ${flake} && nix flake check";
          ngc = "sudo nix-collect-garbage --delete-older-than 7d";

          # Git
          gs = "git status";
          ga = "git add .";
          gc = "git commit -m";
          gp = "git push";
          gl = "git log --oneline -10";
          gd = "git diff";

          # Python
          sp = "source .venv/bin/activate";
          py = "python3";
          pdf = "zathura";
        }
        // lib.optionalAttrs isLaptop {
          dt = "mosh desktop -- tmux new-session -A -s default";
        };
    };

    tmux = {
      enable = true;
      shell = "${pkgs.zsh}/bin/zsh";
      terminal = "screen-256color";
      baseIndex = 1;
      escapeTime = 0;
      historyLimit = 1000000;
      focusEvents = true;
      keyMode = "vi";
      mouse = true;
      customPaneNavigationAndResize = false;
      shortcut = "space";

      plugins = with pkgs.tmuxPlugins; [
        vim-tmux-navigator
        {
          plugin = resurrect;
          extraConfig = ''
            set -g @resurrect-capture-pane-contents 'on'
          '';
        }
        {
          plugin = continuum;
          extraConfig = ''
            set -g status-right ""
            set -g @continuum-restore 'on'
          '';
        }
      ];

      extraConfig = ''
        # True colour
        set -ga terminal-overrides ",*256col*:Tc"

        # Needed for the terminal to report Ctrl+Shift as a distinct modifier,
        # which the C-S-hjkl resize binds below depend on.
        set -s extended-keys on

        # General
        set -g set-clipboard on
        set -g detach-on-destroy off
        set -g status-interval 3
        set -g allow-passthrough on
        set -g renumber-windows on

        set -g status-justify absolute-centre

        set -g status-style bg=default
        set -g status-left-length 99
        set -g status-right-length 99
        set -g status-left '#(cat #{socket_path}-\#{session_id}-vimbridge)'
        set -g status-right '#(cat #{socket_path}-\#{session_id}-vimbridge-R) #S '

        setw -g window-status-separator "  "
        setw -g window-status-format "#[fg=${c.base03},bg=default]#W"
        setw -g window-status-current-format "#[fg=${c.base0A},bg=default,bold]#W"
        setw -g window-status-last-style "fg=${c.base04},bg=default"

        set -g message-style "bg=default,fg=${c.base05}"
        set -g message-command-style "bg=default,fg=${c.base05}"
        set -g mode-style "bg=${c.base02},fg=${c.base05}"

        set -g pane-border-style "fg=${c.base01},bg=default"
        set -g pane-active-border-style "fg=${c.base0A},bg=default"

        unbind r
        bind r source-file ${config.xdg.configHome}/tmux/tmux.conf \; display "Config reloaded"

        unbind d
        bind D detach

        bind c new-window -c "#{pane_current_path}"

        # Splits open in the current pane's directory.
        # | and - are mnemonic for the resulting divider; \ and _ are the
        # unshifted/shifted aliases so either key works without thinking.
        unbind '"'
        unbind %
        bind | split-window -h -c "#{pane_current_path}"
        bind '\' split-window -h -c "#{pane_current_path}"
        bind - split-window -v -c "#{pane_current_path}"
        bind _ split-window -v -c "#{pane_current_path}"

        bind j select-window -t 1
        bind k select-window -t 2
        bind l select-window -t 3

        bind -n C-S-h resize-pane -L 5
        bind -n C-S-j resize-pane -D 5
        bind -n C-S-k resize-pane -U 5
        bind -n C-S-l resize-pane -R 5

        bind d run-shell "tmux has-session -t default 2>/dev/null && tmux switch-client -t default || (tmux new-session -ds default -c ~/ && tmux switch-client -t default)"

        bind u run-shell "tmux has-session -t uct 2>/dev/null && tmux switch-client -t uct || (tmux new-session -ds uct -c ~/UCT && tmux switch-client -t uct)"

        bind p run-shell "tmux has-session -t personal 2>/dev/null && tmux switch-client -t personal || (tmux new-session -ds personal -c ~/Personal && tmux switch-client -t personal)"

        # Copy mode
        bind-key -T copy-mode-vi 'v' send -X begin-selection
        bind-key -T copy-mode-vi 'y' send-keys -X copy-pipe-and-cancel "${pkgs.wl-clipboard}/bin/wl-copy"
        unbind -T copy-mode-vi MouseDragEnd1Pane
        bind P paste-buffer
      '';
    };

    git = {
      enable = true;
      settings = {
        user = {
          name = "jackbmontgomery";
          email = "jack.b.montgomery0@gmail.com";
        };
        init.defaultBranch = "main";
        core.editor = "nvim";
        pull.rebase = true;
        push = {
          autoSetupRemote = true;
        };
      };
    };
    gh = {
      enable = true;
      gitCredentialHelper = {
        enable = true;
        hosts = ["github.com"];
      };
    };
  };
}
