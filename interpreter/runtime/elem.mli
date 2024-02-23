open Value
open Elem_types

val alloc  : ref_  list -> elem
val talloc : tref_ list -> telem
val size  : elem  -> Table_types.size
val tsize : telem -> Source.region -> int -> Table_types.size
val load  : elem  -> Table_types.index -> ref_  (* raises Bounds *)
val tload : telem -> Table_types.index -> Source.region -> int -> tref_ (* raises Bounds *)
val drop  : elem  -> unit
val tdrop : telem -> Source.region -> int -> unit
