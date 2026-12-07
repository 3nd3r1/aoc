module IntSet = Set.Make (Int)

type button =
  | Empty
  | Add of int
  | Mul of int
  | Div of int
  | Replace of int * int
  | Oct
  | Bksp

(* let string_of_button = function *)
(*   | Empty -> Printf.sprintf "Empty" *)
(*   | Add n -> Printf.sprintf "Add %d" n *)
(*   | Mul n -> Printf.sprintf "Mul %d" n *)
(*   | Div n -> Printf.sprintf "Div %d" n *)
(*   | Replace (a, b) -> Printf.sprintf "Replace (%d, %d)" a b *)
(*   | Oct -> Printf.sprintf "Oct" *)
(*   | Bksp -> Printf.sprintf "Bksp" *)

let to_digit c = Char.code c - Char.code '0'
let to_char n = Char.chr (Char.code '0' + n)

let solve buttons =
  let run_button button x =
    let add a b = string_of_int a ^ string_of_int b |> int_of_string in
    let replace ~from ~to_ n =
      let from_c = to_char from in
      let to_c = to_char to_ in
      n |> string_of_int
      |> String.map (fun c -> if c = from_c then to_c else c)
      |> int_of_string
    in

    let rec oct n = if n < 8 then n else (oct (n / 8) * 10) + (n mod 8) in

    let bksp n =
      if n < 10 then 0
      else
        let s = n |> string_of_int in
        String.sub s 0 (String.length s - 1) |> int_of_string
    in
    match button with
    | Empty -> x
    | Add n -> add x n
    | Mul n -> x * n
    | Div n -> x / n
    | Replace (a, b) -> replace ~from:a ~to_:b x
    | Oct -> oct x
    | Bksp -> bksp x
  in

  let rec f visited x =
    let neighbors x = buttons |> List.map (fun button -> run_button button x) in
    if x > 9999 then visited
    else if IntSet.mem x visited then visited
    else
      let visited = IntSet.add x visited in
      neighbors x |> List.fold_left f visited
  in

  let visited = f IntSet.empty 0 in

  IntSet.fold ( + ) visited 0

let () =
  let parse_button s =
    match s |> String.to_seq |> List.of_seq with
    | [ ('0' .. '9' as a) ] -> Add (to_digit a)
    | [ '*'; ('0' .. '9' as a) ] -> Mul (to_digit a)
    | [ '/'; ('0' .. '9' as a) ] -> Div (to_digit a)
    | [ ('0' .. '9' as a); '-'; '>'; ('0' .. '9' as b) ] ->
        Replace (to_digit a, to_digit b)
    | [ 'o'; 'c'; 't' ] -> Oct
    | [ 'b'; 'k'; 's'; 'p' ] -> Bksp
    | _ -> failwith ("bad button: " ^ s)
  in
  let buttons =
    Empty
    :: (In_channel.with_open_text "input.txt" In_channel.input_all
       |> String.trim
       |> String.replace_all ~sub:"[" ~by:""
       |> String.replace_all ~sub:"]" ~by:""
       |> String.split_on_char ' ' |> List.map parse_button)
  in
  Printf.printf "%d\n" (solve buttons)
