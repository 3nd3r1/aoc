let solve board =
  let n = Array.length board in
  let m = String.length board.(0) in

  (* 0: up, 1: right, 2: down, 3: left *)
  let trace_to_directions trace =
    match trace with
    | '#' -> []
    | '.' -> [ 0; 1; 2; 3 ]
    | '|' -> [ 0; 2 ]
    | '-' -> [ 1; 3 ]
    | 'F' -> [ 1; 2 ]
    | '7' -> [ 2; 3 ]
    | 'L' -> [ 0; 1 ]
    | 'J' -> [ 0; 3 ]
    | _ -> failwith "invalid trace"
  in

  let directions_to_trace directions =
    match directions with
    | [] -> '#'
    | [ 0; 1; 2; 3 ] -> '.'
    | [ 0; 2 ] -> '|'
    | [ 1; 3 ] -> '-'
    | [ 1; 2 ] -> 'F'
    | [ 2; 3 ] -> '7'
    | [ 0; 1 ] -> 'L'
    | [ 0; 3 ] -> 'J'
    | _ -> '.'
  in

  let allows_direction direction trace =
    List.mem direction (trace_to_directions trace)
  in

  let must_direction direction trace =
    if trace = '.' then false
    else List.mem direction (trace_to_directions trace)
  in

  let rec loop board =
    let get_trace i j =
      if i >= n || i < 0 || j >= m || j < 0 then '#' else board.(i).[j]
    in
    let find_trace i j =
      let direction_allowed i j direction =
        match direction with
        | 0 -> allows_direction 2 (get_trace (i - 1) j)
        | 1 -> allows_direction 3 (get_trace i (j + 1))
        | 2 -> allows_direction 0 (get_trace (i + 1) j)
        | 3 -> allows_direction 1 (get_trace i (j - 1))
        | _ -> failwith "invalid direction"
      in
      let direction_must i j direction =
        match direction with
        | 0 -> must_direction 2 (get_trace (i - 1) j)
        | 1 -> must_direction 3 (get_trace i (j + 1))
        | 2 -> must_direction 0 (get_trace (i + 1) j)
        | 3 -> must_direction 1 (get_trace i (j - 1))
        | _ -> failwith "invalid direction"
      in
      let must_directions =
        [ 0; 1; 2; 3 ]
        |> List.filter (fun direction -> direction_must i j direction)
      in

      let allowed_directions =
        [ 0; 1; 2; 3 ]
        |> List.filter (fun direction -> direction_allowed i j direction)
      in

      if List.length must_directions = 2 then
        directions_to_trace must_directions
      else if List.length allowed_directions = 2 then
        directions_to_trace allowed_directions
      else '.'
    in

    let new_board =
      board
      |> Array.mapi (fun i row ->
          row
          |> String.mapi (fun j cell ->
              if cell = '.' then find_trace i j else cell))
    in
    if new_board = board then board else loop new_board
  in
  let board = loop board in

  let print_time board =
    let trace_to_ms trace =
      match trace with
      | '|' -> 2
      | '-' -> 3
      | 'F' -> 5
      | '7' -> 7
      | 'L' -> 11
      | 'J' -> 13
      | _ -> 0
    in
    let position_factor i j = 1 + i + (j * 1000) in
    board
    |> Array.mapi (fun i row ->
        Array.init (String.length row) (fun j ->
            position_factor i j * trace_to_ms row.[j]))
    |> Array.to_list |> Array.concat |> Array.fold_left ( + ) 0
  in
  print_time board

let () =
  let lines = In_channel.with_open_text "input.txt" In_channel.input_lines in
  let board = Array.of_list lines in
  Printf.printf "%d\n" (solve board)
