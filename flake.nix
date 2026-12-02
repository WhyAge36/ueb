{
  description = "Status tile page";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: {
        default = pkgs.callPackage ./package.nix { };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.nodejs
            pkgs.curl
            pkgs.jq
          ];

          shellHook = ''
            zsh
            export PORT=8080
            export DATA_FILE="$PWD/status.json"
            echo "node $(node --version) | PORT=$PORT DATA_FILE=$DATA_FILE"
          '';
        };
      });

      nixosModules.default = import ./module.nix;
    };
}
