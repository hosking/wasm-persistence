open Types
open Value

type 'inst t = 'inst func
and 'inst func =
  | AstFunc of def_type * 'inst * Ast.func
  | HostFunc of def_type * (value list -> value list)
  | SpecialFunc of def_type * ('inst -> Source.region -> int -> value list -> value list)

type 'inst tt = 'inst tfunc
and 'inst tfunc =
  | AstTFunc of def_type * 'inst * Ast.tfunc
  | HostTFunc of def_type * (value list -> value list)
  | SpecialTFunc of def_type * ('inst -> Source.region -> int -> value list -> value list)

val alloc  : def_type -> 'inst -> Ast.func  -> 'inst func
val talloc : def_type -> 'inst -> Ast.tfunc -> 'inst tfunc

val alloc_host  : def_type -> (value list -> value list) -> 'inst func
val talloc_host : def_type -> (value list -> value list) -> 'inst tfunc

val alloc_special  : def_type -> ('inst -> Source.region -> int -> value list -> value list) -> 'inst func
val talloc_special : def_type -> ('inst -> Source.region -> int -> value list -> value list) -> 'inst tfunc

val type_of  : 'inst func  -> def_type
val ttype_of : 'inst tfunc -> def_type
