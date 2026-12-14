let reverse_string s =
  let n = String.length s in
  String.init n (fun i -> s.[n - 1 - i])

let solve seed start length =
  let rec aux s n =
    if String.length s >= start + length then String.sub s (start-1) length
    else aux (s ^ reverse_string (String.sub s (n - 1) n)) (n + 1)
  in
  aux seed 1

let () =
  let text = In_channel.with_open_text "input.txt" In_channel.input_all in
  let seed, start, length =
    Scanf.sscanf text "Seed: %s\nPassword start: %d\nPassword length: %d"
      (fun a b c -> (a, b, c))
  in
  Printf.printf "%s\n" (solve seed start length)
