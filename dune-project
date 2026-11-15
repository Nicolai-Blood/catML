(lang dune 3.24)

(name catml)

(using menhir 3.0)

(generate_opam_files true)

(source
 (github Nicolai-Blood/catML))

(authors "Nicolai Blood")

(license MIT)

(package
 (name catml)
 (synopsis "CatML interpreter: ARITH with pairs, functions, and recursion")
 (description "An interpreter for CatML, extending ARITH with pairs, functions, and recursive function forms.")
 (depends ocaml menhir))
