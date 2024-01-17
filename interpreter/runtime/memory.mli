open Types

type memory'
type memory
type t = memory

type tmemory
type tt = tmemory

type size = int32  (* number of pages *)
type address = int64
type offset = int32
type count = int32

exception Type
exception Bounds
exception SizeOverflow
exception SizeLimit
exception OutOfMemory

val page_size : int64

val alloc  : memory_type  -> memory  (* raises Type, SizeOverflow, OutOfMemory *)
val talloc : tmemory_type -> tmemory (* raises Type, SizeOverflow, OutOfMemory *)
val type_of  : memory  -> memory_type
val ttype_of : tmemory -> tmemory_type
val size  : memory  -> size
val tsize : tmemory -> size
val bound  : memory  -> address
val tbound : tmemory -> address
val grow  : memory  -> size -> unit
val tgrow : tmemory -> size -> unit
  (* raises SizeLimit, SizeOverflow, OutOfMemory *)

val load_byte  : memory  -> address -> int (* raises Bounds *)
val tload_byte : tmemory -> address -> int (* raises Bounds *)
val store_byte  : memory  -> address -> int -> unit (* raises Bounds *)
val tstore_byte : tmemory -> address -> int -> unit (* raises Bounds *)
val load_bytes  : memory  -> address -> int -> string (* raises Bounds *)
val tload_bytes : tmemory -> address -> int -> string (* raises Bounds *)
val store_bytes  : memory  -> address -> string -> unit (* raises Bounds *)
val tstore_bytes : tmemory -> address -> string -> unit (* raises Bounds *)


(* Typed accessors *)

open Value

val load_num :
  memory -> address -> offset -> num_type -> num (* raises Bounds *)
val tload_num :
  tmemory -> address -> offset -> num_type -> num (* raises Bounds *)
val store_num :
  memory -> address -> offset -> num -> unit (* raises Bounds *)
val tstore_num :
  tmemory -> address -> offset -> num -> unit (* raises Bounds *)
val load_num_packed :
  Pack.pack_size -> Pack.extension -> memory -> address -> offset -> num_type -> num
    (* raises Type, Bounds *)
val tload_num_packed :
  Pack.pack_size -> Pack.extension -> tmemory -> address -> offset -> num_type -> num
    (* raises Type, Bounds *)
val store_num_packed :
  Pack.pack_size -> memory -> address -> offset -> num -> unit
    (* raises Type, Bounds *)
val tstore_num_packed :
  Pack.pack_size -> tmemory -> address -> offset -> num -> unit
    (* raises Type, Bounds *)

val load_vec :
  memory -> address -> offset -> vec_type -> vec (* raises Bounds *)
val tload_vec :
  tmemory -> address -> offset -> vec_type -> vec (* raises Bounds *)
val store_vec :
  memory -> address -> offset -> vec -> unit
    (* raises Type, Bounds *)
val tstore_vec :
  tmemory -> address -> offset -> vec -> unit
    (* raises Type, Bounds *)
val load_vec_packed :
  Pack.pack_size -> Pack.vec_extension -> memory -> address -> offset -> vec_type -> vec
    (* raises Type, Bounds *)
val tload_vec_packed :
  Pack.pack_size -> Pack.vec_extension -> tmemory -> address -> offset -> vec_type -> vec
    (* raises Type, Bounds *)

val load_val :
  memory -> address -> offset -> val_type -> value (* raises Type, Bounds *)
val tload_val :
  tmemory -> address -> offset -> val_type -> value (* raises Type, Bounds *)
val store_val :
  memory -> address -> offset -> value -> unit (* raises Type, Bounds *)
val tstore_val :
  tmemory -> address -> offset -> value -> unit (* raises Type, Bounds *)
val load_val_storage :
  memory -> address -> offset -> storage_type -> value (* raises Type, Bounds *)
val tload_val_storage :
  tmemory -> address -> offset -> storage_type -> value (* raises Type, Bounds *)
val store_val_storage :
  memory -> address -> offset -> storage_type -> value -> unit (* raises Type, Bounds *)
val tstore_val_storage :
  tmemory -> address -> offset -> storage_type -> value -> unit (* raises Type, Bounds *)
