let graph = Hashtbl.create 2048

let add_edge a b =
  Hashtbl.add graph a b;
  Hashtbl.add graph b a

let neighbors a = Hashtbl.find_all graph a

let solve () =
  let nodes =
    graph |> Hashtbl.to_seq_keys |> List.of_seq |> List.sort_uniq compare
  in

  let eccentricity start =
    let q = Queue.create () in
    let seen = Hashtbl.create 2048 in
    Queue.push (start, 0) q;
    Hashtbl.replace seen start ();
    let rec loop max_d =
      if Queue.is_empty q then max_d
      else
        let node, d = Queue.pop q in
        neighbors node
        |> List.iter (fun b ->
            if not (Hashtbl.mem seen b) then begin
              Hashtbl.replace seen b ();
              Queue.push (b, d + 1) q
            end);
        loop (max max_d d)
    in
    loop 0
  in

  let _, center_node =
    nodes |> List.map (fun node -> (eccentricity node, node)) |> function
    | [] -> failwith "empty"
    | h :: t -> List.fold_left min h t
  in

  center_node

let () =
  let lines = In_channel.with_open_text "input.txt" In_channel.input_lines in
  lines
  |> List.iter (fun line ->
      match String.split_on_char '-' line with
      | [ a; rest ] ->
          rest |> String.trim |> String.split_on_char ','
          |> List.iter (fun b -> add_edge (int_of_string a) (int_of_string b))
      | _ -> ());
  Printf.printf "%d\n" (solve ())
