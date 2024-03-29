open Types

type module_inst =
{
  types : type_inst list;
  funcs  : func_inst  list;
  tables  : table_inst  list;
  ttables : ttable_inst list;
  memories  : memory_inst  list;
  tmemories : tmemory_inst list;
  globals  : global_inst  list;
  tglobals : tglobal_inst list;
  elems  : elem_inst  list;
  telems : telem_inst list;
  datas   : data_inst  list;
  tdatas  : tdata_inst list;
  exports  : export_inst  list;
}

and type_inst = def_type
and func_inst  = module_inst Lib.Promise.t Func.t
and table_inst  = Table_types.t
and ttable_inst = Table_types.tt
and memory_inst  = Memory_types.t
and tmemory_inst = Memory_types.tt
and global_inst  = Global.t
and tglobal_inst = Global.tt
and elem_inst  = Elem_types.t
and telem_inst = Elem_types.tt
and data_inst  = Data_types.t
and tdata_inst = Data_types.tt
and export_inst  = Ast.name * extern

and extern =
  | ExternFunc of func_inst
  | ExternTable of table_inst
  | TExternTable of ttable_inst
  | ExternMemory of memory_inst
  | TExternMemory of tmemory_inst
  | ExternGlobal of global_inst
  | TExternGlobal of tglobal_inst


(* Reference types *)

type Value.ref_ += FuncRef of func_inst

let () =
  let eq_ref' = !Value.eq_ref' in
  Value.eq_ref' := fun r1 r2 ->
    match r1, r2 with
    | FuncRef _, FuncRef _ -> failwith "eq_ref"
    | _, _ -> eq_ref' r1 r2

let () =
  let type_of_ref' = !Value.type_of_ref' in
  Value.type_of_ref' := function
    | FuncRef f -> IHT (DefHT (Func.type_of f))
    | r -> type_of_ref' r

let () =
  let string_of_ref' = !Value.string_of_ref' in
  Value.string_of_ref' := function
    | FuncRef _ -> "func"
    | r -> string_of_ref' r

let () =
  let eq_ref' = !Value.eq_ref' in
  Value.eq_ref' := fun r1 r2 ->
    match r1, r2 with
    | FuncRef f1, FuncRef f2 -> f1 == f2
    | _, _ -> eq_ref' r1 r2


type Value.tref_ += TFuncRef of func_inst

let () =
  let eq_tref' = !Value.eq_tref' in
  Value.eq_tref' := fun r1 r2 ->
    match r1, r2 with
    | TFuncRef _, TFuncRef _ -> failwith "eq_tref"
    | _, _ -> eq_tref' r1 r2

let () =
  let type_of_tref' = !Value.type_of_tref' in
  Value.type_of_tref' := function
    | TFuncRef f -> TIHT (DefHT (Func.type_of f))
    | r -> type_of_tref' r

let () =
  let string_of_tref' = !Value.string_of_tref' in
  Value.string_of_tref' := function
    | TFuncRef _ -> "tfunc"
    | r -> string_of_tref' r

let () =
  let eq_tref' = !Value.eq_tref' in
  Value.eq_tref' := fun r1 r2 ->
    match r1, r2 with
    | TFuncRef f1, TFuncRef f2 -> f1 == f2
    | _, _ -> eq_tref' r1 r2


(* Projections *)

let func_inst_of_extern = function ExternFunc f -> f | _ -> failwith "func_inst_of_extern"
let table_inst_of_extern = function ExternTable f -> f | _ -> failwith "table_inst_of_extern"
let memory_inst_of_extern = function ExternMemory f -> f | _ -> failwith "memory_inst_of_extern"
let global_inst_of_extern = function ExternGlobal f -> f | _ -> failwith "global_inst_of_extern"


(* Auxiliary functions *)

let empty_module_inst =
  { types = []; funcs = []; tables = []; memories = []; globals = [];
    elems = []; datas = []; exports = [];
    ttables = []; tmemories = []; tglobals = [];
    telems = []; tdatas = []
  }

let extern_type_of c = function
  | ExternFunc func -> ExternFuncT (Func.type_of func)
  | ExternTable tab -> ExternTableT (Table.type_of tab)
  | TExternTable tab -> ExternTTableT (Table.ttype_of tab)
  | ExternMemory mem -> ExternMemoryT (Memory.type_of mem)
  | TExternMemory mem -> ExternTMemoryT (Memory.ttype_of mem)
  | ExternGlobal glob -> ExternGlobalT (Global.type_of glob)
  | TExternGlobal glob -> ExternTGlobalT (Global.ttype_of glob)

let export inst name =
  try Some (List.assoc name inst.exports) with Not_found -> None
