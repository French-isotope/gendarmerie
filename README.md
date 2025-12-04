I've wrote this a few years ago (2020) in order to have fun with haskell and reflex and to help a friend learning his french gendarmerie ranks.

Repo pushed without much work so he can have a look, years ago.

# Build

```
nix build --impure .#js
```

The resulting javascript application will be in `./result/bin/gendarmerie.jsexe/index.html`

(This is ultra long, you may want to use the dev section below for interactive application rebuild)

# Dev

```
$ nix develop
$ cabal repl
ghci> runUI
```

(Note, it fails for now because it uses webkit gtk instead of warp for jsaddle, I'll investigate later)

# Todo

- [X] Convert to flake
- [ ] Use ghc builtin js/webasm backend
- [ ] Fix the "dev" env to use warp
- [ ] Upgrade to not deprecated libsoup
