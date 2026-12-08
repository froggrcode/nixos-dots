# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{
  config,
  lib,
  pkgs,
  ...
}: {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix

    # Window managers — one module each, see the header comment in each.
    ./modules/dwm.nix # main session: dwm + st + dmenu + slstatus
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;

  # NOTE: still unset. Not urgent, but worth setting once so logs/timestamps
  # (like the journalctl ones we've been reading) are correct.
  time.timeZone = "America/Argentina/Mendoza";

  system.stateVersion = "26.05"; # Did you read the comment?

  #=========================================================
  # 1. LOW-LATENCY SYSTEM KERNEL & VIRTUAL MEMORY EXPANSION
  #=========================================================
  # Upgrade core engine to performance zen kernel
  boot.kernelPackages = pkgs.linuxPackages_zen;

  # AGGRESSIVE profile to protect the usable 10GB RAM pool: realtime ZSTD
  # compression with a zram device sized at 100% of RAM, and a high
  # swappiness so the kernel prefers compressing cold pages into zram over
  # dropping file cache.
  zramSwap = {
    enable = true;
    algorithm = "lz4";
    memoryPercent = 100;
    priority = 100;
  };
  boot.kernel.sysctl = {
    "vm.swappiness" = 80;
    "vm.dirty_background_ratio" = 5;
    "vm.dirty_ratio" = 10;
  };

  # Enables AMD CPU microcode updates and other redistributable firmware
  # blobs (WiFi/Bluetooth, etc). hardware-configuration.nix already
  # references this via mkDefault for hardware.cpu.amd.updateMicrocode,
  # but that only activates once this is actually turned on.
  hardware.enableRedistributableFirmware = true;

  #====================================================================
  # 2. IDENTITIES, EXPERIMENTAL SYSTEM COMMANDS, & GRAPHICS INTERFACES
  #====================================================================
  # MATCHED IDENTITY: This must match the unique flake.nix EXACTLY!!!
  networking.hostName = "VDNHk";

  # Globally authorizes modern system properties (Flakes and input variables)
  nix.settings.experimental-features = ["nix-command" "flakes"];

  # Allow the system to download unfree proprietary software like Steam
  nixpkgs.config.allowUnfree = true;

  # Initializes the core X11 engine
  services.xserver.enable = true;

  services.libinput = {
    enable = true;
    touchpad = {
      naturalScrolling = true; # content follows your fingers, like a phone
      tapping = true; # optional: tap to click
    };
  };

  # The window manager lives in ./modules/dwm.nix.
  # Choose the session at the Ly login screen (left/right arrows).

  #--------------------------------------------------------------
  # Thunar (kept — still your GUI file manager fallback)
  #--------------------------------------------------------------
  # Thunar with archive integration. The plugin list is an option of
  # programs.thunar (there is no services.xfce.thunar). The archive plugin
  # needs an archive manager such as file-roller or xarchiver to actually
  # do the work.
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [thunar-archive-plugin];
  };

  # Lets prebuilt binaries (Zed's downloaded language servers) run on NixOS.
  # Lets prebuilt binaries run on NixOS
  programs.nix-ld.enable = true;

  # REQUIRED now that the full Xfce desktop isn't enabled: without this,
  # Thunar has no trash can, can't mount USB drives/network locations, and
  # "Open With" breaks. services.xserver.desktopManager.xfce.enable used to
  # pull this in transitively; now Thunar needs it declared directly.
  services.gvfs.enable = true;
  programs.dconf.enable = true;

  # Battery / lid-event management — now handled directly by systemd/UPower
  # instead of xfce4-power-manager, which only existed because the full
  # Xfce desktop was enabled.
  #
  # Real suspend on lid close. Previously nothing owned this correctly, so
  # the screen was just DPMS-blanking and un-blanking itself after a few
  # seconds — no actual sleep state was ever entered.
  services.logind.settings.Login.HandleLidSwitch = "suspend";

  # slock must be installed through this module: it needs a setuid wrapper
  # to read your password hash, which the plain package from home.packages
  # cannot have on NixOS (the store is read-only and cannot hold setuid
  # files). Without the wrapper slock either refuses to start or, when run
  # with sudo, checks ROOT's password instead of yours.
  #
  # Locking before suspend/lid close is done inside your session by xss-lock
  # (see ~/dots/config/dwm/autostart.sh): a system service has no access to
  # your X display, so it cannot lock the screen.
  # slock built from our own source (suckless/slock) with the blur patch.
  # Still goes through programs.slock, so it keeps the setuid wrapper.
  programs.slock = {
    enable = true;
    package = pkgs.slock.overrideAttrs (old: {
      src = ./suckless/slock;
      # imlib2 for the blur; dwm's build inputs bring Xft, Xinerama and friends
      buildInputs = (old.buildInputs or []) ++ [pkgs.imlib2] ++ pkgs.dwm.buildInputs;
    });
  };
  # services.tumbler.enable (thumbnail generation) and programs.xfconf.enable
  # (Xfce's settings-storage daemon) are left OUT here on purpose.

  # GPU: enables OpenGL/Vulkan for the Ryzen 3700U's Vega iGPU, plus 32-bit
  # support — this is REQUIRED for Steam and most Windows games via Proton,
  # since many are still 32-bit binaries under the hood.
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # AUDIO: PipeWire is the modern standard, declared here for
  # reproducibility and 32-bit compatibility (game audio via Proton often
  # needs the 32-bit ALSA bridge specifically).
  security.rtkit.enable = true; # required by pipewire for realtime audio scheduling
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true; # 32-bit game audio compatibility
    pulse.enable = true; # exposes a Pulse-compatible socket most apps expect
  };

  # Bluetooth: radio loaded but stays OFF at boot by default — reduces
  # passive attack surface. Turn on manually via the blueman applet or
  # `bluetoothctl power on` when actually needed.
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = false;

  # System tray applet + pairing daemon for Bluetooth. This also
  # provides the `blueman-manager` GUI.
  services.blueman.enable = true;

  # WiFi: randomizes the MAC address on each connection/scan, making the
  # device harder to track/fingerprint across networks (mitigates the
  # passive "which networks has this laptop visited" leak from probe requests).
  networking.networkmanager.wifi.macAddress = "random";

  # Fn-lock: on this ASUS VivoBook, Fn-lock defaults to ON at every boot,
  # meaning F1-F12 act as literal function keys until Fn+Esc is pressed.
  # This kernel module parameter flips that default so media/brightness
  # keys work immediately after boot, no manual unlock needed.
  boot.extraModprobeConfig = ''
    options asus_wmi fnlock_default=n
  '';

  # Fonts: Nerd Fonts provide the glyph/icon set that terminals, launchers
  # and bars expect for icons — without this, apps will render empty boxes
  # where icons should be.
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.bigblue-terminal
    nerd-fonts.lilex
    nerd-fonts.iosevka
  ];

  fonts.fontconfig.localConf = ''
    <?xml version='1.0'?>
    <!DOCTYPE fontconfig SYSTEM 'fonts.dtd'>
    <fontconfig>
      <match target="font">
        <test name="family" qual="any" compare="eq">
          <string>BigBlueTerm Nerd Font</string>
        </test>
        <edit mode="assign" name="antialias"><bool>false</bool></edit>
        <edit mode="assign" name="hinting"><bool>false</bool></edit>
      </match>
    </fontconfig>
  '';

  # =========================================================================
  # GLOBAL ENVIRONMENT VARIABLES
  # =========================================================================
  # This forces Yazi and the entire system to use Micro instead of Nano.
  environment.variables = {
    EDITOR = "micro";
    VISUAL = "micro";
  };

  # This explicitly overrides the yazi execution call to bundle your variable definitions!
  programs.bash.shellAliases = {
    yazi = "EDITOR=nvim yazi";
  };

  # Deploys the ultra-lightweight LY terminal-style user login greeting screen
  services.displayManager.ly.enable = true;

  #==================================================
  # 3. USER ACCOUNTS & EXTRA GROUP SYSTEM PRIVILEGES
  #==================================================
  # This builds the login account profile ('artyom' matching flake.nix)
  users.users.artyom = {
    isNormalUser = true; # Identifies this as an interactive human account
    description = "artyom";
    # Group clearances: wheel = admin privileges | vboxusers = running local VMs safely
    extraGroups = ["wheel" "networkmanager" "video" "wireshark" "vboxusers"];
  };

  #====================================================================
  # 4. SYSTEM RUNTIMES, SECURITY WORKSPACES, & HARDWARE GAMING ENGINE
  #====================================================================
  programs.steam = {
    enable = true; # Deploys Steam client system-wide with proper graphics wrappers
    gamescopeSession.enable = true; # lets you launch games in a Gamescope micro-compositor session
  };

  # Gamemode: temporarily applies CPU governor/priority tweaks while a game
  # runs, then reverts them on exit. Genuinely useful on a laptop APU where
  # you're fighting for every bit of CPU/GPU headroom.
  programs.gamemode.enable = true;

  programs.wireshark.enable = true; # Permits capturing network packets without using sudo
  virtualisation.virtualbox.host.enable = true; # Loads your local hypervisor engine module

  #====================================================================
  # 5. GARBAGE COLLECTION & STORE MAINTENANCE
  #====================================================================
  # Automatically runs a GC pass on a schedule. --delete-generations +10
  # keeps only the 10 most recent generations across all profiles and
  # deletes everything older, regardless of how old they are — a hard
  # count cap rather than a time-based one.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-generations +10";
  };

  # Caps how many old generations actually show up as boot entries in
  # systemd-boot. This is SEPARATE from nix.gc above — GC prunes store
  # paths/generations, but boot menu entries are a separate list capped
  # here. Keeping this in sync with the number above avoids a mismatch
  # where GC deletes a generation nix-generations still shows in the
  # boot menu.
  boot.loader.systemd-boot.configurationLimit = 10;

  # Deduplicates identical files across store paths at build time — cheap
  # to enable, meaningfully reduces store size over time, especially with
  # unstable pulling frequent rebuilds of similar packages.
  nix.settings.auto-optimise-store = true;

  # system software apps made available across your machine globally
  environment.systemPackages = with pkgs; [
    # Core system tools and build pipelines (xclip = native X11 clipboard)
    git
    gnumake
    gcc
    python3
    nodejs
    wget
    curl
    htop
    tmux
    xclip
    fastfetch

    # Cybersecurity analysis — nmap is small/fast enough to keep installed
    # permanently. metasploit and burpsuite moved to on-demand `nix shell`
    # aliases in home.nix (see programs.bash.shellAliases) since they're
    # large and only used occasionally.
    nmap

    # Browsers
    google-chrome

    # Steam / gaming quality-of-life
    protontricks # run winetricks against a specific Proton prefix (fixes many game-specific issues)
    mangohud # in-game FPS/performance overlay
    protonup-qt # GUI tool to download/manage GE-Proton versions into Steam's compat tools
  ];
}
