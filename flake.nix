{
  inputs.nixpkgs.url = "nixpkgs/nixos-unstable";
  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      devShells.x86_64-linux.default = pkgs.mkShell {
        packages = with pkgs; [
          kdePackages.qtdeclarative
          quickshell
        ];
        shellHook = ''
          export CMAKE_BUILD_PARALLEL_LEVEL=$(nproc)

          # Add Qt-related environment variables.
          # https://discourse.nixos.org/t/qt-development-environment-on-a-flake-system/23707/5
          setQtEnvironment=$(mktemp)
          random=$(openssl rand -base64 20 | sed "s/[^a-zA-Z0-9]//g")
          makeShellWrapper "$(type -p sh)" "$setQtEnvironment" "''${qtWrapperArgs[@]}" --argv0 "$random"
          sed "/$random/d" -i "$setQtEnvironment"
          source "$setQtEnvironment"

          # qmlls does not account for the import path and bases its search off qtbase's path.
          # The actual imports come from qtdeclarative. This directs qmlls to the correct imports.
          export QMLLS_BUILD_DIRS=$(pwd)/build:$QML2_IMPORT_PATH
        '';
      };
    };
}
