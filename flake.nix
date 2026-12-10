{
  description = "An exact, iterative Fibonacci benchmark for OCaml";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { nixpkgs, ... }:
    let
      forLinux = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];
      ocamlPackagesFor = system: nixpkgs.legacyPackages.${system}.ocamlPackages;
    in
    {
      packages = forLinux (system: {
        default = (ocamlPackagesFor system).buildDunePackage {
          pname = "fibonacci";
          version = "0.1.0";
          src = nixpkgs.lib.fileset.toSource {
            root = ./.;
            fileset = nixpkgs.lib.fileset.unions [ ./dune-project ./lib ./bin ./test ];
          };
          buildInputs = with ocamlPackagesFor system; [ zarith mtime ];
          doCheck = true;
        };
      });

      devShells = forLinux (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          ocamlPackages = ocamlPackagesFor system;
        in
        {
          default = pkgs.mkShell {
            packages = [ ocamlPackages.ocaml ocamlPackages.findlib pkgs.dune_3 ];
            buildInputs = with ocamlPackages; [ zarith mtime ];
          };
        });
    };
}
