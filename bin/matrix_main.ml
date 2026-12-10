let () =
  let result =
    Fibonacci_matrix.within_budget ~now_ns:Mtime_clock.elapsed_ns
      ~budget_ns:1_000_000_000L
  in
  Printf.printf "Index: %d\nElapsed: %.9f s\nValue: %s\n" result.index
    (Int64.to_float result.elapsed_ns /. 1e9)
    (Fibonacci_format.scientific_3 result.value)
