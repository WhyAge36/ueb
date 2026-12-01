{
  description = "Status tile page";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.nodejs   # node + npm (current LTS)
            pkgs.curl     # for testing the API
            pkgs.jq       # pretty-print JSON responses
          ];

          # dev defaults; override in your shell if needed
          shellHook = ''
            zsh
            export PORT=8080
            export DATA_FILE="$PWD/status.json"
            export STATUS_PASSWORD=dev
            echo "node $(node --version) | PORT=$PORT DATA_FILE=$DATA_FILE"
          '';
        };
      });
    };
}
