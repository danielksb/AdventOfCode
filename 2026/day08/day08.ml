let string_revert str =
  String.split_all ~sep:"" str |> List.rev |> String.concat ""

let expand_seed seed size =
  let rec loop seed step =
    if String.length seed > size then seed
    else
      let new_part = String.sub seed (step - 1) step in
      let rev_part = string_revert new_part in
      loop (seed ^ rev_part) (step + 1)
  in
  loop seed 1

let solve_part1 seed start length =
  let full_seed = expand_seed seed (start + length) in
  String.sub full_seed (start - 1) length

let sum steps = (steps + 1) * steps / 2

let steps len i =
  let n = i - len + 1 in
  (sqrt (float_of_int (1 + (8 * n))) -. 1.) /. 2. |> Float.ceil |> int_of_float

let rec search_index len i =
  if i < len then i
  else
    let step_i = steps len i in
    let sum_i = sum step_i in
    let current_length = sum_i + len in
    let last_index = current_length - 1 in
    let skipped_chars = step_i - 1 in
    let pos_in_selection = last_index - i in
    let origin_index = skipped_chars + pos_in_selection in
    (* Printf.printf "> i = %d\n" i; *)
    search_index len origin_index

(* range from 1 to n *)
let range n = Iarray.init n (fun x -> x + 1)

let solve_part2 seed start length =
  let indexes = range length |> Iarray.map (fun n -> n + start - 2) in
  let original_indexes =
    Iarray.map (search_index (String.length seed)) indexes
  in
  let code =
    original_indexes
    |> Iarray.map (fun i -> String.get seed i)
    |> Iarray.to_seq |> String.of_seq
  in
  code

let main =
  let seed = "abcde" in
  let start = 60 in
  let length = 8 in
  Printf.printf "%s\n" (solve_part1 seed start length);
  let start = start + 100000000000000 in
  Printf.printf "%s\n" (solve_part2 seed start length)
