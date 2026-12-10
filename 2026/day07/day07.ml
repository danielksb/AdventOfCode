let input = In_channel.with_open_text "input.txt" In_channel.input_lines

(* let input =
  {|A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B|}
  |> String.split_on_char '\n' *)

module StringMap = Map.Make (String)

module Command = struct
  type t =
    | At of int * int
    | From of int * int * string
    | Between of string * string
    | InLineForward of string * string
    | InLineBackward of string * string

  let to_string cmd =
    match cmd with
    | At (x, y) -> Printf.sprintf "is at (%d, %d)" x y
    | From (x, y, t) -> Printf.sprintf "is (%d,%d) from %s" x y t
    | Between (x, y) -> Printf.sprintf "is between %s and %s" x y
    | InLineForward (x, y) -> Printf.sprintf "is in line of %s -> %s" x y
    | InLineBackward (x, y) -> Printf.sprintf "is in line of %s <- %s" x y
end

let matches_isat line =
  Scanf.sscanf_opt line "%[^ ] is at %d,%d" (fun s x y ->
      (s, Command.At (x, y)))

let matches_from line =
  Scanf.sscanf_opt line "%[^ ] is %d,%d from %[^ ]" (fun s x y t ->
      (s, Command.From (x, y, t)))

let matches_between line =
  Scanf.sscanf_opt line "%[^ ] is between %[^ ] and %[^ ]" (fun s x y ->
      (s, Command.Between (x, y)))

let revert_cmd (s, cmd) =
  match cmd with
  | Command.At (x, y) -> [ (s, Command.At (x, y)) ]
  | Command.From (x, y, t) -> [ (t, Command.From (-x, -y, s)) ]
  | Command.Between (x, y) ->
      [ (y, Command.InLineForward (x, s)); (x, Command.InLineBackward (s, y)) ]
  | _ ->
      raise
      @@ Invalid_argument ("cannot invert command " ^ Command.to_string cmd)

exception NoMatch of string

let parse_line line =
  match
    [ matches_isat; matches_between; matches_from ]
    |> List.find_map (fun fn -> fn line)
  with
  | None -> raise @@ NoMatch line
  | Some cmds -> cmds

let rec search cache cmds node =
  let find_node cmd =
    (* Printf.printf "> %s %s\n" node (Command.to_string cmd); *)
    match cmd with
    | Command.At (x, y) ->
        let coord = (x, y) in
        (coord, StringMap.add node coord cache)
    | Command.From (dx, dy, t) ->
        let (tx, ty), new_cache = search cache cmds t in
        let coord = (tx + dx, ty + dy) in
        (coord, StringMap.add node coord new_cache)
    | Command.Between (a, b) ->
        let (ax, ay), new_cache_a = search cache cmds a in
        let (bx, by), new_cache_b = search cache cmds b in
        let tx = (ax + bx) / 2 in
        let ty = (ay + by) / 2 in
        let coord = (tx, ty) in
        ( coord,
          StringMap.add_seq (StringMap.to_seq new_cache_a) new_cache_b
          |> StringMap.add node coord )
    | Command.InLineForward (a, b) ->
        let (ax, ay), new_cache_a = search cache cmds a in
        let (bx, by), new_cache_b = search cache cmds b in
        let tx = (bx * 2) - ax in
        let ty = (by * 2) - ay in
        let coord = (tx, ty) in
        ( coord,
          StringMap.add_seq (StringMap.to_seq new_cache_a) new_cache_b
          |> StringMap.add node coord )
    | Command.InLineBackward (a, b) ->
        let (ax, ay), new_cache_a = search cache cmds a in
        let (bx, by), new_cache_b = search cache cmds b in
        let tx = (ax * 2) - bx in
        let ty = (ay * 2) - by in
        let coord = (tx, ty) in
        ( coord,
          StringMap.add_seq (StringMap.to_seq new_cache_a) new_cache_b
          |> StringMap.add node coord )
  in

  match StringMap.find_opt node cache with
  | Some coord -> (coord, cache)
  | None -> (
      let cmd_opt = StringMap.find_opt node cmds in
      match cmd_opt with
      | None -> raise @@ Invalid_argument ("cannot find cmd for " ^ node)
      | Some cmd -> find_node cmd)

