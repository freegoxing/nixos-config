{ pkgs, ... }:

{
  nixpkgs.overlays = [
    (import ../../overlays/steam.nix)
  ];

  home.packages = [
    (pkgs.steam.override {
      extraPkgs =
        pkgs': with pkgs'; [
          nautilus
        ];
    })
  ];
}
