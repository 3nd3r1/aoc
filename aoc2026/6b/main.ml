let graph = Hashtbl.create 2048

let add_edge a b =
  Hashtbl.add graph a b;
  Hashtbl.add graph b a

let neighbors a = Hashtbl.find_all graph a

let solve () =
  let target = 2026 in
  let coord_1 = (47, 30) in
  let coord_2 = (29, 59) in
  let coord_3 = (56, 35) in

  let bfs start =
    let q = Queue.create () in
    let dists = Hashtbl.create 2048 in
    Queue.push (start, 0) q;
    Hashtbl.replace dists start 0;
    let rec loop () =
      if Queue.is_empty q then dists
      else
        let node, d = Queue.pop q in
        neighbors node
        |> List.iter (fun b ->
            if not (Hashtbl.mem dists b) then begin
              Hashtbl.replace dists b (d + 1);
              Queue.push (b, d + 1) q
            end);
        loop ()
    in
    loop ()
  in

  let d1 = bfs 1 in
  let d2 = bfs 2 in
  let d3 = bfs 3 in
  let d_target = bfs target in

  let manhattan (x1, y1) (x2, y2) = abs (x1 - x2) + abs (y1 - y2) in
  let find_coords target =
    let dist_1 = Hashtbl.find d1 target in
    let dist_2 = Hashtbl.find d2 target in
    let dist_3 = Hashtbl.find d3 target in
    List.init ((2 * dist_1) + 1) (fun i -> i - dist_1)
    |> List.concat_map (fun dx ->
        let dy = dist_1 - abs dx in
        [
          (fst coord_1 + dx, snd coord_1 + dy);
          (fst coord_1 + dx, snd coord_1 - dy);
        ])
    |> List.filter (fun p ->
        manhattan p coord_2 = dist_2 && manhattan p coord_3 = dist_3)
    |> List.sort_uniq compare
  in

  let nodes =
    graph |> Hashtbl.to_seq_keys |> List.of_seq |> List.sort_uniq compare
  in

  let known =
    nodes
    |> List.filter_map (fun node ->
        match find_coords node with
        | [ coord ] -> Some (node, coord)
        | _ -> None)
  in

  let results =
    find_coords target
    |> List.filter (fun p ->
        List.for_all
          (fun (node, coord) -> manhattan p coord = Hashtbl.find d_target node)
          known)
  in
  Printf.printf "%d\n" (List.length results);
  List.hd results

let () =
  let lines = In_channel.with_open_text "input.txt" In_channel.input_lines in
  lines
  |> List.iter (fun line ->
      match String.split_on_char '-' line with
      | [ a; rest ] ->
          rest |> String.trim |> String.split_on_char ','
          |> List.iter (fun b -> add_edge (int_of_string a) (int_of_string b))
      | _ -> ());
  let x, y = solve () in
  Printf.printf "%d,%d\n" x y
