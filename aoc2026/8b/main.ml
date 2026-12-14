let range a b = Seq.init (max 0 (b - a)) (fun i -> a + i)

let solve seed start length =
  let seed_length = String.length seed in
  let start = start + 100000000000000 in
  let n_of_id id =
    if id < seed_length then 0
    else
      let id = id - seed_length in
      1 + int_of_float ((sqrt (float_of_int ((8 * id) + 1)) -. 1.0) /. 2.0)
  in

  let rec find_char i =
    let n = n_of_id i in
    if n = 0 then seed.[i]
    else
      let n_i = i - seed_length - ((n - 1) * n / 2) in
      find_char ((2 * (n - 1)) - n_i)
  in

  range (start - 1) (start + length - 1) |> Seq.map find_char |> String.of_seq

let () =
  let text = In_channel.with_open_text "input.txt" In_channel.input_all in
  let seed, start, length =
    Scanf.sscanf text "Seed: %s\nPassword start: %d\nPassword length: %d"
      (fun a b c -> (a, b, c))
  in
  Printf.printf "%s\n" (solve seed start length)
