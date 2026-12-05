module Button = struct
    type t = Num of int
          | Mul of int
          | Div of int
          | Replace of int * int
          | Oct
          | Bksp

  let apply state btn =
    match btn with
      | Num a -> if state == 0 then a else state * 10 + a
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
    if k == 0 then [[]] else
      List.concat_map (fun x -> List.map (fun rest -> x :: rest ) (loop ( k - 1)))
                      list
  in loop 1 @ loop 2 @ loop 3

let solve_part01 btns = 
  let all_combs = btn_combinations btns in
  let all_res = all_combs |> List.map (fun xs -> 
      let res = List.fold_left Button.apply 0 xs in
      let btn_str = List.map Button.to_string xs |> String.concat " " in
      (res, btn_str)) in
  all_res
      |> List.sort_uniq (fun (a, _) (b, _) -> Int.compare a b)
      |> List.iter (fun (res, btns) -> Printf.printf "%d: %s\n" res btns);
  all_res
      |> List.sort_uniq (fun (a, _) (b, _) -> Int.compare a b)
      |> List.map fst
      |> List.fold_left Int.add 0

let main =
  let btns = Button.[Num 9; Mul 9; Div 2; Replace (1, 9); Oct; Bksp] in
  solve_part01 btns |> Printf.printf "Part 01: %d\n"

