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

let range n = Iarray.init (n + 1) (fun i -> n - i)
let possible_solutions n =
  let a = range n |> Iarray.mapi (fun v i -> (v, i)) in
  let b = range n |> Iarray.mapi (fun v i -> (-v, i)) in
  let c = range n |> Iarray.mapi (fun v i -> (-v, -i)) in
  let d = range n |> Iarray.mapi (fun v i -> (v, -i)) in
  Iarray.concat [a; b; c; d;]

module PointSet = Set.Make (struct
  type t = int * int

  let compare = compare
end)

let point_to_string (x, y) = Printf.sprintf "(%d,%d)" x y

let pointset_to_string pointset =
  pointset |> PointSet.to_list |> List.map point_to_string |> String.concat ","

let find_distances manual start target =
  let rec loop queue visited =
    match queue with
    | [] -> None
    | (point, steps) :: rest ->
        if point = target then Some steps
        else
          let next_points = Manual.find point manual in
          let new_steps = steps + 1 in
          let new_queue, new_visited =
            List.fold_left
              (fun (q, v) new_point ->
                if IntSet.mem new_point v then (q, v)
                else (q @ [ (new_point, new_steps) ], IntSet.add new_point v))
              (rest, visited) next_points
          in
          loop new_queue new_visited
  in
  loop [ (start, 0) ] (IntSet.singleton start)

let rec reduce_pointsets = function
    | [] -> PointSet.empty
    | [x] -> x
    | x::xs -> List.fold_left PointSet.inter x xs

(* finds the distance between target and known positions and returns all possible positions*)
let find_possible_positions manual known_positions target =
  let candidates = known_positions
  |> List.map (fun (point, (x, y)) ->
      let min_dist = find_distances manual point target |> Option.get in
      let possible_solutions = possible_solutions min_dist in
      let possible_points =
        possible_solutions |> Iarray.map (fun (tx, ty) -> (tx + x, ty + y))
      in
      PointSet.of_seq @@ Iarray.to_seq possible_points)
  in
  reduce_pointsets candidates

let find_more_known_points manual known_points amount =
  let keys manual = manual |> Manual.to_seq |> Seq.map fst |> IntSet.of_seq in
  let all_nodes = keys manual |> IntSet.remove 1 |> IntSet.remove 2 |> IntSet.remove 3 in

  let more_points = IntSet.to_seq all_nodes |> Seq.filter_map (fun point ->
    let possible_positions = find_possible_positions manual known_points point in
    if PointSet.cardinal possible_positions = 1 then Some (point, PointSet.choose possible_positions) else None
  )
  in
  more_points |> Seq.take amount |> List.of_seq

let solve_part2 manual =
  (* let points = [ (1, (11, 20)); (2, (10, 22)); (3, (12, 20)) ] in
  let target = 7 in *)
  let points = [ (1, (47, 30)); (2, (29, 59)); (3, (56, 35)) ] in
  let target = 2026 in
  (* let possible_solutions = find_possible_positions manual points target in
  Printf.printf "possible positions for original points: %s\n" (pointset_to_string possible_solutions); *)
  let more_points = find_more_known_points manual points 5 in
  let new_points = List.append points more_points in
  let possible_solutions = find_possible_positions manual new_points target in
  pointset_to_string possible_solutions


let main =
  let manual = create_manual input in
  solve_part1 manual |> Printf.printf "Part 01: %d\n";
  solve_part2 manual |> Printf.printf "Part 02: %s\n"
