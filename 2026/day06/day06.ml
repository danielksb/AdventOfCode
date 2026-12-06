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
  manual
  |> Manual.iter (fun f t ->
      Printf.printf "%d -> %s\n" f
        (t |> List.map string_of_int |> String.concat ","))

module IntSet = Set.Make (Int)

let rec solve_part1 manual =
  let keys manual = manual |> Manual.to_seq |> Seq.map fst |> IntSet.of_seq in
  let is_edge from_val to_vals = List.length to_vals <= 3 in
  let edges_man, candidates_man = Manual.partition is_edge manual in
  let edges_points = keys edges_man in
  let is_not_edge_point v = IntSet.mem v edges_points = false in
  let candidates = Manual.map (List.filter is_not_edge_point) candidates_man in
  Printf.printf "> %d\n" (Manual.cardinal candidates);
  if Manual.cardinal candidates = 1 then Manual.choose candidates |> fst
  else solve_part1 candidates

let rec find_distances manual target visited_points point steps =
  let next_points =
    Manual.find point manual
    |> List.filter (fun v -> IntSet.mem v visited_points = false)
  in
  if target = point then [ steps ]
  else
    let new_visited_points = IntSet.add point visited_points in
    (* Printf.printf "> (%d, %d) = %s\n" point steps (next_points |> List.map string_of_int |> String.concat ","); *)
    let new_steps = steps + 1 in
    next_points
    |> List.concat_map (fun new_point ->
        find_distances manual target new_visited_points new_point new_steps)

let range n = List.init (n + 1) Fun.id
let possible_solutions n = range n |> List.rev |> List.mapi (fun v i -> (v, i))

module PointSet = Set.Make (struct
  type t = int * int

  let compare = compare
end)

let point_to_string (x, y) = Printf.sprintf "(%d,%d)" x y

let solve_part2 manual =
  (* let points = [ (1, (11, 20)); (2, (10, 22)); (3, (12, 20)) ] in *)
  (* let target = 7 in *)
  let points = [ (1, (47, 30)); (2, (29, 59)); (3, (56, 35)) ] in
  let target = 2026 in
  let candidates =
    points
    |> List.map (fun (point, (x, y)) ->
        let all_dists = find_distances manual point IntSet.empty target 0 in
        let min_dist = all_dists |> List.sort compare |> List.hd in
        let possible_solutions = possible_solutions min_dist in
        let possible_points =
          possible_solutions |> List.map (fun (tx, ty) -> (tx + x, ty + y))
        in
        possible_points |> List.map point_to_string |> String.concat "," |> Printf.printf "possible solutions: %s\n";
        Out_channel.flush_all ();
        PointSet.of_list possible_points)
  in
  let candAB = PointSet.inter (List.nth candidates 0) (List.nth candidates 1) in
  let candBC = PointSet.inter (List.nth candidates 1) (List.nth candidates 2) in
  let cand = PointSet.inter candAB candBC in
  cand |> PointSet.to_list |> List.map point_to_string |> String.concat ","

let main =
  let manual = create_manual input in
  (* print_manual manual; *)
  (* solve_part1 manual |> Printf.printf "Part 01: %d\n"; *)
  solve_part2 manual |> Printf.printf "Part 02: %s\n";
