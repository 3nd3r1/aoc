type instruction =
  | At of int * int
  | From of int * int * string
  | Between of string * string

let solve instructions =
  let target_name = "SHOVEL" in
  let rec find_coord name =
    let instruction = Hashtbl.find instructions name in
    match instruction with
    | At (x, y) -> (x, y)
    | From (dx, dy, from_name) ->
        let x, y = find_coord from_name in
        (x + dx, y + dy)
    | Between (name_a, name_b) ->
        let x_a, y_a = find_coord name_a in
        let x_b, y_b = find_coord name_b in
        ((x_a + x_b) / 2, (y_a + y_b) / 2)
  in
  find_coord target_name

let () =
  let lines = In_channel.with_open_text "input.txt" In_channel.input_lines in

  let parse_instruction line =
    let parse_coord s =
      match String.split_on_char ',' s with
      | [ x; y ] -> (int_of_string x, int_of_string y)
      | _ -> failwith "failed to parse coord"
    in
    match String.split_on_char ' ' line with
    | [ name; "is"; "at"; coord_str ] ->
        let x, y = parse_coord coord_str in
        (name, At (x, y))
    | [ name; "is"; coord_str; "from"; from_name ] ->
        let dx, dy = parse_coord coord_str in
        (name, From (dx, dy, from_name))
    | [ name; "is"; "between"; name_a; "and"; name_b ] ->
        (name, Between (name_a, name_b))
    | _ -> failwith "failed to parse instruction"
  in

  let instructions =
    lines |> List.map parse_instruction |> List.to_seq |> Hashtbl.of_seq
  in
  let x, y = solve instructions in
  Printf.printf "%d,%d\n" x y
