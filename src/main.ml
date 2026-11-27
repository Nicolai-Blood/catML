open Lang

let parse (s : string) : expr =
  let lexbuf = Lexing.from_string s in
  let ast = Parser.prog Lexer.read lexbuf in
  ast

let read_cat_file() =
  if Array.length Sys.argv < 2 then print_endline("Must provide a catML file name as command line arguent.\nCheck file name/path and run again.") else
  let file = Sys.argv.(1) in
  let fileContents = In_channel.with_open_text file In_channel.input_all in
  let e = parse(fileContents) in
  (* tracer e *)
  print_endline(string_of_expr (multistep e))

let () = read_cat_file()
