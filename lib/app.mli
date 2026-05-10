(** Hello-world Bonsai UI for the Tauri shell.

    Renders a counter (purely client-side Bonsai state) and a name input that
    invokes the Rust [greet] command over the Tauri IPC bridge. *)

open! Core
open! Bonsai_web

val component : local_ Bonsai.graph -> Vdom.Node.t Bonsai.t
