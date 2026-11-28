open Lang

let run_cat_file() =
  if Array.length Sys.argv < 2 then print_endline("Must provide a catML file name as command line arguent.\nCheck file name/path and run again.") else
  let file = Sys.argv.(1) in
  let fileContents = In_channel.with_open_text file In_channel.input_all in
  let lexbuf = Lexing.from_string fileContents in
  match Parser.prog Lexer.read lexbuf with
  | exception Failure _ -> print_endline("Error Lexing: Invalid Input")
  | exception Parser.Error -> print_endline("Error Parsing: Invalid Syntax")
  | ast -> match type_of_expr(empty_context, ast) with
    | None -> print_endline ("Error Typing: Expression cannot be typed")
    | Some _ -> print_endline(string_of_expr (multistep ast))



let () = run_cat_file()
