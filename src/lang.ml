(*
   CatML Abstract Syntax
   ----------------------
*)
type arith_type = INT | BOOL | PAIR of arith_type * arith_type | FUN of arith_type * arith_type
type var = string
type expr =
     (* boolean expression forms *)
     | Bool of bool | And of expr * expr | Or of expr * expr | Not of expr
     (* arithmetic expression forms *)
     | Int of int | Plus of expr * expr | Mult of expr * expr | Equal of expr * expr
     (* conditional expression form *)
     | If of expr * expr * expr
     (* Variables and let expressions *)
     | Var of var | Let of var * expr * expr | Pair of expr * expr
     (* App, Fix, First/Second and Fun *)
     | App of expr * expr | Fix of var * arith_type * var * expr | Fun of var * arith_type * expr  | First of expr | Second of expr

     (* TODO: Add pairs; functions; and recursive functions *)


(*
  is_val : expr -> bool
  in : AST [[e]]
  out : true iff e is a value
*)
let rec is_val e = match e with
   | Int _ -> true
   | Bool _ -> true
   | Fun _ -> true
   | Fix _ -> true
   | Pair(e1, e2) -> is_val e1 && is_val e2
   | _ -> false

(*************************)
(* Operational Semantics *)
(*************************)

(* Define substitution *)
let rec subst (x, v, e) : expr =
  match e with
  | Var y -> if x = y then v else (Var y)
  | Let(y,e1,e2) -> Let(y,subst(x,v,e1), if x = y then e2 else subst(x,v,e2))
  | Fun(y,tp, e) -> Fun(y,tp, if y = x then e else subst(x, v, e))
  | App(e1, e2) -> App(subst(x, v, e1),subst(x, v, e2))
  | Bool _ | Int _ -> e
  | Fix(f, tp, y, body) -> if x = f || x = y then e else Fix(f, tp, y, subst(x, v, body))
  | And(e1,e2) -> And(subst(x,v,e1), subst(x,v,e2))
  | Or(e1,e2) -> Or(subst(x,v,e1), subst(x,v,e2))
  | Not(e') -> Not(subst(x,v,e'))
  | First e' -> First(subst(x, v, e'))
  | Second e' -> Second(subst(x, v, e'))
  | Plus(e1,e2) -> Plus(subst(x,v,e1), subst(x,v,e2))
  | Mult(e1,e2) -> Mult(subst(x,v,e1), subst(x,v,e2))
  | Equal(e1,e2) -> Equal(subst(x,v,e1), subst(x,v,e2))
  | Pair(e1, e2) -> Pair(subst(x,v,e1),subst(x,v,e2))
  | If(e0,e1,e2) -> If(subst(x,v,e0), subst(x,v,e1), subst(x,v,e2))

