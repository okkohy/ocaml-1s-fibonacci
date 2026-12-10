type result = {
  index : int;
  value : Z.t;
  elapsed_ns : int64;
}

let at_index n =
  if n < 0 then invalid_arg "Fibonacci index must be nonnegative";
  if n = 0 then Z.zero
  else
    (* Read the bits of [n] from most to least significant. Each step squares
       Q^k and, for a set bit, multiplies by Q. Applying those operations to
       the first column yields the fast-doubling identities:
       F(2k) = F(k) * (2*F(k+1) - F(k))
       F(2k+1) = F(k)^2 + F(k+1)^2.
       This is the same iterative exponentiation of Q^n with its symmetry
       and structure used to avoid general 2x2 matrix multiplication. *)
    let highest_bit = ref 1 in
    while !highest_bit <= n / 2 do
      highest_bit := !highest_bit * 2
    done;
    let bit = ref !highest_bit in
    let current = ref Z.zero in
    let next = ref Z.one in
    while !bit > 0 do
      let twice_next_minus_current =
        Z.sub (Z.shift_left !next 1) !current
      in
      let even_index = Z.mul !current twice_next_minus_current in
      let odd_index =
        Z.add (Z.mul !current !current) (Z.mul !next !next)
      in
      if n land !bit = 0 then (
        current := even_index;
        next := odd_index)
      else (
        current := odd_index;
        next := Z.add even_index odd_index);
      bit := !bit / 2
    done;
    !current

let within_budget ~now_ns ~budget_ns =
  if budget_ns < 0L then invalid_arg "Fibonacci time budget must be nonnegative";
  (* Q^n = [[F(n+1), F(n)], [F(n), F(n-1)]]. Multiplication by
     Q = [[1, 1], [1, 0]] gives the next top row (a+b, a), requiring just
     one big-integer addition instead of a general four-entry matrix product. *)
  let top_left = ref Z.one in
  let top_right = ref Z.zero in
  let index = ref 0 in
  let elapsed_ns = ref 0L in
  let start_ns = now_ns () in
  while !elapsed_ns < budget_ns do
    let next_top_left = Z.add !top_left !top_right in
    elapsed_ns := Int64.sub (now_ns ()) start_ns;
    if !elapsed_ns <= budget_ns then (
      top_right := !top_left;
      top_left := next_top_left;
      incr index)
  done;
  { index = !index; value = !top_right; elapsed_ns = !elapsed_ns }
