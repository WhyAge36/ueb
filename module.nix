{ pkgs, config, lib, ... }:

let
    cfg = config.services.ueb;
    ueb = pkgs.callPackage ./package.nix { };
in
{
    options.services.ueb = {
        enable = lib.mkEnableOption "Uebungs progress page";
        
        port = lib.mkOption {
            type = lib.types.port;
            default = 8080;
            description = "Port the server listens on.";
        };
    };

    config = lib.mkIf cfg.enable {
        systemd.services.ueb = {
            description = "Uebungs progress page";
            wantedBy = ["multi-user.target"];
            after = ["network.target"];

            environment = {
                PORT = toString cfg.port;
                DATA_FILE = "/var/lib/ueb/status.json";
            };
            serviceConfig = {
                ExecStart = "${ueb}/bin/ueb";
                DynamicUser = true;
                StateDirectory = "ueb";
                Restart = "on-failure";
            };
        };
    };
}
