# tauri-app — OxCaml + Bonsai + Tauri Mobile

A hello-world app whose frontend is written in OCaml using [Bonsai](https://github.com/janestreet/bonsai_web)
(compiled to JavaScript with js_of_ocaml under the OxCaml toolchain) and shipped
inside a [Tauri 2](https://tauri.app) shell that runs on desktop and iOS.

The UI shows a Bonsai-state counter and a name input that round-trips through the
Rust `greet` command over Tauri's IPC bridge.

## Layout

```
dune-project              tauri_app dune package
lib/                      Bonsai component (the app logic)
  app.ml / app.mli        counter + greet UI; calls window.__TAURI__.core.invoke
  dune
bin/                      js_of_ocaml entry point
  main.ml                 Bonsai_web.Start.start App.component
  dune
src/                      Tauri frontendDist (static assets)
  index.html              mounts #app, loads main.bc.js
  styles.css
  main.bc.js              built bundle, copied here by the dune step (git-ignored)
src-tauri/                Tauri/Rust project
  src/lib.rs              the `greet` command
  tauri.conf.json         beforeDev/BuildCommand wires in the dune build
```

## How the build fits together

`tauri.conf.json` sets both `beforeDevCommand` and `beforeBuildCommand` to:

```
dune build && cp -f _build/default/bin/main.bc.js src/main.bc.js
```

So every `tauri dev` / `tauri build` (including the mobile targets) first compiles
the OCaml to `_build/default/bin/main.bc.js`, then copies it into `src/` where
Tauri picks it up as a static asset via `frontendDist: "../src"`.

## Prerequisites

- An opam switch with the OxCaml toolchain and `bonsai_web` / `core` installed
  (this project was set up against the `tauri` switch).
- The Tauri CLI (installed as a dev dependency; run via `pnpm tauri …`).
- For iOS: Xcode + the initialized `src-tauri/gen/apple` project.

## Running

Make sure `dune` is on `PATH` for the session (Tauri shells out to it):

```sh
eval $(opam env --switch=tauri)
```

Then:

```sh
pnpm tauri dev        # desktop webview
pnpm tauri ios dev    # iOS simulator/device
pnpm tauri build      # production desktop bundle
```

To rebuild just the frontend without launching Tauri:

```sh
dune build && cp -f _build/default/bin/main.bc.js src/main.bc.js
```

`beforeDevCommand` is a one-shot build, so after editing OCaml either restart
`tauri dev` or rerun the line above and refresh the webview.

## Notes

- The dev bundle is large (~60 MB) because js_of_ocaml output is unminified and
  includes all of Core/Bonsai. For shipping, enable a release profile and
  js_of_ocaml optimization flags.
- Calling out to Rust: `lib/app.ml` invokes `window.__TAURI__.core.invoke` through
  `Js.Unsafe`; `withGlobalTauri: true` in `tauri.conf.json` is what exposes that
  global to the frontend.
