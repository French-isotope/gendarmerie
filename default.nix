with import <nixpkgs> {};

mkShell {
  buildInputs = [
    (haskellPackages.ghcWithPackages(p: with p; [tagsoup]))
  ];
}
