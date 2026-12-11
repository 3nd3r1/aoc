type instruction =
  | IfAdd of int * int * bool
  | IfMinus of int * int * bool
  | Add of int
  | Minus of int

(* let string_of_instruction instruction = *)
(*   match instruction with *)
(*   | IfAdd (x, a, true) -> Printf.sprintf "if acc > %d then acc + %d" a x *)
(*   | IfAdd (x, a, false) -> Printf.sprintf "if acc < %d then acc + %d" a x *)
(*   | IfMinus (x, a, true) -> Printf.sprintf "if acc > %d then %d - acc" a x *)
(*   | IfMinus (x, a, false) -> Printf.sprintf "if acc < %d then %d - acc" a x *)
(*   | Add x -> Printf.sprintf "acc + %d" x *)
(*   | Minus x -> Printf.sprintf "acc - %d" x *)

let solve start instructions =
  instructions
  |> List.fold_left
       (fun acc instruction ->
         match instruction with
         | IfAdd (x, a, true) -> if acc > a then acc + x else acc
         | IfAdd (x, a, false) -> if acc < a then acc + x else acc
         | IfMinus (x, a, true) -> if acc > a then x - acc else acc
         | IfMinus (x, a, false) -> if acc < a then x - acc else acc
         | Add x -> acc + x
         | Minus x -> x - acc)
       start

let () =
  let parse_instruction line =
    match String.split_on_char ' ' line with
    | [ "acc"; "="; "acc"; "+"; x; "if"; "acc"; comp; y ] ->
        IfAdd (int_of_string x, int_of_string y, comp = ">")
    | [ "acc"; "="; x; "-"; "acc"; "if"; "acc"; comp; y ] ->
        IfMinus (int_of_string x, int_of_string y, comp = ">")
    | [ "acc"; "="; "acc"; "+"; x ] -> Add (int_of_string x)
    | [ "acc"; "="; x; "-"; "acc" ] -> Minus (int_of_string x)
    | _ -> failwith "bad instruction"
  in
  let lines = In_channel.with_open_text "input.txt" In_channel.input_lines in
  let instructions = lines |> List.map parse_instruction in
  Printf.printf "%d\n" (solve 2026 instructions)
