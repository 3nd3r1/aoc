let range a b = Seq.init (max 0 (b - a)) (fun i -> a + i)

let solve grid =
  let n = Array.length grid in
  let m = String.length grid.(0) in

  let is_tree i j = grid.(i).[j] = '#' in
  let squares i j =
    let max_k = min (n - i) (m - j) in
    range 1 max_k
    |> Seq.concat_map (fun k ->
        range 0 k
        |> Seq.filter (fun o ->
            is_tree i (j + o)
            && is_tree (i + o) (j + k)
            && is_tree (i + k - o) j
            && is_tree (i + k) (j + k - o)))
    |> Seq.length
  in

  range 0 n
  |> Seq.concat_map (fun i -> range 0 m |> Seq.map (fun j -> squares i j))
  |> Seq.fold_left ( + ) 0

let () =
  let lines = In_channel.with_open_text "input.txt" In_channel.input_lines in
  let grid = Array.of_list lines in
  let ans = solve grid in
  Printf.printf "%d\n" ans
