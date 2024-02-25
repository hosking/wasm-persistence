open Ast
open Pack
open Source
open Types
open Value
open Instance
open Txns

(* Errors *)

module Link = Error.Make ()
module Trap = Error.Make ()
module Crash = Error.Make ()
module Exhaustion = Error.Make ()

exception Link = Link.Error
exception Trap = Trap.Error
exception Crash = Crash.Error (* failure that cannot happen in valid code *)
exception Exhaustion = Exhaustion.Error

let table_error at = function
  | Table.Bounds -> "out of bounds table access"
  | Table_types.SizeOverflow -> "table size overflow"
  | Table.SizeLimit -> "table size limit reached"
  | Table.Type -> Crash.error at "type mismatch at table access"
  | exn -> raise exn

let ttable_error at = function
  | Table.Bounds -> "out of bounds ttable access"
  | Table_types.SizeOverflow -> "ttable size overflow"
  | Table.SizeLimit -> "ttable size limit reached"
  | Table.Type -> Crash.error at "type mismatch at ttable access"
  | exn -> raise exn

let memory_error at = function
  | Memory.Bounds -> "out of bounds memory access"
  | Memory_types.SizeOverflow -> "memory size overflow"
  | Memory_types.SizeLimit -> "memory size limit reached"
  | Memory.Type -> Crash.error at "type mismatch at memory access"
  | exn -> raise exn

let tmemory_error at = function
  | Memory.Bounds -> "out of bounds tmemory access"
  | Memory_types.SizeOverflow -> "tmemory size overflow"
  | Memory_types.SizeLimit -> "tmemory size limit reached"
  | Memory.Type -> Crash.error at "type mismatch at tmemory access"
  | exn -> raise exn

let numeric_error at = function
  | Ixx.Overflow -> "integer overflow"
  | Ixx.DivideByZero -> "integer divide by zero"
  | Ixx.InvalidConversion -> "invalid conversion to integer"
  | Value.TypeError (i, v, t) ->
    Crash.error at
      ("type error, expected " ^ string_of_num_type t ^ " as operand " ^
       string_of_int i ^ ", got " ^ string_of_num_type (type_of_num v))
  | exn -> raise exn


(* Administrative Expressions & Configurations *)

type 'a stack = 'a list

type frame =
{
  inst : module_inst;
  locals : value option ref list;
}

let get_locals ls =
  List.map (fun lcl -> !lcl) ls

let set_locals ls vs =
  List.iter2 (fun lcl v -> lcl := v) ls vs

type code = value stack * admin_instr list

and admin_instr = admin_instr' phrase
and admin_instr' =
  | Plain of instr'
  | Refer of ref_
  | TRefer of tref_
  | Invoke of func_inst
  | TInvoke of tfunc_inst
  | Trapping of string
  | Txn of int * int * int * code
  | Aborting of int32
  | TxnCatch of int * code * value option list option * instr list
  | Returning of value stack
  | ReturningInvoke  of value stack * func_inst
  | ReturningTInvoke of value stack * tfunc_inst
  | Breaking of int32 * value stack
  | Label of int * instr list * code
  | Frame of int * frame * code

type config =
{
  frame : frame;
  code : code;
  budget : int;  (* to model stack overflow *)
  tid : int;  (* transaction id; 0 means none *)
}

let frame inst locals = {inst; locals}
let config inst vs es tid =
  {frame = frame inst []; code = vs, es; budget = !Flags.budget; tid = tid}

let plain e = Plain e.it @@ e.at

let admin_instr_of_value (v : value) at : admin_instr' =
  match v with
  | Num n -> Plain (Const (n @@ at))
  | Vec v -> Plain (VecConst (v @@ at))
  | Ref  r -> Refer  r
  | TRef r -> TRefer r

let is_jumping e =
  match e.it with
  | Trapping _
  | Returning _ | ReturningInvoke _ | ReturningTInvoke _
  | Breaking _
  | Aborting _ -> true
  | _ -> false

let lookup category list x =
  try Lib.List32.nth list x.it with Failure _ ->
    Crash.error x.at ("undefined " ^ category ^ " " ^ Int32.to_string x.it)

let type_ (inst : module_inst) x = lookup "type" inst.types x
let func  (inst : module_inst) x = lookup "function"  inst.funcs  x
let tfunc (inst : module_inst) x = lookup "tfunction" inst.tfuncs x
let table  (inst : module_inst) x = lookup "table"  inst.tables  x
let ttable (inst : module_inst) x = lookup "ttable" inst.ttables x
let memory  (inst : module_inst) x = lookup "memory"  inst.memories  x
let tmemory (inst : module_inst) x = lookup "tmemory" inst.tmemories x
let global  (inst : module_inst) x = lookup "global"  inst.globals  x
let tglobal (inst : module_inst) x = lookup "tglobal" inst.tglobals x
let elem  (inst : module_inst) x = lookup "element segment"  inst.elems  x
let telem (inst : module_inst) x = lookup "telement segment" inst.telems x
let data  (inst : module_inst) x = lookup "data segment"  inst.datas  x
let tdata (inst : module_inst) x = lookup "tdata segment" inst.tdatas x
let local (frame : frame) x = lookup "local" frame.locals x

let all_str_type (inst : module_inst) x = expand_def_type (type_ inst x)
let func_type (inst : module_inst) x = as_func_str_type (as_str_type (all_str_type inst x))
let struct_type  (inst : module_inst) x = as_struct_str_type   (as_str_type  (all_str_type inst x))
let tstruct_type (inst : module_inst) x = as_tstruct_str_type  (as_tstr_type (all_str_type inst x))
let array_type  (inst : module_inst) x = as_array_str_type  (as_str_type  (all_str_type inst x))
let tarray_type (inst : module_inst) x = as_tarray_str_type (as_tstr_type (all_str_type inst x))

let subst_of (inst : module_inst) = function
  | StatX x when x < Lib.List32.length inst.types ->
    DefHT (type_ inst (x @@ Source.no_region))
  | x -> VarHT x

let any_ref (inst : module_inst) x i at =
  try Table.load (table inst x) i with Table.Bounds ->
    Trap.error at ("undefined element " ^ Int32.to_string i)

let any_tref (inst : module_inst) x i at =
  try Table.tload (ttable inst x) i with Table.Bounds ->
    Trap.error at ("undefined telement " ^ Int32.to_string i)

let func_ref (inst : module_inst) x i at =
  match any_ref inst x i at with
  | FuncRef f -> f
  | NullRef _ -> Trap.error at ("uninitialized element " ^ Int32.to_string i)
  | _ -> Crash.error at ("type mismatch for element " ^ Int32.to_string i)

let tfunc_ref (inst : module_inst) x i at =
  match any_tref inst x i at with
  | TFuncRef f -> f
  | NullTRef _ -> Trap.error at ("uninitialized telement " ^ Int32.to_string i)
  | _ -> Crash.error at ("type mismatch for telement " ^ Int32.to_string i)

let block_type (inst : module_inst) bt at =
  match bt with
  | ValBlockType None -> InstrT ([], [], [])
  | ValBlockType (Some t) -> InstrT ([], [subst_val_type (subst_of inst) t], [])
  | VarBlockType x ->
    let FuncT (ts1, ts2) = func_type inst x in InstrT (ts1, ts2, [])

