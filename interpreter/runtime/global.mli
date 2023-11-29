open Types
open Value

type global
type t = global

type tglobal
type tt = tglobal

exception Type
exception NotMutable

val alloc  : global_type  -> value -> global   (* raises Type *)
val talloc : tglobal_type -> value -> tglobal  (* raises Type *)
val type_of  : global  -> global_type
val ttype_of : tglobal -> tglobal_type

val load  : global  -> value
val tload : tglobal -> value
val store  : global  -> value -> unit  (* raises Type, NotMutable *)
val tstore : tglobal -> value -> unit  (* raises Type, NotMutable *)
