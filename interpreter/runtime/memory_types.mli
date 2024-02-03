open Types
open Bigarray
open Value

exception SizeOverflow
exception SizeLimit
exception OutOfMemory

type memory' = (int, int8_unsigned_elt, c_layout) Array1.t
type memory = {mutable ty : memory_type; mutable content : memory'}
type t = memory

type tmemory = {mutable tty : tmemory_type; mutable tcontent : memory';
                mutable ginfo : granule_info_array; sz_ginfo : granule_info}
type tt = tmemory

type size = int32  (* number of pages *)
type address = int64
type offset = int32
type count = int32

type granule += GranuleMemory of tmemory * int
type granule += GranuleMemorySize of tmemory

type undo += UndoMemory of tmemory * int * memory'
type undo += UndoMemorySize of tmemory * int32

val create : int32 -> memory'

val tmemory_gsize : int
val tmemory_gidx : int -> int
val tmemory_base_idx : int -> int64
val page_size : int64
val valid_limits : int32 limits -> bool
val tbound : tmemory -> address
val tsize : tmemory -> int32

val tmemory_set_granule_data : tmemory -> int -> memory' -> unit

val trestore : tmemory -> size -> unit
  (* raises SizeLimit, SizeOverflow, OutOfMemory *)
