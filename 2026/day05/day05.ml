module Button = struct
  type t =
    | Num of int
    | Mul of int
    | Div of int
    | Replace of int * int
    | Oct
    | Bksp

  let apply state btn =
    match btn with
    | Num a -> if state == 0 then a else (state * 10) + a
    | Mul a -> state * a
    | Div a -> state / a
    | Replace (a, b) ->
        let ac = String.get (string_of_int a) 0 in
        let bc = String.get (string_of_int b) 0 in
        string_of_int state
        |> String.map (fun x -> if x == ac then bc else x)
        |> int_of_string
    | Oct -> Printf.sprintf "%o" state |> int_of_string
    | Bksp -> state / 10

  let apply2 state btn =
    let res = apply state btn in
    if res > 9999 then state else res

  let to_string btn =
    match btn with
    | Num a -> Printf.sprintf "[%d]" a
    | Mul a -> Printf.sprintf "[*%d]" a
    | Div a -> Printf.sprintf "[/%d]" a
    | Replace (a, b) -> Printf.sprintf "[%d->%d]" a b
    | Oct -> "[oct]"
    | Bksp -> "[bksp]"
end

let parse_buttons code = code |> String.split_on_char ' '

let btn_combinations list =
  let rec loop k =
    if k == 0 then [ [] ]
    else
      List.concat_map
        (fun x -> List.map (fun rest -> x :: rest) (loop (k - 1)))
        list
  in
  loop 1 @ loop 2 @ loop 3

let solve_part1 btns =
  let all_combs = btn_combinations btns in
  let all_res =
    all_combs
    |> List.map (fun xs ->
        let res = List.fold_left Button.apply 0 xs in
        let btn_str = List.map Button.to_string xs |> String.concat " " in
        (res, btn_str))
  in
  all_res
  |> List.sort_uniq (fun (a, _) (b, _) -> Int.compare a b)
  |> List.iter (fun (res, btns) -> Printf.printf "%d: %s\n" res btns);
  all_res
  |> List.sort_uniq (fun (a, _) (b, _) -> Int.compare a b)
  |> List.map fst |> List.fold_left Int.add 0

let next_btns all_btns state =
  all_btns
  |> List.filter_map (fun btn ->
      let new_state = Button.apply2 state btn in
      if new_state = state then None else Some new_state)

module IntSet = Set.Make (Int)

let print_int_list ints =
  Printf.printf "%s\n" (List.map string_of_int ints |> String.concat ",")

let solve_part2 btns =
  let rec search explored_states open_states =
    (* print_int_list (IntSet.to_list open_states); *)
    if IntSet.is_empty open_states then explored_states
    else
      let state = IntSet.choose open_states in
      let new_explored_states = IntSet.add state explored_states in
      let next_states =
        next_btns btns state
        |> List.filter (fun s -> IntSet.mem s explored_states = false)
      in
      let new_open_states =
        open_states |> IntSet.remove state
        |> IntSet.add_seq (List.to_seq next_states)
      in
      search new_explored_states new_open_states
  in
  let all_states = search IntSet.empty (IntSet.singleton 0) in
  IntSet.fold Int.add all_states 0

let main =
  let btns = Button.[ Num 9; Mul 9; Div 2; Replace (1, 9); Oct; Bksp ] in
  solve_part1 btns |> Printf.printf "Part 01: %d\n";
  solve_part2 btns |> Printf.printf "Part 02: %d\n"
