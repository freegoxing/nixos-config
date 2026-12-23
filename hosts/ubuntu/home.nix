{
  lib,
  pkgs,
  inputs,
  ...
}:

let
  nur = import inputs.nur { inherit pkgs; };
in
{
  nixpkgs.config = {
    allowUnfreePredicate =
      pkg:
      builtins.elem (lib.getName pkg) [
        "pycharm"
        "nvidia-x11"
        "wechat"
        "wpsoffice-cn"
        "geogebra"
        "google-chrome"
        "obsidian"
        "wemeet"
        "libwemeetwrap"
        "baidunetdisk"
        "lceda-pro"
        "qq"
        "z-library-desktop"
        "nomachine-client"
        "bilibili"
        "vscode"
        "chatgpt"
        "chatgpt-primary-runtime"
        "steam"
        "steam-unwrapped"
        "nutstore"
        "unrar"
        "quartus-prime-lite"
        "quartus-prime-lite-unwrapped"
      ];

    nvidia.acceptLicense = true;
  };

  nixpkgs.overlays = [
    (import ../../overlays/chatgpt.nix)
    (import ../../overlays/krop.nix)
    (import ../../overlays/cutecom.nix)
    (import ../../overlays/quartus.nix)
  ];

  imports = [
    ../../home/desktop/gnome
    ../../home/desktop/gtk.nix
    ../../home/desktop/mime.nix
    ../../home/shell
    ./shell.nix
    ./ssh.nix
    ../../home/packages.nix
    ../../home/programs/kitty.nix
    ../../home/programs/lutris.nix
    ../../home/programs/jujutsu.nix
    ../../home/programs/nvim.nix
    ../../home/programs/zed.nix
    ../../home/programs/texlive.nix
    ../../home/programs/bottles.nix
    ../../home/programs/obs.nix
    ../../home/programs/direnv.nix
    ../../home/programs/git.nix
    ../../home/programs/ssh
    ../../home/programs/steam.nix
    ../../home/programs/texstudio.nix
  ];

  home.username = "free";
  home.homeDirectory = "/home/free";
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    nur.baidunetdisk
    nur.lceda-pro
    nur.equation-exporter
    nur.codexplusplus
    nur.nutstore
    z-library-desktop

    cargo-tauri

    nomachine-client
    bilibili
    picgo
    chatgpt
    cutecom
    krop
    nvd
    qbittorrent
    quartus-prime-lite-custom
  ];

  programs.home-manager.enable = true;

  programs.ssh.package = pkgs.openssh;
  services.ssh-agent.enable = true;

  targets.genericLinux.enable = true;

  targets.genericLinux.gpu.nvidia = {
    enable = true;
    version = "595.112.07";
    sha256 = "sha256-Gjjs1Tii2mIypzMBhAY69Z6fyUbJCMylVb0HkJhIufA=";
  };

  targets.genericLinux.nixGL.prime.installScript = "nvidia";
}
