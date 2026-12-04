let range a b = Seq.init (max 0 (b - a)) (fun i -> a + i)

let solve barcode =
  let n = String.length barcode in

  let merge barcode_a barcode_b =
    Seq.map2
      (fun c_a c_b ->
        match (c_a, c_b) with
        | '?', c | c, '?' -> c
        | c_a, c_b when c_a = c_b -> c_a
        | _ -> 'x')
      (String.to_seq barcode_a) (String.to_seq barcode_b)
    |> String.of_seq
  in

  let is_good_k k =
    Seq.init
      ((n + k - 1) / k)
      (fun i -> String.sub barcode (i * k) (min k (n - (i * k))))
    |> Seq.fold_left merge (String.make k '?')
    |> String.for_all (( <> ) 'x')
  in

  match range 1 (String.length barcode) |> Seq.find is_good_k with
  | Some i -> i
  | None -> n

let () =
  let text =
    In_channel.with_open_text "input.txt" In_channel.input_all
    |> String.replace_all ~sub:"\n" ~by:""
  in

  Printf.printf "%d" (solve text)
