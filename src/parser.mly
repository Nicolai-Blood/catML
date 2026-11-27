%{
open Lang
%}

%token <int> INT
%token <string> ID
%token TRUE
%token FALSE
%token TIMES
%token PLUS
%token LPAREN
%token RPAREN
%token COMMA
%token ARROW
%token FIRST
%token SECOND
%token NOT
%token AND
%token DOT
%token OR
%token FUN
%token FIX
%token LET
%token EQUALS
%token IN
%token IF
%token THEN
%token COLON
%token <Lang.arith_type> TYPE
%token ELSE
%token EOF

%nonassoc IN
%nonassoc ELSE
%right ARROW
%left OR
%left AND
%left EQUALS
%left PLUS
%left TIMES
%nonassoc INT
%nonassoc ID
%nonassoc TRUE
%nonassoc FALSE
%nonassoc FIRST
%nonassoc SECOND
%nonassoc LPAREN
%nonassoc RPAREN
%nonassoc NOT
%nonassoc FUN
%nonassoc FIX
%nonassoc LET
%nonassoc IF
%nonassoc APP



%start <Lang.expr> prog

%%

prog:
  | e = expr; EOF { e }
  ;

expr:
  | TRUE { Bool true }
  | FALSE { Bool false }
  | i    = INT { Int i }
  | x    = ID  { Var x }
  | e1 = expr; AND; e2 = expr; { And(e1, e2) }
  | e1 = expr; OR; e2 = expr; { Or(e1, e2) }
  | NOT; e = expr; { Not e }
  | e1 = expr; EQUALS; e2 = expr { Equal (e1, e2) }
  | e1 = expr; TIMES;  e2 = expr { Mult(e1, e2) }
  | e1 = expr; PLUS;   e2 = expr { Plus(e1, e2) }
  | LET; x = ID; EQUALS; e1 = expr; IN; e2 = expr   { Let (x, e1, e2) }
  | IF; e1 = expr; THEN; e2 = expr; ELSE; e3 = expr { If (e1, e2, e3) }
  | LPAREN; e1 = expr; COMMA; e2= expr; RPAREN { Pair(e1, e2) }
  | FIRST; e = expr { First e }
  | SECOND; e = expr { Second e }
  | FUN; LPAREN; x = ID; COLON; t = tp; RPAREN; ARROW; e = expr { Fun(x, t, e) }
  | FIX; LPAREN; f = ID; COLON; t = tp; RPAREN; DOT; x = ID; ARROW; e = expr { Fix(f, t, x, e) }
  | LPAREN; e=expr; RPAREN {e}
  | e1 = expr; e2 = expr { App(e1, e2) }
  ;

  tp:
    | t = TYPE; { t }
    | t1 = tp; ARROW; t2 = tp; { Lang.FUN(t1, t2) }
    | LPAREN; t = tp; RPAREN; { t }
    ;
