{ pkgs, ... }:

{
  nixpkgs.overlays = [
    (import ../overlays/prismlauncher.nix)
    (import ../overlays/okular.nix)
  ];

  home.packages = with pkgs; [
    # Nix
    cachix

    # CLI utilities
    fastfetch
    eza
    fd
    bat
    jq
    tokei
    mdcat
    curl
    dos2unix
    hexedit
    ripgrep
    lz4
    lzip
    pigz
    unrar

    # Development tools
    cmake
    clang
    sdcc
    gputils
    uv
    pnpm
    gh
    vscode

    # virtual manager
    virt-manager

    # Rust toolchain
    rustc
    cargo
    rustfmt
    clippy
    rust-analyzer

    # Cargo tools
    cargo-binstall
    cargo-binutils

    # Documentation & publishing
    typst
    pandoc
    texstudio
    obsidian
    hexo-cli

    # Office & PDF
    wpsoffice-cn
    okular-unified
    pdfarranger
    pdf2svg

    # Graphics & science
    inkscape
    gimp
    drawio
    geogebra
    imagemagick
    pngquant

    # Multimedia
    vlc
    kdePackages.kdenlive

    # Internet & communication
    google-chrome
    thunderbird-esr
    filezilla
    remmina

    # Desktop utilities
    ulauncher
    mission-center

    # Gaming
    prismlauncher
    protonplus

    peazip

    wechat
    qq

    gparted-full
  ];
}
