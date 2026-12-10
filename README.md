# Fibonacci in OCaml

A small experiment in agentic coding: an OCaml program that looks for the largest Fibonacci number it can calculate in one second. It includes a straightforward iterative version and a matrix-based version, both using exact integers internally.

The benchmark depends on your machine, so your result may differ. With Nix installed, run either version with:
Models: GPT6-Luna and GPT6.2-Sol

```sh
nix develop --command dune exec fibonacci
nix develop --command dune exec fibonacci-matrix
```

Run the tests with `nix develop --command dune runtest`.
