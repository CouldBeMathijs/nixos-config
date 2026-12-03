{
  lib,
  config,
  pkgs,
  ...
}:
let
  name = "syncthing";
  cfg = config.${name};
  hostName = "${config.networking.hostName}.local";
  syncthingPowerScript = pkgs.writeShellScript "syncthing-power" ''
    API_KEY=$(cat /etc/syncthing-api-key)
    URL="http://127.0.0.1:8384/rest/system"

    case "$1" in
      pause)
        ${pkgs.curl}/bin/curl -s -X POST -H "X-API-Key: $API_KEY" "$URL/pause"
        ;;
      resume)
        ${pkgs.curl}/bin/curl -s -X POST -H "X-API-Key: $API_KEY" "$URL/resume"
        ;;
    esac
  '';
in
{
  options.${name} = {
    enable = lib.mkEnableOption "Enable my ${name} configuration";
    user = lib.mkOption {
      type = lib.types.nonEmptyStr;
      description = "System user to run Syncthing as; also determines the data directory path.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.syncthing = {
      enable = true;
      user = cfg.user;
      group = "users";
      dataDir = "/home/${cfg.user}";
      overrideFolders = false;
      overrideDevices = false;
      guiAddress = "127.0.0.1:8384";
      settings.gui.insecureSkipHostcheck = true;
    };
    services.nginx.virtualHosts."syncthing.${hostName}" = {
      locations."/".proxyPass = "http://127.0.0.1:8384";
      locations."/".proxyWebsockets = true;
    };

    services.dnsmasq.settings.address = [ "/syncthing.${hostName}/${config.custom.staticIP}" ];

    services.homepage-dashboard.services = lib.mkOrder 901 [
      {
        "Tools" = [
          {
            Syncthing = {
              icon = "syncthing";
              href = "http://syncthing.${hostName}";
            };
          }
        ];
      }
    ];

    services.udev.extraRules = ''
      SUBSYSTEM=="power_supply", ATTR{online}=="0", RUN+="${syncthingPowerScript} pause"
      SUBSYSTEM=="power_supply", ATTR{online}=="1", RUN+="${syncthingPowerScript} resume"
    '';
  };
}
