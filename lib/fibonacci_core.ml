type result = {
  index : int;
  value : Z.t;
  elapsed_ns : int64;
}

let within_budget ~now_ns ~budget_ns =
  if budget_ns < 0L then invalid_arg "Fibonacci time budget must be nonnegative";
  let index = ref 0 in
  (* F(-1) = 1 makes the first addition produce F(1) from F(0). *)
  let previous = ref Z.one in
  let current = ref Z.zero in
  let elapsed_ns = ref 0L in
  let start_ns = now_ns () in
  while !elapsed_ns < budget_ns do
    let next = Z.add !previous !current in
    elapsed_ns := Int64.sub (now_ns ()) start_ns;
    if !elapsed_ns <= budget_ns then (
      previous := !current;
      current := next;
      incr index)
  done;
  { index = !index; value = !current; elapsed_ns = !elapsed_ns }