type step_result = Step of expr | NotReducible
(*
   step : expr -> step_result
   in : An expression [[e]]
   out : An expression [[e']] if e -> e' in the operational semantics;
         if no such [[e']] exists, returns [[NotReducible]]
*)
let rec step (e : expr) : step_result =
   match e with
   | Bool _ | Int _ -> NotReducible
   | Fun _ | Fix _ -> NotReducible
   | Not (Bool b) -> Step (Bool (not b))
   | Not e1 ->
      begin match step e1 with
       | Step e1' -> Step (Not e1')
       | NotReducible -> NotReducible
      end
   | And (Bool b1, Bool b2) -> Step (Bool (b1 && b2))
   | And (e1, e2) ->
      begin match step e1 with
       | Step e1' -> Step (And (e1', e2))
       | NotReducible ->
          begin match step e2 with
           | Step e2' -> Step (And (e1, e2'))
           | NotReducible -> NotReducible
          end
       end
   | Pair(e1, e2) ->
     begin match step e1 with
       | Step e1' -> Step(Pair(e1', e2))
       | NotReducible ->
         if not (is_val e1) then NotReducible else
         begin match step e2 with
           | Step e2' -> Step (Pair(e1, e2'))
           | NotReducible -> NotReducible
           end
       end
   | First (Pair(v1, v2)) when is_val v1 && is_val v2 -> Step v1
   | First e' -> begin match step e' with
     | Step e'' -> Step (First e'')
     | NotReducible -> NotReducible
     end
   | Second (Pair(v1, v2)) when is_val v1 && is_val v2 -> Step v2
   | Second e' -> begin match step e' with
     | Step e'' -> Step (Second e'')
     | NotReducible -> NotReducible
     end
   | App (e1, e2) ->
     begin match step e1 with
       | Step e1' -> Step(App(e1', e2))
       | NotReducible ->
         if not (is_val e1) then NotReducible else
         begin match step e2 with
           | Step e2' -> Step (App (e1, e2'))
           | NotReducible ->
             if not (is_val e2) then NotReducible else
             begin match e1 with
              | Fun(x, _, body) -> Step(subst(x, e2, body))
              | Fix(f, _, x, body) -> Step(subst(f, e1, subst(x, e2, body)))
              | _ -> NotReducible
              end
           end
       end
   | Or (Bool b1, Bool b2) -> Step (Bool (b1 || b2))
   | Or (e1, e2) ->
      begin match step e1 with
       | Step e1' -> Step (Or (e1', e2))
       | NotReducible ->
          begin match step e2 with
           | Step e2' -> Step (Or (e1, e2'))
           | NotReducible -> NotReducible
          end
       end
   | Plus (Int n1, Int n2) -> Step (Int (n1 + n2))
   | Plus (e1, e2) ->
      begin match step e1 with
       | Step e1' -> Step (Plus (e1', e2))
       | NotReducible ->
          begin match step e2 with
           | Step e2' -> Step (Plus (e1, e2'))
           | NotReducible -> NotReducible
          end
       end
   | Mult (Int n1, Int n2) -> Step (Int (n1 * n2))
   | Mult (e1, e2) ->
      begin match step e1 with
       | Step e1' -> Step (Mult (e1', e2))
       | NotReducible ->
           begin match step e2 with
           | Step e2' -> Step (Mult (e1, e2'))
           | NotReducible -> NotReducible
           end
       end
   | Equal (Int n1, Int n2) -> Step (Bool (n1 = n2))
   | Equal (e1, e2) ->
      begin match step e1 with
       | Step e1' -> Step (Equal (e1', e2))
       | NotReducible ->
          begin match step e2 with
           | Step e2' -> Step (Equal (e1, e2'))
           | NotReducible -> NotReducible
          end
       end
   | If (Bool true, e1, _) -> Step e1
   | If (Bool false, _, e2) -> Step e2
   | If (e1, e2, e3) ->
      begin match step e1 with
       | Step e1' -> Step (If (e1', e2, e3))
       | NotReducible -> NotReducible
      end
   | Var _ -> NotReducible
   | Let(x,e1,e2) ->
      begin match step e1 with
      | Step e1' -> Step (Let(x,e1',e2))
      | NotReducible -> if is_val e1 then Step(subst(x,e1,e2)) else NotReducible
      end


