open Value

type elem
type t = elem

type telem
type tt = telem

exception Bounds

val alloc  : ref_  list -> elem
val talloc : tref_ list -> telem
val size  : elem  -> Table_types.size
val tsize : telem -> Table_types.size
val load  : elem  -> Table_types.index -> ref_  (* raises Bounds *)
val tload : telem -> Table_types.index -> tref_ (* raises Bounds *)
val drop  : elem  -> unit
val tdrop : telem -> unit

