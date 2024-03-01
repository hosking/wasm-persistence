open Source
open Ast
open Types

module Set = Set.Make(Int32)

type t =
{
  types : Set.t;
  globals  : Set.t;
  tglobals : Set.t;
  tables  : Set.t;
  ttables : Set.t;
  memories  : Set.t;
  tmemories : Set.t;
  funcs  : Set.t;
  tfuncs : Set.t;
  elems  : Set.t;
  telems : Set.t;
  datas  : Set.t;
  tdatas : Set.t;
  locals  : Set.t;
  labels : Set.t;
}

let empty : t =
{
  types = Set.empty;
  globals  = Set.empty;
  tglobals = Set.empty;
  tables  = Set.empty;
  ttables = Set.empty;
  memories  = Set.empty;
  tmemories = Set.empty;
  funcs  = Set.empty;
  tfuncs = Set.empty;
  elems  = Set.empty;
  telems = Set.empty;
  datas  = Set.empty;
  tdatas = Set.empty;
  locals  = Set.empty;
  labels = Set.empty;
}

let union (s1 : t) (s2 : t) : t =
{
  types = Set.union s1.types s2.types;
  globals  = Set.union s1.globals  s2.globals;
  tglobals = Set.union s1.tglobals s2.tglobals;
  tables  = Set.union s1.tables  s2.tables;
  ttables = Set.union s1.ttables s2.ttables;
  memories  = Set.union s1.memories  s2.memories;
  tmemories = Set.union s1.tmemories s2.tmemories;
  funcs  = Set.union s1.funcs  s2.funcs;
  tfuncs = Set.union s1.tfuncs s2.tfuncs;
  elems  = Set.union s1.elems  s2.elems;
  telems = Set.union s1.telems s2.telems;
  datas  = Set.union s1.datas  s2.datas;
  tdatas = Set.union s1.tdatas s2.tdatas;
  locals  = Set.union s1.locals  s2.locals;
  labels = Set.union s1.labels s2.labels;
}

let types s = {empty with types = s}
let globals  s = {empty with globals  = s}
let tglobals s = {empty with tglobals = s}
let tables  s = {empty with tables  = s}
let ttables s = {empty with ttables = s}
let memories  s = {empty with memories  = s}
let tmemories s = {empty with tmemories = s}
let funcs  s = {empty with funcs  = s}
let tfuncs s = {empty with tfuncs = s}
let elems  s = {empty with elems  = s}
let telems s = {empty with telems = s}
let datas  s = {empty with datas  = s}
let tdatas s = {empty with tdatas = s}
let locals  s = {empty with locals  = s}
let labels s = {empty with labels = s}

let idx' x' = Set.singleton x'
let idx x = Set.singleton x.it
let zero = Set.singleton 0l
let shift s = Set.map (Int32.add (-1l)) (Set.remove 0l s)

let (++) = union
let opt free xo = Lib.Option.get (Option.map free xo) empty
let list free xs = List.fold_left union empty (List.map free xs)

