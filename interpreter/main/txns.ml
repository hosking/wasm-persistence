open Aggr
open Global
open Table
open Memory
open Value

(* Pairs of undo action and transaction id *)

let undos : (undo * int) list ref = ref []

(* Triple of granule, transaction id, version (-1 if written) *)
(*   can appear for read and write by same transaction *)

let granules : (granule * int * int * granule_info) list ref = ref []

let current_txn : int ref = ref 0
let other_txn   : int ref = ref (-1)
let other_commit_at_end     : bool ref = ref true
let other_commit_on_conflict: bool ref = ref true

let get_next_txn_id () =
  current_txn := !current_txn + 1;
  !current_txn

module Transaction = Error.Make ()
exception Transaction = Transaction.Error

let ttrace s = print_endline ("[" ^ s ^ "]")
let ttracei i s = ttrace ("T" ^ string_of_int i ^ ": " ^ s)

let add_undo at tid u =
  if !Flags.ttrace then ttracei tid "add undo";
  if tid > 0 then undos := (u, tid) :: !undos
  else Transaction.error at "adding undo when not in transaction"

let run_undo u =
  match u with
  | UndoStruct (TStructRef (TStruct (_, flds, _)), oflds)
  | UndoArray  (TArrayRef  (TArray  (_, flds, _)), oflds) ->
    restore_fields flds oflds
  | UndoGlobal (gl, v) -> tglobal_set_granule_data gl v
  | UndoTable (tab, gidx, refs) -> Table.ttable_set_granule_data tab gidx refs
  | UndoTableSize (tab, osize, r) -> Table.trestore tab osize r
  | UndoMemory (mem, gidx, data) -> Memory.tmemory_set_granule_data mem gidx data
  | UndoMemorySize (mem, osize) -> Memory.trestore mem osize
  | _ -> ()  (* TODO: throw an error *)

let run_undos i =
  if !Flags.ttrace then ttracei i "run_undos";
  let (us, rest) = List.partition (fun elt -> (snd elt) = i) !undos in
  ignore (List.map run_undo (List.map fst us));
  undos := rest;
  ()

let drop_undos i =
  if !Flags.ttrace then ttracei i "drop_undos";
  let (us, rest) = List.partition (fun elt -> (snd elt) = i) !undos in
  undos := rest;
  ()

let granules_equal g1 g2 =
  match (g1, g2) with
  | (GranuleStruct r1, GranuleStruct r2)
  | (GranuleArray  r1, GranuleArray  r2) -> r1 = r2
  | (GranuleGlobal gg1, GranuleGlobal gg2) -> gg1 = gg2
  | (GranuleTable (t1, i1), GranuleTable (t2, i2)) -> t1 == t2 && i1 = i2
  | (GranuleTableSize t1, GranuleTableSize t2) -> t1 == t2
  | (GranuleMemory (m1, i1), GranuleMemory (m2, i2)) -> m1 == m2 && i1 = i2
  | (GranuleMemorySize m1, GranuleMemorySize m2) -> m1 == m2
  | _ -> false

let conflicting tid ng nv otid og ov =
  (granules_equal ng og) && (tid != otid) && (nv < 0 || ov < 0)

let conflicter tid ng nv =
  List.find_map (fun (og, otid, ov, ogi) ->
                   if (conflicting tid ng nv otid og ov) then (Option.some otid) else Option.none) !granules

let existing_version ntid ng =
   Option.map (fun (og, otid, ov, ogi) -> ov)
     (List.find_opt (fun (og, otid, ov, ogi) -> (granules_equal og ng) && (otid = ntid)) !granules)

let check_granule gi v = !gi = v

let check_granules i =
  if !Flags.ttrace then ttracei i "check_granules";
  List.for_all (fun (g, tid, v, gi) -> check_granule gi v)
    (List.filter (fun (g, tid, v, gi) -> i = tid && v >= 0) !granules)

let apply_granule gi = (gi := !gi + 1)

