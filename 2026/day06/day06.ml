let input = In_channel.with_open_text "input.txt" In_channel.input_lines

let parse_line line =
  let parts = String.split_on_char '-' line in
  let from_val = List.nth parts 0 |> int_of_string in
  let to_val =
    List.nth parts 1 |> String.split_on_char ',' |> List.map int_of_string
  in
  (from_val, to_val)

module Manual = Map.Make (Int)

let insert_instruction from_val to_vals manual =
  match Manual.find_opt from_val manual with
  | None -> Manual.add from_val to_vals manual
  | Some existing_vals ->
      let new_vals = List.append existing_vals to_vals in
      Manual.add from_val new_vals manual

let create_manual input =
  let add_instructions ins manual =
    List.fold_left
      (fun m (from_val, to_val) -> insert_instruction from_val to_val m)
      manual ins
  in
  let swap_val_key (from_val, to_val) =
    List.map (fun tv -> (tv, List.singleton from_val)) to_val
  in
  let init_instructions = List.map parse_line input in
  let other_direction = List.concat_map swap_val_key init_instructions in
  add_instructions (List.append init_instructions other_direction) Manual.empty


let print_manual manual =
  manual |> Manual.iter (fun f t ->
      Printf.printf "%d -> %s\n" f
        (t |> List.map string_of_int |> String.concat ","))

module IntSet = Set.Make(Int)

let rec solve_part1 manual =
  let keys manual =
    manual |> Manual.to_seq |> Seq.map fst |> IntSet.of_seq
  in
  let is_edge from_val to_vals = List.length to_vals <= 3 in
  let (edges_man, candidates_man) = Manual.partition is_edge manual in
  let edges_points = keys edges_man in
  let is_not_edge_point v =IntSet.mem v edges_points = false
  in
  let candidates = Manual.map (List.filter is_not_edge_point) candidates_man in
  Printf.printf "> %d\n" (Manual.cardinal candidates);
  if Manual.cardinal candidates = 1 then Manual.choose candidates |> fst else solve_part1 candidates



let main =
  let manual = create_manual input in
  print_manual manual;
  solve_part1 manual |> Printf.printf "Part 01: %d\n"
