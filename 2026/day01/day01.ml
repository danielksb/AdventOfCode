let input = In_channel.with_open_text "input.txt" In_channel.input_lines

module StringMap = Map.Make(String)

let count map key =
  match StringMap.find_opt key map with
  | Some(count) -> StringMap.add key (count + 1) map
  | None -> StringMap.add key 1 map

let counts = List.fold_left count StringMap.empty input
  |> StringMap.to_list
  |> List.sort (fun (_, left) (_, right) -> Int.compare right left)
  |> List.map (fun x -> fst x |> int_of_string)


let product values = List.fold_left Int.mul 1 values

let take_last n l = List.drop ((List.length l) - n) l

let part1 = counts |> List.take 3 |> product 
let part2 = counts |> take_last 3 |> product

let main =
  Printf.printf "part 01: %d\npart 02: %d\n" part1 part2
