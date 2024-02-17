open Value
open Txns2
open Free

(* Pairs of undo action and transaction id *)

let undos : (undo * int) list ref = ref []

(* Triple of granule, transaction id, version (-1 if written) *)
(*   can appear for read and write by same transaction *)

let granules : (granule * int * int * granule_info) list ref = ref []

let current_txn : int ref = ref (!Flags.timestamp   )
let lo_txn :      int ref = ref (!Flags.lo_timestamp)
let hi_txn :      int ref = ref (!Flags.hi_timestamp)

let pending_txns : Set.t ref = ref Set.empty

let get_next_txn_id () =
  current_txn := !current_txn + 1;
  pending_txns := Set.add (Int32.of_int !current_txn) !pending_txns;
  !current_txn

let get_next_lo_txn_id () =
  lo_txn := !lo_txn + 1;
  pending_txns := Set.add (Int32.of_int !lo_txn) !pending_txns;
  !lo_txn

let get_next_hi_txn_id () =
  hi_txn := !hi_txn + 1;
  pending_txns := Set.add (Int32.of_int !hi_txn) !pending_txns;
  !hi_txn

module Transaction = Error.Make ()
exception Transaction = Transaction.Error

let ttrace s = print_endline ("[" ^ s ^ "]")
let ttracei i s = ttrace ("T" ^ string_of_int i ^ ": " ^ s)

let add_undo at tid u =
  if !Flags.ttrace then ttracei tid "add undo";
  if tid > 0 then undos := (u, tid) :: !undos
  else Transaction.error at "adding undo when not in transaction"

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

let conflicting tid ng nv otid og ov =
  (* This rule says: if see a granule already held for writing by somebody  *)
  (* else, then there is a conflict.  If it's held for reading, given that  *)
  (* in practice we do not record read locks but rather validate on commit, *)
  (* then we do not report a conflict at this point in time.                *)
  (granules_equal ng og) && (tid != otid) && (ov < 0)

let conflicter tid ng nv =
  List.find_map (fun (og, otid, ov, ogi) ->
                   if (conflicting tid ng nv otid og ov) then (Option.some otid) else Option.none) !granules

let existing_version ntid ng =
   Option.map (fun (og, otid, ov, ogi) -> ov)
     (List.find_opt (fun (og, otid, ov, ogi) -> (granules_equal og ng) && (otid = ntid)) !granules)

let check_granule g tid gi v =
  (* This embodies: no committed writer since we sampled the version number, *)
  (* and no current writer.                                                  *)
  !gi = v &&
  not (List.exists (fun (og, otid, ov, ogi) -> conflicting tid g v otid og ov) !granules)

let check_granules i =
  if !Flags.ttrace then ttracei i "check_granules";
  List.for_all (fun (g, tid, v, gi) -> check_granule g tid gi v)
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
  drop_granules tid;
  pending_txns := Set.remove (Int32.of_int tid) !pending_txns

let abort_current_txn () = abort_txn !current_txn

let commit_txn tid =
  if check_granules tid (* validate *)
  then (
    if !Flags.ttrace then ttracei tid "committing";
    drop_undos tid;
    apply_granules tid;
    drop_granules tid;
    pending_txns := Set.remove (Int32.of_int tid) !pending_txns;
    true)
  else (
    abort_txn tid;
    false)

let commit_current_txn () = commit_txn !current_txn

let abort_for_conflict at loser tid =
  if tid = loser then
    true
  else (
    let loser32 = Int32.of_int loser in
    if Set.mem loser32 !pending_txns then (
      abort_txn loser;
      pending_txns := Set.remove loser32 !pending_txns;
    );
    false
  )

let handle_conflict at tid conf_tid =
  (* abort the one with the later timestamp *)
  abort_for_conflict at (max tid conf_tid) tid

type granule_status =
  | GSAbortSelf
  | GSOld
  | GSNew

let add_granule_direct ng tid nv gi =
  granules := (ng, tid, nv, gi) :: !granules

let add_granule_checked at tid ng gi nv =
  if tid <= 0 then
    Transaction.error at "adding granule when not in transaction";
  let cf = conflicter tid ng nv in
    if Option.is_some cf && handle_conflict at tid (Option.get cf) then (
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
          add_granule_direct ng tid nv gi;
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
