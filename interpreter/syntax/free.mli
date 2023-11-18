module Set : Set.S with type elt = int32

type t =
{
  types : Set.t;
  globals  : Set.t;
  tglobals : Set.t;
  tables  : Set.t;
  ttables : Set.t;
  memories  : Set.t;
  tmemories : Set.t;
  funcs  : Set.t;
  tfuncs : Set.t;
  elems  : Set.t;
  telems : Set.t;
  datas  : Set.t;
  tdatas : Set.t;
  locals  : Set.t;
  tlocals : Set.t;
  labels : Set.t;
}

val empty : t
val union : t -> t -> t

val num_type  : Types.num_type  -> t
val vec_type  : Types.vec_type  -> t
val ref_type  : Types.ref_type  -> t
val tref_type : Types.tref_type -> t
val val_type  : Types.val_type  -> t

val func_type : Types.func_type -> t
val global_type : Types.global_type -> t
val table_type : Types.table_type -> t
val memory_type : Types.memory_type -> t
val extern_type : Types.extern_type -> t

val tfunc_type : Types.tfunc_type -> t
val tglobal_type : Types.tglobal_type -> t
val ttable_type : Types.ttable_type -> t
val tmemory_type : Types.tmemory_type -> t
val textern_type : Types.textern_type -> t

val str_type  : Types.str_type  -> t
val tstr_type : Types.tstr_type -> t
val sub_type : Types.sub_type -> t
val rec_type : Types.rec_type -> t
val def_type : Types.def_type -> t

val instr : Ast.instr -> t
val block : Ast.instr list -> t
val const : Ast.const -> t

val type_ : Ast.type_ -> t
val global  : Ast.global  -> t
val tglobal : Ast.tglobal -> t
val func  : Ast.func  -> t
val tfunc : Ast.tfunc -> t
val table  : Ast.table  -> t
val ttable : Ast.ttable -> t
val memory  : Ast.memory  -> t
val tmemory : Ast.tmemory -> t
val elem  : Ast.elem_segment  -> t
val telem : Ast.telem_segment -> t
val data  : Ast.data_segment  -> t
val tdata : Ast.tdata_segment -> t
val export  : Ast.export  -> t
val texport : Ast.texport -> t
val import  : Ast.import  -> t
val timport : Ast.timport -> t
val start : Ast.start -> t

val module_ : Ast.module_ -> t

val opt : ('a -> t) -> 'a option -> t
val list : ('a -> t) -> 'a list -> t
