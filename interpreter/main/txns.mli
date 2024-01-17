open Aggr
open Memory
open Table
open Value

(* Each possibility describes an unit of concurrency control *)

type granule =
  | HeapItem  of tref_ 
  | TxnTable  of ttable  ref * int
  | TxnMemory of tmemory ref * int

type undo =
  | UndoHeapItem of tref_ * field list
  | UndoTableSet  of granule * tref_ list
  | UndoTableGrow of ttable ref * int
  | UndoMemorySet  of granule * memory'
  | UndoMemoryGrow of tmemory ref * int

val undos : (undo * int) list ref

val current_txn : int ref
val other_txn   : int ref

exception Transaction of Source.region * string

val add_undo : Source.region -> undo -> unit

val run_undos  : int -> unit
val drop_undos : int -> unit

val add_granule : Source.region -> granule -> int -> unit
val check_granules : int ->bool
val drop_granules : int -> unit
