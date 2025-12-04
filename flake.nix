{
  description = "A small haskell reflex web app to learn gendarmerie ranks";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs";
  };

  outputs = { self, nixpkgs, ... }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      pkgsCross = nixpkgs.legacyPackages.x86_64-linux.pkgsCross.ghcjs;
    in
    {
      packages.x86_64-linux = rec {
        js = pkgsCross.haskellPackages.callCabal2nix "gendarmerie" ./. {};
        warp = pkgs.haskellPackages.callCabal2nix "gendarmerie" ./. { };
        default = js;
      };
      devShells.x86_64-linux = {
        default = self.packages.x86_64-linux.warp.env.overrideAttrs
          (old: {
            nativeBuildInputs = old.nativeBuildInputs ++ [
              pkgs.cabal-install
              pkgs.haskellPackages.haskell-language-server
            ];
          });
      };
    };
}
