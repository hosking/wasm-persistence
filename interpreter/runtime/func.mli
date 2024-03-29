open Types
open Value

type 'inst t = 'inst func
and 'inst func =
  | AstFunc  of def_type * 'inst * Ast.func
  | AstTFunc of def_type * 'inst * Ast.func
  | HostFunc  of def_type * (value list -> value list)
  | HostTFunc of def_type * (value list -> value list)
  | SpecialFunc  of def_type * (int -> value list -> value list)
  | SpecialTFunc of def_type * (int -> value list -> value list)

val alloc  : def_type -> 'inst -> Ast.func -> 'inst func
val talloc : def_type -> 'inst -> Ast.func -> 'inst func

val alloc_host  : def_type -> (value list -> value list) -> 'inst func
val talloc_host : def_type -> (value list -> value list) -> 'inst func

val alloc_special  : def_type -> (int -> value list -> value list) -> 'inst func
val talloc_special : def_type -> (int -> value list -> value list) -> 'inst func

val type_of : 'inst func -> def_type