let apply_granules i =
  if !Flags.ttrace then ttracei i "apply_granules";
  List.iter (fun (g, tid, v, gi) -> apply_granule gi)
            (List.filter (fun (g, tid, v, gi) -> tid = i) !granules)

let drop_granules i =
  if !Flags.ttrace then ttracei i "drop_granules";
  granules := List.filter (fun (g, tid, v, gi) -> tid != i) !granules;
  ()

(* Conflict resolution: *)
(* Principle: wait-die, i.e., if lower priority (newer, meaning higher tid),
   then die, otherwise wait.  However, in testing, we can't really wait, so
   in that case we resolve the conflicting transaction according to whether it
   is supposed to commit or abort, and then we continue.
*)

let abort_txn tid =
  if !Flags.ttrace then ttracei tid "aborting";
  run_undos tid;
  drop_granules tid

let abort_current_txn () = abort_txn !current_txn
let abort_other_txn   () = abort_txn !other_txn

let commit_txn tid =
  if check_granules tid (* validate *)
  then (
    if !Flags.ttrace then ttracei tid "committing";
    drop_undos tid;
    apply_granules tid;
    drop_granules tid;
    true)
  else (
    abort_txn tid;
    false)

let commit_other_txn at =
  if not (commit_txn !other_txn) then
    Transaction.error at "other txn could not commit"

let commit_current_txn () = commit_txn !current_txn

let abort_for_conflict at tid =
  if tid = !current_txn then
    false
  else if tid = !other_txn then (
    if !other_commit_on_conflict then (
      if not (commit_txn tid) then
        Transaction.error at "other txn could not commit";
      true
    )
    else (
      abort_txn tid;
      true
    )
  )
  else
    Transaction.error at "unexpected tid"

let handle_conflict at tid conf_tid =
  (* abort the one with the later timestamp *)
  abort_for_conflict at (if conf_tid < tid then tid else conf_tid)

type granule_status =
  | GSAbortSelf
  | GSOld
  | GSNew

let add_granule_checked at tid ng gi nv =
  if tid <= 0 then
    Transaction.error at "adding granule when not in transaction";
  let cf = conflicter tid ng nv in
    if Option.is_some cf && not (handle_conflict at tid (Option.get cf)) then (
      if !Flags.ttrace then ttrace (
        "conflicter and handle_conflict victim; tid = " ^ string_of_int tid ^
        "; otid = " ^ string_of_int (Option.get cf));
      GSAbortSelf)
    else (
      let cv = !gi in
      let (add_new, remove_old, problem) =
        match existing_version tid ng with
        | Some ov ->
          if ov < 0 then (
            if !Flags.ttrace then ttracei tid "ov < 0";        (false, false, false))
          else if cv != ov then (
            if !Flags.ttrace then ttracei tid "cv != ov";      (false, false, true ))
          else if nv = ov then (
            if !Flags.ttrace then ttracei tid "n = ov";        (false, false, false))
          else if nv < 0 then (
            if !Flags.ttrace then ttracei tid "nv < 0";        (true , true , false))
          else (
            if !Flags.ttrace then ttracei tid "Some ov other"; (false, false, true ))
        | None -> (
            if !Flags.ttrace then ttracei tid ("no existing version; nv = " ^ string_of_int nv);
                                                         (true , false, false)) in
      if problem then (
        if !Flags.ttrace then ttracei tid "problem - aborting self";
        GSAbortSelf)
      else (
        if remove_old then (
          if !Flags.ttrace then ttracei tid "removing old granule";
          granules := List.filter (fun (og, otid, ov, ogi) -> (og != ng) || (tid != otid)) !granules
        );
        if add_new then (
          if !Flags.ttrace then ttracei tid "adding new granule";
          granules := (ng, tid, nv, gi) :: !granules;
          GSNew)
        else
          GSOld
        )
      )

let denied_granule at tid gr gi v uf =
  if !Flags.ttrace then ttracei tid "denied_granule";
  match add_granule_checked at tid gr gi v with
  | GSAbortSelf -> true
  | GSOld -> false
  | GSNew -> (
    (match uf () with
     | Some u -> add_undo at tid u
     | None -> ());
    false
    )
