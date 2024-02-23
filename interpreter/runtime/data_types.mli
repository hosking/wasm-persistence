open Value

type data = string ref
type t = data

type tdata = { seg : string ref; ginfo : granule_info }
type tt = tdata

exception Bounds

type granule += GranuleData of tdata

type undo += UndoData of tdata * string

val trestore : tdata -> string -> unit
