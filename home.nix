{
  config,
  pkgs,
  ...
}: let
  dotfiles = "${config.home.homeDirectory}/NixDotfiles/config";
  create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;

  configs = {
    niri = "niri";
    nvim = "nvim";
    alacritty = "alacritty";
    zsh = "zsh";
  };
in {
  home.username = "thom17";
  home.homeDirectory = "/home/thom17";
  home.stateVersion = "26.11";

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "thomaskurk";
        email = "sapyx@tuta.io";
      };
      credential.helper = "store --file=/home/thom17/.config/github/credentials";
    };
  };

  # User session variables
  home.sessionVariables = {
    GTK_THEME = "adw-gtk3-dark";
    QT_STYLE_OVERRIDE = "breeze";
    WINEPREFIX = "${config.xdg.dataHome}/wine";
    GNUPGHOME = "${config.xdg.dataHome}/gnupg";
    ANDROID_USER_HOME = "${config.xdg.dataHome}/android";
    ANDROID_AVD_HOME = "${config.xdg.dataHome}/android/avd";
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  home.pointerCursor = {
    enable = true;
    name = "breeze_cursors";
    package = pkgs.kdePackages.breeze;
    size = 20;
    gtk.enable = true;
  };

  # GTK / GNOME user settings
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "adw-gtk3-dark";
      icon-theme = "Papirus-Dark";
      font-name = "SF Pro Display 12";
    };
  };

  # Enable XDG MIME management
  xdg.mime.enable = true;

  xdg.desktopEntries.nvim-wrapper = {
    name = "Neovim";
    genericName = "Text Editor";
    exec = "${pkgs.kitty}/bin/kitty -e ${config.home.profileDirectory}/bin/nvim %F";
    icon = "nvim";
    terminal = false;
    categories = ["Utility" "TextEditor"];
    mimeType = [
      "text/plain"
      "text/x-shellscript"
      "application/x-shellscript"
      "text/markdown"
    ];
  };

  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      "text/plain" = ["nvim-wrapper.desktop"];
      "text/x-shellscript" = ["nvim-wrapper.desktop"];
      "application/x-shellscript" = ["nvim-wrapper.desktop"];
      "text/markdown" = ["nvim-wrapper.desktop"];

      "image/jpeg" = ["org.gnome.eog.desktop"];
      "image/png" = ["org.gnome.eog.desktop"];
      "image/gif" = ["org.gnome.eog.desktop"];
      "image/webp" = ["org.gnome.eog.desktop"];
      "image/bmp" = ["org.gnome.eog.desktop"];
      "image/tiff" = ["org.gnome.eog.desktop"];

      "text/html" = ["firefox.desktop"];
      "application/xhtml+xml" = ["firefox.desktop"];
      "x-scheme-handler/http" = ["firefox.desktop"];
      "x-scheme-handler/https" = ["firefox.desktop"];
      "x-scheme-handler/about" = ["firefox.desktop"];
      "x-scheme-handler/unknown" = ["firefox.desktop"];
    };
  };
  qt = {
    enable = true;
    platformTheme.name = "qt5ct";
  };

  xdg.configFile =
    (builtins.mapAttrs (name: subpath: {
        source = create_symlink "${dotfiles}/${subpath}";
      })
      configs)
    // {
      "zsh-antidote-init.zsh".text = ''
        source ${pkgs.antidote}/share/antidote/antidote.zsh
        antidote load "$ZDOTDIR/zshrc/zsh_plugins.txt"
      '';

      "noctalia/config.toml".text = ''
        [shell]
        polkit_agent = true

        [lockscreen]
        enabled = false

        [idle.behavior.lock]
        timeout = 900
        action = "command"
        command = "qylock-lock"
        enabled = true

        [idle.behavior.suspend]
        timeout = 1800
        action = "suspend"
        enabled = true
      '';
    };

  home.packages = with pkgs; [
    neovim
    alacritty
    overskride
    kdePackages.breeze
    lua-language-server
    stylua
    adw-gtk3
    python3
    prettier
    steam
    zsh-history-substring-search
    zsh-syntax-highlighting
    jdt-language-server
    jdk21
    basedpyright
    ruff
    zsh-completions
    antidote
    imagemagick
    gnumake
    gcc
    blesh
    bash-completion
    gamemode
    zathura
    mangohud
    nwg-look
    kdePackages.qt6ct
    libsForQt5.qt5ct
    tmux
    unzip
    eog
    helium
    nixd
    alejandra
    wine
    eza
    hyprpicker
    steam-run
    localsend
    fetch
    playerctl
    lua
    vscodium-fhs
    alpaca
    btop
    kitty
    jan
    amberol
    pwvucontrol
    clapper
    xdg-ninja
    qt6.qtmultimedia
    fastfetch
    (papirus-icon-theme.override {color = "white";})
    (prismlauncher.override {
      jdks = [jdk25 jdk21 jdk17 jdk8];
      additionalPrograms = [ffmpeg];
      additionalLibs = [];
    })
  ];
}
