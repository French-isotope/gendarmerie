(import ./reflex.nix {
  config .android_sdk.accept_license = true;
  config.allowBroken = true;

  haskellOverlays = [(
    selfPkgs: superPkgs:
    let
      pkgs = superPkgs.callPackage ({ pkgs }: pkgs) {};
    in
      {
        clay = pkgs.haskell.lib.doJailbreak superPkgs.clay;
        #random-shuffle = superPkgs.callHackage "random-shuffle" "0.0.4" {};
      }
  )];
}).project ({ pkgs, ... }: {
  useWarp = true;
  packages = {
    gendarmerie = pkgs.lib.sourceByRegex ./.  [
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
    ghc = ["gendarmerie"];
    ghcjs = ["gendarmerie"];
  };

  android.gendarmerie = {
    executableName = "gendarmerie";
    applicationId = "org.guibou.gendarmerie";
    displayName = "gendarmerie";
  };
})
