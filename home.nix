{
  config,
  pkgs,
  inputs,
  ...
}: let
  # Structural map linking layout config profiles directly to home tracking folders
  configs = {
    dwm = "dwm"; # dwm autostart.sh (dwm's own source: nixos/suckless/dwm)
    eww = "eww"; # eww control panel (eww.yuck + eww.scss)
    colors = "colors"; # shared palette (kanagawa_hybrid.lua), read by the nvim theme
    kitty = "kitty"; # Kitty terminal style folder
    rofi = "rofi"; # App launcher / picker config
    picom = "picom"; # Picom compositor config folder
    gtk-themes = "gtk-themes"; # DesktopPal97 and future manual theme drops
    nvim = "nvim"; # Neovim config, ported from tonybanters/nvim
    micro = "micro"; #micro term editor
  };

  # Tokyo Night (night variant) colors for GTK, using libadwaita's named colors.
  # Shared by gtk-3.0 and gtk-4.0 below. Change a hex here to retheme.
  tokyoNightCss = ''
    @define-color accent_color #7aa2f7;
    @define-color accent_bg_color #7aa2f7;
    @define-color accent_fg_color #1a1b26;
    @define-color destructive_color #f7768e;
    @define-color destructive_bg_color #f7768e;
    @define-color destructive_fg_color #1a1b26;
    @define-color success_color #9ece6a;
    @define-color success_bg_color #9ece6a;
    @define-color success_fg_color #1a1b26;
    @define-color warning_color #e0af68;
    @define-color warning_bg_color #e0af68;
    @define-color warning_fg_color #1a1b26;
    @define-color error_color #f7768e;
    @define-color error_bg_color #f7768e;
    @define-color error_fg_color #1a1b26;
    @define-color window_bg_color #1a1b26;
    @define-color window_fg_color #c0caf5;
    @define-color view_bg_color #16161e;
    @define-color view_fg_color #c0caf5;
    @define-color headerbar_bg_color #16161e;
    @define-color headerbar_fg_color #c0caf5;
    @define-color headerbar_border_color #292e42;
    @define-color headerbar_backdrop_color #1a1b26;
    @define-color headerbar_shade_color rgba(0, 0, 0, 0.36);
    @define-color card_bg_color #1f2335;
    @define-color card_fg_color #c0caf5;
    @define-color card_shade_color rgba(0, 0, 0, 0.36);
    @define-color dialog_bg_color #1f2335;
    @define-color dialog_fg_color #c0caf5;
    @define-color popover_bg_color #1f2335;
    @define-color popover_fg_color #c0caf5;
    @define-color sidebar_bg_color #16161e;
    @define-color sidebar_fg_color #c0caf5;
    @define-color sidebar_backdrop_color #1a1b26;
    @define-color sidebar_shade_color rgba(0, 0, 0, 0.36);
    @define-color shade_color rgba(0, 0, 0, 0.36);
    @define-color scrollbar_outline_color rgba(0, 0, 0, 0.5);
  '';
