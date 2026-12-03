module StringMap = Map.Make (String)

let top_three ~descending counts =
  counts |> StringMap.bindings
  |> List.stable_sort (fun (_, a) (_, b) ->
      if descending then Int.compare b a else Int.compare a b)
  |> List.take 3
  |> List.map (fun (t, _) -> int_of_string t)

let product numbers = List.fold_left ( * ) 1 numbers

let count_num input =
  input
  |> String.split_all ~sep:"\n" ~drop:(String.equal "")
  |> List.fold_left
       (fun counts text ->
         StringMap.update text
           (function None -> Some 1 | Some count -> Some (count + 1))
           counts)
       StringMap.empty

let () =
  let count_map =
    In_channel.with_open_text Sys.argv.(1) In_channel.input_all |> count_num
  in

  count_map |> top_three ~descending:true |> product |> Printf.printf "%d\n";
  count_map |> top_three ~descending:false |> product |> Printf.printf "%d\n"
