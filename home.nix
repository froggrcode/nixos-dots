{ config, pkgs, bookokrat, ... }:
let
	# Structural map linking layout config profiles directly to home tracking folders
	configs = {
	 oxwm = "oxwm";             # OXWM window manager config folder
	 kitty = "kitty";           # Kitty terminal style folder
#	 rofi = "rofi";             # App launcher / picker config
#	 picom = "picom";           # Picom compositor config folder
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
	kitty         # GPU accelerated terminal emulator (supports images in terminal)
	rofi          # X11 multi-purpose app launcher and picker
	brightnessctl # Actual brightness hardware control used by XF86MonBrightness* binds
	gtk3          # Provides gtk-launch, used for default-browser keybind
	playerctl     # Controls Spotify/browser media (play/pause/next) from keybinds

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
	vscodium      # Open-source VS Code build, no Microsoft telemetry/branding
	discord
	spotify       # unfree — nixpkgs.config.allowUnfree is already set in configuration.nix

	#---------------------------
	# Reading
	#---------------------------
	bookokrat.packages.${pkgs.system}.default # Terminal EPUB/PDF reader — attribute
	                                            # name confirmed via `nix flake show`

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

programs.git = {
  enable = true;
   settings = {
     user = {
      name = "artyom";
      email = "artyom@vdnhk.local";
    };
  };
};

# Picom: lightweight X11 compositor — transparent terminals and clean text
# fading over the Vega iGPU (GLX backend) without a RAM tax.
services.picom = {
  enable = true;
  backend = "xrender";
  vSync = true;

  shadow = true;
  shadowOffsets = [ (-7) (-7) ];
  shadowExclude = [
    "name = 'Notification'"
    "class_g ?= 'Notify-osd'"
    "_GTK_FRAME_EXTENTS@:c"
  ];

  fade = true;
  fadeSteps = [ 0.03 0.03 ];

  inactiveOpacity = 0.8;
  opacityRules = [
    "100:class_g = 'kitty' && fullscreen"
    "90:class_g = 'kitty'"
  ];

  wintypes = {
    tooltip = { fade = true; shadow = true; opacity = 0.95; focus = true; full-shadow = false; };
    dock = { shadow = false; clip-shadow-above = true; };
    dnd = { shadow = false; };
    popup_menu = { opacity = 0.95; };
    dropdown_menu = { opacity = 0.95; };
  };

  # everything without a dedicated option, in picom's own key names
  settings = {
    shadow-radius = 7;
    frame-opacity = 1.0;
    inactive-opacity-override = false;
    blur-kern = "3x3box";
    blur-background-exclude = [
      "window_type = 'dock'"
      "window_type = 'desktop'"
      "_GTK_FRAME_EXTENTS@:c"
    ];
    dithered-present = false;
    mark-wmwin-focused = true;
    mark-ovredir-focused = true;
    detect-client-opacity = true;
    detect-transient = true;
    use-damage = true;
    log-level = "warn";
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
    name = "Adwaita-dark";
    package = pkgs.gnome-themes-extra;
  };
  iconTheme = {
    name = "Papirus-Dark";
    package = pkgs.papirus-icon-theme;
  };
  font = {
    name = "JetBrainsMono Nerd Font";
    size = 11;
  };
};

home.pointerCursor = {
  name = "Bibata-Modern-Classic";
  package = pkgs.bibata-cursors;
  size = 24;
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
		plenary-nvim              # Lua utility library — required dependency for telescope
		telescope-nvim            # Fuzzy finder over files/buffers/grep/etc inside neovim
		telescope-fzf-native-nvim # Native C fzf sorter, makes telescope search much faster
		harpoon2                  # Primeagen's fast file-switching plugin (harpoon marks)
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
