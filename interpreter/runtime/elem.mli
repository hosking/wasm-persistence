open Value

type elem
type t = elem

type telem
type tt = telem

exception Bounds

val alloc  : ref_  list -> elem
val talloc : tref_ list -> telem
val size  : elem  -> Table.size
val tsize : telem -> Table.size
val load  : elem  -> Table.index -> ref_  (* raises Bounds *)
val tload : telem -> Table.index -> tref_ (* raises Bounds *)
val drop  : elem  -> unit
val tdrop : telem -> unit

