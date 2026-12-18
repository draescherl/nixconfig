{
  pkgs,
  inputs,
  username,
  ...
}:
{
  imports = [ inputs.luciole.nixosModules.default ];

  programs.nh.enable = true;
  programs.nh.clean = {
    enable = true;
    extraArgs = "--keep 5 --keep-since 7d";
  };
  programs.fish.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    settings = {
      global = {
        warn_timeout = 0;
        hide_env_diff = true;
      };

      whitelist = {
        prefix = [ "/home/${username}/Documents" ];
      };
    };
  };

  # File explorer.
  services.gvfs.enable = true; # Enable trash and network folders.
  programs.luciole.enable = true;
  nix.settings = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  # Noctalia.
  hardware.i2c.enable = true;
  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  environment.systemPackages = with pkgs; [
    # Required for noctalia shell.
    adwaita-icon-theme
    wl-clip-persist

    # Graphical apps.
    alacritty
    bruno
    gnome-text-editor
    loupe
    papers
    proton-pass
    proton-vpn
    protonmail-desktop
    signal-desktop
    ungoogled-chromium
    vesktop
    vlc
    zed-editor-fhs
    zen-browser

    # CLI apps.
    bat
    claude-code
    ddcutil
    delta
    dig
    eza
    fd
    fzf
    gcc
    git
    git-lfs
    gnumake
    go-task
    htop
    jq
    mistral-vibe
    neovim
    nushell
    postgresql
    proton-pass-cli
    proton-vpn-cli
    pspg
    ripgrep
    rustic
    sd
    sops
    starship
    stow
    tokei
    tree-sitter
    wev
    wget
    wireguard-tools
    wl-clipboard
    zoxide

    # LSPs.
    bash-language-server
    lua-language-server
    nixd
    postgres-language-server
    pyright
    rubocop
    ruby-lsp
    rust-analyzer

    # Formatters.
    isort
    nixfmt
    rustfmt
    shellcheck
    stylua
  ];
}
