let range a b = Seq.init (max 0 (b - a)) (fun i -> a + i)
let choices = List.to_seq [ 'r'; 'o'; 'y'; 'g'; 'b'; 'v' ]

let barcode_eq barcode_a barcode_b =
  Seq.for_all2
    (fun c_a c_b -> c_a = c_b || c_a = '?' || c_b = '?')
    (String.to_seq barcode_a) (String.to_seq barcode_b)

let rec expand_chars = function
  | [] -> Seq.return []
  | '?' :: rest ->
      Seq.concat_map
        (fun v -> Seq.map (fun tail -> v :: tail) (expand_chars rest))
        choices
  | c :: rest -> Seq.map (fun tail -> c :: tail) (expand_chars rest)

let expand_string s =
  s |> String.to_seq |> List.of_seq |> expand_chars
  |> Seq.map (fun cs -> cs |> List.to_seq |> String.of_seq)

let solve_barcode barcode =
  let n = String.length barcode in
  let is_good_part part =
    let k = String.length part in
    Seq.init
      ((n + k - 1) / k)
      (fun i -> String.sub barcode (i * k) (min k (n - (i * k))))
    |> Seq.for_all (barcode_eq part)
  in

  let is_good_k k =
    expand_string (String.sub barcode 0 k) |> Seq.exists is_good_part
  in

  match range 1 (String.length barcode) |> Seq.find is_good_k with
  | Some i -> i
  | None -> n

let solve barcodes =
  barcodes |> List.map solve_barcode |> List.fold_left ( + ) 0

let () =
  let lines = In_channel.with_open_text "input.txt" In_channel.input_lines in
  Printf.printf "%d" (solve lines)
