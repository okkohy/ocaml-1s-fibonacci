type result = {
  index : int;
  value : Z.t;
  elapsed_ns : int64;
}

(** Compute [F n] using iterative exponentiation by squaring of
    [((1, 1), (1, 0))^n]. Raises [Invalid_argument] when [n] is negative. *)
val at_index : int -> Z.t

(** Generate successive powers of [((1, 1), (1, 0))] by multiplying the
    previous power by the base matrix. Return the largest completed index
    observed within [budget_ns], using the same clock and budget semantics as
    [Fibonacci_core.within_budget]. *)
val within_budget : now_ns:(unit -> int64) -> budget_ns:int64 -> result
