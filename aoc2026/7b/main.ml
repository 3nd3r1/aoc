type instruction =
  | At of int * int
  | From of int * int * string
  | Between of string * string

let solve instructions =
  let id_tbl =
    instructions
    |> List.concat_map (function
      | a, At _ -> [ a ]
      | a, From (_, _, b) -> [ a; b ]
      | a, Between (b, c) -> [ a; b; c ])
    |> List.sort_uniq String.compare
    |> List.mapi (fun i s -> (s, i))
    |> List.to_seq |> Hashtbl.of_seq
  in
  let id = Hashtbl.find id_tbl in
  let n, m = (Hashtbl.length id_tbl, List.length instructions) in
  let mat = Array.make_matrix m (n + 2) 0.0 in
  List.iteri
    (fun r (name, instr) ->
      let row = mat.(r) in
      match instr with
      | At (x, y) ->
          row.(id name) <- 1.0;
          row.(n) <- float x;
          row.(n + 1) <- float y
      | From (dx, dy, b) ->
          row.(id name) <- 1.0;
          row.(id b) <- row.(id b) -. 1.0;
          row.(n) <- float dx;
          row.(n + 1) <- float dy
      | Between (a, b) ->
          row.(id name) <- 2.0;
          row.(id a) <- row.(id a) -. 1.0;
          row.(id b) <- row.(id b) -. 1.0)
    instructions;
  let pivot_of = Array.make n (-1) in
  let pr = ref 0 in
  for col = 0 to n - 1 do
    let best = ref !pr in
    for r = !pr + 1 to m - 1 do
      if abs_float mat.(r).(col) > abs_float mat.(!best).(col) then best := r
    done;
    if !best < m && abs_float mat.(!best).(col) > 1e-9 then (
      let prow = mat.(!best) in
      mat.(!best) <- mat.(!pr);
      mat.(!pr) <- prow;
      let pval = prow.(col) in
      for c = col to n + 1 do
        prow.(c) <- prow.(c) /. pval
      done;
      for r = 0 to m - 1 do
        let f = mat.(r).(col) in
        if r <> !pr && abs_float f > 1e-12 then
          for c = col to n + 1 do
            mat.(r).(c) <- mat.(r).(c) -. (f *. prow.(c))
          done
      done;
      pivot_of.(col) <- !pr;
      incr pr)
  done;
  let row = mat.(pivot_of.(id "X")) in
  (int_of_float (Float.round row.(n)), int_of_float (Float.round row.(n + 1)))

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

  let instructions = lines |> List.map parse_instruction in

  let x, y = solve instructions in
  Printf.printf "%d,%d\n" x y