in {
  # Identity settings — this MUST match directly the username used inside the flake!
  home.username = "artyom";
  home.homeDirectory = "/home/artyom";

  #=================================
  # STANDARD USER DIRECTORIES
  #=================================
  # Declares the six standard XDG folders so GTK/Qt apps (Thunar's sidebar,
  # file-save dialogs, etc.) resolve "Documents"/"Downloads"/etc. correctly
  # instead of relying on some app having created them by accident.
  # createDirectories only creates what's missing — Pictures/Downloads
  # already exist and are left untouched.
  xdg.userDirs = {
    enable = true;
    createDirectories = true;

    desktop = "${config.home.homeDirectory}/Desktop";
    documents = "${config.home.homeDirectory}/Documents";
    download = "${config.home.homeDirectory}/Downloads";
    music = "${config.home.homeDirectory}/Music";
    pictures = "${config.home.homeDirectory}/Pictures";
    videos = "${config.home.homeDirectory}/Videos";
    templates = "${config.home.homeDirectory}/Templates";
    publicShare = "${config.home.homeDirectory}/Public";
  };

  #=================================
  # USER-SPACE APPLICATION PACKAGES
  #=================================
  home.packages = with pkgs; [
    #---------------------------
    # Desktop shell / appearance
    #---------------------------
    kitty # GPU accelerated terminal emulator (supports images in terminal)
    rofi # X11 multi-purpose app launcher and picker
    brightnessctl # Actual brightness hardware control used by XF86MonBrightness* binds
    gtk3 # Provides gtk-launch, used for default-browser keybind
    pamixer # tiny CLI, talks to PipeWire's Pulse-compat layer, a few hundred KB
    playerctl # Controls Spotify/browser media (play/pause/next) from keybinds
    picom # Compositor
    feh # Wallpaper setter / lightweight image viewer (used by dwm autostart.sh)
    dunst # Notification daemon (started from dwm's autostart.sh)
    # (slock itself comes from programs.slock in configuration.nix: it needs
    # a setuid wrapper)
    xautolock # Watches idle time, triggers slock on timeout
    xss-lock # Locks before suspend / lid close and on `loginctl lock-session`
    mpc # CLI for MPD: slstatus uses it to show the current song
    #---------------------------
    # GTK themes (installed only; pick the active one in Xfce Appearance -> Style)
    #---------------------------
    # Currently using this one for Window Manager -> Style too, since it
    # actually ships working xfwm4 border/title-bar assets.
    gruvbox-dark-gtk
    gruvbox-plus-icons
    colloid-icon-theme
    kanagawa-icon-theme
    papirus-icon-theme
    # GTK theme: adw-gtk3 (set in the gtk block below), recolored with Tokyo
    # Night through CSS, so it does not depend on a theme package whose
    # internal names change between versions.
    adw-gtk3

    #---------------------------
    # Screenshots / recording
    #---------------------------
    maim # Screenshot capture
    slop # Region selection used by maim -s and ffmpeg region recording
    ffmpeg # Screen recording via x11grab

    #---------------------------
    # Editors
    #---------------------------
    micro # Simple terminal editor, kept as system-wide EDITOR/VISUAL
    # (neovim is configured separately below via programs.neovim)

    #---------------------------
    # File management
    #---------------------------
    yazi # Terminal file manager, daily driver
    thunar # GUI file manager — fallback for drag-and-drop, USB drives,
    # or anything genuinely awkward to do from a TUI

    #---------------------------
    # GUI daily drivers
    #---------------------------
    discord
    rmpc # Removed spotify for this

    #---------------------------
    # Browsers
    #---------------------------
    # Helium — pulled from its own flake, see flake.nix inputs
    inputs.heliumnix.packages.${pkgs.stdenv.hostPlatform.system}.default

    #---------------------------
    # Reading
    #---------------------------
    # EPUB/PDF/comic reader with highlights and notes. It is a WebKitGTK
    # app, so it uses more memory than a terminal reader while it is open.
    readest
    calibre

    #---------------------------
    # Control panel (config: ~/dots/config/eww) — keeps the dwm bar clean
    #---------------------------
    eww # pop-up panel: volume, brightness, wifi, bluetooth, power

    #---------------------------
    # Content creation
    #---------------------------
    kdePackages.kdenlive # video editor
    audacity # audio editor
    obs-studio # screen recording / streaming

    #---------------------------
    # Shell quality-of-life: fuzzy search, better output, smarter navigation
    #---------------------------
    fzf # Fuzzy finder — powers reverse history search, file picking, etc.
    ripgrep # Fast recursive text search (used by fzf, telescope, and neovim pickers)
    fd # Fast, friendlier alternative to `find`
    bat # `cat` with syntax highlighting and line numbers
    eza # Modern replacement for `ls`, with color and icons
    zoxide # Adds a fuzzy `z` jump command, doesn't touch real `cd`

    #---------------------------
    # Rust development
    #---------------------------
    rustc
    cargo
    rust-analyzer # LSP server — this is what neovim's future LSP config will talk to
    clippy # Rust linter
    rustfmt # Rust auto-formatter

    #---------------------------
    # Python development
    #---------------------------
    python3Packages.pip
    python3Packages.ipython # nicer interactive REPL than the bare python3 shell
    pyright # LSP server for Python
    ruff # Extremely fast Python linter/formatter

    #---------------------------
    # C / Nix / Lua development
    #---------------------------
    clang-tools # LSP server for C
    nil # LSP server for Nix
    alejandra # Nix formatter — nvim's nil_ls config calls this
    lua-language-server # LSP server for Lua — used for the nvim config
    nix-search-tv
  ];

  #=====================================
  # DEFAULT APPLICATIONS
  #=====================================
  # Readest ships its own .desktop file; this only makes it the default for
  # EPUBs. If the file name below is wrong, find the real one with:
  #   ls /etc/profiles/per-user/$USER/share/applications | grep -i readest
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "application/epub+zip" = "readest.desktop";
    };
  };

  #=============================
  # USER PROGRAM CONFIGURATIONS
  #=============================
  services.mpd = {
    enable = true;
    musicDirectory = "${config.home.homeDirectory}/Music";
  };

  programs.tealdeer = {
    enable = true;
    settings = {
      updates.auto_update = true; # keeps the page cache fresh without you thinking about it
    };
  };

  programs.firefox = {
    enable = true;

    # Force-install Bitwarden so it's there on first launch
    policies.ExtensionSettings = {
      "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
        installation_mode = "force_installed";
      };
    };
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "froggrcode";
        email = "140923756+froggrcode@users.noreply.github.com";
      };
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true; # lets git push use the token gh stored
  };

  programs.fzf = {
    enable = true;
    enableBashIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableBashIntegration = true;
  };

  programs.bash = {
    enable = true;
    shellAliases = {
      btw = "echo i use nixos by the way";

      ls = "eza --icons=always";
      ll = "eza -la --icons=always";
      cat = "bat";
      v = "nvim";
      cdwm = "v ~/dots/nixos/suckless/dwm/config.h";
      nixsw = "git -C ~/dots/nixos/ add -A && sudo nixos-rebuild switch --flake ~/dots/nixos#VDNHk";
      dwmr = "git -C ~/dots/nixos add -A && sudo nixos-rebuild test --flake ~/dots/nixos#VDNHk && pkill -HUP -x dwm";
      ns = "nix-search-tv print | fzf --preview 'nix-search-tv preview {}' --scheme history";
      # cd left untouched — use `z` directly for fuzzy jumps via zoxide

      # Cybersecurity tools — run on-demand via nix shell rather than kept
      # permanently installed. First run per tool downloads and caches it;
      # subsequent runs are fast. See configuration.nix for the packages
      # this replaces.
      metasploit = "nix shell nixpkgs#metasploit --command msfconsole";
      burpsuite = "nix shell nixpkgs#burpsuite --command burpsuite";
    };
  };

  gtk = {
    enable = true;
    # adw-gtk3 follows the libadwaita color names, so the two CSS blocks below
    # recolor GTK3 apps (Thunar, ...) and GTK4/libadwaita apps the same way.
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    gtk3.extraCss = tokyoNightCss;
    gtk4.extraCss = tokyoNightCss;
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    font = {
      name = "Lilex Nerd Font";
      size = 11;
    };
  };
  #
  # Tell GTK apps to prefer the dark variant (also what libadwaita apps read).
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  home.pointerCursor = {
    name = "Bibata-Modern-Ice";
    package = pkgs.bibata-cursors;
    size = 16;
    enable = true;
    gtk.enable = true;
    x11.enable = true; # covers XWayland apps (Steam, some older tools) too
  };

  #=========================================================================
  # NEOVIM — SCAFFOLDING FOR A FUTURE PRIMEAGEN-STYLE SETUP
  #=========================================================================
  # This is deliberately minimal for now — just declaring the plugins so
  # they're available and version-pinned via Nix, NOT a full working config.
  # The actual keybinds/init.lua wiring (which is most of the real work —
  # telescope pickers, harpoon marks, treesitter parsers, LSP servers) is a
  # separate future session. Right now this just gets the ingredients in
  # place so that session can start writing Lua instead of also fighting
  # package installation.
  programs.neovim = {
    enable = true;
    defaultEditor = false; # micro stays EDITOR/VISUAL for now — flip this later
    # once the neovim config is actually built out

    sideloadInitLua = true;

    plugins = with pkgs.vimPlugins; [
      plenary-nvim # Lua utility library — required dependency for telescope
      telescope-nvim # Fuzzy finder over files/buffers/grep/etc inside neovim
      telescope-fzf-native-nvim # Native C fzf sorter, makes telescope search much faster
      harpoon2 # Primeagen's fast file-switching plugin (harpoon marks)
      nvim-treesitter.withAllGrammars # Better syntax highlighting/parsing per-language
      kanagawa-nvim
      everforest
      tokyonight-nvim

      # Gruvbox Material — configured explicitly for Dark & Hard variants
      {
        plugin = gruvbox-material;
        type = "lua";
        config = ''
          -- 1. Set the background to dark mode
          vim.o.background = "dark"

          -- 2. Select the 'hard' contrast variant
          vim.g.gruvbox_material_background = "hard"

          -- 3. Load the colorscheme
          vim.cmd("colorscheme gruvbox-material")
        '';
      }

      (pkgs.vimUtils.buildVimPlugin {
        pname = "vesper-nvim";
        version = "main";
        src = pkgs.fetchFromGitHub {
          owner = "datsfilipe";
          repo = "vesper.nvim";
          rev = "main";
          hash = "sha256-Tx621yTfTu3dLctXKPaJy6rZn2YvWP8eFAJoVvEeR/c=";
        };
        nvimSkipModules = ["init"]; # skip the require-check module that fails
      })

      # Ported from tonybanters/nvim's plugin-list.lua
      nvim-web-devicons # File icons (used by telescope, lualine)
      nvim-cmp # Completion engine
      cmp-nvim-lsp # Feeds LSP capabilities into nvim-cmp — lsp.lua calls this directly
      cmp-path # Path completion source
      cmp-buffer # Buffer-word completion source
      lualine-nvim # Statusline
      nvim-highlight-colors # Inline color swatches for hex/rgb/hsl — useful for editing your Kanagawa colors file
      vim-fugitive # Git integration
      undotree # Visual undo history — bound to <leader>u
      vim-oscyank # SSH-safe clipboard yank via OSC52 — Kitty supports this natively
    ];
  };

  #==========================
  # BATTERY WATCHER
  #==========================
  # Runs ~/dots/config/scripts/battery-check.sh every 2 minutes. The script
  # itself is yours — check /sys/class/power_supply/*/capacity (or
  # `upower -i $(upower -e | grep BAT)`) and decide what counts as critical
  # and what to do about it. This unit only owns the scheduling.
  systemd.user.services.battery-check = {
    Unit.Description = "Run custom battery threshold script";
    Service = {
      Type = "oneshot";
      ExecStart = "%h/dots/config/scripts/battery-check.sh";
    };
  };

  systemd.user.timers.battery-check = {
    Unit.Description = "Timer for battery-check";
    Timer = {
      OnBootSec = "2m";
      OnUnitActiveSec = "2m";
    };
    Install.WantedBy = ["timers.target"];
  };

  #==========================
  # AUTOMATIC SYMLINK MAPPER
  #==========================
  xdg.configFile =
    builtins.mapAttrs (name: subpath: {
      source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dots/config/${subpath}";
      recursive = true;
    })
    configs;

  home.stateVersion = "26.05";
}
