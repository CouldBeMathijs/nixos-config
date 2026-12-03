# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ pkgs, ... }:

{
  networking.hostName = "athena";

  gnome-boxes.enable = true;
  niri.enable = true;
  sddm-minimal-theme.enable = true;
  syncthing = {
    enable = true;
    name = "mathijs";
  };
  tailscale.enable = true;
  virtualisation.vmware.host.enable = true;

  restic-client = {
    enable = true;
    remoteLocation = [
      "rest:http://zeus.local:8000/athena"
      "rest:http://zeus.tail65fbd9.ts.net:8000/athena"
    ];
    passwordFile = "/var/lib/restic-password";
  };

  imports = [
    ./../../modules/nixos
    ./../../modules/nixos/desktop.nix
    ./external-backup.nix
  ];

  services = {
    envfs.enable = true;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.mathijs = {
    isNormalUser = true;
    description = "Mathijs Pittoors";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
      "wireshark"
      "burning"
    ];
  };
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelParams = [
      "pcie_aspm=off"
    ];
  };

  environment.systemPackages = with pkgs; [
    android-tools
    openvpn
  ];

  programs.zsh.enable = true;
  locale.code = "en_IE";
}
