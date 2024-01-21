open Types
open Value

type table
type t = table

type ttable
type tt = ttable

type size = int32
type index = int32
type count = int32

exception Type
exception Bounds
exception SizeOverflow
exception SizeLimit
exception OutOfMemory

val alloc  : table_type  -> ref_  -> table  (* raises Type, OutOfMemory *)
val talloc : ttable_type -> tref_ -> ttable (* raises Type, OutOfMemory *)
val type_of  : table  -> table_type
val ttype_of : ttable -> ttable_type
val size  : table  -> size
val tsize : ttable -> size
val grow  : table  -> size -> ref_  -> unit
  (* raises SizeOverflow, SizeLimit, OutOfMemory *)
val tgrow : ttable -> size -> tref_ -> unit
  (* raises SizeOverflow, SizeLimit, OutOfMemory *)
val trestore : ttable -> size -> tref_ -> unit
  (* raises SizeLimit, OutOfMemory *)

val load  : table  -> index -> ref_  (* raises Bounds *)
val tload : ttable -> index -> tref_ (* raises Bounds *)
val store  : table  -> index -> ref_  -> unit (* raises Type, Bounds *)
val tstore : ttable -> index -> tref_ -> unit (* raises Type, Bounds *)
val blit : table -> index -> ref_ list -> unit (* raises Bounds *)

val ttable_ginfo : ttable -> int -> granule_info
val ttable_sz_ginfo : ttable -> granule_info

val ttable_get_granule_data : ttable -> int32 -> tref_ array
val ttable_set_granule_data : ttable -> int32 -> tref_ array -> unit

type granule += GranuleTable of ttable * int32

val granule_of_ttable : ttable -> int -> granule

type granule += GranuleTableSize of ttable

val granule_of_ttable_size : ttable -> granule

type undo += UndoTable of ttable * int32 * tref_ array

val undo_of_table : ttable -> int -> undo

type undo += UndoTableSize of ttable * int32 * tref_

val undo_of_table_size : ttable -> tref_ -> undo
