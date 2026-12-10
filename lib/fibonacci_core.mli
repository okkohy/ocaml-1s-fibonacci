type result = {
  index : int;
  value : Z.t;
  elapsed_ns : int64;
}

(** [within_budget ~now_ns ~budget_ns] returns the largest Fibonacci index
    whose completion was observed within the budget. [now_ns] must be a
    monotonic nanosecond clock. [elapsed_ns] is the elapsed time at the last
    observation, which can include one discarded addition after the deadline.
    A budget of zero returns F(0); a negative budget is invalid. *)
val within_budget : now_ns:(unit -> int64) -> budget_ns:int64 -> result
