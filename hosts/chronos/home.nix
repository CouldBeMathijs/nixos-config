{ pkgs, ... }:

{
  imports = [
    ../../modules/home-manager
    ../../modules/home-manager/common.nix
    ../../modules/home-manager/desktop.nix
  ];

  dosbox.enable = true;
  gramps.enable = true;
  helix.enable = true;
  niri-config.enable = true;
  ollama.enable = true;
  shell.zsh.enable = true;
  vivaldi.enable = true;
  vscodium.enable = true;

  home.packages = with pkgs; [
    subtitlecomposer
  ];
}