(*
   multistep : expr -> expr
   in : AST [[e]]
   out : [[e']] such that e ->* e' -/-> in the operational semantics
*)
let rec multistep e = match step e with
    | Step e' -> multistep e'
    | NotReducible -> e





(*****************)
(* Type checking *)
(*****************)

(* ARITH TYPES WERE HERE!! *)
(* TODO: add pairs and function types *)

(* Define a type to represent finite maps/typing contexts *)
type context = (var * arith_type) list

(* empty_context : context *)
let empty_context : context = []

(* lookup : context * var -> arith_type option
 * input :
 *    g - a typing context
 *    x - a variable
 * output :
 *    if (x,tau) is in g, return Some tau
 *    otherwise, return None
 *)
let rec lookup (g,x) : arith_type option =
  match g with
  | [] -> None
  | (y,tp)::g' -> if x = y then Some tp else lookup(g',x)

(* extend : context * var * arith_type -> context
 * input:
 *    g - a typing context
 *    x - a variable
 *    tp - an arith_type
 * output:
 *    A typing context that maps x to tp and any other y to g(y)
 *)
let extend (g,x,tp) : context = (x,tp)::g

let rec type_of_expr (g, e) : arith_type option =
  match e with
  | Var x -> lookup(g,x)
  | Let(x,e1,e2) ->
    begin match type_of_expr (g,e1) with
    | None -> None
    | Some tp -> type_of_expr (extend(g,x,tp), e2)
    end
  | Bool _ -> Some BOOL
  | And(e1,e2) | Or(e1,e2) ->
    begin match type_of_expr(g,e1), type_of_expr (g,e2) with
     | Some BOOL, Some BOOL -> Some BOOL
     | _, _ -> None
    end
  | Not(e') ->
    begin match type_of_expr (g,e') with
    | Some BOOL -> Some BOOL
    | _ -> None
    end
  | Int _ -> Some INT
  | Plus(e1,e2) | Mult(e1,e2) ->
    begin match type_of_expr (g,e1), type_of_expr (g,e2) with
     | Some INT, Some INT -> Some INT
     | _, _ -> None
    end
  | Equal(e1,e2) ->
    begin match type_of_expr (g,e1), type_of_expr (g,e2) with
     | Some INT, Some INT -> Some BOOL
     | _, _ -> None
    end
  | If(e0,e1,e2) ->
    begin match type_of_expr (g,e0), type_of_expr (g,e1), type_of_expr (g,e2) with
    | Some BOOL, Some t1, Some t2 ->
      if t1 = t2 then Some t1
      else None
    | _, _, _ -> None
    end
    | Pair(e1, e2) -> begin match type_of_expr(g, e1), type_of_expr(g, e2) with
      | Some tp1, Some tp2 -> Some(PAIR(tp1, tp2))
      | _, _ -> None
      end
    | First e' -> begin match type_of_expr(g, e') with
      | Some(PAIR(tp1, _)) -> Some(tp1)
      | _ -> None
   end
    | Second e' -> begin match type_of_expr (g, e') with
      | Some(PAIR(_, tp2)) -> Some(tp2)
      | _ -> None
      end
    | Fun (x,tp , e) -> begin match type_of_expr (extend(g, x, tp), e) with
      | Some(tp1) -> Some(FUN (tp, tp1))
      | _ -> None
      end
    | App(e1, e2) -> begin match type_of_expr (g, e1) with
        | Some(FUN(tp1, tp2)) -> begin match type_of_expr (g, e2) with
          | Some(t) when t = tp1 -> Some(tp2)
          | _ -> None
          end
        | _ -> None
        end
    | Fix (f, tp, x, e) -> begin match tp with
      | FUN(tp1, tp2) -> begin match type_of_expr(extend(extend(g, f, tp),x, tp1), e) with
        | Some(t') when t' = tp2 -> Some(tp)
        | _ -> None
        end
      | _ -> None
      end






(********************************************)
(* Utility functions for working with ARITH *)
(********************************************)



(*
  string_of_expr : expr -> string
  in : An expression AST [[e]].
  out : The concrete expression e in string format.
*)
let rec string_of_expr e = match e with
  (* TODO: extend string_of_expr *)
   | Var x -> x
   | Let(x,e1,e2) -> "Let " ^ x ^ " = " ^ string_of_expr e1 ^ " In " ^ string_of_expr e2
   | Bool true -> "True"
   | Bool false -> "False"
   | Int n -> string_of_int n
   | And (e1, e2) -> "(" ^ (string_of_expr e1) ^ " And " ^ (string_of_expr e2) ^ ")"
   | Or (e1, e2) -> "(" ^ (string_of_expr e1) ^ " Or " ^ (string_of_expr e2) ^ ")"
   | Not e1 -> "(Not " ^ (string_of_expr e1) ^ ")"
   | Plus (e1, e2) -> "(" ^ (string_of_expr e1) ^ " + " ^ (string_of_expr e2) ^ ")"
   | Mult (e1, e2) -> "(" ^ (string_of_expr e1) ^ " x " ^ (string_of_expr e2) ^ ")"
   | Equal (e1, e2) -> "(" ^ (string_of_expr e1) ^ " = " ^ (string_of_expr e2) ^ ")"
   | If(e1, e2, e3) -> "If " ^ (string_of_expr e1) ^ " Then " ^ (string_of_expr e2) ^ " Else " ^ (string_of_expr e3)
   | Pair(e1, e2) -> "(" ^ string_of_expr e1 ^ "," ^ string_of_expr e2 ^ ")"
   | First e1 -> "(First " ^ string_of_expr e1 ^ ")"
   | Second e1 -> "(Second " ^ string_of_expr e1 ^ ")"
   | Fun(x, tp, e1) -> "(Fun " ^ x ^ ":" ^ "->" ^ string_of_expr e1 ^ ")"
   | Fix(f, tp, x, e1) -> "(Fix " ^ f ^ "." ^ x ^ " -> " ^ string_of_expr e1 ^ ")"
   | App(e1, e2) -> "(" ^ string_of_expr e1 ^ " " ^ string_of_expr e2 ^ ")"


(*
  pretty_trace : expr -> bool -> unit
  in : AST [[e]], stepper flag
  out : ()
  side effects : Pretty prints execution trace of e. Blocks on keystroke
  between reductions if stepper is on.
*)
let rec pretty_trace e stepper =
   Printf.printf "%s" (string_of_expr e); if stepper then ignore (read_line()) else ();
   if (is_val e) then (Printf.printf "\n"; flush stdout) else
    match step e with
    | NotReducible -> Printf.printf "  (Bad, Stuck Expression)\n"; flush stdout
    | Step e' -> Printf.printf "->\n"; flush stdout; pretty_trace e' stepper

(*
  stepper : expr -> ()
  in : AST [[e]]
  out : ()
  side effects : Pretty prints execution trace of e. Blocks on keystroke
  between reductions.
*)
let rec stepper e = pretty_trace e true;;
(*
  tracer : expr -> ()
  in : AST [[e]]
  out : ()
  side effects : Pretty prints execution trace of e.
*)
let rec tracer e = pretty_trace e false;;
