open! Core
open! Bonsai_web
open Bonsai.Let_syntax
open Js_of_ocaml

let invoke_greet ~name ~set_message : unit Effect.t =
  (* window.__TAURI__.core.invoke("greet", { name }).then(set_message). *)
  Effect.of_thunk (fun () ->
    let tauri =
      Js.Unsafe.get Js.Unsafe.global (Js.string "__TAURI__")
    in
    let core = Js.Unsafe.get tauri (Js.string "core") in
    let args =
      Js.Unsafe.obj [| "name", Js.Unsafe.inject (Js.string name) |]
    in
    let promise =
      Js.Unsafe.meth_call
        core
        "invoke"
        [| Js.Unsafe.inject (Js.string "greet"); Js.Unsafe.inject args |]
    in
    let on_fulfilled =
      Js.wrap_callback (fun result ->
        let msg = Js.to_string (Js.Unsafe.coerce result) in
        Effect.Expert.handle_non_dom_event_exn (set_message msg))
    in
    ignore
      (Js.Unsafe.meth_call
         promise
         "then"
         [| Js.Unsafe.inject on_fulfilled |]))
;;

let counter_section (local_ graph : Bonsai.graph) =
  let count, set_count = Bonsai.state 0 ~equal:Int.equal graph in
  let%arr count and set_count in
  Vdom.Node.div
    ~attrs:[ Vdom.Attr.class_ "row" ]
    [ Vdom.Node.button
        ~attrs:[ Vdom.Attr.on_click (fun _ -> set_count (count - 1)) ]
        [ Vdom.Node.text "-" ]
    ; Vdom.Node.span
        ~attrs:
          [ Vdom.Attr.style
              (Css_gen.create ~field:"padding" ~value:"0 1em")
          ]
        [ Vdom.Node.text [%string "Count: %{count#Int}"] ]
    ; Vdom.Node.button
        ~attrs:[ Vdom.Attr.on_click (fun _ -> set_count (count + 1)) ]
        [ Vdom.Node.text "+" ]
    ]
;;

let greet_section (local_ graph : Bonsai.graph) =
  let name, set_name = Bonsai.state "" ~equal:String.equal graph in
  let message, set_message = Bonsai.state "" ~equal:String.equal graph in
  let%arr name and set_name and message and set_message in
  let greet_button =
    Vdom.Node.button
      ~attrs:
        [ Vdom.Attr.on_click (fun _ -> invoke_greet ~name ~set_message) ]
      [ Vdom.Node.text "Greet" ]
  in
  Vdom.Node.div
    [ Vdom.Node.div
        ~attrs:[ Vdom.Attr.class_ "row" ]
        [ Vdom.Node.input
            ~attrs:
              [ Vdom.Attr.id "greet-input"
              ; Vdom.Attr.placeholder "Enter a name..."
              ; Vdom.Attr.on_input (fun _ value -> set_name value)
              ]
            ()
        ; greet_button
        ]
    ; (match String.is_empty message with
       | true -> Vdom.Node.none
       | false ->
         Vdom.Node.p
           ~attrs:[ Vdom.Attr.id "greet-msg" ]
           [ Vdom.Node.text message ])
    ]
;;

let component (local_ graph : Bonsai.graph) =
  let counter = counter_section graph in
  let greet = greet_section graph in
  let%arr counter and greet in
  Vdom.Node.main
    ~attrs:[ Vdom.Attr.class_ "container" ]
    [ Vdom.Node.h1 [ Vdom.Node.text "Hello from OxCaml + Bonsai" ]
    ; Vdom.Node.p
        [ Vdom.Node.text
            "Counter is local Bonsai state; Greet round-trips through \
             the Tauri Rust command."
        ]
    ; counter
    ; greet
    ]
;;
