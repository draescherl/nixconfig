{
  pkgs,
  ...
}:
{
  programs.nh.enable = true;
  programs.nh.clean = {
    enable = true;
    extraArgs = "--keep 5 --keep-since 7d";
  };
  programs.fish.enable = true;

  hardware.i2c.enable = true;

  environment.systemPackages = with pkgs; [
    alacritty
    bat
    bruno
    claude-code
    ddcutil
    delta
    dig
    direnv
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
    nix-direnv
    nushell
    postgresql
    proton-pass
    proton-pass-cli
    proton-vpn
    proton-vpn-cli
    protonmail-desktop
    pspg
    ripgrep
    rustic
    sd
    signal-desktop
    sops
    starship
    stow
    tokei
    tree-sitter
    ungoogled-chromium
    vesktop
    wget
    wireguard-tools
    zed-editor-fhs
    zen-browser
    zoxide

    # LSPs
    bash-language-server
    lua-language-server
    metals
    nixd
    postgres-language-server
    pyright
    rubocop
    ruby-lsp
    rust-analyzer

    # Formatters
    isort
    nixfmt
    rustfmt
    shellcheck
    stylua
  ];
}
