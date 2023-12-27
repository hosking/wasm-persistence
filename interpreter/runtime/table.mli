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

val load  : table  -> index -> ref_  (* raises Bounds *)
val tload : ttable -> index -> tref_ (* raises Bounds *)
val store  : table  -> index -> ref_  -> unit (* raises Type, Bounds *)
val tstore : ttable -> index -> tref_ -> unit (* raises Type, Bounds *)
val blit : table -> index -> ref_ list -> unit (* raises Bounds *)
