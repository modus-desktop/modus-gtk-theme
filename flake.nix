{
  description = "Modus themes for GTK";

  inputs = {
    flake-parts = {
      inputs = {
        nixpkgs-lib = {
          follows = "nixpkgs";
        };
      };

      url = "git+https://github.com/hercules-ci/flake-parts.git?ref=main";
    };

    nixpkgs = {
      url = "git+https://github.com/NixOS/nixpkgs.git?ref=nixpkgs-unstable";
    };
  };

  outputs =
    inputs@{
      flake-parts,
      ...
    }:
    let
      inherit (flake-parts.lib)
        mkFlake
        ;

      mkPackage =
        {
          adw-gtk3,
          dart-sass,
          lib,
          stdenvNoCC,
        }:
        let
          inherit (lib)
            fileset
            licenses
            platforms
            ;
        in
        stdenvNoCC.mkDerivation {
          pname = "modus-gtk-theme";
          version = "0.1.0";

          src = fileset.toSource {
            root = ./.;

            fileset = fileset.unions [
              ./Makefile
              ./src
            ];
          };

          nativeBuildInputs = [
            dart-sass
          ];

          dontConfigure = true;

          makeFlags = [
            "ADW_GTK3_DIR=${adw-gtk3}/share/themes"
            "PREFIX=${placeholder "out"}"
          ];

          meta = {
            description = "Modus themes for GTK";
            license = licenses.mit;
            platforms = platforms.linux;
          };
        };

      projectRoot = ./.;
    in
    mkFlake
      {
        inherit
          inputs
          ;

        specialArgs = {
          inherit
            projectRoot
            ;
        };
      }
      {
        imports = [
          flake-parts.flakeModules.partitions
        ];

        flake = {
          overlays = {
            default = final: _: {
              modus-gtk-theme = final.callPackage mkPackage { };
            };
          };
        };

        partitionedAttrs = {
          checks = "tool";
          devShells = "tool";
          formatter = "tool";
        };

        partitions = {
          tool = {
            extraInputsFlake = ./tool;
            module = ./tool/flake-module.nix;
          };
        };

        perSystem =
          {
            pkgs,
            ...
          }:
          let
            modus-gtk-theme = pkgs.callPackage mkPackage { };
          in
          {
            packages = {
              inherit
                modus-gtk-theme
                ;

              default = modus-gtk-theme;
            };
          };

        systems = [
          "x86_64-linux"
        ];
      };
}