let take n (vs : 'a stack) at =
  try Lib.List.take n vs with Failure _ -> Crash.error at "stack underflow"

let drop n (vs : 'a stack) at =
  try Lib.List.drop n vs with Failure _ -> Crash.error at "stack underflow"

let split n (vs : 'a stack) at = take n vs at, drop n vs at


(* Evaluation *)

(*
 * Conventions:
 *   e  : instr
 *   v  : value
 *   es : instr list
 *   vs : value stack
 *   c : config
 *)

let mem_oob frame x i n =
  I64.gt_u (I64.add (I64_convert.extend_i32_u i) (I64_convert.extend_i32_u n))
    (Memory.bound (memory frame.inst x))

let tmem_oob frame x i n =
  I64.gt_u (I64.add (I64_convert.extend_i32_u i) (I64_convert.extend_i32_u n))
    (Memory_types.tbound (tmemory frame.inst x))

let data_oob frame x i n =
  I64.gt_u (I64.add (I64_convert.extend_i32_u i) (I64_convert.extend_i32_u n))
    (Data.size (data frame.inst x))

let tdata_oob frame x i n at tid =
  I64.gt_u (I64.add (I64_convert.extend_i32_u i) (I64_convert.extend_i32_u n))
    (Data.tsize (tdata frame.inst x) at tid)

let table_oob frame x i n =
  I64.gt_u (I64.add (I64_convert.extend_i32_u i) (I64_convert.extend_i32_u n))
    (I64_convert.extend_i32_u (Table.size (table frame.inst x)))

let ttable_oob frame x i n =
  I64.gt_u (I64.add (I64_convert.extend_i32_u i) (I64_convert.extend_i32_u n))
    (I64_convert.extend_i32_u (Table_types.tsize (ttable frame.inst x)))

let elem_oob frame x i n =
  I64.gt_u (I64.add (I64_convert.extend_i32_u i) (I64_convert.extend_i32_u n))
    (I64_convert.extend_i32_u (Elem.size (elem frame.inst x)))

let telem_oob frame x i n at tid =
  I64.gt_u (I64.add (I64_convert.extend_i32_u i) (I64_convert.extend_i32_u n))
    (I64_convert.extend_i32_u (Elem.tsize (telem frame.inst x) at tid))

let array_oob a i n =
  I64.gt_u (I64.add (I64_convert.extend_i32_u i) (I64_convert.extend_i32_u n))
    (I64_convert.extend_i32_u (Aggr.array_length a))

let tarray_oob a i n =
  I64.gt_u (I64.add (I64_convert.extend_i32_u i) (I64_convert.extend_i32_u n))
    (I64_convert.extend_i32_u (Aggr.tarray_length a))

let rec step (c : config) : config =
  let vs, es = c.code in
  let e = List.hd es in
  let vs', es' =
    match e.it, vs with
    | Plain e', vs ->
      (match e', vs with
      | Unreachable, vs ->
        vs, [Trapping "unreachable executed" @@ e.at]

      | Nop, vs ->
        vs, []

      | Block (bt, es'), vs ->
        let InstrT (ts1, ts2, _xs) = block_type c.frame.inst bt e.at in
        let n1 = List.length ts1 in
        let n2 = List.length ts2 in
        let args, vs' = split n1 vs e.at in
        vs', [Label (n2, [], (args, List.map plain es')) @@ e.at]

      | Loop (bt, es'), vs ->
        let InstrT (ts1, ts2, _xs) = block_type c.frame.inst bt e.at in
        let n1 = List.length ts1 in
        let args, vs' = split n1 vs e.at in
        vs', [Label (n1, [e' @@ e.at], (args, List.map plain es')) @@ e.at]

      | If (bt, es1, es2), Num (I32 i) :: vs' ->
        if i = 0l then
          vs', [Plain (Block (bt, es2)) @@ e.at]
        else
          vs', [Plain (Block (bt, es1)) @@ e.at]

      | TTry (bt, es1, es2), vs ->
        let InstrT (ts1, ts2, _xs) = block_type c.frame.inst bt e.at in
        let n1 = List.length ts1 in
        let n2 = List.length ts2 in
        let args, vs' = split n1 vs e.at in
        if c.tid = 0 then
          vs', [TxnCatch (n2, (args, List.map plain es1), Option.none, es2) @@ e.at]
        else
          (* just run es1 as a block *)
          vs', [Label (n2, [e' @@ e.at], (args, List.map plain es1)) @@ e.at]

      | TBlock (bt, es1, es2), vs ->
        let InstrT (ts1, ts2, _xs) = block_type c.frame.inst bt e.at in
        let n1 = List.length ts1 in
        let n2 = List.length ts2 in
        let args, vs' = split n1 vs e.at in
        if c.tid = 0 then (
          let tid = get_next_txn_id () in (
            if !Flags.ttrace then
              print_endline ("TBlock new txn id = " ^ string_of_int tid);
            let txn = [Txn (tid, n1, n2, (args, List.map plain es1)) @@ e.at] in
            let lo = Option.some (get_locals c.frame.locals) in
            vs', [TxnCatch (n2, (args, txn), lo, es2) @@ e.at]
          )
        )
        else
          (* just run es1 as a block *)
          vs', [Label (n2, [e' @@ e.at], (args, List.map plain es1)) @@ e.at]

      | TFail, Num (I32 i) :: vs' ->
        vs', [Aborting i @@ e.at]

      | Br x, vs ->
        [], [Breaking (x.it, vs) @@ e.at]

      | BrIf x, Num (I32 i) :: vs' ->
        if i = 0l then
          vs', []
        else
          vs', [Plain (Br x) @@ e.at]

      | BrTable (xs, x), Num (I32 i) :: vs' ->
        if I32.ge_u i (Lib.List32.length xs) then
          vs', [Plain (Br x) @@ e.at]
        else
          vs', [Plain (Br (Lib.List32.nth xs i)) @@ e.at]

      | BrOnNull x, Ref (NullRef _) :: vs' ->
        vs', [Plain (Br x) @@ e.at]

      | BrOnTNull x, TRef (NullTRef _) :: vs' ->
        vs', [Plain (Br x) @@ e.at]

      | BrOnNull x, Ref r :: vs' ->
        Ref r :: vs', []

      | BrOnTNull x, TRef r :: vs' ->
        TRef r :: vs', []

      | BrOnNonNull x, Ref (NullRef _) :: vs' ->
        vs', []

      | BrOnTNonNull x, TRef (NullTRef _) :: vs' ->
        vs', []

      | BrOnNonNull x, Ref r :: vs' ->
        Ref r :: vs', [Plain (Br x) @@ e.at]

      | BrOnTNonNull x, TRef r :: vs' ->
        TRef r :: vs', [Plain (Br x) @@ e.at]

      | BrOnCast (x, _rt1, rt2), Ref r :: vs' ->
        let rt2' = subst_ref_type (subst_of c.frame.inst) rt2 in
        if Match.match_ref_type [] (type_of_ref r) rt2' then
          Ref r :: vs', [Plain (Br x) @@ e.at]
        else
          Ref r :: vs', []

      | BrOnTCast (x, _rt1, rt2), TRef r :: vs' ->
        let rt2' = subst_tref_type (subst_of c.frame.inst) rt2 in
        if Match.match_tref_type [] (type_of_tref r) rt2' then
          TRef r :: vs', [Plain (Br x) @@ e.at]
        else
          TRef r :: vs', []

      | BrOnCastFail (x, _rt1, rt2), Ref r :: vs' ->
        let rt2' = subst_ref_type (subst_of c.frame.inst) rt2 in
        if Match.match_ref_type [] (type_of_ref r) rt2' then
          Ref r :: vs', []
        else
          Ref r :: vs', [Plain (Br x) @@ e.at]

      | BrOnTCastFail (x, _rt1, rt2), TRef r :: vs' ->
        let rt2' = subst_tref_type (subst_of c.frame.inst) rt2 in
        if Match.match_tref_type [] (type_of_tref r) rt2' then
          TRef r :: vs', []
        else
          TRef r :: vs', [Plain (Br x) @@ e.at]

      | Return, vs ->
        [], [Returning vs @@ e.at]

      | Call x, vs ->
        vs, [Invoke (func c.frame.inst x) @@ e.at]

      | TCall x, vs ->
        vs, [TInvoke (tfunc c.frame.inst x) @@ e.at]

      | CallRef _x, Ref (NullRef _) :: vs ->
        vs, [Trapping "null function reference" @@ e.at]

      | TCallRef _x, TRef (NullTRef _) :: vs ->
        vs, [Trapping "null tfunction reference" @@ e.at]

      | CallRef _x, Ref (FuncRef f) :: vs ->
        vs, [Invoke f @@ e.at]

      | TCallRef _x, TRef (TFuncRef f) :: vs ->
        vs, [TInvoke f @@ e.at]

      | CallIndirect (x, y), Num (I32 i) :: vs ->
        let f = func_ref c.frame.inst x i e.at in
        if Match.match_def_type [] (Func.type_of f) (type_ c.frame.inst y) then
          vs, [Invoke f @@ e.at]
        else
          vs, [Trapping ("indirect call type mismatch, expected " ^
            string_of_def_type (type_ c.frame.inst y) ^ " but got " ^
            string_of_def_type (Func.type_of f)) @@ e.at]

      | TCallIndirect (x, y), Num (I32 i) :: vs ->
        let f = tfunc_ref c.frame.inst x i e.at in
        if Match.match_def_type [] (Func.ttype_of f) (type_ c.frame.inst y) then
          vs, [TInvoke f @@ e.at]
        else
          vs, [Trapping ("indirect tcall type mismatch, expected " ^
            string_of_def_type (type_ c.frame.inst y) ^ " but got " ^
            string_of_def_type (Func.ttype_of f)) @@ e.at]

      | ReturnCallRef _x, Ref (NullRef _) :: vs ->
        vs, [Trapping "null function reference" @@ e.at]

      | ReturnTCallRef _x, TRef (NullTRef _) :: vs ->
        vs, [Trapping "null tfunction reference" @@ e.at]

      | ReturnCallRef x, vs ->
        (match (step {c with code = (vs, [Plain (CallRef x) @@ e.at])}).code with
        | vs', [{it = Invoke a; at}] -> vs', [ReturningInvoke (vs', a) @@ at]
        | vs', [{it = Trapping s; at}] -> vs', [Trapping s @@ at]
        | _ -> assert false
        )

      | ReturnTCallRef x, vs ->
        (match (step {c with code = (vs, [Plain (TCallRef x) @@ e.at])}).code with
        | vs', [{it = TInvoke a; at}] -> vs', [ReturningTInvoke (vs', a) @@ at]
        | vs', [{it = Trapping s; at}] -> vs', [Trapping s @@ at]
        | _ -> assert false
        )

      | ReturnCall x, vs ->
        (match (step {c with code = (vs, [Plain (Call x) @@ e.at])}).code with
        | vs', [{it = Invoke a; at}] -> vs', [ReturningInvoke (vs', a) @@ at]
        | _ -> assert false
        )

      | ReturnTCall x, vs ->
        (match (step {c with code = (vs, [Plain (TCall x) @@ e.at])}).code with
        | vs', [{it = TInvoke a; at}] -> vs', [ReturningTInvoke (vs', a) @@ at]
        | _ -> assert false
        )

      | ReturnCallIndirect (x, y), vs ->
        (match
          (step {c with code = (vs, [Plain (CallIndirect (x, y)) @@ e.at])}).code
        with
        | vs', [{it = Invoke a; at}] -> vs', [ReturningInvoke (vs', a) @@ at]
        | vs', [{it = Trapping s; at}] -> vs', [Trapping s @@ at]
        | _ -> assert false
        )

      | ReturnTCallIndirect (x, y), vs ->
        (match
          (step {c with code = (vs, [Plain (TCallIndirect (x, y)) @@ e.at])}).code
        with
        | vs', [{it = TInvoke a; at}] -> vs', [ReturningTInvoke (vs', a) @@ at]
        | vs', [{it = Trapping s; at}] -> vs', [Trapping s @@ at]
        | _ -> assert false
        )

      | Drop, v :: vs' ->
        vs', []

      | Select _, Num (I32 i) :: v2 :: v1 :: vs' ->
        if i = 0l then
          v2 :: vs', []
        else
          v1 :: vs', []

      | LocalGet x, vs ->
        (match !(local c.frame x) with
        | Some v ->
          v :: vs, []
        | None ->
          Crash.error e.at "read of uninitialized local"
        )

      | LocalSet x, v :: vs' ->
        local c.frame x := Some v;
        vs', []

      | LocalTee x, v :: vs' ->
        local c.frame x := Some v;
        v :: vs', []

      | GlobalGet x, vs ->
        Global.load (global c.frame.inst x) :: vs, []

      | TGlobalGet x, vs ->
        let tg = (tglobal c.frame.inst x) in
        let TGlobalT (mut, _) = Global.ttype_of tg in
        let gi = Global.tglobal_ginfo tg in
        if mut = Var &&
          denied_granule e.at c.tid
                         (Global.granule_of_tglobal tg)
                         gi Read
                         (fun () -> Option.none) then (
          if !Flags.ttrace then print_endline "TGlobalGet aborting";
          vs, [Aborting 0l @@ e.at])
        else (
          if !Flags.ttrace then print_endline "TGlobalGet ok";
          Global.tload (tglobal c.frame.inst x) :: vs, [])

      | GlobalSet x, v :: vs' ->
        (try Global.store (global c.frame.inst x) v; vs', []
        with Global.NotMutable -> Crash.error e.at "write to immutable global"
           | Global.Type -> Crash.error e.at "type mismatch at global write")

      | TGlobalSet x, v :: vs' ->
        (try
          let tg = (tglobal c.frame.inst x) in
          let TGlobalT (mut, _) = Global.ttype_of tg in
          let gi = Global.tglobal_ginfo tg in
          if mut = Var &&
            denied_granule e.at c.tid
                           (Global.granule_of_tglobal tg)
                           gi Write
                           (fun () -> Option.some (Global.undo_of_global tg)) then (
            if !Flags.ttrace then print_endline "TGlobalSet aborting";
            vs, [Aborting 0l @@ e.at])
          else (
            if !Flags.ttrace then print_endline "TGlobalSet ok";
            Global.tstore (tglobal c.frame.inst x) v; vs', []
          )
        with Global.NotMutable -> Crash.error e.at "write to immutable tglobal"
           | Global.Type -> Crash.error e.at "type mismatch at tglobal write")

      | TableGet x, Num (I32 i) :: vs' ->
        (try Ref (Table.load (table c.frame.inst x) i) :: vs', []
        with exn -> vs', [Trapping (table_error e.at exn) @@ e.at])

      | TTableGet x, Num (I32 i) :: vs' ->
        let tab = (ttable c.frame.inst x) in
        let idx = Int32.to_int i in
        let tsize = Int32.to_int (Table_types.tsize tab) in
        if idx >= 0 && idx < tsize && c.tid >= 0 &&
           (let gi = Table.ttable_ginfo tab idx in
            denied_granule e.at c.tid
                           (Table.granule_of_ttable tab idx)
                           gi Read
                           (fun () -> Option.none)) then (
          if !Flags.ttrace then print_endline "TTableGet aborting";
          vs, [Aborting 0l @@ e.at])
        else (
          if !Flags.ttrace then print_endline "TTableGet ok";
          (try TRef (Table.tload (ttable c.frame.inst x) i) :: vs', []
          with exn -> vs', [Trapping (ttable_error e.at exn) @@ e.at])
        )

      | TableSet x, Ref r :: Num (I32 i) :: vs' ->
        (try Table.store (table c.frame.inst x) i r; vs', []
        with exn -> vs', [Trapping (table_error e.at exn) @@ e.at])

      | TTableSet x, TRef r :: Num (I32 i) :: vs' ->
        let tab = (ttable c.frame.inst x) in
        let idx = Int32.to_int i in
        let tsize = Int32.to_int (Table_types.tsize tab) in
        if idx >= 0 && idx < tsize && c.tid >= 0 && 
           (let gi = Table.ttable_ginfo tab idx in
            denied_granule e.at c.tid
                           (Table.granule_of_ttable tab idx)
                           gi Write
                           (fun () -> Option.some (Table.undo_of_table tab idx))) then (
            if !Flags.ttrace then print_endline "TTableSet aborting";
            vs, [Aborting 0l @@ e.at])
        else (
          if !Flags.ttrace then print_endline "TTableSet ok";
          (try Table.tstore (ttable c.frame.inst x) i r; vs', []
          with exn -> vs', [Trapping (ttable_error e.at exn) @@ e.at])
        )

      | TableSize x, vs ->
        Num (I32 (Table.size (table c.frame.inst x))) :: vs, []

      | TTableSize x, vs ->
        let tab = (ttable c.frame.inst x) in
        let gi = Table.ttable_sz_ginfo tab in
        if denied_granule e.at c.tid
                          (Table.granule_of_ttable_size tab)
                          gi Read
                          (fun () -> Option.none) then (
          if !Flags.ttrace then print_endline "TTableSize aborting";
          vs, [Aborting 0l @@ e.at])
        else (
          if !Flags.ttrace then print_endline "TTableSize ok";
          Num (I32 (Table_types.tsize (ttable c.frame.inst x))) :: vs, []
        )

      | TableGrow x, Num (I32 delta) :: Ref r :: vs' ->
        let tab = table c.frame.inst x in
        let old_size = Table.size tab in
        let result =
          try Table.grow tab delta r; old_size
          with Table_types.SizeOverflow | Table.SizeLimit | Table_types.OutOfMemory -> -1l
        in Num (I32 result) :: vs', []

      | TTableGrow x, Num (I32 delta) :: TRef r :: vs' ->
        let tab = (ttable c.frame.inst x) in
        let old_size = Table_types.tsize tab in
        let gi = Table.ttable_sz_ginfo tab in
        if denied_granule e.at c.tid
                          (Table.granule_of_ttable_size tab)
                          gi Write
                          (fun () -> Option.some (Table.undo_of_table_size tab r))
        then (
          if !Flags.ttrace then print_endline "TTableGrow aborting";
          vs, [Aborting 0l @@ e.at])
        else (
          if !Flags.ttrace then print_endline "TTableGrow ok";
          let result =
            try Table.tgrow tab delta r c.tid; old_size
            with Table_types.SizeOverflow | Table.SizeLimit | Table_types.OutOfMemory -> -1l
          in Num (I32 result) :: vs', []
        )

      | TableFill x, Num (I32 n) :: Ref r :: Num (I32 i) :: vs' ->
        if table_oob c.frame x i n then
          vs', [Trapping (table_error e.at Table.Bounds) @@ e.at]
        else if n = 0l then
          vs', []
        else
          let _ = assert (I32.lt_u i 0xffff_ffffl) in
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Plain (Const (I32 i @@ e.at));
            Refer r;
            Plain (TableSet x);
            Plain (Const (I32 (I32.add i 1l) @@ e.at));
            Refer r;
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (TableFill x);
          ]

      | TTableFill x, Num (I32 n) :: TRef r :: Num (I32 i) :: vs' ->
        if ttable_oob c.frame x i n then
          vs', [Trapping (ttable_error e.at Table.Bounds) @@ e.at]
        else if n = 0l then
          vs', []
        else
          let _ = assert (I32.lt_u i 0xffff_ffffl) in
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Plain (Const (I32 i @@ e.at));
            TRefer r;
            Plain (TTableSet x);
            Plain (Const (I32 (I32.add i 1l) @@ e.at));
            TRefer r;
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (TTableFill x);
          ]

      | TableCopy (x, y), Num (I32 n) :: Num (I32 s) :: Num (I32 d) :: vs' ->
        if table_oob c.frame x d n || table_oob c.frame y s n then
          vs', [Trapping (table_error e.at Table.Bounds) @@ e.at]
        else if n = 0l then
          vs', []
        else if I32.le_u d s then
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Plain (Const (I32 d @@ e.at));
            Plain (Const (I32 s @@ e.at));
            Plain (TableGet y);
            Plain (TableSet x);
            Plain (Const (I32 (I32.add d 1l) @@ e.at));
            Plain (Const (I32 (I32.add s 1l) @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (TableCopy (x, y));
          ]
        else (* d > s *)
          let n' = I32.sub n 1l in
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Plain (Const (I32 (I32.add d n') @@ e.at));
            Plain (Const (I32 (I32.add s n') @@ e.at));
            Plain (TableGet y);
            Plain (TableSet x);
            Plain (Const (I32 d @@ e.at));
            Plain (Const (I32 s @@ e.at));
            Plain (Const (I32 n' @@ e.at));
            Plain (TableCopy (x, y));
          ]

      | TTableCopy (x, y), Num (I32 n) :: Num (I32 s) :: Num (I32 d) :: vs' ->
        if ttable_oob c.frame x d n || ttable_oob c.frame y s n then
          vs', [Trapping (ttable_error e.at Table.Bounds) @@ e.at]
        else if n = 0l then
          vs', []
        else if I32.le_u d s then
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Plain (Const (I32 d @@ e.at));
            Plain (Const (I32 s @@ e.at));
            Plain (TTableGet y);
            Plain (TTableSet x);
            Plain (Const (I32 (I32.add d 1l) @@ e.at));
            Plain (Const (I32 (I32.add s 1l) @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (TTableCopy (x, y));
          ]
        else (* d > s *)
          let n' = I32.sub n 1l in
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Plain (Const (I32 (I32.add d n') @@ e.at));
            Plain (Const (I32 (I32.add s n') @@ e.at));
            Plain (TTableGet y);
            Plain (TTableSet x);
            Plain (Const (I32 d @@ e.at));
            Plain (Const (I32 s @@ e.at));
            Plain (Const (I32 n' @@ e.at));
            Plain (TTableCopy (x, y));
          ]

      | TableInit (x, y), Num (I32 n) :: Num (I32 s) :: Num (I32 d) :: vs' ->
        if table_oob c.frame x d n || elem_oob c.frame y s n then
          vs', [Trapping (table_error e.at Table.Bounds) @@ e.at]
        else if n = 0l then
          vs', []
        else
          let seg = elem c.frame.inst y in
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Plain (Const (I32 d @@ e.at));
            Refer (Elem.load seg s);
            Plain (TableSet x);
            Plain (Const (I32 (I32.add d 1l) @@ e.at));
            Plain (Const (I32 (I32.add s 1l) @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (TableInit (x, y));
          ]

      | TTableInit (x, y), Num (I32 n) :: Num (I32 s) :: Num (I32 d) :: vs' ->
        if ttable_oob c.frame x d n || telem_oob c.frame y s n e.at c.tid then
          vs', [Trapping (ttable_error e.at Table.Bounds) @@ e.at]
        else if n = 0l then
          vs', []
        else
          let seg = telem c.frame.inst y in
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Plain (Const (I32 d @@ e.at));
            TRefer (Elem.tload seg s e.at c.tid);
            Plain (TTableSet x);
            Plain (Const (I32 (I32.add d 1l) @@ e.at));
            Plain (Const (I32 (I32.add s 1l) @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (TTableInit (x, y));
          ]

      | ElemDrop x, vs ->
        let seg = elem c.frame.inst x in
        Elem.drop seg;
        vs, []

      | TElemDrop x, vs ->
        let seg = telem c.frame.inst x in
        Elem.tdrop seg e.at c.tid;
        vs, []

      | Load {offset; ty; pack; _}, Num (I32 i) :: vs' ->
        let mem = memory c.frame.inst (0l @@ e.at) in
        let a = I64_convert.extend_i32_u i in
        (try
          let n =
            match pack with
            | None -> Memory.load_num mem a offset ty
            | Some (sz, ext) -> Memory.load_num_packed sz ext mem a offset ty
          in Num n :: vs', []
        with exn -> vs', [Trapping (memory_error e.at exn) @@ e.at])

      | TLoad {offset; ty; pack; _}, Num (I32 i) :: vs' ->
        let mem = tmemory c.frame.inst (0l @@ e.at) in
        let a = I64_convert.extend_i32_u i in
        (try
          let n =
            match pack with
            | None -> Memory.tload_num mem a offset ty e.at c.tid
            | Some (sz, ext) -> Memory.tload_num_packed sz ext mem a offset ty e.at c.tid
          in
            Num n :: vs', []
         with
         | Memory.MemConflict (_, _) -> vs', [Aborting 0l @@ e.at]
         | exn -> vs', [Trapping (tmemory_error e.at exn) @@ e.at])

      | Store {offset; pack; _}, Num n :: Num (I32 i) :: vs' ->
        let mem = memory c.frame.inst (0l @@ e.at) in
        let a = I64_convert.extend_i32_u i in
        (try
          (match pack with
          | None -> Memory.store_num mem a offset n
          | Some sz -> Memory.store_num_packed sz mem a offset n
          );
          vs', []
        with exn -> vs', [Trapping (memory_error e.at exn) @@ e.at]);

      | TStore {offset; pack; _}, Num n :: Num (I32 i) :: vs' ->
        let mem = tmemory c.frame.inst (0l @@ e.at) in
        let a = I64_convert.extend_i32_u i in
        (try
          (match pack with
          | None -> Memory.tstore_num mem a offset n e.at c.tid
          | Some sz -> Memory.tstore_num_packed sz mem a offset n e.at c.tid
          );
          vs', []
        with
        | Memory.MemConflict (_, _) -> vs', [Aborting 0l @@ e.at]
        | exn -> vs', [Trapping (tmemory_error e.at exn) @@ e.at]);

      | VecLoad {offset; ty; pack; _}, Num (I32 i) :: vs' ->
        let mem = memory c.frame.inst (0l @@ e.at) in
        let a = I64_convert.extend_i32_u i in
        (try
          let v =
            match pack with
            | None -> Memory.load_vec mem a offset ty
            | Some (sz, ext) -> Memory.load_vec_packed sz ext mem a offset ty
          in Vec v :: vs', []
        with exn -> vs', [Trapping (memory_error e.at exn) @@ e.at])

      | TVecLoad {offset; ty; pack; _}, Num (I32 i) :: vs' ->
        let mem = tmemory c.frame.inst (0l @@ e.at) in
        let a = I64_convert.extend_i32_u i in
        (try
          let v =
            match pack with
            | None -> Memory.tload_vec mem a offset ty e.at c.tid
            | Some (sz, ext) -> Memory.tload_vec_packed sz ext mem a offset ty e.at c.tid
          in
            Vec v :: vs', []
        with
        | Memory.MemConflict (_, _) -> vs', [Aborting 0l @@ e.at]
        | exn -> vs', [Trapping (tmemory_error e.at exn) @@ e.at])

      | VecStore {offset; _}, Vec v :: Num (I32 i) :: vs' ->
        let mem = memory c.frame.inst (0l @@ e.at) in
        let addr = I64_convert.extend_i32_u i in
        (try
          Memory.store_vec mem addr offset v;
          vs', []
        with exn -> vs', [Trapping (memory_error e.at exn) @@ e.at]);

      | TVecStore {offset; _}, Vec v :: Num (I32 i) :: vs' ->
        let mem = tmemory c.frame.inst (0l @@ e.at) in
        let addr = I64_convert.extend_i32_u i in
        (try
          Memory.tstore_vec mem addr offset v e.at c.tid;
          vs', []
        with
        | Memory.MemConflict (_, _) -> vs', [Aborting 0l @@ e.at]
        | exn -> vs', [Trapping (tmemory_error e.at exn) @@ e.at]);

      | VecLoadLane ({offset; ty; pack; _}, j), Vec (V128 v) :: Num (I32 i) :: vs' ->
        let mem = memory c.frame.inst (0l @@ e.at) in
        let addr = I64_convert.extend_i32_u i in
        (try
          let v =
            match pack with
            | Pack8 ->
              V128.I8x16.replace_lane j v
                (I32Num.of_num 0 (Memory.load_num_packed Pack8 SX mem addr offset I32T))
            | Pack16 ->
              V128.I16x8.replace_lane j v
                (I32Num.of_num 0 (Memory.load_num_packed Pack16 SX mem addr offset I32T))
            | Pack32 ->
              V128.I32x4.replace_lane j v
                (I32Num.of_num 0 (Memory.load_num mem addr offset I32T))
            | Pack64 ->
              V128.I64x2.replace_lane j v
                (I64Num.of_num 0 (Memory.load_num mem addr offset I64T))
          in Vec (V128 v) :: vs', []
        with exn -> vs', [Trapping (memory_error e.at exn) @@ e.at])

      | TVecLoadLane ({offset; ty; pack; _}, j), Vec (V128 v) :: Num (I32 i) :: vs' ->
        let mem = tmemory c.frame.inst (0l @@ e.at) in
        let addr = I64_convert.extend_i32_u i in
        (try
          let v =
            match pack with
            | Pack8 ->
              V128.I8x16.replace_lane j v
                (I32Num.of_num 0 (Memory.tload_num_packed Pack8 SX mem addr offset I32T e.at c.tid))
            | Pack16 ->
              V128.I16x8.replace_lane j v
                (I32Num.of_num 0 (Memory.tload_num_packed Pack16 SX mem addr offset I32T e.at c.tid))
            | Pack32 ->
              V128.I32x4.replace_lane j v
                (I32Num.of_num 0 (Memory.tload_num mem addr offset I32T e.at c.tid))
            | Pack64 ->
              V128.I64x2.replace_lane j v
                (I64Num.of_num 0 (Memory.tload_num mem addr offset I64T e.at c.tid))
          in Vec (V128 v) :: vs', []
        with
        | Memory.MemConflict (_, _) -> vs', [Aborting 0l @@ e.at]
        | exn -> vs', [Trapping (tmemory_error e.at exn) @@ e.at])

      | VecStoreLane ({offset; ty; pack; _}, j), Vec (V128 v) :: Num (I32 i) :: vs' ->
        let mem = memory c.frame.inst (0l @@ e.at) in
        let addr = I64_convert.extend_i32_u i in
        (try
          (match pack with
          | Pack8 ->
            Memory.store_num_packed Pack8 mem addr offset (I32 (V128.I8x16.extract_lane_s j v))
          | Pack16 ->
            Memory.store_num_packed Pack16 mem addr offset (I32 (V128.I16x8.extract_lane_s j v))
          | Pack32 ->
            Memory.store_num mem addr offset (I32 (V128.I32x4.extract_lane_s j v))
          | Pack64 ->
            Memory.store_num mem addr offset (I64 (V128.I64x2.extract_lane_s j v))
          );
          vs', []
        with exn -> vs', [Trapping (memory_error e.at exn) @@ e.at])

      | TVecStoreLane ({offset; ty; pack; _}, j), Vec (V128 v) :: Num (I32 i) :: vs' ->
        let mem = tmemory c.frame.inst (0l @@ e.at) in
        let addr = I64_convert.extend_i32_u i in
        (try
          (match pack with
          | Pack8 ->
            Memory.tstore_num_packed Pack8 mem addr offset (I32 (V128.I8x16.extract_lane_s j v)) e.at c.tid
          | Pack16 ->
            Memory.tstore_num_packed Pack16 mem addr offset (I32 (V128.I16x8.extract_lane_s j v)) e.at c.tid
          | Pack32 ->
            Memory.tstore_num mem addr offset (I32 (V128.I32x4.extract_lane_s j v)) e.at c.tid
          | Pack64 ->
            Memory.tstore_num mem addr offset (I64 (V128.I64x2.extract_lane_s j v)) e.at c.tid
          );
          vs', []
        with
        | Memory.MemConflict (_, _) -> vs', [Aborting 0l @@ e.at]
        | exn -> vs', [Trapping (tmemory_error e.at exn) @@ e.at])

      | MemorySize, vs ->
        let mem = memory c.frame.inst (0l @@ e.at) in
        Num (I32 (Memory.size mem)) :: vs, []

      | TMemorySize, vs ->
        let mem = tmemory c.frame.inst (0l @@ e.at) in
        let gi = Memory.tmemory_sz_ginfo mem in
        if denied_granule e.at c.tid
                          (Memory.granule_of_tmemory_size mem)
                          gi Read
                          (fun () -> Option.some (Memory.undo_of_memory_size mem))
        then (
          if !Flags.ttrace then print_endline "TMemorySize aborting";
          vs, [Aborting 0l @@ e.at])
        else (
          if !Flags.ttrace then print_endline "TMemorySize ok";
          Num (I32 (Memory_types.tsize mem)) :: vs, []
        )

      | MemoryGrow, Num (I32 delta) :: vs' ->
        let mem = memory c.frame.inst (0l @@ e.at) in
        let old_size = Memory.size mem in
        let result =
          try Memory.grow mem delta; old_size
          with Memory_types.SizeOverflow | Memory_types.SizeLimit | Memory_types.OutOfMemory -> -1l
        in Num (I32 result) :: vs', []

      | TMemoryGrow, Num (I32 delta) :: vs' ->
        let mem = tmemory c.frame.inst (0l @@ e.at) in
        let old_size = Memory_types.tsize mem in
        let gi = Memory.tmemory_sz_ginfo mem in
        if denied_granule e.at c.tid
                          (Memory.granule_of_tmemory_size mem)
                          gi Write
                          (fun () -> Option.some (Memory.undo_of_memory_size mem))
        then (
          if !Flags.ttrace then print_endline "TMemoryGrow aborting";
          vs, [Aborting 0l @@ e.at])
        else (
          if !Flags.ttrace then print_endline "TMemoryGrow ok";
          let result =
            try Memory.tgrow mem delta c.tid; old_size
            with Memory_types.SizeOverflow | Memory_types.SizeLimit | Memory_types.OutOfMemory -> -1l
          in Num (I32 result) :: vs', []
        )

      | MemoryFill, Num (I32 n) :: Num k :: Num (I32 i) :: vs' ->
        if mem_oob c.frame (0l @@ e.at) i n then
          vs', [Trapping (memory_error e.at Memory.Bounds) @@ e.at]
        else if n = 0l then
          vs', []
        else
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Plain (Const (I32 i @@ e.at));
            Plain (Const (k @@ e.at));
            Plain (Store
              {ty = Types.I32T; align = 0; offset = 0l; pack = Some Pack8});
            Plain (Const (I32 (I32.add i 1l) @@ e.at));
            Plain (Const (k @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (MemoryFill);
          ]

      | TMemoryFill, Num (I32 n) :: Num k :: Num (I32 i) :: vs' ->
        if tmem_oob c.frame (0l @@ e.at) i n then
          vs', [Trapping (tmemory_error e.at Memory.Bounds) @@ e.at]
        else if n = 0l then
          vs', []
        else
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Plain (Const (I32 i @@ e.at));
            Plain (Const (k @@ e.at));
            Plain (TStore
              {ty = Types.I32T; align = 0; offset = 0l; pack = Some Pack8});
            Plain (Const (I32 (I32.add i 1l) @@ e.at));
            Plain (Const (k @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (TMemoryFill);
          ]

      | MemoryCopy, Num (I32 n) :: Num (I32 s) :: Num (I32 d) :: vs' ->
        if mem_oob c.frame (0l @@ e.at) s n || mem_oob c.frame (0l @@ e.at) d n then
          vs', [Trapping (memory_error e.at Memory.Bounds) @@ e.at]
        else if n = 0l then
          vs', []
        else if I32.le_u d s then
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Plain (Const (I32 d @@ e.at));
            Plain (Const (I32 s @@ e.at));
            Plain (Load
              {ty = Types.I32T; align = 0; offset = 0l; pack = Some (Pack8, ZX)});
            Plain (Store
              {ty = Types.I32T; align = 0; offset = 0l; pack = Some Pack8});
            Plain (Const (I32 (I32.add d 1l) @@ e.at));
            Plain (Const (I32 (I32.add s 1l) @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (MemoryCopy);
          ]
        else (* d > s *)
          let n' = I32.sub n 1l in
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Plain (Const (I32 (I32.add d n') @@ e.at));
            Plain (Const (I32 (I32.add s n') @@ e.at));
            Plain (Load
              {ty = Types.I32T; align = 0; offset = 0l; pack = Some (Pack8, ZX)});
            Plain (Store
              {ty = Types.I32T; align = 0; offset = 0l; pack = Some Pack8});
            Plain (Const (I32 d @@ e.at));
            Plain (Const (I32 s @@ e.at));
            Plain (Const (I32 n' @@ e.at));
            Plain (MemoryCopy);
          ]

      | TMemoryCopy, Num (I32 n) :: Num (I32 s) :: Num (I32 d) :: vs' ->
        if tmem_oob c.frame (0l @@ e.at) s n || tmem_oob c.frame (0l @@ e.at) d n then
          vs', [Trapping (tmemory_error e.at Memory.Bounds) @@ e.at]
        else if n = 0l then
          vs', []
        else if I32.le_u d s then
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Plain (Const (I32 d @@ e.at));
            Plain (Const (I32 s @@ e.at));
            Plain (TLoad
              {ty = Types.I32T; align = 0; offset = 0l; pack = Some (Pack8, ZX)});
            Plain (TStore
              {ty = Types.I32T; align = 0; offset = 0l; pack = Some Pack8});
            Plain (Const (I32 (I32.add d 1l) @@ e.at));
            Plain (Const (I32 (I32.add s 1l) @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (TMemoryCopy);
          ]
        else (* d > s *)
          let n' = I32.sub n 1l in
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Plain (Const (I32 (I32.add d n') @@ e.at));
            Plain (Const (I32 (I32.add s n') @@ e.at));
            Plain (TLoad
              {ty = Types.I32T; align = 0; offset = 0l; pack = Some (Pack8, ZX)});
            Plain (TStore
              {ty = Types.I32T; align = 0; offset = 0l; pack = Some Pack8});
            Plain (Const (I32 d @@ e.at));
            Plain (Const (I32 s @@ e.at));
            Plain (Const (I32 n' @@ e.at));
            Plain (TMemoryCopy);
          ]

      | MemoryInit x, Num (I32 n) :: Num (I32 s) :: Num (I32 d) :: vs' ->
        if mem_oob c.frame (0l @@ e.at) d n || data_oob c.frame x s n then
          vs', [Trapping (memory_error e.at Memory.Bounds) @@ e.at]
        else if n = 0l then
          vs', []
        else
          let seg = data c.frame.inst x in
          let a = I64_convert.extend_i32_u s in
          let b = Data.load_byte seg a in
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Plain (Const (I32 d @@ e.at));
            Plain (Const (I32 (I32.of_int_u (Char.code b)) @@ e.at));
            Plain (Store
              {ty = Types.I32T; align = 0; offset = 0l; pack = Some Pack8});
            Plain (Const (I32 (I32.add d 1l) @@ e.at));
            Plain (Const (I32 (I32.add s 1l) @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (MemoryInit x);
          ]

      | TMemoryInit x, Num (I32 n) :: Num (I32 s) :: Num (I32 d) :: vs' ->
        if tmem_oob c.frame (0l @@ e.at) d n || tdata_oob c.frame x s n e.at c.tid then
          vs', [Trapping (tmemory_error e.at Memory.Bounds) @@ e.at]
        else if n = 0l then
          vs', []
        else
          let td = tdata c.frame.inst x in
          let a = I64_convert.extend_i32_u s in
          let b = Data.tload_byte td a e.at c.tid in
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Plain (Const (I32 d @@ e.at));
            Plain (Const (I32 (I32.of_int_u (Char.code b)) @@ e.at));
            Plain (TStore
              {ty = Types.I32T; align = 0; offset = 0l; pack = Some Pack8});
            Plain (Const (I32 (I32.add d 1l) @@ e.at));
            Plain (Const (I32 (I32.add s 1l) @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (TMemoryInit x);
          ]

      | DataDrop x, vs ->
        let seg = data c.frame.inst x in
        Data.drop seg;
        vs, []

      | TDataDrop x, vs ->
        let td = tdata c.frame.inst x in
        Data.tdrop td e.at c.tid;
        vs, []

      | RefNull t, vs' ->
        Ref (NullRef (subst_heap_type (subst_of c.frame.inst) t)) :: vs', []

      | TRefNull t, vs' ->
        TRef (NullTRef (subst_theap_type (subst_of c.frame.inst) t)) :: vs', []

      | RefFunc x, vs' ->
        let f = func c.frame.inst x in
        Ref (FuncRef f) :: vs', []

      | TRefTFunc x, vs' ->
        let f = tfunc c.frame.inst x in
        TRef (TFuncRef f) :: vs', []

      | RefIsNull, Ref (NullRef _) :: vs' ->
        value_of_bool true :: vs', []

      | RefIsNull, Ref _ :: vs' ->
        value_of_bool false :: vs', []

      | TRefIsNull, TRef (NullTRef _) :: vs' ->
        value_of_bool true :: vs', []

      | TRefIsNull, TRef _ :: vs' ->
        value_of_bool false :: vs', []

      | RefAsNonNull, Ref (NullRef _) :: vs' ->
        vs', [Trapping "null reference" @@ e.at]

      | TRefAsNonNull, TRef (NullTRef _) :: vs' ->
        vs', [Trapping "null treference" @@ e.at]

      | RefAsNonNull, Ref r :: vs' ->
        Ref r :: vs', []

      | TRefAsNonNull, TRef r :: vs' ->
        TRef r :: vs', []

      | RefTest rt, Ref r :: vs' ->
        let rt' = subst_ref_type (subst_of c.frame.inst) rt in
        value_of_bool (Match.match_ref_type [] (type_of_ref r) rt') :: vs', []

      | TRefTest rt, TRef r :: vs' ->
        let rt' = subst_tref_type (subst_of c.frame.inst) rt in
        value_of_bool (Match.match_tref_type [] (type_of_tref r) rt') :: vs', []

      | RefCast rt, Ref r :: vs' ->
        let rt' = subst_ref_type (subst_of c.frame.inst) rt in
        if Match.match_ref_type [] (type_of_ref r) rt' then
          Ref r :: vs', []
        else
          vs', [Trapping ("cast failure, expected " ^
            string_of_ref_type rt ^ " but got " ^
            string_of_ref_type (type_of_ref r)) @@ e.at]

      | TRefCast rt, TRef r :: vs' ->
        let rt' = subst_tref_type (subst_of c.frame.inst) rt in
        if Match.match_tref_type [] (type_of_tref r) rt' then
          TRef r :: vs', []
        else
          vs', [Trapping ("cast failure, expected " ^
            string_of_tref_type rt ^ " but got " ^
            string_of_tref_type (type_of_tref r)) @@ e.at]

      | TRefCastRead, TRef r :: vs' ->
        if match r with
           | Aggr.TStructRef (Aggr.TStruct (_, _, gi))
           | Aggr.TArrayRef  (Aggr.TArray  (_, _, gi)) ->
             if denied_granule e.at c.tid
                               (Aggr.granule_of_aggr e.at r)
                               gi Read
                               (fun () -> Option.none) then (
                if !Flags.ttrace then print_endline "TRefCastRead aborting";
                false)
             else (
               if !Flags.ttrace then print_endline "TRefCastRead ok";
               true)
           | _ -> true
        then
          TRef r :: vs', []
        else
          vs, [Aborting 0l @@ e.at]

      | TRefCastWrite, TRef r :: vs' ->
        if match r with
           | Aggr.TStructRef (Aggr.TStruct (_, _, gi)) 
           | Aggr.TArrayRef  (Aggr.TArray  (_, _, gi)) ->
             if denied_granule e.at c.tid
                               (Aggr.granule_of_aggr e.at r)
                               gi Write
                               (fun () -> Option.some (Aggr.undo_of_aggr e.at r)) then (
                if !Flags.ttrace then print_endline "TRefCastWrite aborting";
                false)
             else (
               if !Flags.ttrace then print_endline "TRefCastWrite ok";
               true)
           | _ -> true
        then
          TRef r :: vs', []
        else
          vs, [Aborting 0l @@ e.at]

      | RefEq, Ref r1 :: Ref r2 :: vs' ->
        value_of_bool (eq_ref r1 r2) :: vs', []

      | TRefEq, TRef r1 :: TRef r2 :: vs' -> 
        value_of_bool (eq_tref r1 r2) :: vs', []

      | RefI31, Num (I32 i) :: vs' ->
        Ref (I31.I31Ref (I31.of_i32 i)) :: vs', []

      | TRefTI31, Num (I32 i) :: vs' ->
        TRef (I31.TI31Ref (I31.of_i32 i)) :: vs', []

      | I31Get ext, Ref (NullRef _) :: vs' ->
        vs', [Trapping "null i31 reference" @@ e.at]

      | TI31Get ext, TRef (NullTRef _) :: vs' ->
        vs', [Trapping "null ti31 treference" @@ e.at]

      | I31Get ext, Ref (I31.I31Ref i) :: vs' ->
        Num (I32 (I31.to_i32 ext i)) :: vs', []

      | TI31Get ext, TRef (I31.TI31Ref i) :: vs' ->
        Num (I32 (I31.to_i32 ext i)) :: vs', []

      | StructNew (x, initop), vs' ->
        let StructT fts = struct_type c.frame.inst x in
        let args, vs'' =
          match initop with
          | Explicit ->
            let args, vs'' = split (List.length fts) vs' e.at in
            List.rev args, vs''
          | Implicit ->
            let ts = List.map unpacked_field_type fts in
            try List.map Option.get (List.map default_value ts), vs'
            with Invalid_argument _ -> Crash.error e.at "non-defaultable type"
        in
        let struct_ =
          try Aggr.alloc_struct (type_ c.frame.inst x) args
          with Failure _ -> Crash.error e.at "type mismatch packing value"
        in Ref (Aggr.StructRef struct_) :: vs'', []

      | TStructNew (x, initop), vs' ->
        let TStructT fts = tstruct_type c.frame.inst x in
        let args, vs'' =
          match initop with
          | Explicit ->
            let args, vs'' = split (List.length fts) vs' e.at in
            List.rev args, vs''
          | Implicit ->
            let ts = List.map unpacked_field_type fts in
            try List.map Option.get (List.map default_value ts), vs'
            with Invalid_argument _ -> Crash.error e.at "non-defaultable type"
        in
        let struct_ =
          try Aggr.alloc_tstruct (type_ c.frame.inst x) args
          with Failure _ -> Crash.error e.at "type mismatch packing value"
        in TRef (Aggr.TStructRef struct_) :: vs'', []

      | StructGet (x, y, exto), Ref (NullRef _) :: vs' ->
        vs', [Trapping "null structure reference" @@ e.at]

      | TStructGet (x, y, exto), TRef (NullTRef _) :: vs' ->
        vs', [Trapping "null tstructure reference" @@ e.at]

      | StructGet (x, y, exto), Ref Aggr.(StructRef (Struct (_, fs))) :: vs' ->
        let f =
          try Lib.List32.nth fs y.it
          with Failure _ -> Crash.error y.at "undefined field"
        in
        (try Aggr.read_field f exto :: vs', []
        with Failure _ -> Crash.error e.at "type mismatch reading field")

      | TStructGet (x, y, exto), TRef Aggr.(TStructRef (TStruct (_, fs, _))) :: vs' ->
        let f =
          try Lib.List32.nth fs y.it
          with Failure _ -> Crash.error y.at "undefined field"
        in
        (try Aggr.tread_field f exto :: vs', []
        with Failure _ -> Crash.error e.at "type mismatch reading field")

      | StructSet (x, y), v :: Ref (NullRef _) :: vs' ->
        vs', [Trapping "null structure reference" @@ e.at]

      | TStructSet (x, y), v :: TRef (NullTRef _) :: vs' ->
        vs', [Trapping "null tstructure reference" @@ e.at]

      | StructSet (x, y), v :: Ref Aggr.(StructRef (Struct (_, fs))) :: vs' ->
        let f =
          try Lib.List32.nth fs y.it
          with Failure _ -> Crash.error y.at "undefined field"
        in
        (try Aggr.write_field f v; vs', []
        with Failure _ -> Crash.error e.at "type mismatch writing field")

      | TStructSet (x, y), v :: TRef Aggr.(TStructRef (TStruct (_, fs, _))) :: vs' ->
        let f =
          try Lib.List32.nth fs y.it
          with Failure _ -> Crash.error y.at "undefined field"
        in
        (try Aggr.twrite_field f v; vs', []
        with Failure _ -> Crash.error e.at "type mismatch writing field")

      | ArrayNew (x, initop), Num (I32 n) :: vs' ->
        let ArrayT (FieldT (_mut, st)) = array_type c.frame.inst x in
        let arg, vs'' =
          match initop with
          | Explicit -> List.hd vs', List.tl vs'
          | Implicit ->
            try Option.get (default_value (unpacked_storage_type st)), vs'
            with Invalid_argument _ -> Crash.error e.at "non-defaultable type"
        in
        let array =
          try Aggr.alloc_array (type_ c.frame.inst x) (Lib.List32.make n arg)
          with Failure _ -> Crash.error e.at "type mismatch packing value"
        in Ref (Aggr.ArrayRef array) :: vs'', []

      | TArrayNew (x, initop), Num (I32 n) :: vs' ->
        let TArrayT (FieldT (_mut, st)) = tarray_type c.frame.inst x in
        let arg, vs'' =
          match initop with
          | Explicit -> List.hd vs', List.tl vs'
          | Implicit ->
            try Option.get (default_value (unpacked_storage_type st)), vs'
            with Invalid_argument _ -> Crash.error e.at "non-defaultable type"
        in
        let array =
          try Aggr.alloc_tarray (type_ c.frame.inst x) (Lib.List32.make n arg)
          with Failure _ -> Crash.error e.at "type mismatch packing value"
        in TRef (Aggr.TArrayRef array) :: vs'', []

      | ArrayNewFixed (x, n), vs' ->
        let args, vs'' = split (I32.to_int_u n) vs' e.at in
        let array =
          try Aggr.alloc_array (type_ c.frame.inst x) (List.rev args)
          with Failure _ -> Crash.error e.at "type mismatch packing value"
        in Ref (Aggr.ArrayRef array) :: vs'', []

      | TArrayNewFixed (x, n), vs' ->
        let args, vs'' = split (I32.to_int_u n) vs' e.at in
        let array =
          try Aggr.alloc_tarray (type_ c.frame.inst x) (List.rev args)
          with Failure _ -> Crash.error e.at "type mismatch packing value"
        in TRef (Aggr.TArrayRef array) :: vs'', []

      | ArrayNewElem (x, y), Num (I32 n) :: Num (I32 s) :: vs' ->
        if elem_oob c.frame y s n then
          vs', [Trapping (table_error e.at Table.Bounds) @@ e.at]
        else
          let seg = elem c.frame.inst y in
          let rs = Lib.List32.init n (fun i -> Elem.load seg (Int32.add s i)) in
          let args = List.map (fun r -> Ref r) rs in
          let array =
            try Aggr.alloc_array (type_ c.frame.inst x) args
            with Failure _ -> Crash.error e.at "type mismatch packing value"
          in Ref (Aggr.ArrayRef array) :: vs', []

      | TArrayNewElem (x, y), Num (I32 n) :: Num (I32 s) :: vs' ->
        if telem_oob c.frame y s n e.at c.tid then
          vs', [Trapping (ttable_error e.at Table.Bounds) @@ e.at]
        else
          let seg = telem c.frame.inst y in
          let rs = Lib.List32.init n (fun i -> Elem.tload seg (Int32.add s i) e.at c.tid) in
          let args = List.map (fun r -> TRef r) rs in
          let array =
            try Aggr.alloc_tarray (type_ c.frame.inst x) args
            with Failure _ -> Crash.error e.at "type mismatch packing value"
          in TRef (Aggr.TArrayRef array) :: vs', []

      | ArrayNewData (x, y), Num (I32 n) :: Num (I32 s) :: vs' ->
        if data_oob c.frame y s n then
          vs', [Trapping (memory_error e.at Memory.Bounds) @@ e.at]
        else
          let ArrayT (FieldT (_mut, st)) = array_type c.frame.inst x in
          let seg = data c.frame.inst y in
          let args = Lib.List32.init n
            (fun i ->
              let a = I32.(add s (mul i (I32.of_int_u (storage_size st)))) in
              Data.load_val_storage seg (I64_convert.extend_i32_u a) st
            )
          in
          let array =
            try Aggr.alloc_array (type_ c.frame.inst x) args
            with Failure _ -> Crash.error e.at "type mismatch packing value"
          in Ref (Aggr.ArrayRef array) :: vs', []

      | TArrayNewData (x, y), Num (I32 n) :: Num (I32 s) :: vs' ->
        if tdata_oob c.frame y s n e.at c.tid then
          vs', [Trapping (tmemory_error e.at Memory.Bounds) @@ e.at]
        else
          let TArrayT (FieldT (_mut, st)) = tarray_type c.frame.inst x in
          let td = tdata c.frame.inst y in
          let args = Lib.List32.init n
            (fun i ->
              let a = I32.(add s (mul i (I32.of_int_u (storage_size st)))) in
              Data.tload_val_storage td (I64_convert.extend_i32_u a) st e.at c.tid
            )
          in
          let array =
            try Aggr.alloc_tarray (type_ c.frame.inst x) args
            with Failure _ -> Crash.error e.at "type mismatch packing value"
          in TRef (Aggr.TArrayRef array) :: vs', []

      | ArrayGet (x, exto), Num (I32 i) :: Ref (NullRef _) :: vs' ->
        vs', [Trapping "null array reference" @@ e.at]

      | TArrayGet (x, exto), Num (I32 i) :: TRef (NullTRef _) :: vs' ->
        vs', [Trapping "null tarray reference" @@ e.at]

      | ArrayGet (x, exto), Num (I32 i) :: Ref (Aggr.ArrayRef a) :: vs'
        when array_oob a i 1l ->
        vs', [Trapping "out of bounds array access" @@ e.at]

      | TArrayGet (x, exto), Num (I32 i) :: TRef (Aggr.TArrayRef a) :: vs'
        when tarray_oob a i 1l ->
        vs', [Trapping "out of bounds tarray access" @@ e.at]

      | ArrayGet (x, exto), Num (I32 i) :: Ref Aggr.(ArrayRef (Array (_, fs))) :: vs' ->
        (try Aggr.read_field (Lib.List32.nth fs i) exto :: vs', []
        with Failure _ -> Crash.error e.at "type mismatch reading array")

      | TArrayGet (x, exto), Num (I32 i) :: TRef Aggr.(TArrayRef (TArray (_, fs, _))) :: vs' ->
        (try Aggr.tread_field (Lib.List32.nth fs i) exto :: vs', []
        with Failure _ -> Crash.error e.at "type mismatch reading tarray")

      | ArraySet x, v :: Num (I32 i) :: Ref (NullRef _) :: vs' ->
        vs', [Trapping "null array reference" @@ e.at]

      | TArraySet x, v :: Num (I32 i) :: TRef (NullTRef _) :: vs' ->
        vs', [Trapping "null tarray reference" @@ e.at]

      | ArraySet x, v :: Num (I32 i) :: Ref (Aggr.ArrayRef a) :: vs'
        when array_oob a i 1l ->
        vs', [Trapping "out of bounds array access" @@ e.at]

      | TArraySet x, v :: Num (I32 i) :: TRef (Aggr.TArrayRef a) :: vs'
        when tarray_oob a i 1l ->
        vs', [Trapping "out of bounds tarray access" @@ e.at]

      | ArraySet x, v :: Num (I32 i) :: Ref Aggr.(ArrayRef (Array (_, fs))) :: vs' ->
        (try Aggr.write_field (Lib.List32.nth fs i) v; vs', []
        with Failure _ -> Crash.error e.at "type mismatch writing array")

      | TArraySet x, v :: Num (I32 i) :: TRef Aggr.(TArrayRef (TArray (_, fs, _))) :: vs' ->
        (try Aggr.twrite_field (Lib.List32.nth fs i) v; vs', []
        with Failure _ -> Crash.error e.at "type mismatch writing tarray")

      | ArrayLen, Ref (NullRef _) :: vs' ->
        vs', [Trapping "null array reference" @@ e.at]

      | TArrayLen, TRef (NullTRef _) :: vs' ->
        vs', [Trapping "null tarray reference" @@ e.at]

      | ArrayLen, Ref Aggr.(ArrayRef (Array (_, fs))) :: vs' ->
        Num (I32 (Lib.List32.length fs)) :: vs', []

      | TArrayLen, TRef Aggr.(TArrayRef (TArray (_, fs, _))) :: vs' ->
        Num (I32 (Lib.List32.length fs)) :: vs', []

      | ArrayCopy (x, y),
        Num _ :: Num _ :: Ref (NullRef _) :: Num _ :: Ref _ :: vs' ->
        vs', [Trapping "null array reference" @@ e.at]

      | TArrayCopy (x, y),
        Num _ :: Num _ :: TRef (NullTRef _) :: Num _ :: TRef _ :: vs' ->
        vs', [Trapping "null tarray reference" @@ e.at]

      | ArrayCopy (x, y),
        Num _ :: Num _ :: Ref _ :: Num _ :: Ref (NullRef _) :: vs' ->
        vs', [Trapping "null array reference" @@ e.at]

      | TArrayCopy (x, y),
        Num _ :: Num _ :: TRef _ :: Num _ :: TRef (NullTRef _) :: vs' ->
        vs', [Trapping "null tarray reference" @@ e.at]

      | ArrayCopy (x, y),
        Num (I32 n) ::
          Num (I32 s) :: Ref (Aggr.ArrayRef sa) ::
          Num (I32 d) :: Ref (Aggr.ArrayRef da) :: vs' ->
        if array_oob sa s n || array_oob da d n then
          vs', [Trapping "out of bounds array access" @@ e.at]
        else if n = 0l then
          vs', []
        else
        let exto =
          match as_array_str_type (as_str_type (expand_def_type (Aggr.type_of_array sa))) with
          | ArrayT (FieldT (_, PackStorageT _)) -> Some ZX
          | _ -> None
        in
        if I32.le_u d s then
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Refer (Aggr.ArrayRef da);
            Plain (Const (I32 d @@ e.at));
            Refer (Aggr.ArrayRef sa);
            Plain (Const (I32 s @@ e.at));
            Plain (ArrayGet (y, exto));
            Plain (ArraySet x);
            Refer (Aggr.ArrayRef da);
            Plain (Const (I32 (I32.add d 1l) @@ e.at));
            Refer (Aggr.ArrayRef sa);
            Plain (Const (I32 (I32.add s 1l) @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (ArrayCopy (x, y));
          ]
        else (* d > s *)
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Refer (Aggr.ArrayRef da);
            Plain (Const (I32 (I32.add d 1l) @@ e.at));
            Refer (Aggr.ArrayRef sa);
            Plain (Const (I32 (I32.add s 1l) @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (ArrayCopy (x, y));
            Refer (Aggr.ArrayRef da);
            Plain (Const (I32 d @@ e.at));
            Refer (Aggr.ArrayRef sa);
            Plain (Const (I32 s @@ e.at));
            Plain (ArrayGet (y, exto));
            Plain (ArraySet x);
          ]

      | TArrayCopy (x, y),
        Num (I32 n) ::
          Num (I32 s) :: TRef (Aggr.TArrayRef sa) ::
          Num (I32 d) :: TRef (Aggr.TArrayRef da) :: vs' ->
        if tarray_oob sa s n || tarray_oob da d n then
          vs', [Trapping "out of bounds tarray access" @@ e.at]
        else if n = 0l then
          vs', []
        else
        let exto =
          match as_tarray_str_type (as_tstr_type (expand_def_type (Aggr.type_of_tarray sa))) with
          | TArrayT (FieldT (_, PackStorageT _)) -> Some ZX
          | _ -> None
        in
        if I32.le_u d s then
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            TRefer (Aggr.TArrayRef da);
            Plain (Const (I32 d @@ e.at));
            TRefer (Aggr.TArrayRef sa);
            Plain (Const (I32 s @@ e.at));
            Plain (TArrayGet (y, exto));
            Plain (TArraySet x);
            TRefer (Aggr.TArrayRef da);
            Plain (Const (I32 (I32.add d 1l) @@ e.at));
            TRefer (Aggr.TArrayRef sa);
            Plain (Const (I32 (I32.add s 1l) @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (TArrayCopy (x, y));
          ]
        else (* d > s *)
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            TRefer (Aggr.TArrayRef da);
            Plain (Const (I32 (I32.add d 1l) @@ e.at));
            TRefer (Aggr.TArrayRef sa);
            Plain (Const (I32 (I32.add s 1l) @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (TArrayCopy (x, y));
            TRefer (Aggr.TArrayRef da);
            Plain (Const (I32 d @@ e.at));
            TRefer (Aggr.TArrayRef sa);
            Plain (Const (I32 s @@ e.at));
            Plain (TArrayGet (y, exto));
            Plain (TArraySet x);
          ]

      | ArrayFill x, Num (I32 n) :: v :: Num (I32 i) :: Ref (NullRef _) :: vs' ->
        vs', [Trapping "null array reference" @@ e.at]

      | TArrayFill x, Num (I32 n) :: v :: Num (I32 i) :: TRef (NullTRef _) :: vs' ->
        vs', [Trapping "null tarray reference" @@ e.at]

      | ArrayFill x, Num (I32 n) :: v :: Num (I32 i) :: Ref (Aggr.ArrayRef a) :: vs' ->
        if array_oob a i n then
          vs', [Trapping "out of bounds array access" @@ e.at]
        else if n = 0l then
          vs', []
        else
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Refer (Aggr.ArrayRef a);
            Plain (Const (I32 i @@ e.at));
            admin_instr_of_value v e.at;
            Plain (ArraySet x);
            Refer (Aggr.ArrayRef a);
            Plain (Const (I32 (I32.add i 1l) @@ e.at));
            admin_instr_of_value v e.at;
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (ArrayFill x);
          ]

      | TArrayFill x, Num (I32 n) :: v :: Num (I32 i) :: TRef (Aggr.TArrayRef a) :: vs' ->
        if tarray_oob a i n then
          vs', [Trapping "out of bounds tarray access" @@ e.at]
        else if n = 0l then
          vs', []
        else
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            TRefer (Aggr.TArrayRef a);
            Plain (Const (I32 i @@ e.at));
            admin_instr_of_value v e.at;
            Plain (TArraySet x);
            TRefer (Aggr.TArrayRef a);
            Plain (Const (I32 (I32.add i 1l) @@ e.at));
            admin_instr_of_value v e.at;
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (TArrayFill x);
          ]

      | ArrayInitData (x, y),
        Num _ :: Num _ :: Num _ :: Ref (NullRef _) :: vs' ->
        vs', [Trapping "null array reference" @@ e.at]

      | TArrayInitData (x, y),
        Num _ :: Num _ :: Num _ :: TRef (NullTRef _) :: vs' ->
        vs', [Trapping "null tarray reference" @@ e.at]

      | ArrayInitData (x, y),
        Num (I32 n) :: Num (I32 s) :: Num (I32 d) :: Ref (Aggr.ArrayRef a) :: vs' ->
        if array_oob a d n then
          vs', [Trapping "out of bounds array access" @@ e.at]
        else if data_oob c.frame y s n then
          vs', [Trapping (memory_error e.at Memory.Bounds) @@ e.at]
        else if n = 0l then
          vs', []
        else
          let ArrayT (FieldT (_mut, st)) = array_type c.frame.inst x in
          let seg = data c.frame.inst y in
          let v = Data.load_val_storage seg (I64_convert.extend_i32_u s) st in
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Refer (Aggr.ArrayRef a);
            Plain (Const (I32 d @@ e.at));
            admin_instr_of_value v e.at;
            Plain (ArraySet x);
            Refer (Aggr.ArrayRef a);
            Plain (Const (I32 (I32.add d 1l) @@ e.at));
            Plain (Const (I32 (I32.add s (I32.of_int_u (storage_size st))) @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (ArrayInitData (x, y));
          ]

      | TArrayInitData (x, y),
        Num (I32 n) :: Num (I32 s) :: Num (I32 d) :: TRef (Aggr.TArrayRef a) :: vs' ->
        if tarray_oob a d n then
          vs', [Trapping "out of bounds tarray access" @@ e.at]
        else if tdata_oob c.frame y s n e.at c.tid then
          vs', [Trapping (tmemory_error e.at Memory.Bounds) @@ e.at]
        else if n = 0l then
          vs', []
        else
          let TArrayT (FieldT (_mut, st)) = tarray_type c.frame.inst x in
          let td = tdata c.frame.inst y in
          let v = Data.tload_val_storage td (I64_convert.extend_i32_u s) st e.at c.tid in
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            TRefer (Aggr.TArrayRef a);
            Plain (Const (I32 d @@ e.at));
            admin_instr_of_value v e.at;
            Plain (TArraySet x);
            TRefer (Aggr.TArrayRef a);
            Plain (Const (I32 (I32.add d 1l) @@ e.at));
            Plain (Const (I32 (I32.add s (I32.of_int_u (storage_size st))) @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (TArrayInitData (x, y));
          ]

      | ArrayInitElem (x, y),
        Num _ :: Num _ :: Num _ :: Ref (NullRef _) :: vs' ->
        vs', [Trapping "null array reference" @@ e.at]

      | TArrayInitElem (x, y),
        Num _ :: Num _ :: Num _ :: TRef (NullTRef _) :: vs' ->
        vs', [Trapping "null tarray reference" @@ e.at]

      | ArrayInitElem (x, y),
        Num (I32 n) :: Num (I32 s) :: Num (I32 d) :: Ref (Aggr.ArrayRef a) :: vs' ->
        if array_oob a d n then
          vs', [Trapping "out of bounds array access" @@ e.at]
        else if elem_oob c.frame y s n then
          vs', [Trapping (table_error e.at Table.Bounds) @@ e.at]
        else if n = 0l then
          vs', []
        else
          let seg = elem c.frame.inst y in
          let v = Ref (Elem.load seg s) in
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            Refer (Aggr.ArrayRef a);
            Plain (Const (I32 d @@ e.at));
            admin_instr_of_value v e.at;
            Plain (ArraySet x);
            Refer (Aggr.ArrayRef a);
            Plain (Const (I32 (I32.add d 1l) @@ e.at));
            Plain (Const (I32 (I32.add s 1l) @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (ArrayInitElem (x, y));
          ]

      | TArrayInitElem (x, y),
        Num (I32 n) :: Num (I32 s) :: Num (I32 d) :: TRef (Aggr.TArrayRef a) :: vs' ->
        if tarray_oob a d n then
          vs', [Trapping "out of bounds tarray access" @@ e.at]
        else if telem_oob c.frame y s n e.at c.tid then
          vs', [Trapping (ttable_error e.at Table.Bounds) @@ e.at]
        else if n = 0l then
          vs', []
        else
          let seg = telem c.frame.inst y in
          let v = TRef (Elem.tload seg s e.at c.tid) in
          vs', List.map (Lib.Fun.flip (@@) e.at) [
            TRefer (Aggr.TArrayRef a);
            Plain (Const (I32 d @@ e.at));
            admin_instr_of_value v e.at;
            Plain (TArraySet x);
            TRefer (Aggr.TArrayRef a);
            Plain (Const (I32 (I32.add d 1l) @@ e.at));
            Plain (Const (I32 (I32.add s 1l) @@ e.at));
            Plain (Const (I32 (I32.sub n 1l) @@ e.at));
            Plain (TArrayInitElem (x, y));
          ]

      | ExternConvert Internalize, Ref (NullRef _) :: vs' ->
        Ref (NullRef NoneHT) :: vs', []

      | TExternConvert Internalize, TRef (NullTRef _) :: vs' ->
        TRef (NullTRef TNoneHT) :: vs', []

      | ExternConvert Internalize, Ref (Extern.ExternRef r) :: vs' ->
        Ref r :: vs', []

      | TExternConvert Internalize, TRef (Extern.ExternTRef r) :: vs' ->
        TRef r :: vs', []

      | ExternConvert Externalize, Ref (NullRef _) :: vs' ->
        Ref (NullRef NoExternHT) :: vs', []

      | TExternConvert Externalize, TRef (NullTRef _) :: vs' ->
        TRef (NullTRef TNoExternHT) :: vs', []

      | ExternConvert Externalize, Ref r :: vs' ->
        Ref (Extern.ExternRef r) :: vs', []

      | TExternConvert Externalize, TRef r :: vs' ->
        TRef (Extern.ExternTRef r) :: vs', []

      | Const n, vs ->
        Num n.it :: vs, []

      | Test testop, Num n :: vs' ->
        (try value_of_bool (Eval_num.eval_testop testop n) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | Compare relop, Num n2 :: Num n1 :: vs' ->
        (try value_of_bool (Eval_num.eval_relop relop n1 n2) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | Unary unop, Num n :: vs' ->
        (try Num (Eval_num.eval_unop unop n) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | Binary binop, Num n2 :: Num n1 :: vs' ->
        (try Num (Eval_num.eval_binop binop n1 n2) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | Convert cvtop, Num n :: vs' ->
        (try Num (Eval_num.eval_cvtop cvtop n) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | VecConst v, vs ->
        Vec v.it :: vs, []

      | VecTest testop, Vec n :: vs' ->
        (try value_of_bool (Eval_vec.eval_testop testop n) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | VecUnary unop, Vec n :: vs' ->
        (try Vec (Eval_vec.eval_unop unop n) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | VecBinary binop, Vec n2 :: Vec n1 :: vs' ->
        (try Vec (Eval_vec.eval_binop binop n1 n2) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | VecCompare relop, Vec n2 :: Vec n1 :: vs' ->
        (try Vec (Eval_vec.eval_relop relop n1 n2) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | VecConvert cvtop, Vec n :: vs' ->
        (try Vec (Eval_vec.eval_cvtop cvtop n) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | VecShift shiftop, Num s :: Vec v :: vs' ->
        (try Vec (Eval_vec.eval_shiftop shiftop v s) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | VecBitmask bitmaskop, Vec v :: vs' ->
        (try Num (Eval_vec.eval_bitmaskop bitmaskop v) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | VecTestBits vtestop, Vec n :: vs' ->
        (try value_of_bool (Eval_vec.eval_vtestop vtestop n) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | VecUnaryBits vunop, Vec n :: vs' ->
        (try Vec (Eval_vec.eval_vunop vunop n) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | VecBinaryBits vbinop, Vec n2 :: Vec n1 :: vs' ->
        (try Vec (Eval_vec.eval_vbinop vbinop n1 n2) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | VecTernaryBits vternop, Vec v3 :: Vec v2 :: Vec v1 :: vs' ->
        (try Vec (Eval_vec.eval_vternop vternop v1 v2 v3) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | VecSplat splatop, Num n :: vs' ->
        (try Vec (Eval_vec.eval_splatop splatop n) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | VecExtract extractop, Vec v :: vs' ->
        (try Num (Eval_vec.eval_extractop extractop v) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | VecReplace replaceop, Num r :: Vec v :: vs' ->
        (try Vec (Eval_vec.eval_replaceop replaceop v r) :: vs', []
        with exn -> vs', [Trapping (numeric_error e.at exn) @@ e.at])

      | _ ->
        let s1 = string_of_values (List.rev vs) in
        let s2 = string_of_result_type (List.map type_of_value (List.rev vs)) in
        Crash.error e.at
          ("missing or ill-typed operand on stack (" ^ s1 ^ " : " ^ s2 ^ ")")
      )

    | Refer r, vs ->
      Ref r :: vs, []

    | TRefer r, vs ->
      TRef r :: vs, []

    | Trapping _, vs ->
      assert false

    | Returning _, vs
    | ReturningInvoke  _, vs
    | ReturningTInvoke _, vs ->
      Crash.error e.at "undefined frame"

    | Breaking _, vs ->
      Crash.error e.at "undefined label"

    | Aborting _, vs ->
      Crash.error e.at "uncaught transaction failure"

    | Label (n, es0, (vs', [])), vs ->
      vs' @ vs, []

    | Label (n, es0, (vs', {it = Breaking (0l, vs0); at} :: es')), vs ->
      take n vs0 e.at @ vs, List.map plain es0

    | Label (n, es0, (vs', {it = Breaking (k, vs0); at} :: es')), vs ->
      vs, [Breaking (Int32.sub k 1l, vs0) @@ at]

    | Label (n, es0, (vs', e' :: es')), vs when is_jumping e' ->
      vs, [e']

    | Label (n, es0, code'), vs ->
      let c' = step {c with code = code'} in
      vs, [Label (n, es0, c'.code) @@ e.at]

    | Txn (tid, m, n, (vs', [])), vs ->
      if commit_txn tid then
        (take n vs' e.at) @ (drop m vs e.at), []
      else
        (drop m vs e.at), [Aborting 0l @@ e.at]

    | Txn (tid, m, n, (vs', {it = Aborting i; at} :: es')), vs ->
      abort_txn tid;
      (drop m vs e.at), [Aborting i @@ at]

    | Txn (tid, m, n, (vs', {it = Trapping msg; at} :: es')), vs ->
      if !Flags.ttrace then print_endline "Txn trapping abort";
      abort_txn tid;
      (drop m vs e.at), [Trapping msg @@ at]

    | Txn (tid, m, n, code'), vs ->
      (try
         let c' = step {c with code = code'; tid = tid} in
         vs, [Txn (tid, m, n, c'.code) @@ e.at]
       with exn -> (
         if !Flags.ttrace then print_endline "Crash abort";
         abort_txn tid;
         raise exn
       ))

    | TxnCatch (n, (vs', []), _, es1), vs ->
      vs' @ vs, []

    | TxnCatch (n, (vs', {it = Aborting i; at} :: es'), lo, es1), vs ->
      (match lo with
       | Some lcls -> set_locals c.frame.locals lcls
       | None -> ());
      vs, [Label (n, [], (Num (I32 i) :: vs, List.map plain es1)) @@ e.at]

    | TxnCatch (n, (vs', {it = Breaking (0l, vs0); at} :: es'), _, es1), vs ->
      take n vs0 e.at @ vs, []

    | TxnCatch (n, (vs', {it = Breaking (k, vs0); at} :: es'), _, es1), vs ->
      vs, [Breaking (Int32.sub k 1l, vs0) @@ at]

    | TxnCatch (n, (vs', {it = Trapping msg; at} :: es'), _, es1), vs ->
      vs, [Trapping msg @@ at]

    | TxnCatch (n, (vs', {it = Returning vs0; at} :: es'), _, es1), vs ->
      vs, [Returning vs0 @@ at]

    | TxnCatch (n, code', lcls, es1), vs ->
      let c' = step {c with code = code'} in
      vs, [TxnCatch (n, c'.code, lcls, es1) @@ e.at]

    | Frame (n, frame', (vs', [])), vs ->
      vs' @ vs, []

    | Frame (n, frame', (vs', {it = Trapping msg; at} :: es')), vs ->
      vs, [Trapping msg @@ at]

    | Frame (n, frame', (vs', {it = Aborting i; at} :: es')), vs ->
      vs, [Aborting i @@ at]

    | Frame (n, frame', (vs', {it = Returning vs0; at} :: es')), vs ->
      take n vs0 e.at @ vs, []

    | Frame (n, frame', (vs', {it = ReturningInvoke (vs0, f); at} :: es')), vs ->
      let FuncT (ts1, _ts2) = as_func_str_type (as_str_type (expand_def_type (Func.type_of f))) in
      take (List.length ts1) vs0 e.at @ vs, [Invoke f @@ at]

    | Frame (n, frame', (vs', {it = ReturningTInvoke (vs0, f); at} :: es')), vs ->
      let TFuncT (ts1, _ts2) = as_tfunc_str_type (as_tstr_type (expand_def_type (Func.ttype_of f))) in
      take (List.length ts1) vs0 e.at @ vs, [TInvoke f @@ at]

    | Frame (n, frame', code'), vs ->
      let c' = step {frame = frame'; code = code'; budget = c.budget - 1; tid = c.tid} in
      vs, [Frame (n, frame', c'.code) @@ e.at]

    | Invoke f, vs when c.budget = 0 ->
      Exhaustion.error e.at "call stack exhausted"

    | TInvoke f, vs when c.budget = 0 ->
      Exhaustion.error e.at "call stack exhausted"

    | TInvoke f, vs when c.tid = 0 ->
      let tid = get_next_txn_id () in (
      if !Flags.ttrace then
        print_endline ("TInvoke new txn id = " ^ string_of_int tid);
      let TFuncT (ts1, ts2) = as_tfunc_str_type (as_tstr_type (expand_def_type (Func.ttype_of f))) in
      let n1, n2 = List.length ts1, List.length ts2 in
      vs, [Txn (tid, n1, n2, (vs, [e])) @@ e.at])

    | Invoke f, vs ->
      let FuncT (ts1, ts2) = as_func_str_type (as_str_type (expand_def_type (Func.type_of f))) in
      let n1, n2 = List.length ts1, List.length ts2 in
      let args, vs' = split n1 vs e.at in
      (match f with
      | Func.AstFunc (_, inst', func) ->
        let {locals; body; _} = func.it in
        let m = Lib.Promise.value inst' in
        let s = subst_of m in
        let ts = List.map (fun loc -> subst_val_type s loc.it.ltype) locals in
        let locs' = List.(rev (map Option.some args) @ map default_value ts) in
        let frame' = {inst = m; locals = List.map ref locs'} in
        let instr' = [Label (n2, [], ([], List.map plain body)) @@ func.at] in
        vs', [Frame (n2, frame', ([], instr')) @@ e.at]
      | Func.HostFunc (_, f) ->
        (try List.rev (f (List.rev args)) @ vs', []
        with Crash (_, msg) -> Crash.error e.at msg)
      | Func.SpecialFunc (_, f) ->
        (try
           List.rev (f c.tid (List.rev args)) @ vs', []
         with Crash (_, msg) -> Crash.error e.at msg)
      )

    | TInvoke f, vs ->
      let TFuncT (ts1, ts2) = as_tfunc_str_type (as_tstr_type (expand_def_type (Func.ttype_of f))) in
      let n1, n2 = List.length ts1, List.length ts2 in
      let args, vs' = split n1 vs e.at in
      (match f with
      | Func.AstTFunc (_, inst', func) ->
        let {locals; tbody; _} = func.it in
        let m = Lib.Promise.value inst' in
        let s = subst_of m in
        let ts = List.map (fun loc -> subst_val_type s loc.it.ltype) locals in
        let locs' = List.(rev (map Option.some args) @ map default_value ts) in
        let frame' = {inst = m; locals = List.map ref locs'} in
        let instr' = [Label (n2, [], ([], List.map plain tbody)) @@ func.at] in
        vs', [Frame (n2, frame', ([], instr')) @@ e.at]
      | Func.HostTFunc (_, f) ->
        (try List.rev (f (List.rev args)) @ vs', []
         with
         | Crash (_, "uncaught transaction failure") -> vs', [Aborting 0l @@ e.at]
         | Crash (_, msg) -> Crash.error e.at msg)
      | Func.SpecialTFunc (_, f) ->
        (try
          List.rev (f c.tid (List.rev args)) @ vs', []
         with
         | Crash (_, "uncaught transaction failure") -> vs', [Aborting 0l @@ e.at]
         | Crash (_, msg) -> Crash.error e.at msg)
      )

  in {c with code = vs', es' @ List.tl es}


let rec eval (c : config) : value stack =
  match c.code with
  | vs, [] ->
    vs

  | vs, {it = Trapping msg; at} :: _ ->
    Trap.error at msg

  | vs, es ->
    eval (step c)


(* Functions & Constants *)

let at_func = function
 | Func.AstFunc (_, _, f) -> f.at
 | Func.HostFunc _ -> no_region
 | Func.SpecialFunc (_, _) -> no_region

let at_tfunc = function
 | Func.AstTFunc (_, _, f) -> f.at
 | Func.HostTFunc _ -> no_region
 | Func.SpecialTFunc (_, _) -> no_region

let invoke (func : func_inst) (vs : value list) : value list =
  let at = at_func func in
  let FuncT (ts1, _ts2) = as_func_str_type (as_str_type (expand_def_type (Func.type_of func))) in
  if List.length vs <> List.length ts1 then
    Crash.error at "wrong number of arguments";
  if not (List.for_all2 (fun v -> Match.match_val_type [] (type_of_value v)) vs ts1) then
    Crash.error at "wrong types of arguments";
  let c = config empty_module_inst (List.rev vs) [Invoke func @@ at] 0 in
  try List.rev (eval c) with Stack_overflow ->
    Exhaustion.error at "call stack exhausted"

let tinvoke (func : tfunc_inst) (vs : value list) tid : value list =
  let at = at_tfunc func in
  let TFuncT (ts1, _ts2) = as_tfunc_str_type (as_tstr_type (expand_def_type (Func.ttype_of func))) in
  if List.length vs <> List.length ts1 then
    Crash.error at "wrong number of arguments";
  if not (List.for_all2 (fun v -> Match.match_val_type [] (type_of_value v)) vs ts1) then
    Crash.error at "wrong types of arguments";
  let c = config empty_module_inst (List.rev vs) [TInvoke func @@ at] tid in
  try List.rev (eval c) with Stack_overflow ->
    Exhaustion.error at "call stack exhausted"

let eval_const (inst : module_inst) (const : const) : value =
  let c = config inst [] (List.map plain const.it) 0 in
  match eval c with
  | [v] -> v
  | vs -> Crash.error const.at "wrong number of results on stack"


(* Modules *)

let init_type (inst : module_inst) (type_ : type_) : module_inst =
  let rt = subst_rec_type (subst_of inst) type_.it in
  let x = Lib.List32.length inst.types in
  {inst with types = inst.types @ roll_def_types x rt}

let init_import (inst : module_inst) (ex : extern) (im : import) : module_inst =
  let {idesc; _} = im.it in
  let it =
    match idesc.it with
    | FuncImport x -> ExternFuncT (type_ inst x)
    | TableImport tt -> ExternTableT tt
    | MemoryImport mt -> ExternMemoryT mt
    | GlobalImport gt -> ExternGlobalT gt
  in
  let et = subst_extern_type (subst_of inst) it in
  let et' = extern_type_of inst.types ex in
  if not (Match.match_extern_type [] et' et) then
    Link.error im.at ("incompatible import type for " ^
      "\"" ^ Utf8.encode im.it.module_name ^ "\" " ^
      "\"" ^ Utf8.encode im.it.item_name ^ "\": " ^
      "expected " ^ Types.string_of_extern_type et ^
      ", got " ^ Types.string_of_extern_type et');
  match ex with
  | ExternFunc func -> {inst with funcs = inst.funcs @ [func]}
  | ExternTable tab -> {inst with tables = inst.tables @ [tab]}
  | ExternMemory mem -> {inst with memories = inst.memories @ [mem]}
  | ExternGlobal glob -> {inst with globals = inst.globals @ [glob]}

let init_timport (inst : module_inst) (ex : textern) (im : timport) : module_inst =
  let {tidesc; _} = im.it in
  let it =
    match tidesc.it with
    | TFuncImport x -> ExternTFuncT (type_ inst x)
    | TTableImport tt -> ExternTTableT tt
    | TMemoryImport mt -> ExternTMemoryT mt
    | TGlobalImport gt -> ExternTGlobalT gt
  in
  let et = subst_textern_type (subst_of inst) it in
  let et' = textern_type_of inst.types ex in
  if not (Match.match_textern_type [] et' et) then
    Link.error im.at ("incompatible timport type for " ^
      "\"" ^ Utf8.encode im.it.module_name ^ "\" " ^
      "\"" ^ Utf8.encode im.it.titem_name ^ "\": " ^
      "expected " ^ Types.string_of_textern_type et ^
      ", got " ^ Types.string_of_textern_type et');
  match ex with
  | TExternFunc func -> {inst with tfuncs = inst.tfuncs @ [func]}
  | TExternTable tab -> {inst with ttables = inst.ttables @ [tab]}
  | TExternMemory mem -> {inst with tmemories = inst.tmemories @ [mem]}
  | TExternGlobal glob -> {inst with tglobals = inst.tglobals @ [glob]}

let init_func (inst : module_inst) (f : func) : module_inst =
  let func = Func.alloc (type_ inst f.it.ftype) (Lib.Promise.make ()) f in
  {inst with funcs = inst.funcs @ [func]}

let init_tfunc (inst : module_inst) (f : tfunc) : module_inst =
  let func = Func.talloc (type_ inst f.it.tftype) (Lib.Promise.make ()) f in
  {inst with tfuncs = inst.tfuncs @ [func]}

let init_global (inst : module_inst) (glob : global) : module_inst =
  let {gtype; ginit} = glob.it in
  let gt = subst_global_type (subst_of inst) gtype in
  let v = eval_const inst ginit in
  let glob = Global.alloc gt v in
  {inst with globals = inst.globals @ [glob]}

let init_tglobal (inst : module_inst) (glob : tglobal) : module_inst =
  let {tgtype; tginit} = glob.it in
  let gt = subst_tglobal_type (subst_of inst) tgtype in
  let v = eval_const inst tginit in
  let glob = Global.talloc gt v in
  {inst with tglobals = inst.tglobals @ [glob]}

let init_table (inst : module_inst) (tab : table) : module_inst =
  let {ttype; tinit} = tab.it in
  let tt = subst_table_type (subst_of inst) ttype in
  let r =
    match eval_const inst tinit with
    | Ref r -> r
    | _ -> Crash.error tinit.at "non-reference table initializer"
  in
  let tab = Table.alloc tt r in
  {inst with tables = inst.tables @ [tab]}

let init_ttable (inst : module_inst) (tab : ttable) : module_inst =
  let {tttype; ttinit} = tab.it in
  let tt = subst_ttable_type (subst_of inst) tttype in
  let r =
    match eval_const inst ttinit with
    | TRef r -> r
    | _ -> Crash.error ttinit.at "non-treference table initializer"
  in
  let tab = Table.talloc tt r in
  {inst with ttables = inst.ttables @ [tab]}

let init_memory (inst : module_inst) (mem : memory) : module_inst =
  let {mtype} = mem.it in
  let mt = subst_memory_type (subst_of inst) mtype in
  let mem = Memory.alloc mt in
  {inst with memories = inst.memories @ [mem]}

let init_tmemory (inst : module_inst) (mem : tmemory) : module_inst =
  let {tmtype} = mem.it in
  let mt = subst_tmemory_type (subst_of inst) tmtype in
  let mem = Memory.talloc mt in
  {inst with tmemories = inst.tmemories @ [mem]}

let init_elem (inst : module_inst) (seg : elem_segment) : module_inst =
  let {etype; einit; _} = seg.it in
  let elem = Elem.alloc (List.map (fun c -> as_ref (eval_const inst c)) einit) in
  {inst with elems = inst.elems @ [elem]}

let init_telem (inst : module_inst) (seg : telem_segment) : module_inst =
  let {tetype; teinit; _} = seg.it in
  let elem = Elem.talloc (List.map (fun c -> as_tref (eval_const inst c)) teinit) in
  {inst with telems = inst.telems @ [elem]}

let init_data (inst : module_inst) (seg : data_segment) : module_inst =
  let {dinit; _} = seg.it in
  let data = Data.alloc dinit in
  {inst with datas = inst.datas @ [data]}

let init_tdata (inst : module_inst) (seg : tdata_segment) : module_inst =
  let {tdinit; _} = seg.it in
  let data = Data.talloc tdinit in
  {inst with tdatas = inst.tdatas @ [data]}

let init_export (inst : module_inst) (ex : export) : module_inst =
  let {name; edesc} = ex.it in
  let ext =
    match edesc.it with
    | FuncExport x -> ExternFunc (func inst x)
    | TableExport x -> ExternTable (table inst x)
    | MemoryExport x -> ExternMemory (memory inst x)
    | GlobalExport x -> ExternGlobal (global inst x)
  in
  {inst with exports = inst.exports @ [(name, ext)]}

let init_texport (inst : module_inst) (ex : texport) : module_inst =
  let {name; tedesc} = ex.it in
  let ext =
    match tedesc.it with
    | TFuncExport x -> TExternFunc (tfunc inst x)
    | TTableExport x -> TExternTable (ttable inst x)
    | TMemoryExport x -> TExternMemory (tmemory inst x)
    | TGlobalExport x -> TExternGlobal (tglobal inst x)
  in
  {inst with texports = inst.texports @ [(name, ext)]}


let init_func_inst (inst : module_inst) (func : func_inst) =
  match func with
  | Func.AstFunc (_, prom, _) when Lib.Promise.value_opt prom = None ->
    Lib.Promise.fulfill prom inst
  | _ -> ()

let init_tfunc_inst (inst : module_inst) (func : tfunc_inst) =
  match func with
  | Func.AstTFunc (_, prom, _) when Lib.Promise.value_opt prom = None ->
    Lib.Promise.fulfill prom inst
  | _ -> ()

let run_elem i elem =
  let at = elem.it.emode.at in
  let x = i @@ at in
  match elem.it.emode.it with
  | Passive -> []
  | Active {index; offset} ->
    offset.it @ [
      Const (I32 0l @@ at) @@ at;
      Const (I32 (Lib.List32.length elem.it.einit) @@ at) @@ at;
      TableInit (index, x) @@ at;
      ElemDrop x @@ at
    ]
  | Declarative ->
    [ElemDrop x @@ at]

let run_telem i elem =
  let at = elem.it.temode.at in
  let x = i @@ at in
  match elem.it.temode.it with
  | Passive -> []
  | Active {index; offset} ->
    offset.it @ [
      Const (I32 0l @@ at) @@ at;
      Const (I32 (Lib.List32.length elem.it.teinit) @@ at) @@ at;
      TTableInit (index, x) @@ at;
      TElemDrop x @@ at
    ]
  | Declarative ->
    [TElemDrop x @@ at]

let run_data i data =
  let at = data.it.dmode.at in
  let x = i @@ at in
  match data.it.dmode.it with
  | Passive -> []
  | Active {index; offset} ->
    assert (index.it = 0l);
    offset.it @ [
      Const (I32 0l @@ at) @@ at;
      Const (I32 (Int32.of_int (String.length data.it.dinit)) @@ at) @@ at;
      MemoryInit x @@ at;
      DataDrop x @@ at
    ]
  | Declarative -> assert false

let run_tdata i data =
  let at = data.it.tdmode.at in
  let x = i @@ at in
  match data.it.tdmode.it with
  | Passive -> []
  | Active {index; offset} ->
    assert (index.it = 0l);
    offset.it @ [
      Const (I32 0l @@ at) @@ at;
      Const (I32 (Int32.of_int (String.length data.it.tdinit)) @@ at) @@ at;
      TMemoryInit x @@ at;
      TDataDrop x @@ at
    ]
  | Declarative -> assert false

let run_start start =
  [Call start.it.sfunc @@ start.at]

let run_tstart tstart =
  [TCall tstart.it.tsfunc @@ tstart.at]


let init_list f xs (inst : module_inst) : module_inst =
  List.fold_left f inst xs

let init_list2 f xs ys (inst : module_inst) : module_inst =
  List.fold_left2 f inst xs ys

let init (m : module_) (exts : extern list) (texts : textern list) : module_inst =
  if List.length exts <> List.length m.it.imports then
    Link.error m.at "wrong number of imports provided for initialisation";
  let inst =
    empty_module_inst
    |> init_list init_type m.it.types
    |> init_list2 init_import  exts  m.it.imports
    |> init_list2 init_timport texts m.it.timports
    |> init_list init_func  m.it.funcs
    |> init_list init_tfunc m.it.tfuncs
    |> init_list init_global m.it.globals
    |> init_list init_tglobal m.it.tglobals
    |> init_list init_table  m.it.tables
    |> init_list init_ttable m.it.ttables
    |> init_list init_memory m.it.memories
    |> init_list init_tmemory m.it.tmemories
    |> init_list init_elem m.it.elems
    |> init_list init_telem m.it.telems
    |> init_list init_data m.it.datas
    |> init_list init_tdata m.it.tdatas
    |> init_list init_export  m.it.exports
    |> init_list init_texport m.it.texports
  in
  List.iter (init_func_inst  inst) inst.funcs ;
  List.iter (init_tfunc_inst inst) inst.tfuncs;
  let es_elem = List.concat (Lib.List32.mapi run_elem m.it.elems) in
  let es_telem = List.concat (Lib.List32.mapi run_telem m.it.telems) in
  let es_data = List.concat (Lib.List32.mapi run_data m.it.datas) in
  let es_tdata = List.concat (Lib.List32.mapi run_tdata m.it.tdatas) in
  let es_start  = Lib.Option.get (Lib.Option.map run_start  m.it.start ) [] in
  let es_tstart = Lib.Option.get (Lib.Option.map run_tstart m.it.tstart) [] in
  ignore (
    eval (config inst [] (List.map plain (es_elem @ es_telem @ es_data @ es_tdata @ es_start @ es_tstart)) (-1))
  );
  inst
