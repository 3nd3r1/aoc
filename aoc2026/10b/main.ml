module StateTbl = Hashtbl.Make (struct
  type t = (int * int) list

  let equal = ( = )
  let hash = Hashtbl.hash_param 100 100
end)

module IntMap = Map.Make (Int)

let push_pq f x pq =
  IntMap.update f (function None -> Some [ x ] | Some xs -> Some (x :: xs)) pq

let pop_pq pq =
  match IntMap.min_binding_opt pq with
  | None -> None
  | Some (_, []) -> assert false
  | Some (f, [ x ]) -> Some (x, IntMap.remove f pq)
  | Some (f, x :: xs) -> Some (x, IntMap.add f xs pq)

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
  let shelters =
    region |> Array.to_seqi
    |> Seq.concat_map (fun (i, row) ->
        row |> String.to_seqi
        |> Seq.filter_map (fun (j, c) -> if c = 'S' then Some (i, j) else None))
    |> List.of_seq
  in

  let moves = [ (-1, 0); (1, 0); (0, -1); (0, 1) ] in
  let is_valid (i, j) =
    i >= 0 && i < n && j >= 0 && j < m && region.(i).[j] <> '#'
  in
  let move_state (di, dj) state =
    state
    |> List.map (fun (i, j) ->
        let ni, nj = (i + di, j + dj) in
        if is_valid (ni, nj) then (ni, nj) else (i, j))
  in
  let neighbors state = moves |> List.map (fun move -> move_state move state) in
  let is_goal state =
    state |> List.for_all (fun (i, j) -> region.(i).[j] = 'S')
  in

  let dist = Array.make_matrix n m max_int in
  let bfs (i, j) =
    let neighbors (i, j) =
      moves |> List.map (fun (di, dj) -> (i + di, j + dj))
    in
    let q = Queue.create () in
    Queue.push ((i, j), 0) q;
    dist.(i).(j) <- 0;
    let rec loop () =
      if Queue.is_empty q then ()
      else
        let pos, d = Queue.pop q in
        neighbors pos
        |> List.iter (fun (ni, nj) ->
            if ni >= 0 && ni < n && nj >= 0 && nj < m && dist.(ni).(nj) > d + 1
            then begin
              dist.(ni).(nj) <- d + 1;
              Queue.push ((ni, nj), d + 1) q
            end);
        loop ()
    in
    loop ()
  in

  shelters |> List.iter (fun shelter -> bfs shelter);

  let heuristic state =
    List.fold_left (fun acc (i, j) -> max acc dist.(i).(j)) 0 state
  in

  let astar start =
    let best = StateTbl.create 4096 in
    StateTbl.add best start 0;
    let rec loop pq =
      match pop_pq pq with
      | None -> None
      | Some ((state, g), pq) ->
          if g > StateTbl.find best state then loop pq
          else if is_goal state then Some g
          else
            let pq =
              neighbors state
              |> List.fold_left
                   (fun pq next ->
                     let ng = g + 1 in
                     match StateTbl.find_opt best next with
                     | Some oldg when oldg <= ng -> pq
                     | _ ->
                         StateTbl.replace best next ng;
                         push_pq (ng + heuristic next) (next, ng) pq)
                   pq
            in
            loop pq
    in
    loop (push_pq (heuristic start) (start, 0) IntMap.empty)
  in

  match astar robots with None -> 0 | Some dist -> dist

let solve regions = regions |> List.map solve_region |> List.fold_left ( * ) 1

let () =
  let lines = In_channel.with_open_text "input.txt" In_channel.input_lines in
  let regions = split_blocks lines in
  Printf.printf "%d\n" (solve regions)
