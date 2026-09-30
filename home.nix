{ config, pkgs, inputs, ... }:
let
  # Structural map linking layout config profiles directly to home tracking folders
  configs = {
    oxwm = "oxwm";             # OXWM window manager config folder
    kitty = "kitty";           # Kitty terminal style folder
    rofi = "rofi";             # App launcher / picker config
    picom = "picom";           # Picom compositor config folder
    gtk-themes = "gtk-themes"; # DesktopPal97 and future manual theme drops
  };
in
{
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
    kitty                          # GPU accelerated terminal emulator (supports images in terminal)
    rofi                           # X11 multi-purpose app launcher and picker
    brightnessctl                  # Actual brightness hardware control used by XF86MonBrightness* binds
    gtk3                           # Provides gtk-launch, used for default-browser keybind
    playerctl                      # Controls Spotify/browser media (play/pause/next) from keybinds
    picom                          # Compositor
    feh                            # Wallpaper setter / lightweight image viewer for OXWM
    dunst                          # Notification daemon (start it only from OXWM autostart to avoid clashing with xfce4-notifyd)
    xfce4-whiskermenu-plugin       # Whisker Menu — still has to be added to the panel by hand via the panel editor
	 
	
    #---------------------------
    # GTK themes (installed only; pick the active one in Xfce Appearance -> Style)
    #---------------------------
    # Currently using this one for Window Manager -> Style too, since it
    # actually ships working xfwm4 border/title-bar assets.
    gruvbox-dark-gtk
    gruvbox-plus-icons
    colloid-icon-theme
    kanagawa-icon-theme
    # Catppuccin widget colors for Appearance -> Style. Plain nixpkgs build —
    # no custom derivation. Known limitation: this build has no xfwm4 folder,
    # so it can't be used for Window Manager -> Style (Gruvbox handles that).
    (catppuccin-gtk.override {
      variant = "mocha";
      accents = [ "blue" ];
    })

    #---------------------------
    # Screenshots / recording
    #---------------------------
    maim                           # Screenshot capture
    slop                           # Region selection used by maim -s and ffmpeg region recording
    ffmpeg                         # Screen recording via x11grab

    #---------------------------
    # Editors
    #---------------------------
    micro         # Simple terminal editor, kept as system-wide EDITOR/VISUAL
                  # (neovim is configured separately below via programs.neovim)

    #---------------------------
    # File management
    #---------------------------
    yazi          # Terminal file manager, daily driver
    thunar        # GUI file manager — fallback for drag-and-drop, USB drives,
                  # or anything genuinely awkward to do from a TUI

    #---------------------------
    # GUI daily drivers
    #---------------------------
    zed-editor    # GUI IDE
    discord
    rmpc       # Removed spotify for this

    #---------------------------
    # Browsers
    #---------------------------
    # Helium — pulled from its own flake, see flake.nix inputs
    inputs.heliumnix.packages.${pkgs.stdenv.hostPlatform.system}.default

    #---------------------------
    # Reading
    #---------------------------
    # Terminal EPUB/PDF reader — attribute name confirmed via `nix flake show`
    inputs.bookokrat.packages.${pkgs.stdenv.hostPlatform.system}.default

    #---------------------------
    # Shell quality-of-life: fuzzy search, better output, smarter navigation
    #---------------------------
    fzf           # Fuzzy finder — powers reverse history search, file picking, etc.
    ripgrep       # Fast recursive text search (used by fzf, telescope, and neovim pickers)
    fd            # Fast, friendlier alternative to `find`
    bat           # `cat` with syntax highlighting and line numbers
    eza           # Modern replacement for `ls`, with color and icons
    zoxide        # Adds a fuzzy `z` jump command, doesn't touch real `cd`

    #---------------------------
    # Rust development
    #---------------------------
    rustc
    cargo
    rust-analyzer # LSP server — this is what neovim's future LSP config will talk to
    clippy        # Rust linter
    rustfmt       # Rust auto-formatter

    #---------------------------
    # Python development
    #---------------------------
    python3Packages.pip
    python3Packages.ipython # nicer interactive REPL than the bare python3 shell
    pyright                 # LSP server for Python
    ruff                    # Extremely fast Python linter/formatter
  ];

  #=====================================
  # DEFAULT APPLICATIONS & DESKTOP ENTRIES
  #=====================================
  # bookokrat ships no .desktop file of its own (it's a TUI tool, not meant
  # to be launched from a GUI menu by default) — this creates one so it
  # shows up in rofi, and registers it as the system default for EPUBs.
  # Kitty is forced into an isolated, clean mono font layout for reading.
  # The font argument is double-quoted because .desktop Exec lines do not
  # understand single quotes; %f passes the opened file through to bookokrat.
  xdg.desktopEntries.bookokrat = {
    name = "Bookokrat";
    genericName = "EPUB/PDF Reader";
    comment = "Terminal EPUB/PDF reader";
    exec = "kitty -o \"font_family=JetBrainsMono Nerd Font\" -o font_size=13 bookokrat %f";
    terminal = false; # already wrapped in kitty ourselves — launcher shouldn't
                       # also try to open its own terminal around it
    categories = [ "Utility" "Office" ];
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "application/epub+zip" = "bookokrat.desktop";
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
        name = "artyom";
        email = "artyom@vdnhk.local";
      };
    };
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
      find = "fd";
      # cd left untouched — use `z` directly for fuzzy jumps via zoxide

      # Cybersecurity tools — run on-demand via nix shell rather than kept
      # permanently installed. First run per tool downloads and caches it;
      # subsequent runs are fast. See configuration.nix for the packages
      # this replaces.
      metasploit = "nix shell nixpkgs#metasploit --command msfconsole";
      burpsuite  = "nix shell nixpkgs#burpsuite --command burpsuite";
    };
  };

  gtk = {
    enable = true;
    theme = {
      name = "gruvbox-dark";
      package = pkgs.gruvbox-dark-gtk;
    };
    iconTheme = {
      name = "Gruvbox-Plus-Dark";
      package = pkgs.gruvbox-plus-icons;
    };
    font = {
      name = "JetBrainsMono Nerd Font";
      size = 11;
    };
  };
  
programs.rofi = {
  enable = true;
  extraConfig = {
    show-icons = true;
    icon-theme = "Gruvbox-Plus-Dark"; # <-- Exactly matches your iconTheme.name
    drun-display-format = "{icon} {name}";
  };
};

  home.pointerCursor = {
    name = "Bibata-Modern-Amber";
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

    plugins = with pkgs.vimPlugins; [
      plenary-nvim                    # Lua utility library — required dependency for telescope
      telescope-nvim                  # Fuzzy finder over files/buffers/grep/etc inside neovim
      telescope-fzf-native-nvim       # Native C fzf sorter, makes telescope search much faster
      harpoon2                        # Primeagen's fast file-switching plugin (harpoon marks)
      nvim-treesitter.withAllGrammars # Better syntax highlighting/parsing per-language
    ];
  };

  #==========================
  # AUTOMATIC SYMLINK MAPPER
  #==========================
  xdg.configFile = builtins.mapAttrs (name: subpath: {
    source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dots/config/${subpath}";
    recursive = true;
  }) configs;

  home.stateVersion = "26.05";
}
