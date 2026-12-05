# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  config,
  pkgs,
  ...
}:

{
  networking.hostName = "dionysus";

  niri.enable = true;
  sddm-minimal-theme.enable = true;

  gaming.steam.enable = true;
  gaming.heroic.enable = true;
  tailscale.enable = true;
  syncthing = {
    enable = true;
    user = "mathijs";
  };

  locale.code = "en_IE";

  restic-client = {
    enable = true;
    remoteLocation = [
      "rest:http://zeus.local:8000/dionysus"
      "rest:http://zeus.tail65fbd9.ts.net:8000/dionysus"
    ];
    passwordFile = "/var/lib/restic-password";
  };
  programs.zsh.enable = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;
  environment.systemPackages = with pkgs; [
    proton-vpn
  ];

  # Enable networking
  networking.networkmanager.enable = true;

  imports = [
    ./../../modules/nixos
    ./../../modules/nixos/desktop.nix
  ];
  services = {
    envfs.enable = true;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.mathijs = {
    isNormalUser = true;
    shell = pkgs.zsh;
    description = "Mathijs Pittoors";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  fileSystems."/mnt/external-backup" = {
    device = "/dev/disk/by-uuid/ac21d4ec-7a5e-4836-bcdb-9430dd641c94";
    fsType = "ext4";
    options = [
      "noauto"
      "x-systemd.automount"
      "nofail"
      "x-systemd.device-timeout=2s"
      "x-systemd.idle-timeout=5min"
    ];
  };

  # Nvidia

  # Enable OpenGL
  hardware.graphics = {
    enable = true;
  };

  # Load nvidia driver for Xorg and Wayland
  services.xserver.videoDrivers = [
    "nvidia"
    "amdgpu"
  ];

  hardware.nvidia = {

    # Modesetting is required.
    modesetting.enable = true;

    # Nvidia power management. Experimental, and can cause sleep/suspend to fail.
    # Enable this if you have graphical corruption issues or application crashes after waking
    # up from sleep. This fixes it by saving the entire VRAM memory to /tmp/ instead
    # of just the bare essentials.
    powerManagement.enable = false;

    # Fine-grained power management. Turns off GPU when not in use.
    # Experimental and only works on modern Nvidia GPUs (Turing or newer).
    powerManagement.finegrained = false;

    # Use the NVidia open source kernel module (not to be confused with the
    # independent third-party "nouveau" open source driver).
    # Support is limited to the Turing and later architectures. Full list of
    # supported GPUs is at:
    # https://github.com/NVIDIA/open-gpu-kernel-modules#compatible-gpus
    # Only available from driver 515.43.04+
    open = true;

    # Enable the Nvidia settings menu,
    # accessible via `nvidia-settings`.
    nvidiaSettings = true;

    # Optionally, you may need to select the appropriate driver version for your specific GPU.
    package = config.boot.kernelPackages.nvidiaPackages.stable;

    prime = {

      offload = {
        enable = true;
        enableOffloadCmd = true;
      };

      nvidiaBusId = "PCI:1:0:0";
      amdgpuBusId = "PCI:5:0:0";
    };
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        # Shows battery charge of connected devices on supported
        # Bluetooth adapters. Defaults to 'false'.
        Experimental = true;
        # When enabled other devices can connect faster to us, however
        # the tradeoff is increased power consumption. Defaults to
        # 'false'.
        FastConnectable = true;
      };
      Policy = {
        # Enable all controllers when they are found. This includes
        # adapters present on start as well as adapters that are plugged
        # in later on. Defaults to 'true'.
        AutoEnable = true;
      };
    };
  };
}