let solve_part1 cmds =
  let (x, y), _ = search StringMap.empty cmds "SHOVEL" in
  Printf.printf "Part 1: (%d, %d)" x y

let cmd_insert map (node, cmd) =
  match StringMap.find_opt node map with
  | Some cmds -> StringMap.add node (Seq.cons cmd cmds) map
  | None -> StringMap.add node (Seq.singleton cmd) map

module StringSet = Set.Make (String)

let search2 (multimap : Command.t Seq.t StringMap.t) (node : string) =
  let multimap_find node = StringMap.find_opt node multimap |> Option.map List.of_seq |> Option.value ~default:[] in
  let rec find_node (visited : StringSet.t) (node : string) (depth: int) =
    (* Printf.printf "> find %*s\n" depth node; *)
    if StringSet.mem node visited then None
    else
    let exec_cmd visited cmd =
      (* Printf.printf "exec %s %s\n" node (Command.to_string cmd); *)
      let ( let* ) = Option.bind in
      match cmd with
      | Command.At (x, y) ->
          let coord = (x, y) in
          (* Printf.printf "> found %s" node; *)
          Some coord
      | Command.From (dx, dy, t) ->
          find_node (StringSet.add node visited) t (depth + 1)
          |> Option.map (fun (tx, ty) ->
              let coord = (tx + dx, ty + dy) in
              coord)
      | Command.Between (a, b) ->
          let* ax, ay = find_node (StringSet.add node visited) a (depth + 1)in
          let* bx, by = find_node (StringSet.add node visited) b (depth + 1)in
          let tx = (ax + bx) / 2 in
          let ty = (ay + by) / 2 in
          let coord = (tx, ty) in
          Some coord
      | Command.InLineForward (a, b) ->
          let* ax, ay = find_node (StringSet.add node visited) a (depth + 1)in
          let* bx, by = find_node (StringSet.add node visited) b (depth + 1)in
          let tx = (bx * 2) - ax in
          let ty = (by * 2) - ay in
          let coord = (tx, ty) in
          Some coord
      | Command.InLineBackward (a, b) ->
          let* ax, ay = find_node (StringSet.add node visited) a (depth + 1)in
          let* bx, by = find_node (StringSet.add node visited) b (depth + 1)in
          let tx = (ax * 2) - bx in
          let ty = (ay * 2) - by in
          let coord = (tx, ty) in
          Some coord
    in
    let candidates = multimap_find node in
    (* Printf.printf "candidates> %s %s\n" node (List.map Command.to_string candidates |> String.concat ","); *)
    let result = List.find_map (exec_cmd visited) candidates in
    result
  in
  find_node StringSet.empty node 0

let cmdmap_keys_to_string (m: Command.t Seq.t StringMap.t) =
  StringMap.to_list m
  |> List.map fst
  |> String.concat ","

let cmdseq_to_string (s: Command.t Seq.t) =
  Seq.map Command.to_string s |> List.of_seq |> String.concat ","

let cmdseq_to_multimap s = Seq.fold_left cmd_insert StringMap.empty s

let coord_to_string (x, y) = Printf.sprintf "(%d, %d)" x y

let main =
  (* let cmds = input |> List.map parse_line |> StringMap.of_list in *)
  (* solve_part1 cmds; *)

  let mcmds = List.map parse_line input
              |> List.concat_map (fun cmd -> cmd :: revert_cmd cmd)
              |> List.to_seq
              |> cmdseq_to_multimap in
  let coord = search2 mcmds "X" in
  Printf.printf "Part 02: %s\n" (coord |> Option.map coord_to_string |> Option.value ~default:"Not found");
