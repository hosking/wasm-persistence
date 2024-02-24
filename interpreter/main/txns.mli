open Value
open Free

val current_txn : int ref

val get_next_txn_id    : unit -> int
val get_next_lo_txn_id : unit -> int
val get_next_hi_txn_id : unit -> int

val pending_txns : Set.t ref

exception Transaction of Source.region * string

val add_undo : Source.region -> int -> undo -> unit

val run_undos  : int -> unit
val drop_undos : int -> unit

val check_granules : int -> bool

val abort_current_txn : unit -> unit

val commit_current_txn : unit -> bool

val commit_txn : int -> bool
val abort_txn : int -> unit

type granule_status =
  | GSAbortSelf
  | GSOld
  | GSNew

val add_granule_direct : granule -> int -> cc_token -> granule_info -> unit

val denied_granule : Source.region -> int ->
                     granule -> granule_info -> cc_request -> (unit -> undo option) -> bool
