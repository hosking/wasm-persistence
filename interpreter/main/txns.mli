open Value

val current_txn : int ref
val other_txn   : int ref
val other_commit_at_end     : bool ref
val other_commit_on_conflict: bool ref

exception Transaction of Source.region * string
exception Conflict of Source.region * string

val add_undo : Source.region -> undo -> unit

val run_undos  : int -> unit
val drop_undos : int -> unit

val check_granules : int ->bool
val drop_granules : int -> unit

val abort_current_txn : unit
val abort_other_txn   : unit

val commit_current_txn : bool
val commit_other_txn : Source.region -> unit

val add_granule_checked : Source.region -> granule -> int -> unit
