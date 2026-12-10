let split_blocks lines =
  let rec aux acc current = function
    | [] ->
        let acc = if current = [] then acc else List.rev current :: acc in
        List.rev acc
    | "" :: rest ->
        let acc = if current = [] then acc else List.rev current :: acc in
        aux acc [] rest
    | line :: rest -> aux acc (line :: current) rest
  in
  aux [] [] lines

let solve_region region =
  let region = region |> Array.of_list in
  let n = Array.length region in
  let m = String.length region.(0) in
  let robots =
    region |> Array.to_seqi
    |> Seq.concat_map (fun (i, row) ->
        row |> String.to_seqi
        |> Seq.filter_map (fun (j, c) -> if c = '@' then Some (i, j) else None))
    |> List.of_seq
  in

  let moves = [ (-1, 0); (1, 0); (0, -1); (0, 1) ] in
  let move_robot (di, dj) (i, j) = (i + di, j + dj) in
  let neighbors (i, j) =
    moves |> List.map (fun move -> move_robot move (i, j))
  in
  let is_valid (i, j) =
    i >= 0 && i < n && j >= 0 && j < m && region.(i).[j] <> '#'
  in
  let is_goal (i, j) = region.(i).[j] = 'S' in

  let bfs start =
    let q = Queue.create () in
    let visited = Hashtbl.create 2048 in
    Queue.push (start, 0) q;
    Hashtbl.add visited start ();
    let rec loop () =
      match Queue.take_opt q with
      | None -> None
      | Some (pos, dist) ->
          if is_goal pos then Some dist
          else (
            neighbors pos
            |> List.iter (fun newpos ->
                if is_valid newpos && not (Hashtbl.mem visited newpos) then begin
                  Hashtbl.add visited newpos ();
                  Queue.push (newpos, dist + 1) q
                end);
            loop ())
    in
    loop ()
  in

  robots
  |> List.map (fun robot ->
      match bfs robot with None -> 0 | Some dist -> dist)
  |> List.fold_left ( + ) 0

let solve regions = regions |> List.map solve_region |> List.fold_left ( * ) 1

let () =
  let lines = In_channel.with_open_text "input.txt" In_channel.input_lines in
  let regions = split_blocks lines in
  Printf.printf "%d\n" (solve regions)
