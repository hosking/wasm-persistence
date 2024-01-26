open Aggr
open Table
open Memory
open Value

(* Pairs of undo action and transaction id *)

let undos : (undo * int) list ref = ref []

(* Triple of granule, transaction id, version (-1 if written) *)
(*   can appear for read and write by same transaction *)

let granules : (granule * int * int) list ref = ref []

let current_txn : int ref = ref (-1)
let other_txn   : int ref = ref (-1)
let other_commit_at_end     : bool ref = ref true
let other_commit_on_conflict: bool ref = ref true

let get_next_txn_id () =
  let tid = !current_txn in (
    current_txn := !current_txn + 1;
    tid)

module Transaction = Error.Make ()
exception Transaction = Transaction.Error

let add_undo at tid u =
  if tid > 0 then undos := (u, tid) :: !undos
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

let conflicting tid ng nv otid og ov =
  (ng = og) && (tid != otid) && (nv < 0 || ov < 0)

let conflicter tid ng nv =
  List.find_map (fun (og, otid, ov) ->
                   if (conflicting tid ng nv otid og ov) then (Option.some otid) else Option.none) !granules

let existing_version ng =
   Option.map (fun (og, tid, ov) -> ov)
     (List.find_opt (fun (og, tid, ov) -> (ng = og) && (!current_txn = tid)) !granules)

let current_version g = 0

let check_granule g v = current_version g = v

let check_granules i =
  List.for_all (fun (g, tid, v) -> check_granule g v)
    (List.filter (fun (g, tid, v) -> i = tid && v >= 0) !granules)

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

let abort_for_conflict at tid =
  if tid = !current_txn then
    false
  else if tid = !other_txn then (
    if !other_commit_on_conflict then (
      if not (commit_txn tid) then
        ignore (Transaction.Error (at, "other txn could not commit"));
      true
    )
    else (
      abort_txn tid;
      true
    )
  )
  else (
    ignore (Transaction.Error (at, "unexpected tid"));
    true (* value doesn't matter *)
  )

let handle_conflict at tid conf_tid =
  (* abort the one with the later timestamp *)
  abort_for_conflict at (if conf_tid < tid then tid else conf_tid)

type granule_status =
  | GSAbortSelf
  | GSOld
  | GSNew

let add_granule_checked at tid ng nv =
  if tid <= 0 then
    ignore (Transaction.Error (at, "adding granule when not in transaction"));
  let cf = conflicter tid ng nv in
    if Option.is_some cf && not (handle_conflict at tid (Option.get cf)) then
      GSAbortSelf
    else (
      let cv = current_version ng in
      let (add_new, remove_old, problem) =
        match existing_version ng with
        | Some ov ->
          if ov < 0 then (false, false, false)
          else if cv != ov then (false, false, true)
          else if nv = ov then (false, false, false)
          else if nv < 0 then (true, true, false)
          else (false, false, true)
        | None -> (true, false, false) in
      if problem then
        GSAbortSelf
      else (
        if remove_old then
          granules := List.filter (fun (og, tid, ov) -> (og != ng) || ( tid != !current_txn)) !granules;
        if add_new then (
          granules := (ng, !current_txn, nv) :: !granules;
          GSNew)
        else
          GSOld
        )
      )

let denied_granule at tid gr v uf =
  match add_granule_checked at tid gr v with
  | GSAbortSelf -> true
  | GSOld -> false
  | GSNew -> add_undo at tid (uf ()); false
