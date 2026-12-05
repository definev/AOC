module Point = struct
  type t = { x : int; y : int }

  let make x y = { x; y }
  let sub a b = make (a.x - b.x) (a.y - b.y)
  let compare : t -> t -> int = Stdlib.compare
end

module PointSet = Set.Make (Point)

module Square = struct
  type t = { tl : Point.t; br : Point.t }

  let make tl br = { tl; br }
  let from tl square = { tl; br = { x = tl.x + square; y = tl.y + square } }
  let tr square = Point.make square.tl.x square.br.y
  let bl square = Point.make square.br.x square.tl.y
  let compare : t -> t -> int = Stdlib.compare
end

let parse_points input =
  input |> String.split_on_char '\n'
  |> List.fold_left
       (fun (points, _y) line ->
         let row =
           line |> String.to_seqi
           |> Seq.fold_left
                (fun acc (x, ch) ->
                  if ch = '#' then Point.make x _y :: acc else acc)
                []
           |> List.rev
         in
         (List.rev_append row points, _y + 1))
       ([], 0)
  |> fst |> List.rev |> PointSet.of_list

let count_square points =
  let max_square = PointSet.cardinal points in
  let rec count_square size total =
    if size > max_square then total
    else
      let count =
        PointSet.fold
          (fun point acc ->
            let square = Square.from point size in
            if
              PointSet.mem square.tl points
              && PointSet.mem square.br points
              && PointSet.mem (Square.bl square) points
              && PointSet.mem (Square.tr square) points
            then acc + 1
            else acc)
          points 0
      in
      count_square (size + 1) (total + count)
  in
  count_square 2 0

let count_rotated_square points =
  PointSet.fold
    (fun p1 total ->
      PointSet.fold
        (fun p2 total ->
          if p1 = p2 then total
          else
            let delta = Point.sub p1 p2 in
            if delta.x mod 2 = 0 = (delta.y mod 2 = 0) then
              let p3 =
                Point.make
                  ((p1.x + p2.x - delta.y) / 2)
                  ((p1.y + p2.y + delta.x) / 2)
              in
              let p4 =
                Point.make
                  ((p1.x + p2.x + delta.y) / 2)
                  ((p1.y + p2.y - delta.x) / 2)
              in
              if PointSet.mem p3 points && PointSet.mem p4 points then total + 1
              else total
            else total)
        points total)
    points 0
  / 4

let () =
  let input = In_channel.with_open_text Sys.argv.(1) In_channel.input_all in
  let points = parse_points input in

  print_int (count_square points);
  print_newline ();
  print_int (count_rotated_square points);
