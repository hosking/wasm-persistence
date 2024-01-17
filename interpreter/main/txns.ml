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

(* Pairs of undo action and transaction id *)
(*   should be run in reverse order *)

let undos : (undo * int) list ref = ref []

(* Quadruple of granule, transaction id, version (-1 if written) *)
(*   can appear for read and write by same transaction *)

let granules : (granule * int * int) list ref = ref []

let current_txn : int ref = ref (-1)
let other_txn   : int ref = ref (-1)

module Transaction = Error.Make ()
exception Transaction = Transaction.Error

let add_undo at u =
  if !current_txn > 0 then undos := !undos @ [(u, !current_txn)]
  else ignore (Transaction.Error (at, "adding undo when not in transaction"))

let run_undo u =
  match u with
  | UndoHeapItem (r, flds) -> ()
  | UndoTableSet (g, a) -> ()
  | UndoTableGrow (r, i) -> ()
  | UndoMemorySet (g, m) -> ()
  | UndoMemoryGrow (r, i) -> ()

let run_undos i =
  let (us, rest) = List.partition (fun elt -> (snd elt) = i) !undos in
  ignore (List.map run_undo (List.map fst (List.rev us)));
  undos := rest;
  ()

let drop_undos i =
  let (us, rest) = List.partition (fun elt -> (snd elt) = i) !undos in
  undos := rest;
  ()

let add_granule at g nv =
  if !current_txn <= 0 then
    ignore (Transaction.Error (at, "adding granule when not in transaction"));
  if List.for_all (fun (g, tid, ov) -> (tid == !current_txn) || (nv >= 0 && ov >= 0)) !granules
  then
    granules := !granules @ [(g, !current_txn, nv)]
  else
    ignore (Transaction.Error (at, "transaction conflict"))

let check_granules = function
  | _ -> true

let drop_granules i =
  granules := List.filter (fun (g, tid, v) -> tid != i) !granules;
  ()
