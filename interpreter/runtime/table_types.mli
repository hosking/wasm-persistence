open Types
open Value

exception SizeOverflow
exception OutOfMemory

type size = int32
type index = int32
type count = int32

type table = {mutable ty : table_type; mutable content : ref_ array}
type t = table

type ttable = {mutable tty : ttable_type; mutable tcontent : tref_ array;
               mutable ginfo : granule_info_array; sz_ginfo : granule_info}
type tt = ttable

val ttable_gsize : int

val ttable_gidx : int -> int32
val ttable_base_idx : int32 -> int32

val tsize : ttable -> int32

val create : int32 -> 'a -> 'a array

type granule += GranuleTable of ttable * int32

type granule += GranuleTableSize of ttable

type undo += UndoTable of ttable * int32 * tref_ array

type undo += UndoTableSize of ttable * int32 * tref_

val trestore : ttable -> size -> tref_ -> unit
  (* raises SizeLimit, OutOfMemory *)

val ttable_set_granule_data : ttable -> int32 -> tref_ array -> unit
