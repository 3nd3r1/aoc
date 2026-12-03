{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShell {
  buildInputs = with pkgs; [
    rustc
    cargo
    ocaml
    dune_3
    ocamlformat
  ];

  shellHook = ''
    echo "Rust version: $(rustc --version)"
    echo "Cargo version: $(cargo --version)"
    echo "OCaml version: $(ocaml -version)"
    echo "Dune version: $(dune --version)"
  '';
}
