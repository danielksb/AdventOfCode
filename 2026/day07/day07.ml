let input = In_channel.with_open_text "input.txt" In_channel.input_lines

(* let input = {|A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B|} |> String.split_on_char '\n' *)

module StringMap = Map.Make (String)

module Command = struct
  type t =
    | At of int * int
    | From of int * int * string
    | Between of string * string

  let to_string cmd =
    match cmd with
    | At (x, y) -> Printf.sprintf "is at (%d, %d)" x y
    | From (x, y, t) -> Printf.sprintf "is (%d,%d) from %s" x y t
    | Between (x, y) -> Printf.sprintf "is between %s and %s" x y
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

exception NoMatch of string

let parse_line line =
  match
    [ matches_isat; matches_between; matches_from ]
    |> List.find_map (fun fn -> fn line)
  with
  | None -> raise @@ NoMatch line
  | Some (from, cmd) -> (from, cmd)

let rec search cmds node =
  let cmd_opt = StringMap.find_opt node cmds in
  match cmd_opt with
  | None -> raise @@ NoMatch ("cmd " ^ node)
  | Some cmd -> (
      (* Printf.printf "> %s\n" (Command.to_string cmd); *)
      match cmd with
      | Command.At (x, y) -> (x, y)
      | Command.From (dx, dy, t) ->
          let tx, ty = search cmds t in
          (tx + dx, ty + dy)
      | Command.Between (a, b) ->
          let ax, ay = search cmds a in
          let bx, by = search cmds b in
          let tx = (ax + bx) / 2 in
          let ty = (ay + by) / 2 in
          (tx, ty))

let solve_part1 cmds =
  let x, y = search cmds "SHOVEL" in
  Printf.printf "Part 1: (%d, %d)" x y

let main =
  let cmds = input |> List.map parse_line |> StringMap.of_list in
  (* cmds |> StringMap.to_list |> List.iter (fun (s, cmd) -> Printf.printf "%s %s\n" s (Command.to_string cmd)); *)
  let x, y = search cmds "X" in
  Printf.printf "Part 1: (%d, %d)" x y
