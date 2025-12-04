let
  pkgs = import <nixpkgs> {};
  self = import ./.;
in
{
  js = pkgs.haskell.lib.dontHaddock self.ghcjs.gendarmerie;
}
