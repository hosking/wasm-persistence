(*
 * Simple collection of functions useful for writing test cases.
 *)

open Types
open Value
open Instance
open Txns
open Free

let global (GlobalT (_, t, _) as gt) =
  let v =
    match t with
    | NumT I32T -> Num (I32 666l)
    | NumT I64T -> Num (I64 666L)
    | NumT F32T -> Num (F32 (F32.of_float 666.6))
    | NumT F64T -> Num (F64 (F64.of_float 666.6))
    | VecT V128T -> Vec (V128 (V128.I32x4.of_lanes [666l; 666l; 666l; 666l]))
    | RefT (_, t) -> Ref (NullRef t)
    | TRefT (_, _, t) -> TRef (NullTRef t)
    | BotT -> assert false
  in ExternGlobal (Global.alloc gt v)

let tglobal (GlobalT (_, t, _) as gt) =
  let v =
    match t with
    | NumT I32T -> Num (I32 666l)
    | NumT I64T -> Num (I64 666L)
    | NumT F32T -> Num (F32 (F32.of_float 666.6))
    | NumT F64T -> Num (F64 (F64.of_float 666.6))
    | VecT V128T -> Vec (V128 (V128.I32x4.of_lanes [666l; 666l; 666l; 666l]))
    | RefT (_, t) -> Ref (NullRef t)
    | TRefT (_, _, t) -> TRef (NullTRef t)
    | BotT -> assert false
  in TExternGlobal (Global.talloc gt v)

let table =
  let tt = TableT ({min = 10l; max = Some 20l}, RefT (Null, FuncHT)) in
  ExternTable (Table.alloc tt (NullRef FuncHT))

let ttable =
  let tt = TableT ({min = 10l; max = Some 20l}, TRefT (Null, TPermNone, TFuncHT)) in
  TExternTable (Table.talloc tt (NullTRef TFuncHT))

let ttable_granule_size _ _ =
  let g = !Flags.ttable_granule in
  [Num (I32 (Int32.of_int g))]

let memory =
  let mt = MemoryT {min = 1l; max = Some 2l} in
  ExternMemory (Memory.alloc mt)

let tmemory =
  let mt = TMemoryT {min = 1l; max = Some 2l} in
  TExternMemory (Memory.talloc mt)

let tmemory_granule_size _ _ =
  let g = !Flags.tmemory_granule in
  [Num (I32 (Int32.of_int g))]

let func f ft =
  let dt = DefT (RecT [SubT (Final, [], ST (DefFuncT ft))], 0l) in
  ExternFunc (Func.alloc_host dt (f ft))

let tfunc f ft =
  let dt = DefT (RecT [SubT (Final, [], TST (DefTFuncT ft))], 0l) in
  ExternFunc (Func.talloc_host dt (f ft))

let specfunc f ft =
  let dt = DefT (RecT [SubT (Final, [], ST (DefFuncT ft))], 0l) in
  ExternFunc (Func.alloc_special dt (f ft))

let spectfunc f ft =
  let dt = DefT (RecT [SubT (Final, [], TST (DefTFuncT ft))], 0l) in
  ExternFunc (Func.talloc_special dt (f ft))

let print_value v =
  Printf.printf "%s : %s\n"
    (string_of_value v) (string_of_val_type (type_of_value v))

let print _ vs =
  List.iter print_value vs;
  flush_all ();
  []

let next_lo_tid _ args =
  let tid = Txns.get_next_lo_txn_id () in
  [Num (I32 (Int32.of_int tid))]

let next_hi_tid _ args =
  let tid = Txns.get_next_hi_txn_id () in
  [Num (I32 (Int32.of_int tid))]

(*
  host_commit_txn result code meanings:
  0: tid was around and commit was successful
  1: tid was around but commit failed
  2: tid was not around
  3: argument type mismatch
*)
let host_commit_txn _ args =
  match args with
  | [Num (I32 tid)] ->
    let itid = Int32.to_int tid in
    if Set.mem tid !pending_txns
    then
      if Txns.commit_txn itid
      then (
        (* well-formed and success *)
        [Num (I32 0l)]
        )
      else
        (* well-formed and failure *)
        [Num (I32 1l)]
    else
      (* not well-formed: tid is not around *)
      [Num (I32 2l)]
  | _ -> (* not well-formed: bad arguments *)
    [Num (I32 3l)]

(*
  host_abort_txn result code meanings:
  0: tid was around so abort was run
  2: tid was not around
  3: argument type mismatch
*)
let host_abort_txn _ args =
  match args with
  | [Num (I32 tid)] ->
    let itid = Int32.to_int tid in
    if Set.mem tid !pending_txns
    then (
      Txns.abort_txn itid;
      (* well-formed *)
      [Num (I32 0l)]
      )
    else
      (* not well-formed: tid is not around *)
      [Num (I32 2l)]
  | _ ->
    (* not well-formed: bad arguments *)
    [Num (I32 3l)]

let current_tid _ otid args =
  [Num (I32 (Int32.of_int otid))]

