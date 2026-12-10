
let string_revert str =
  String.split_all ~sep:"" str |> List.rev |> String.concat ""

let expand_seed seed size =
  let rec loop seed step =
    if String.length seed > size then seed
    else
      let new_part = String.sub seed (step - 1) (step) in
      let rev_part = string_revert new_part in
      loop (seed ^ rev_part) (step + 1)
  in
  loop seed 1

let solve_part1 seed start length =
  let full_seed = (expand_seed seed (start + length)) in
  String.sub full_seed (start - 1) length

let main =
  let seed = "abcde" in
  let start = 60 in
  let length = 8 in
  Printf.printf "%s\n" (solve_part1 seed start length)
