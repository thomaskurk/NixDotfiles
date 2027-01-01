{
  config,
  lib,
  pkgs,
  spicetify-nix,
  grub-theme,
  qylock,
  ...
}: let
  spicePkgs = spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in let
  system = pkgs.stdenv.hostPlatform.system;

  qylockQs = qylock.legacyPackages.${system}.mkQuickshell {
    defaultTheme = config.programs.qylock.theme;
    themeOptions = config.programs.qylock.themeOptions;
  };

  qylockLock = pkgs.writeShellScriptBin "qylock-lock" ''
    qm_qml=$(grep -oE '/nix/store/[^:" ]*-qtmultimedia[^:" ]*/lib/qt-6/qml' \
      ${qylockQs}/bin/qylock-lock 2>/dev/null | head -n1)

    if [ -n "$qm_qml" ]; then
      qm_plugins="$(dirname "$qm_qml")/plugins"
      if [ -n "$QT_PLUGIN_PATH" ]; then
        export QT_PLUGIN_PATH="$qm_plugins:$QT_PLUGIN_PATH"
      else
        export QT_PLUGIN_PATH="$qm_plugins"
      fi
    fi

    exec ${qylockQs}/bin/qylock-lock "$@"
  '';
in {
  imports = [
    ./hardware-configuration.nix
  ];

  # Boot
  boot = {
    supportedFilesystems = ["ntfs"];
    plymouth = {
      enable = true;
      theme = "bgrt";
    };

    # Enable "Silent boot"
    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "rd.udev.log_level=3"
      "rd.systemd.show_status=auto"
    ];

    loader.timeout = 30;
  };

  xdg.icons.fallbackCursorThemes = lib.mkForce ["breeze_cursors"];
  programs.seahorse.enable = true;

  # Bootloader
  boot.loader = {
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
      gfxpayloadEfi = "text";
      splashImage = lib.mkForce null;
      efiInstallAsRemovable = false;
      theme = grub-theme;
      configurationLimit = 5;
      extraEntries = ''
        menuentry "Windows 11" --class windows11 {
          insmod part_gpt
          insmod fat
          insmod chain
          search --no-floppy --fs-uuid --set=root 19F2-A1AB
          chainloader /EFI/Microsoft/Boot/bootmgfw.efi
        }
        menuentry "UEFI Firmware Settings" --class efi {
          fwsetup
        }
      '';
    };
  };

  # Networking & Nix
  nix.settings = {
    use-xdg-base-directories = true;
    experimental-features = ["nix-command" "flakes"];

    extra-substituters = ["https://noctalia.cachix.org"];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      glib
      nss
      nspr
      atk
      at-spi2-atk
      cups
      dbus
      expat
      libdrm
      libGL
      libGLU
      alsa-lib
      pango
      cairo
      gdk-pixbuf
      libX11
      libXcomposite
      libXdamage
      libXext
      libXfixes
      libXrandr
      libxcb
      libxkbcommon
      libgbm
      mesa
      zlib
      SDL2
    ];
  };

  # DNS
  networking.nameservers = [
    "94.140.14.14#dns.adguard-dns.com"
    "94.140.15.15#dns.adguard-dns.com"
  ];

  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNSOverTLS = "true";
      Domains = ["~."];
    };
  };

  zramSwap.enable = true;

  # Locale & input
  time.timeZone = "Europe/Istanbul";
  services.xserver.xkb.layout = "us";
  services.xserver.xkb.options = "caps:escape";
  services.libinput.enable = true;

  environment.sessionVariables = {
    XCURSOR_THEME = "breeze_cursors";
    XCURSOR_SIZE = "20";
  };

  # Display manager & compositor session
  programs.qylock = {
    enable = true;
    theme = "last-of-us";
    sddm.enable = true;
    quickshell.enable = false;

    themeOptions = {
      last-of-us = {
        themeMode = "dark";
      };
    };
  };
  services.displayManager.sddm = {
    enable = true;

    wayland = {
      enable = true;
      compositor = "kwin";
    };

    extraPackages = [pkgs.kdePackages.breeze];

    settings = {
      Theme = {
        CursorTheme = "breeze_cursors";
        CursorSize = 20;
      };

      General = {
        # kwin needs the layer-shell integration; keep the cursor env vars too.
        GreeterEnvironment = "QT_WAYLAND_SHELL_INTEGRATION=layer-shell,XCURSOR_THEME=breeze_cursors,XCURSOR_SIZE=20";
      };
    };
  };
  services.displayManager.defaultSession = "niri";
  programs.niri.enable = true;
  programs.firefox.enable = true;

  # Portals (required at system level)
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-gnome
    ];
    config.niri = {
      default = ["gnome" "gtk"];
      "org.freedesktop.impl.portal.FileChooser" = "gtk";
    };
  };

  # Spicetify
  programs.spicetify = {
    enable = true;

    theme =
      spicePkgs.themes.hazy
      // {
        overwriteAssets = true;
      };

    enabledCustomApps = with spicePkgs.apps; [
      marketplace
      newReleases
      ncsVisualizer
    ];

    enabledExtensions = with spicePkgs.extensions; [
      adblock
      hidePodcasts
      shuffle
    ];
  };
  nixpkgs.config.allowUnfree = true;

  # GPU / Vulkan support + 32-bit for Steam games
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Steam udev rules / controller support
  hardware.steam-hardware.enable = true;

  # Shell
  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
    systemd.enable = true;
  };

  # System services
  services.udisks2.enable = true;
  services.gvfs.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.polkit.enable = true;
  programs.direnv.enable = true;

  services.logind.settings.Login = {
    HandlePowerKey = "ignore";
    HandlePowerKeyLongPress = "poweroff";
  };

  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (
        (action.id == "org.freedesktop.udisks2.filesystem-mount" ||
         action.id == "org.freedesktop.udisks2.filesystem-mount-system" ||
         action.id == "org.freedesktop.udisks2.filesystem-mount-other-seat") &&
        subject.isInGroup("wheel")
      ) {
        return polkit.Result.YES;
      }
    });
  '';

  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nix.optimise.automatic = true;
  services.fstrim.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Fonts
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  # User
  users.users.root.shell = lib.mkForce pkgs.zsh;

  users.users.thom17 = {
    isNormalUser = true;
    extraGroups = ["wheel" "networkmanager" "video" "input"];
    shell = pkgs.zsh;
  };

  programs.zsh = {
    enable = true;
    enableGlobalCompInit = false;
    shellInit = ''
      export ZDOTDIR="$HOME/.config/zsh"
    '';
  };

  # System packages
  environment.systemPackages = with pkgs; [
    xwayland-satellite
    curl
    wget
    ripgrep
    kdePackages.breeze
    fzf
    nautilus
    vim
    ntfs3g
    neovim
    tree
    fd
    git
    udiskie
    qylockLock
    wlr-randr
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
  ];

  system.stateVersion = "26.11";
}
