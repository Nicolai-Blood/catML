{
open Parser
}

let white = [' ' '\t' '\n']+
let digit = ['0'-'9']
let int = '-'? digit+
let letter = ['a'-'z' 'A'-'Z']
let id = letter+

rule read =
  parse
  | white { read lexbuf }
  | "True" { TRUE }
  | "False" { FALSE }
  | "*" { TIMES }
  | "+" { PLUS }
  | "(" { LPAREN }
  | ")" { RPAREN }
  | "Let" { LET }
  | "=" { EQUALS }
  | "In" { IN }
  | "If" { IF }
  | "Then" { THEN }
  | "Else" { ELSE }
  | "->" { ARROW }
  | "," { COMMA }
  | "First" { FIRST }
  | "Second" { SECOND }
  | "And" { AND }
  | "Or" { OR }
  | "Not" { NOT }
  | "Fun" { FUN }
  | "Fix" { FIX }
  | "." { DOT }
  | ":" { COLON }
  | "Int" { TYPE Lang.INT } (* Automagically Upper? *)
  | "Bool" { TYPE Lang.BOOL }
  | id { ID (Lexing.lexeme lexbuf) }
  | int { INT (int_of_string (Lexing.lexeme lexbuf)) }
  | eof { EOF }
