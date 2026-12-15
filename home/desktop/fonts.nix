{ pkgs, lib, ... }:

{
  home.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fantasque-sans-mono
  ];

  fonts.fontconfig = {
    enable = true;
    defaultFonts.monospace = lib.mkDefault [
      "JetBrainsMono Nerd Font"
      "DejaVu Sans Mono"
    ];
  };
}