let var_type = function
  | StatX x -> types (idx' x)
  | RecX _ -> empty

let num_type = function
  | I32T | I64T | F32T | F64T -> empty

let vec_type = function
  | V128T -> empty

let idx_heap_type = function
  | VarHT x -> var_type x
  | DefHT _ct -> empty  (* assume closed *)

let heap_type = function
  | AnyHT | NoneHT | EqHT
  | I31HT | StructHT | ArrayHT -> empty
  | FuncHT | NoFuncHT -> empty
  | ExternHT | NoExternHT -> empty
  | IHT i -> idx_heap_type i
  | BotHT -> empty

let theap_type = function
  | TAnyHT | TNoneHT | TEqHT
  | TI31HT | TStructHT | TArrayHT -> empty
  | TFuncHT | TNoFuncHT -> empty
  | TExternHT | TNoExternHT -> empty
  | TIHT i -> idx_heap_type i
  | TBotHT -> empty

let all_heap_type = function
  | HT  t -> heap_type  t
  | THT t -> theap_type t
  | XHT t -> idx_heap_type t

let ref_type = function
  | (_, t) -> heap_type t

let tref_type = function
  | (_, _, t) -> theap_type t

let val_type = function
  | NumT t -> num_type t
  | VecT t -> vec_type t
  | RefT  t -> ref_type  t
  | TRefT t -> tref_type t
  | BotT -> empty

let pack_type t = empty

let storage_type = function
  | ValStorageT t -> val_type t
  | PackStorageT t -> pack_type t

let field_type (FieldT (_mut, st)) = storage_type st

let struct_type (StructT fts) = list field_type fts
let array_type (ArrayT ft) = field_type ft
let func_type (FuncT (ts1, ts2)) = list val_type ts1 ++ list val_type ts2

let str_type = function
  | DefStructT st -> struct_type st
  | DefArrayT at -> array_type at
  | DefFuncT ft -> func_type ft

let tstruct_type (TStructT fts) = list field_type fts
let tarray_type (TArrayT ft) = field_type ft
let tfunc_type (TFuncT (ts1, ts2)) = list val_type ts1 ++ list val_type ts2

let tstr_type = function
  | DefTStructT st -> tstruct_type st
  | DefTArrayT at -> tarray_type at
  | DefTFuncT ft -> tfunc_type ft

let all_str_type = function
  | ST  st -> str_type  st
  | TST st -> tstr_type st

let sub_type = function
  | SubT (_fin, hts, st) -> list all_heap_type hts ++ all_str_type st

let rec_type = function
  | RecT sts -> list sub_type sts

let def_type = function
  | DefT (rt, _i) -> rec_type rt

let global_type (GlobalT (_mut, t, _kind)) = val_type t
let table_type (TableT (_lim, t)) = ref_type t
let memory_type (MemoryT (_lim)) = empty

let extern_type = function
  | ExternFuncT dt -> def_type dt
  | ExternTableT tt -> table_type tt
  | ExternMemoryT mt -> memory_type mt
  | ExternGlobalT gt -> global_type gt

let tglobal_type (GlobalT (_mut, t, _kind)) = val_type t
let ttable_type (TTableT (_lim, t)) = tref_type t
let tmemory_type (TMemoryT (_lim)) = empty

let textern_type = function
  | ExternTFuncT dt -> def_type dt
  | ExternTTableT tt -> ttable_type tt
  | ExternTMemoryT mt -> tmemory_type mt
  | ExternTGlobalT gt -> tglobal_type gt

let block_type = function
  | VarBlockType x -> types (idx x)
  | ValBlockType t -> opt val_type t

let rec instr (e : instr) =
  match e.it with
  | Unreachable | Nop | Drop -> empty
  | Select tso -> list val_type (Lib.Option.get tso [])
  | RefIsNull  | RefAsNonNull  -> empty
  | TRefIsNull | TRefAsNonNull -> empty
  | RefTest  t | RefCast  t -> ref_type t
  | TRefTest t | TRefCast t -> tref_type t
  | TRefCastRead | TRefCastWrite -> empty
  | RefEq  -> empty
  | TRefEq -> empty
  | RefNull  t -> heap_type  t
  | TRefNull t -> theap_type t
  | RefFunc   x -> funcs  (idx x)
  | TRefTFunc x -> tfuncs (idx x)
  | RefI31   | I31Get  _ -> empty
  | TRefTI31 | TI31Get _ -> empty
  | StructNew  (x, _) | ArrayNew  (x, _) | ArrayNewFixed  (x, _) -> types (idx x)
  | TStructNew (x, _) | TArrayNew (x, _) | TArrayNewFixed (x, _) -> types (idx x)
  | ArrayNewElem  (x, y) -> types (idx x) ++ elems  (idx y)
  | TArrayNewElem (x, y) -> types (idx x) ++ telems (idx y)
  | ArrayNewData  (x, y) -> types (idx x) ++ datas  (idx y)
  | TArrayNewData (x, y) -> types (idx x) ++ tdatas (idx y)
  | StructGet  (x, _, _) | StructSet  (x, _) -> types (idx x)
  | TStructGet (x, _, _) | TStructSet (x, _) -> types (idx x)
  | ArrayGet  (x, _) | ArraySet  x -> types (idx x)
  | TArrayGet (x, _) | TArraySet x -> types (idx x)
  | ArrayLen  -> empty
  | TArrayLen -> empty
  | ArrayCopy  (x, y) -> types (idx x) ++ types (idx y)
  | TArrayCopy (x, y) -> types (idx x) ++ types (idx y)
  | ArrayFill  x -> types (idx x)
  | TArrayFill x -> types (idx x)
  | ArrayInitData  (x, y) -> types (idx x) ++ datas  (idx y)
  | TArrayInitData (x, y) -> types (idx x) ++ tdatas (idx y)
  | ArrayInitElem  (x, y) -> types (idx x) ++ elems  (idx y)
  | TArrayInitElem (x, y) -> types (idx x) ++ telems (idx y)
  | ExternConvert  _ -> empty
  | TExternConvert _ -> empty
  | Const _ | Test _ | Compare _ | Unary _ | Binary _ | Convert _ -> empty
  | Block (bt, es) | Loop (bt, es) -> block_type bt ++ block es
  | If (bt, es1, es2) -> block_type bt ++ block es1 ++ block es2
  | TTry (bt, es1, es2) -> block_type bt ++ block es1 ++ block es2
  | TBlock (bt, es1, es2) -> block_type bt ++ block es1 ++ block es2
  | TFail -> empty
  | Br x | BrIf x | BrOnNull x | BrOnNonNull x -> labels (idx x)
  | BrOnTNull x | BrOnTNonNull x -> labels (idx x)
  | BrOnCast (x, t1, t2) | BrOnCastFail (x, t1, t2) ->
    labels (idx x) ++ ref_type t1 ++ ref_type t2
  | BrOnTCast (x, t1, t2) | BrOnTCastFail (x, t1, t2) ->
    labels (idx x) ++ tref_type t1 ++ tref_type t2
  | BrTable (xs, x) -> list (fun x -> labels (idx x)) (x::xs)
  | Return -> empty
  | Call  x | ReturnCall  x -> funcs  (idx x)
  | TCall x | ReturnTCall x -> tfuncs (idx x)
  | CallRef  x | ReturnCallRef  x -> types (idx x)
  | TCallRef x | ReturnTCallRef x -> types (idx x)
  | CallIndirect (x, y) | ReturnCallIndirect (x, y) ->
    tables (idx x) ++ types (idx y)
  | TCallIndirect (x, y) | ReturnTCallIndirect (x, y) ->
    ttables (idx x) ++ types (idx y)
  | LocalGet x | LocalSet x | LocalTee x -> locals (idx x)
  | GlobalGet  x | GlobalSet  x -> globals  (idx x)
  | TGlobalGet x | TGlobalSet x -> tglobals (idx x)
  | TableGet x | TableSet x | TableSize x | TableGrow x | TableFill x ->
    tables (idx x)
  | TTableGet x | TTableSet x | TTableSize x | TTableGrow x | TTableFill x ->
    ttables (idx x)
  | TableCopy  (x, y) -> tables  (idx x) ++ tables  (idx y)
  | TTableCopy (x, y) -> ttables (idx x) ++ ttables (idx y)
  | TableInit  (x, y) -> tables  (idx x) ++ elems  (idx y)
  | TTableInit (x, y) -> ttables (idx x) ++ telems (idx y)
  | ElemDrop  x -> elems  (idx x)
  | TElemDrop x -> telems (idx x)
  | Load _ | Store _
  | VecLoad _ | VecStore _ | VecLoadLane _ | VecStoreLane _
  | MemorySize | MemoryGrow | MemoryCopy | MemoryFill ->
    memories zero
  | TLoad _ | TStore _
  | TVecLoad _ | TVecStore _ | TVecLoadLane _ | TVecStoreLane _
  | TMemorySize | TMemoryGrow | TMemoryCopy | TMemoryFill ->
    tmemories zero
  | VecConst _ | VecTest _ | VecUnary _ | VecBinary _ | VecCompare _
  | VecConvert _ | VecShift _ | VecBitmask _
  | VecTestBits _ | VecUnaryBits _ | VecBinaryBits _ | VecTernaryBits _
  | VecSplat _ | VecExtract _ | VecReplace _ ->
    memories zero
  | MemoryInit  x -> memories  zero ++ datas  (idx x)
  | TMemoryInit x -> tmemories zero ++ tdatas (idx x)
  | DataDrop  x -> datas  (idx x)
  | TDataDrop x -> tdatas (idx x)

and block (es : instr list) =
  let free = list instr es in {free with labels = shift free.labels}

let const (c : const) = block c.it

let global (g : global) = global_type g.it.gtype ++ const g.it.ginit
let func (f : func) =
  {(types (idx f.it.ftype) ++ block f.it.body) with locals = Set.empty}
let table (t : table) = table_type t.it.ttype ++ const t.it.tinit
let memory (m : memory) = memory_type m.it.mtype

let tglobal (g : global) = global_type g.it.gtype ++ const g.it.ginit
let tfunc (f : tfunc) =
  {(types (idx f.it.tftype) ++ block f.it.tbody) with locals = Set.empty}
let ttable (t : ttable) = ttable_type t.it.tttype ++ const t.it.ttinit
let tmemory (m : tmemory) = tmemory_type m.it.tmtype

let segment_mode f (m : segment_mode) =
  match m.it with
  | Passive | Declarative -> empty
  | Active {index; offset} -> f (idx index) ++ const offset

let elem (s : elem_segment) =
  list const s.it.einit ++ segment_mode tables s.it.emode

let data (s : data_segment) =
  segment_mode memories s.it.dmode

let telem (s : telem_segment) =
  list const s.it.teinit ++ segment_mode ttables s.it.temode

let tdata (s : tdata_segment) =
  segment_mode tmemories s.it.tdmode

let type_ (t : type_) = rec_type t.it

let export_desc (d : export_desc) =
  match d.it with
  | FuncExport x -> funcs (idx x)
  | TableExport x -> tables (idx x)
  | MemoryExport x -> memories (idx x)
  | GlobalExport x -> globals (idx x)

let import_desc (d : import_desc) =
  match d.it with
  | FuncImport x -> types (idx x)
  | TableImport tt -> table_type tt
  | MemoryImport mt -> memory_type mt
  | GlobalImport gt -> global_type gt

let export (e : export) = export_desc e.it.edesc
let import (i : import) = import_desc i.it.idesc

let texport_desc (d : texport_desc) =
  match d.it with
  | TFuncExport x -> tfuncs (idx x)
  | TTableExport x -> ttables (idx x)
  | TMemoryExport x -> tmemories (idx x)
  | TGlobalExport x -> tglobals (idx x)

let timport_desc (d : timport_desc) =
  match d.it with
  | TFuncImport x -> types (idx x)
  | TTableImport tt -> ttable_type tt
  | TMemoryImport mt -> tmemory_type mt
  | TGlobalImport gt -> tglobal_type gt

let texport (e : texport) = texport_desc e.it.tedesc
let timport (i : timport) = timport_desc i.it.tidesc

let start  (s : start ) = funcs  (idx s.it.sfunc )
let tstart (s : tstart) = tfuncs (idx s.it.tsfunc)

let module_ (m : module_) =
  list type_ m.it.types ++
  list global  m.it.globals  ++
  list tglobal m.it.tglobals ++
  list table  m.it.tables  ++
  list ttable m.it.ttables ++
  list memory  m.it.memories  ++
  list tmemory m.it.tmemories ++
  list func  m.it.funcs  ++
  list tfunc m.it.tfuncs ++
  opt start  m.it.start  ++
  opt tstart m.it.tstart ++
  list elem  m.it.elems  ++
  list telem m.it.telems ++
  list data  m.it.datas  ++
  list tdata m.it.tdatas ++
  list import  m.it.imports  ++
  list timport m.it.timports ++
  list export  m.it.exports  ++
  list texport m.it.texports