(*
  run_as_tid result code meanings:
  0: all went well
  1: transaction failed (e.g., conflict)
  2: tid is not different from current
  3: argument type mismatch
  4: result type mismatch
*)
let run_as_tid _ otid args =
  match args with
  | [Num (I32 tid); TRef (TFuncRef f); TRef r] ->
    let itid = Int32.to_int tid in
    if itid = otid
    then
      (* bad tid *)
      [Num (I32 2l); TRef (NullTRef TAnyHT)]
    else (
      let vs = [TRef r] in
      try (
        let vs' = Eval.tinvoke f vs itid in
        match vs' with
        | TRef r :: _ ->
          [Num (I32 0l); TRef r]
        | _ ->
          [Num (I32 4l); TRef (NullTRef TAnyHT)])
      with Eval.Crash (_, "uncaught transaction failure") -> (
        abort_txn itid;
        [Num (I32 1l); TRef (NullTRef TAnyHT)]
      )
    )
  | _ ->
    (* not well-formed: bad arguments *)
    [Num (I32 3l); TRef (NullTRef TAnyHT)]

let get_tmemory_granule_size _ _ =
  [Num (I32 (Int32.of_int !Flags.tmemory_granule))]

let lookup name t =
  match Utf8.encode name, t with
  | "print", _ -> func print (FuncT ([], []))
  | "print_i32", _ -> func print (FuncT ([NumT I32T], []))
  | "print_i64", _ -> func print (FuncT ([NumT I64T], []))
  | "print_f32", _ -> func print (FuncT ([NumT F32T], []))
  | "print_f64", _ -> func print (FuncT ([NumT F64T], []))
  | "print_i32_f32", _ -> func print (FuncT ([NumT I32T; NumT F32T], []))
  | "print_f64_f64", _ -> func print (FuncT ([NumT F64T; NumT F64T], []))
  | "global_i32", _ -> global (GlobalT (Cons, NumT I32T, BaseGlobal))
  | "global_i64", _ -> global (GlobalT (Cons, NumT I64T, BaseGlobal))
  | "global_f32", _ -> global (GlobalT (Cons, NumT F32T, BaseGlobal))
  | "global_f64", _ -> global (GlobalT (Cons, NumT F64T, BaseGlobal))
  | "table", _ -> table
  | "memory", _ -> memory
  | "next_lo_tid", _ -> func next_lo_tid (FuncT ([], [NumT I32T]))
  | "next_hi_tid", _ -> func next_hi_tid (FuncT ([], [NumT I32T]))
  | "commit_txn", _ -> func host_commit_txn (FuncT ([NumT I32T], [NumT I32T]))
  | "abort_txn" , _ -> func host_abort_txn  (FuncT ([NumT I32T], [NumT I32T]))
  | "current_tid", _ -> specfunc current_tid (FuncT ([], [NumT I32T]))
  | "run_as_tid", _ -> specfunc run_as_tid (FuncT ([NumT I32T;
                                                    TRefT (Null, TPermNone, TFuncHT);
                                                    TRefT (Null, TPermNone, TAnyHT)],
                                                   [NumT I32T;
                                                    TRefT (Null, TPermNone, TAnyHT)]))
  | "memory-granule_size", _ -> func get_tmemory_granule_size (FuncT ([], [NumT I32T]))

  | "tprint", _ -> tfunc print (TFuncT ([], []))
  | "tprint_i32", _ -> tfunc print (TFuncT ([NumT I32T], []))
  | "tprint_i64", _ -> tfunc print (TFuncT ([NumT I64T], []))
  | "tprint_f32", _ -> tfunc print (TFuncT ([NumT F32T], []))
  | "tprint_f64", _ -> tfunc print (TFuncT ([NumT F64T], []))
  | "tprint_i32_f32", _ -> tfunc print (TFuncT ([NumT I32T; NumT F32T], []))
  | "tprint_f64_f64", _ -> tfunc print (TFuncT ([NumT F64T; NumT F64T], []))
  | "tglobal_i32", _ -> tglobal (GlobalT (Cons, NumT I32T, TxnGlobal))
  | "tglobal_i64", _ -> tglobal (GlobalT (Cons, NumT I64T, TxnGlobal))
  | "tglobal_f32", _ -> tglobal (GlobalT (Cons, NumT F32T, TxnGlobal))
  | "tglobal_f64", _ -> tglobal (GlobalT (Cons, NumT F64T, TxnGlobal))
  | "ttable", _ -> ttable
  | "ttable_granule_size", _ -> func ttable_granule_size (FuncT ([], [NumT I32T]))
  | "tttable_granule_size", _ -> tfunc ttable_granule_size (TFuncT ([], [NumT I32T]))
  | "tmemory", _ -> tmemory
  | "tmemory_granule_size", _ -> func tmemory_granule_size (FuncT ([], [NumT I32T]))
  | "ttmemory_granule_size", _ -> tfunc tmemory_granule_size (TFuncT ([], [NumT I32T]))
  | "tnext_lo_tid", _ -> tfunc next_lo_tid (TFuncT ([], [NumT I32T]))
  | "tnext_hi_tid", _ -> tfunc next_hi_tid (TFuncT ([], [NumT I32T]))
  | "tcommit_txn", _ -> tfunc host_commit_txn (TFuncT ([NumT I32T], [NumT I32T]))
  | "tabort_txn" , _ -> tfunc host_abort_txn  (TFuncT ([NumT I32T], [NumT I32T]))
  | "tcurrent_tid", _ -> spectfunc current_tid (TFuncT ([], [NumT I32T]))
  | "trun_as_tid", _ -> spectfunc run_as_tid (TFuncT ([NumT I32T;
                                                       TRefT (Null, TPermNone, TFuncHT);
                                                       TRefT (Null, TPermNone, TAnyHT)],
                                                      [NumT I32T;
                                                       TRefT (Null, TPermNone, TAnyHT)]))
  | "tmemory-granule_size", _ ->tfunc get_tmemory_granule_size (TFuncT ([], [NumT I32T]))
  | _ -> raise Not_found
