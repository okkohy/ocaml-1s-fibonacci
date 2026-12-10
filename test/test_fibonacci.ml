let check_result label ~index ~value ~elapsed_ns (actual : Fibonacci_core.result) =
  if actual.index <> index || not (Z.equal actual.value (Z.of_string value))
     || actual.elapsed_ns <> elapsed_ns
  then
    failwith
      (Printf.sprintf "%s: expected F(%d) = %s at %Ld ns; got F(%d) = %s at %Ld ns"
         label index value elapsed_ns actual.index (Z.to_string actual.value)
         actual.elapsed_ns)

let check_known_value index value =
  let timestamp = ref 99L in
  let now_ns () =
    timestamp := Int64.succ !timestamp;
    !timestamp
  in
  let budget_ns = Int64.of_int index in
  Fibonacci_core.within_budget ~now_ns ~budget_ns
  |> check_result "completion at deadline" ~index ~value ~elapsed_ns:budget_ns

let check_deadline_overrun () =
  let samples = Queue.of_seq (List.to_seq [ 100L; 102L; 105L; 109L ]) in
  let now_ns () = Queue.take samples in
  Fibonacci_core.within_budget ~now_ns ~budget_ns:8L
  |> check_result "discard completion after deadline" ~index:2 ~value:"1"
       ~elapsed_ns:9L

let check_first_completion_too_late () =
  let samples = Queue.of_seq (List.to_seq [ 110L; 120L ]) in
  let now_ns () = Queue.take samples in
  Fibonacci_core.within_budget ~now_ns ~budget_ns:5L
  |> check_result "first completion after deadline" ~index:0 ~value:"0"
       ~elapsed_ns:10L

let check_negative_budget () =
  let now_ns () = failwith "negative budget should not read the clock" in
  match Fibonacci_core.within_budget ~now_ns ~budget_ns:(-1L) with
  | exception Invalid_argument _ -> ()
  | _ -> failwith "negative budget should be rejected"

let check_matrix_values () =
  List.iter
    (fun (index, expected) ->
      let actual = Fibonacci_matrix.at_index index in
      if not (Z.equal actual (Z.of_string expected)) then
        failwith
          (Printf.sprintf "matrix method: expected F(%d) = %s; got %s" index
             expected (Z.to_string actual)))
    [ (0, "0"); (1, "1"); (2, "1"); (3, "2"); (10, "55");
      (100, "354224848179261915075") ];
  (match Fibonacci_matrix.at_index (-1) with
  | exception Invalid_argument _ -> ()
  | _ -> failwith "matrix method should reject a negative index");
  let reference = ref Z.zero in
  let following = ref Z.one in
  for index = 0 to 500 do
    let actual = Fibonacci_matrix.at_index index in
    if not (Z.equal !reference actual) then
      failwith
        (Printf.sprintf "matrix method disagrees with iterative F(%d)" index);
    let next = Z.add !reference !following in
    reference := !following;
    following := next
  done

let check_matrix_budget () =
  let timestamp = ref 99L in
  let now_ns () =
    timestamp := Int64.succ !timestamp;
    !timestamp
  in
  let result =
    Fibonacci_matrix.within_budget ~now_ns ~budget_ns:10L
  in
  if result.index <> 10 || not (Z.equal result.value (Z.of_int 55))
     || result.elapsed_ns <> 10L
  then failwith "matrix budget method should return F(10) at the deadline"

let check_scientific_formatting () =
  List.iter
    (fun (value, expected) ->
      let actual = Fibonacci_format.scientific_3 (Z.of_string value) in
      if actual <> expected then
        failwith
          (Printf.sprintf "formatting %s: expected %s; got %s" value expected
             actual))
    [ ("0", "0.00e+0"); ("1", "1.00e+0"); ("12", "1.20e+1");
      ("12345", "1.23e+4"); ("12355", "1.24e+4"); ("9999", "1.00e+4");
      ("-12345", "-1.23e+4") ]

let () =
  List.iter (fun (index, value) -> check_known_value index value)
    [ (0, "0"); (1, "1"); (2, "1"); (3, "2"); (10, "55");
      (100, "354224848179261915075") ];
  check_deadline_overrun ();
  check_first_completion_too_late ();
  check_negative_budget ();
  check_matrix_values ();
  check_matrix_budget ();
  check_scientific_formatting ()
