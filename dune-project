(lang dune 3.0)
(name fibonacci)
(version 0.1.0)

(package
 (name fibonacci)
 (synopsis "Compute exact Fibonacci numbers within a time budget")
 (depends ocaml dune zarith mtime))
