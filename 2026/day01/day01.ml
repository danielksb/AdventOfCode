let input = In_channel.with_open_text "test_input.txt" In_channel.input_lines

module StringMap = Map.Make(String)

let count map key =
  match StringMap.find_opt key map with
  | Some(count) -> StringMap.add key (count + 1) map
  | None -> StringMap.add key 1 map

let counts = List.fold_left count StringMap.empty input

let highest_keys = counts
  |> StringMap.to_list
  |> List.sort (fun (_, left) (_, right) -> Int.compare right left)
  |> List.take 3
  |> List.map fst

let lowest_keys = counts
  |> StringMap.to_list
  |> List.sort (fun (_, left) (_, right) -> Int.compare left right)
  |> List.take 3
  |> List.map fst

let result values = List.fold_left
  (fun res key -> res * int_of_string key) 1 values

let part1 = result highest_keys
let part2 = result lowest_keys

let main =
  Printf.printf "part 01: %d\npart 02: %d\n" part1 part2
