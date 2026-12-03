let count_step total ch =
  let at = total mod 6 in
  let step =
    match ch with
    | 'o' -> 1
    | 'y' -> 2
    | 'g' -> 3
    | 'b' -> 4
    | 'v' -> 5
    | 'r' -> 0
    | _ -> 0
  in
  let delta = step - at in
  let go = if delta > 0 then delta else delta + 6 in
  total + go

let calculate_step line = line |> String.to_seq |> Seq.fold_left count_step 0

let letter_rank ch =
  match ch with
  | 'r' -> 6
  | 'v' -> 5
  | 'b' -> 4
  | 'g' -> 3
  | 'y' -> 2
  | 'o' -> 1
  | _ -> 0

let calculate_optimal_step line =
  line |> String.to_seq |> List.of_seq
  |> List.stable_sort (fun a b -> Int.compare (letter_rank b) (letter_rank a))
  |> List.fold_left count_step 0

let () =
  let input = In_channel.with_open_text Sys.argv.(1) In_channel.input_all in
  let lines = String.split_all ~sep:"\n" input in

  lines |> List.map calculate_step
  |> List.iter (fun step -> Printf.printf "%d\n" step);

  lines
  |> List.map calculate_optimal_step
  |> List.iter (fun step -> Printf.printf "%d\n" step)
