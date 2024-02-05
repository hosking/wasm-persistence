open Types
open Value
open Memory_types

(*
type memory'
type memory
type t = memory

type tmemory
type tt = tmemory

type size = int32  (* number of pages *)
type address = int64
type offset = int32
type count = int32
*)

exception Type
exception Bounds
(*
exception SizeOverflow
exception SizeLimit
exception OutOfMemory
*)
exception MemConflict of Source.region * string

(*
val page_size : int64
*)

val alloc  : memory_type  -> memory  (* raises Type, SizeOverflow, OutOfMemory *)
val talloc : tmemory_type -> tmemory (* raises Type, SizeOverflow, OutOfMemory *)
val type_of  : memory  -> memory_type
val ttype_of : tmemory -> tmemory_type
val size  : memory  -> size
(*
val tsize : tmemory -> size
*)
val bound  : memory  -> address
(*
val tbound : tmemory -> address
*)
val grow  : memory  -> size -> unit
val tgrow : tmemory -> size -> int -> unit
  (* raises SizeLimit, SizeOverflow, OutOfMemory *)

val tmemory_ginfo : tmemory -> int -> granule_info
val tmemory_sz_ginfo : tmemory -> granule_info

val tmemory_get_granule_data : tmemory -> int -> memory'
(*
val tmemory_set_granule_data : tmemory -> int -> memory' -> unit
*)

(*
type granule += GranuleMemory of tmemory * int
*)

val granule_of_tmemory : tmemory -> int -> granule

(*
type granule += GranuleMemorySize of tmemory
*)

val granule_of_tmemory_size : tmemory -> granule

(*
type undo += UndoMemory of tmemory * int * memory'
*)

val undo_of_memory : tmemory -> int -> undo

(*
type undo += UndoMemorySize of tmemory * int32
*)

val undo_of_memory_size : tmemory -> undo

val load_byte  : memory  -> address -> int (* raises Bounds *)
val tload_byte : tmemory -> address -> Source.region -> int -> int (* raises Bounds, Conflict *)
val store_byte  : memory  -> address -> int -> unit (* raises Bounds *)
val tstore_byte : tmemory -> address -> int -> Source.region -> int -> unit (* raises Bounds, Conflict *)
val load_bytes  : memory  -> address -> int -> string (* raises Bounds *)
val tload_bytes : tmemory -> address -> int -> Source.region -> int -> string (* raises Bounds, Conflict *)
val store_bytes  : memory  -> address -> string -> unit (* raises Bounds *)
val tstore_bytes : tmemory -> address -> string -> Source.region -> int -> unit (* raises Bounds, Conflict *)


(* Typed accessors *)

open Value

val load_num :
  memory -> address -> offset -> num_type -> num (* raises Bounds *)
val tload_num :
  tmemory -> address -> offset -> num_type -> Source.region -> int -> num (* raises Bounds, Conflict *)
val store_num :
  memory -> address -> offset -> num -> unit (* raises Bounds *)
val tstore_num :
  tmemory -> address -> offset -> num -> Source.region -> int -> unit (* raises Bounds, Conflict *)
val load_num_packed :
  Pack.pack_size -> Pack.extension -> memory -> address -> offset -> num_type -> num
    (* raises Type, Bounds *)
val tload_num_packed :
  Pack.pack_size -> Pack.extension -> tmemory -> address -> offset -> num_type ->
  Source.region -> int -> num
    (* raises Type, Bounds, Conflict *)
val store_num_packed :
  Pack.pack_size -> memory -> address -> offset -> num -> unit
    (* raises Type, Bounds *)
val tstore_num_packed :
  Pack.pack_size -> tmemory -> address -> offset -> num -> Source.region -> int -> unit
    (* raises Type, Bounds, Conflict *)

val load_vec :
  memory -> address -> offset -> vec_type -> vec (* raises Bounds *)
val tload_vec :
  tmemory -> address -> offset -> vec_type -> Source.region -> int -> vec (* raises Bounds, Conflict *)
val store_vec :
  memory -> address -> offset -> vec -> unit
    (* raises Type, Bounds *)
val tstore_vec :
  tmemory -> address -> offset -> vec -> Source.region -> int -> unit
    (* raises Type, Bounds, Conflict *)
val load_vec_packed :
  Pack.pack_size -> Pack.vec_extension -> memory -> address -> offset -> vec_type -> vec
    (* raises Type, Bounds *)
val tload_vec_packed :
  Pack.pack_size -> Pack.vec_extension -> tmemory -> address -> offset -> vec_type ->
  Source.region -> int -> vec
    (* raises Type, Bounds, Conflict *)

val load_val :
  memory -> address -> offset -> val_type -> value (* raises Type, Bounds *)
val tload_val :
  tmemory -> address -> offset -> val_type -> Source.region -> int -> value (* raises Type, Bounds, Conflict *)
val store_val :
  memory -> address -> offset -> value -> unit (* raises Type, Bounds *)
val tstore_val :
  tmemory -> address -> offset -> value -> Source.region -> int -> unit (* raises Type, Bounds, Conflict *)
val load_val_storage :
  memory -> address -> offset -> storage_type -> value (* raises Type, Bounds *)
val tload_val_storage :
  tmemory -> address -> offset -> storage_type -> Source.region -> int -> value (* raises Type, Bounds, Conflict *)
val store_val_storage :
  memory -> address -> offset -> storage_type -> value -> unit (* raises Type, Bounds *)
val tstore_val_storage :
  tmemory -> address -> offset -> storage_type -> value ->
  Source.region -> int -> unit (* raises Type, Bounds, Conflict *)
