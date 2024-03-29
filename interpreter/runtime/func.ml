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

let alloc dt inst f =
  ignore (as_func_str_type (as_str_type (expand_def_type dt)));
  assert Free.((def_type dt).types = Set.empty);
  AstFunc (dt, inst, f)

let talloc dt inst f =
  ignore (as_tfunc_str_type (as_tstr_type (expand_def_type dt)));
  assert Free.((def_type dt).types = Set.empty);
  AstTFunc (dt, inst, f)

let alloc_host dt f =
  ignore (as_func_str_type (as_str_type (expand_def_type dt)));
  HostFunc (dt, f)

let talloc_host dt f =
  ignore (as_tfunc_str_type (as_tstr_type (expand_def_type dt)));
  HostTFunc (dt, f)

let alloc_special dt f =
  ignore (as_func_str_type (as_str_type (expand_def_type dt)));
  SpecialFunc (dt, f)

let talloc_special dt f =
  ignore (as_tfunc_str_type (as_tstr_type (expand_def_type dt)));
  SpecialTFunc (dt, f)

let type_of = function
  | AstFunc  (dt, _, _) -> dt
  | AstTFunc (dt, _, _) -> dt
  | HostFunc  (dt, _) -> dt
  | HostTFunc (dt, _) -> dt
  | SpecialFunc  (dt, _) -> dt
  | SpecialTFunc (dt, _) -> dt
