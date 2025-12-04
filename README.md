I've wrote this a few years ago (2020) in order to have fun with haskell and reflex and to help a friend learning his french gendarmerie ranks.

Repo pushed without much work so he can have a look, years ago.

# Build

```
nix build --impure
```

The resulting javascript application will be in `./result/bin/gendarmerie.jsexe/index.html`

(This is ultra long, you may want to use the dev section below for interactive application rebuild)

# Dev

```
$ nix develop
$ cabal repl
ghci> debugUI
```

You can then open your browser (hint: firefox does not work because of a bug in jsaddle-warp, use chrome unfortunately) at `http://localhost:8080`.

Kill the app with `C-c` and reload with `:reload`

# Todo

- [X] Convert to flake
- [ ] Use ghc builtin js/webasm backend
- [ ] Fix the "dev" env to use warp
- [ ] Upgrade to not deprecated libsoup
