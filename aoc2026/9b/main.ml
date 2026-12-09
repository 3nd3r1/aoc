let dirs = [ (0, 2, (-1, 0)); (1, 3, (0, 1)); (2, 0, (1, 0)); (3, 1, (0, -1)) ]

(* 0: up, 1: right, 2: down, 3: left *)
let dirs_of_trace trace =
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

let trace_of_dirs directions =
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

let can_connect dir trace = List.mem dir (dirs_of_trace trace)
let must_connect dir trace = trace <> '.' && can_connect dir trace

let build_components board =
  let n = Array.length board in
  let m = String.length board.(0) in

  let in_bounds i j = i >= 0 && i < n && j >= 0 && j < m in

  let has_edge i j ni nj dir opp =
    must_connect dir board.(i).[j] || must_connect opp board.(ni).[nj]
  in

  let comp_id = Array.make_matrix n m (-1) in
  let comp_size = Array.make (n * m) 0 in

  let rec dfs id i j =
    if comp_id.(i).(j) <> -1 then 0
    else begin
      comp_id.(i).(j) <- id;
      List.fold_left
        (fun acc (d, opp, (di, dj)) ->
          let ni, nj = (i + di, j + dj) in
          if in_bounds ni nj && has_edge i j ni nj d opp then acc + dfs id ni nj
          else acc)
        1 dirs
    end
  in

  let next_id = ref 0 in
  for r = 0 to n - 1 do
    for c = 0 to m - 1 do
      if board.(r).[c] <> '#' && comp_id.(r).(c) = -1 then begin
        let id = !next_id in
        incr next_id;
        comp_size.(id) <- dfs id r c
      end
    done
  done;
  (comp_id, comp_size)

let trace_to_ms trace =
  match trace with
  | '|' -> 2
  | '-' -> 3
  | 'F' -> 5
  | '7' -> 7
  | 'L' -> 11
  | 'J' -> 13
  | _ -> 0

let position_factor i j = 1 + i + (j * 1000)

let print_time board =
  board
  |> Array.mapi (fun i row ->
      Array.init (String.length row) (fun j ->
          position_factor i j * trace_to_ms row.[j]))
  |> Array.to_list |> Array.concat |> Array.fold_left ( + ) 0

let solve board =
  let n = Array.length board in
  let m = String.length board.(0) in
  let total_cells =
    board |> Array.to_seq
    |> Seq.concat_map (fun row ->
        row |> String.to_seq
        |> Seq.map (fun cell -> if cell <> '#' then 1 else 0))
    |> Seq.fold_left ( + ) 0
  in
  let rec loop board =
    let comp_id, comp_size = build_components board in
    let get_trace i j =
      if i >= n || i < 0 || j >= m || j < 0 then '#' else board.(i).[j]
    in
    let deduce_trace i j =
      let neighbors =
        List.map
          (fun (d, opp, (di, dj)) ->
            let ni, nj = (i + di, j + dj) in
            (d, opp, ni, nj, get_trace ni nj))
          dirs
      in
      let required =
        neighbors
        |> List.filter_map (fun (d, opp, _, _, t) ->
            if must_connect opp t then Some d else None)
      in
      let allowed =
        neighbors
        |> List.filter_map (fun (d, opp, ni, nj, t) ->
            if not (can_connect opp t) then None
            else if must_connect opp t then Some d
            else
              let same_comp = comp_id.(i).(j) = comp_id.(ni).(nj) in
              let closes_early =
                same_comp && comp_size.(comp_id.(i).(j)) < total_cells
              in
              if closes_early then None else Some d)
      in

      if List.length required = 2 then trace_of_dirs required
      else if List.length allowed = 2 then trace_of_dirs allowed
      else '.'
    in

    let new_board =
      board
      |> Array.mapi (fun i row ->
          row
          |> String.mapi (fun j cell ->
              if cell = '.' then deduce_trace i j else cell))
    in
    if new_board = board then board else loop new_board
  in
  let board = loop board in
  print_time board

let () =
  let lines = In_channel.with_open_text "input.txt" In_channel.input_lines in
  let board = Array.of_list lines in
  Printf.printf "%d\n" (solve board)
