open Aggr
open Table
open Memory
open Value

(*
  | HeapItem  of tref_ 
  | TxnTable  of ttable  ref * int
  | TxnMemory of tmemory ref * int
  | TxnTableSize  of ttable ref
  | TxnMemorySize of tmemory ref
*)

(*
  | UndoHeapItem   of ref_ * field list
  | UndoTableSet   of ttable  ref * int * tref_ array
  | UndoMemorySet  of tmemory ref * int * memory'
  | UndoTableGrow  of ttable  ref * int
  | UndoMemoryGrow of tmemory ref * int
*)

(* Pairs of undo action and transaction id *)

let undos : (undo * int) list ref = ref []

(* Triple of granule, transaction id, version (-1 if written) *)
(*   can appear for read and write by same transaction *)

let granules : (granule * int * int) list ref = ref []

let current_txn : int ref = ref (-1)
let other_txn   : int ref = ref (-1)
let other_commit_at_end     : bool ref = ref true
let other_commit_on_conflict: bool ref = ref true

module Transaction = Error.Make ()
exception Transaction = Transaction.Error

module Conflict = Error.Make ()
exception Conflict = Conflict.Error

let add_undo at u =
  if !current_txn > 0 then undos := (u, !current_txn) :: !undos
  else ignore (Transaction.Error (at, "adding undo when not in transaction"))

let run_undo u =
  match u with
  | UndoStruct (TStructRef (TStruct (_, flds, _)), oflds)
  | UndoArray  (TArrayRef  (TArray  (_, flds, _)), oflds) ->
    restore_fields flds oflds
  | UndoTable (tab, gidx, refs) -> Table.ttable_set_granule_data tab gidx refs
  | UndoTableSize (tab, osize, r) -> Table.trestore tab osize r
  | UndoMemory (mem, gidx, data) -> Memory.tmemory_set_granule_data mem gidx data
  | UndoMemorySize (mem, osize) -> Memory.trestore mem osize
  | _ -> ()  (* TODO: throw an error *)

let run_undos i =
  let (us, rest) = List.partition (fun elt -> (snd elt) = i) !undos in
  ignore (List.map run_undo (List.map fst us));
  undos := rest;
  ()

let drop_undos i =
  let (us, rest) = List.partition (fun elt -> (snd elt) = i) !undos in
  undos := rest;
  ()

let conflicting ng nv og tid ov =
  (ng == og) && (!current_txn != tid) && (nv < 0 || ov < 0)

let conflicter ng nv =
  List.find_map (fun (og, tid, ov) ->
                   if (conflicting ng nv og tid ov) then (Option.some tid) else Option.none) !granules

let existing_version ng =
   Option.map (fun (og, tid, ov) -> ov)
     (List.find_opt (fun (og, tid, ov) -> (ng == og) && (!current_txn == tid)) !granules)

let current_version g = 0

let check_granule g v = current_version g == v

let check_granules i =
  List.for_all (fun (g, tid, v) -> check_granule g v)
    (List.filter (fun (g, tid, v) -> i == tid && v >= 0) !granules)

let drop_granules i =
  granules := List.filter (fun (g, tid, v) -> tid != i) !granules;
  ()

(* Conflict resolution: *)
(* Principle: wait-die, i.e., if lower priority (newer, meaning higher tid),
   then die, otherwise wait.  However, in testing, we can't really wait, so
   in that case we resolve the conflicting transaction according to whether it
   is supposed to commit or abort, and then we continue.
*)

let abort_txn tid =
  run_undos tid;
  drop_granules tid

let abort_current_txn = abort_txn !current_txn
let abort_other_txn   = abort_txn !other_txn

let commit_txn tid =
  if check_granules tid (* validate *)
  then (drop_undos tid; drop_granules tid; true)
  else (abort_txn tid; false)

let commit_other_txn at =
  if not (commit_txn !other_txn) then
    ignore (Transaction.Error (at, "other txn could not commit"));
  ()

let commit_current_txn = commit_txn !current_txn

let handle_conflict at tid =
  (* when testing, there is only ever one other txn *)
  if tid != !other_txn then ignore (Transaction.Error (at, "other txn id does not match"));
  if tid < !current_txn
  then ( (* other has higher priority, so current should die *)
    abort_current_txn;
    ignore (Conflict.Error (at, "transaction conflict"))
    )
  else if !other_commit_on_conflict
    then commit_other_txn at
    else abort_other_txn

let add_granule_checked at ng nv =
  if !current_txn <= 0 then
    ignore (Transaction.Error (at, "adding granule when not in transaction"));
  match conflicter ng nv with
  | Some cfr -> handle_conflict at cfr
  | _ -> (
    let cv = current_version ng in
    let (add_new, remove_old, problem) =
      match existing_version ng with
      | Some ov ->
        if ov < 0 then (false, false, false)
        else if cv != ov then (false, false, true)
        else if nv == ov then (false, false, false)
        else if nv < 0 then (true, true, false)
        else (false, false, true)
      | None -> (true, false, false) in
    if problem then (
      abort_current_txn;
      ignore (Conflict.Error (at, "transaction conflict"))
    );
    if remove_old then
      granules := List.filter (fun (og, tid, ov) -> (og != ng) || ( tid != !current_txn)) !granules;
    if add_new then
      granules := (ng, !current_txn, nv) :: !granules
    )
