open Value

val current_txn : int ref
val other_txn   : int ref
val other_commit_at_end     : bool ref
val other_commit_on_conflict: bool ref

val get_next_txn_id    : unit -> int
val get_next_lo_txn_id : unit -> int
val get_next_hi_txn_id : unit -> int

exception Transaction of Source.region * string

val add_undo : Source.region -> int -> undo -> unit

val run_undos  : int -> unit
val drop_undos : int -> unit

val check_granules : int ->bool
val drop_granules : int -> unit

val abort_current_txn : unit -> unit
val abort_other_txn   : unit -> unit

val commit_current_txn : unit -> bool
val commit_other_txn : Source.region -> unit

val commit_txn : int -> bool
val abort_txn : int -> unit

type granule_status =
  | GSAbortSelf
  | GSOld
  | GSNew

val add_granule_direct : granule -> int -> int -> granule_info -> unit

val denied_granule : Source.region -> int -> granule -> granule_info -> int -> (unit -> undo option) -> bool
