{
  nixConfig = {
    extra-substituters = [ "https://nixcache.reflex-frp.org" ];
    extra-trusted-public-keys = [ "ryantrinkle.com-1:JJiAKaRv9mWgpVAz8dwewnZe0AzzEAzPkagE9SP5NWI=" ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs";
    reflex-platform = {
      url = "github:reflex-frp/reflex-platform";
      flake = false;
    };
  };

  outputs = { self, reflex-platform, nixpkgs, ... }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;

      reflex = import reflex-platform {
        config .android_sdk.accept_license = true;
        config.allowBroken = true;

        haskellOverlays = [
          (
            selfPkgs: superPkgs:
              let
                pkgs = superPkgs.callPackage ({ pkgs }: pkgs) { };
              in
              {
                clay = pkgs.haskell.lib.doJailbreak superPkgs.clay;
                #random-shuffle = superPkgs.callHackage "random-shuffle" "0.0.4" {};
              }
          )
        ];
      };

      gendarmerie = reflex.project ({ pkgs, ... }: {
        useWarp = true;
        packages = {
          gendarmerie = pkgs.lib.sourceByRegex ./. [
            "gendarmerie\.cabal$"
            "src"
            "app"
            "data"
            "data/edited_files"
            "src/UIReflex"
            "tests"
            ".*\.hs$"
            ".*\.jpg$"
            ".*\.html$"
            "LICENSE"
          ];
        };

        shells = {
          ghc = [ "gendarmerie" ];
          ghcjs = [ "gendarmerie" ];
        };

        android.gendarmerie = {
          executableName = "gendarmerie";
          applicationId = "org.guibou.gendarmerie";
          displayName = "gendarmerie";
        };
      });
    in
    {
      packages.x86_64-linux = {
        js = gendarmerie.ghcjs.gendarmerie;
        default = pkgs.haskellPackages.callCabal2nix "gendarmerie" ./. { };
      };
      devShells.x86_64-linux = {
        default = self.packages.x86_64-linux.default.env.overrideAttrs
          (old: {
            nativeBuildInputs = old.nativeBuildInputs ++ [
              pkgs.cabal-install
              pkgs.haskellPackages.haskell-language-server
            ];
            shellHook = ''
              export GIO_MODULE_DIR=${pkgs.glib-networking}/lib/gio/modules/
            '';
          });
      };
    };
}
