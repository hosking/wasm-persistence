(*
 * Throughout the implementation we use consistent naming conventions for
 * syntactic elements, associated with the types defined here and in a few
 * other places:
 *
 *   x : idx
 *   v : value
 *   e : instr
 *   f : func
 *   m : module_
 *
 *   t : val_type
 *   s : func_type
 *   c : context / config
 *
 * These conventions mostly follow standard practice in language semantics.
 *)

(* Types *)

open Types
open Pack

type void = Lib.void


(* Operators *)

module IntOp =
struct
  type unop = Clz | Ctz | Popcnt | ExtendS of pack_size
  type binop = Add | Sub | Mul | DivS | DivU | RemS | RemU
             | And | Or | Xor | Shl | ShrS | ShrU | Rotl | Rotr
  type testop = Eqz
  type relop = Eq | Ne | LtS | LtU | GtS | GtU | LeS | LeU | GeS | GeU
  type cvtop = ExtendSI32 | ExtendUI32 | WrapI64
             | TruncSF32 | TruncUF32 | TruncSF64 | TruncUF64
             | TruncSatSF32 | TruncSatUF32 | TruncSatSF64 | TruncSatUF64
             | ReinterpretFloat
end

module FloatOp =
struct
  type unop = Neg | Abs | Ceil | Floor | Trunc | Nearest | Sqrt
  type binop = Add | Sub | Mul | Div | Min | Max | CopySign
  type testop = |
  type relop = Eq | Ne | Lt | Gt | Le | Ge
  type cvtop = ConvertSI32 | ConvertUI32 | ConvertSI64 | ConvertUI64
             | PromoteF32 | DemoteF64
             | ReinterpretInt
end

module I32Op = IntOp
module I64Op = IntOp
module F32Op = FloatOp
module F64Op = FloatOp

module V128Op =
struct
  type itestop = AllTrue
  type iunop = Abs | Neg | Popcnt
  type funop = Abs | Neg | Sqrt | Ceil | Floor | Trunc | Nearest
  type ibinop = Add | Sub | Mul | MinS | MinU | MaxS | MaxU | AvgrU
              | AddSatS | AddSatU | SubSatS | SubSatU | DotS | Q15MulRSatS
              | ExtMulLowS | ExtMulHighS | ExtMulLowU | ExtMulHighU
              | Swizzle | Shuffle of int list | NarrowS | NarrowU
  type fbinop = Add | Sub | Mul | Div | Min | Max | Pmin | Pmax
  type irelop = Eq | Ne | LtS | LtU | LeS | LeU | GtS | GtU | GeS | GeU
  type frelop = Eq | Ne | Lt | Le | Gt | Ge
  type icvtop = ExtendLowS | ExtendLowU | ExtendHighS | ExtendHighU
              | ExtAddPairwiseS | ExtAddPairwiseU
              | TruncSatSF32x4 | TruncSatUF32x4
              | TruncSatSZeroF64x2 | TruncSatUZeroF64x2
  type fcvtop = DemoteZeroF64x2 | PromoteLowF32x4
              | ConvertSI32x4 | ConvertUI32x4
  type ishiftop = Shl | ShrS | ShrU
  type ibitmaskop = Bitmask

  type vtestop = AnyTrue
  type vunop = Not
  type vbinop = And | Or | Xor | AndNot
  type vternop = Bitselect

  type testop = (itestop, itestop, itestop, itestop, void, void) V128.laneop
  type unop = (iunop, iunop, iunop, iunop, funop, funop) V128.laneop
  type binop = (ibinop, ibinop, ibinop, ibinop, fbinop, fbinop) V128.laneop
  type relop = (irelop, irelop, irelop, irelop, frelop, frelop) V128.laneop
  type cvtop = (icvtop, icvtop, icvtop, icvtop, fcvtop, fcvtop) V128.laneop
  type shiftop = (ishiftop, ishiftop, ishiftop, ishiftop, void, void) V128.laneop
  type bitmaskop = (ibitmaskop, ibitmaskop, ibitmaskop, ibitmaskop, void, void) V128.laneop

  type nsplatop = Splat
  type 'a nextractop = Extract of int * 'a
  type nreplaceop = Replace of int

  type splatop = (nsplatop, nsplatop, nsplatop, nsplatop, nsplatop, nsplatop) V128.laneop
  type extractop = (extension nextractop, extension nextractop, unit nextractop, unit nextractop, unit nextractop, unit nextractop) V128.laneop
  type replaceop = (nreplaceop, nreplaceop, nreplaceop, nreplaceop, nreplaceop, nreplaceop) V128.laneop
end

type testop = (I32Op.testop, I64Op.testop, F32Op.testop, F64Op.testop) Value.op
type unop = (I32Op.unop, I64Op.unop, F32Op.unop, F64Op.unop) Value.op
type binop = (I32Op.binop, I64Op.binop, F32Op.binop, F64Op.binop) Value.op
type relop = (I32Op.relop, I64Op.relop, F32Op.relop, F64Op.relop) Value.op
type cvtop = (I32Op.cvtop, I64Op.cvtop, F32Op.cvtop, F64Op.cvtop) Value.op

type vec_testop = (V128Op.testop) Value.vecop
type vec_relop = (V128Op.relop) Value.vecop
type vec_unop = (V128Op.unop) Value.vecop
type vec_binop = (V128Op.binop) Value.vecop
type vec_cvtop = (V128Op.cvtop) Value.vecop
type vec_shiftop = (V128Op.shiftop) Value.vecop
type vec_bitmaskop = (V128Op.bitmaskop) Value.vecop
type vec_vtestop = (V128Op.vtestop) Value.vecop
type vec_vunop = (V128Op.vunop) Value.vecop
type vec_vbinop = (V128Op.vbinop) Value.vecop
type vec_vternop = (V128Op.vternop) Value.vecop
type vec_splatop = (V128Op.splatop) Value.vecop
type vec_extractop = (V128Op.extractop) Value.vecop
type vec_replaceop = (V128Op.replaceop) Value.vecop

type ('t, 'p) memop = {ty : 't; align : int; offset : int32; pack : 'p}
type loadop = (num_type, (pack_size * extension) option) memop
type storeop = (num_type, pack_size option) memop

type vec_loadop = (vec_type, (pack_size * vec_extension) option) memop
type vec_storeop = (vec_type, unit) memop
type vec_laneop = (vec_type, pack_size) memop * int

type initop = Explicit | Implicit
type externop = Internalize | Externalize


(* Expressions *)

type idx = int32 Source.phrase
type num = Value.num Source.phrase
type vec = Value.vec Source.phrase
type name = Utf8.unicode

type block_type = VarBlockType of idx | ValBlockType of val_type option

type instr = instr' Source.phrase
and instr' =
  | Unreachable                       (* trap unconditionally *)
  | Nop                               (* do nothing *)
  | Drop                              (* forget a value *)
  | Select of val_type list option    (* branchless conditional *)
  | Block of block_type * instr list  (* execute in sequence *)
  | Loop of block_type * instr list   (* loop header *)
  | If of block_type * instr list * instr list   (* conditional *)
  | TTry   of block_type * instr list * instr list  (* transaction fail handler *)
  | TBlock of block_type * instr list * instr list  (* transaction block with fail handler *)
  | TFail                             (* cause transaction to fail *)
  | Br of idx                         (* break to n-th surrounding label *)
  | BrIf of idx                       (* conditional break *)
  | BrTable of idx list * idx         (* indexed break *)
  | BrOnNull  of idx                  (* break on null *)
  | BrOnTNull of idx                  (* break on null *)
  | BrOnNonNull  of idx               (* break on null inverted *)
  | BrOnTNonNull of idx               (* break on null inverted *)
  | BrOnCast  of idx * ref_type  * ref_type      (* break on type *)
  | BrOnTCast of idx * tref_type * tref_type     (* break on type *)
  | BrOnCastFail  of idx * ref_type  * ref_type  (* break on type inverted *)
  | BrOnTCastFail of idx * tref_type * tref_type (* break on type inverted *)
  | Return                            (* break from function body *)
  | Call  of idx                      (* call function  *)
  | TCall of idx                      (* call tfunction *)
  | CallRef  of idx                   (* call function through reference  *)
  | TCallRef of idx                   (* call tfunction through reference *)
  | CallIndirect  of idx * idx        (* call function through table   *)
  | TCallIndirect of idx * idx        (* call tfunction through ttable *)
  | ReturnCall  of idx                (* tail-call function  *)
  | ReturnTCall of idx                (* tail-call tfunction *)
  | ReturnCallRef  of idx             (* tail call through reference  *)
  | ReturnTCallRef of idx             (* tail tcall through reference *)
  | ReturnCallIndirect  of idx * idx  (* tail-call function  through table  *)
  | ReturnTCallIndirect of idx * idx  (* tail-call tfunction through ttable *)
  | LocalGet of idx                   (* read local idxiable *)
  | LocalSet of idx                   (* write local idxiable *)
  | LocalTee of idx                   (* write local idxiable and keep value *)
  | GlobalGet  of idx                 (* read global  idxiable *)
  | TGlobalGet of idx                 (* read tglobal idxiable *)
  | GlobalSet  of idx                 (* write global  idxiable *)
  | TGlobalSet of idx                 (* write tglobal idxiable *)
  | TableGet  of idx                  (* read table element *)
  | TTableGet of idx                  (* read ttable element *)
  | TableSet  of idx                  (* write table element *)
  | TTableSet of idx                  (* write ttable element *)
  | TableSize  of idx                 (* size of table  *)
  | TTableSize of idx                 (* size of ttable *)
  | TableGrow  of idx                 (* grow table  *)
  | TTableGrow of idx                 (* grow ttable *)
  | TableFill  of idx                 (* fill table  with unique value *)
  | TTableFill of idx                 (* fill ttable with unique value *)
  | TableCopy  of idx * idx           (* copy table  range *)
  | TTableCopy of idx * idx           (* copy ttable range *)
  | TableInit  of idx * idx           (* initialize table range from segment *)
  | TTableInit of idx * idx           (* initialize ttable range from segment *)
  | ElemDrop  of idx                  (* drop passive element segment *)
  | TElemDrop of idx                  (* drop passive telement segment *)
  | Load  of loadop                   (* read memory  at address *)
  | TLoad of loadop                   (* read tmemory at address *)
  | Store  of storeop                 (* write memory  at address *)
  | TStore of storeop                 (* write tmemory at address *)
  | VecLoad  of vec_loadop            (* read memory  at address *)
  | TVecLoad of vec_loadop            (* read tmemory at address *)
  | VecStore  of vec_storeop          (* write memory  at address *)
  | TVecStore of vec_storeop          (* write tmemory at address *)
  | VecLoadLane  of vec_laneop        (* read single lane at address *)
  | TVecLoadLane of vec_laneop        (* read single lane at address *)
  | VecStoreLane  of vec_laneop       (* write single lane to address *)
  | TVecStoreLane of vec_laneop       (* write single lane to address *)
  | MemorySize                        (* size of memory *)
  | TMemorySize                       (* size of tmemory *)
  | MemoryGrow                        (* grow memory *)
  | TMemoryGrow                       (* grow tmemory *)
  | MemoryFill                        (* fill memory  range with value *)
  | TMemoryFill                       (* fill tmemory range with value *)
  | MemoryCopy                        (* copy memory  ranges *)
  | TMemoryCopy                       (* copy tmemory ranges *)
  | MemoryInit of idx                 (* initialize memory range from segment *)
  | TMemoryInit of idx                (* initialize tmemory range from segment *)
  | DataDrop  of idx                  (* drop passive data segment *)
  | TDataDrop of idx                  (* tdrop passive data segment *)
  | Const of num                      (* constant *)
  | Test of testop                    (* numeric test *)
  | Compare of relop                  (* numeric comparison *)
  | Unary of unop                     (* unary numeric operator *)
  | Binary of binop                   (* binary numeric operator *)
  | Convert of cvtop                  (* conversion *)
  | RefNull of heap_type              (* null reference *)
  | RefFunc of idx                    (* function reference *)
  | RefIsNull                         (* type test *)
  | TRefIsNull                        (* type test *)
  | RefAsNonNull                      (* type cast *)
  | TRefAsNonNull                     (* type cast *)
  | RefTest of ref_type               (* type test *)
  | TRefTest of tref_type             (* type test *)
  | RefCast of  ref_type              (* type cast *)
  | TRefCast of tref_type             (* type cast *)
  | TRefCastRead                      (* gain read  access *)
  | TRefCastWrite                     (* gain write access *)
  | RefEq                             (* reference equality *)
  | TRefEq                            (* treference equality *)
  | RefI31                            (* scalar reference *)
  | TRefTI31                          (* scalar treference *)
  | I31Get  of extension              (* read scalar *)
  | TI31Get of extension              (* read scalar *)
  | StructNew  of idx * initop        (* allocate structure  *)
  | TStructNew of idx * initop        (* allocate tstructure *)
  | StructGet  of idx * idx * extension option  (* read structure field  *)
  | TStructGet of idx * idx * extension option  (* read tstructure field *)
  | StructSet  of idx * idx           (* write structure field  *)
  | TStructSet of idx * idx           (* write tstructure field *)
  | ArrayNew  of idx * initop         (* allocate array *)
  | TArrayNew of idx * initop         (* allocate tarray *)
  | ArrayNewFixed  of idx * int32     (* allocate fixed array *)
  | TArrayNewFixed of idx * int32     (* allocate fixed tarray *)
  | ArrayNewElem  of idx * idx        (* allocate array from element segment *)
  | TArrayNewElem of idx * idx        (* allocate tarray from telement segment *)
  | ArrayNewData  of idx * idx        (* allocate array from data segment *)
  | TArrayNewData of idx * idx        (* allocate tarray from tdata segment *)
  | ArrayGet  of idx * extension option  (* read array slot *)
  | TArrayGet of idx * extension option  (* read tarray slot *)
  | ArraySet  of idx                  (* write array slot *)
  | TArraySet of idx                  (* write tarray slot *)
  | ArrayLen                          (* read array length *)
  | TArrayLen                         (* read tarray length *)
  | ArrayCopy  of idx * idx           (* copy between two arrays *)
  | TArrayCopy of idx * idx           (* copy between two tarrays *)
  | ArrayFill  of idx                 (* fill array with value *)
  | TArrayFill of idx                 (* fill tarray with value *)
  | ArrayInitData  of idx * idx       (* fill array from data segment *)
  | TArrayInitData of idx * idx       (* fill tarray from tdata segment *)
  | ArrayInitElem  of idx * idx       (* fill array from elem segment *)
  | TArrayInitElem of idx * idx       (* fill tarray from telem segment *)
  | ExternConvert  of externop        (* extern  conversion *)
  | TExternConvert of externop        (* textern conversion *)
  | VecConst of vec                   (* constant *)
  | VecTest of vec_testop             (* vector test *)
  | VecCompare of vec_relop           (* vector comparison *)
  | VecUnary of vec_unop              (* unary vector operator *)
  | VecBinary of vec_binop            (* binary vector operator *)
  | VecConvert of vec_cvtop           (* vector conversion *)
  | VecShift of vec_shiftop           (* vector shifts *)
  | VecBitmask of vec_bitmaskop       (* vector masking *)
  | VecTestBits of vec_vtestop        (* vector bit test *)
  | VecUnaryBits of vec_vunop         (* unary bit vector operator *)
  | VecBinaryBits of vec_vbinop       (* binary bit vector operator *)
  | VecTernaryBits of vec_vternop     (* ternary bit vector operator *)
  | VecSplat of vec_splatop           (* number to vector conversion *)
  | VecExtract of vec_extractop       (* extract lane from vector *)
  | VecReplace of vec_replaceop       (* replace lane in vector *)

  | TRefNull of theap_type            (* null reference *)
  | TRefTFunc of idx                  (* tfunction reference *)

(* Locals, globals & Functions *)

type const = instr list Source.phrase

type local = local' Source.phrase
and local' =
{
  ltype : val_type;
}

type global = global' Source.phrase
and global' =
{
  gtype : global_type;
  ginit : const;
}

type tglobal = tglobal' Source.phrase
and tglobal' =
{
  tgtype : tglobal_type;
  tginit : const;
}

type func = func' Source.phrase
and func' =
{
  ftype : idx;
  locals : local list;
  body : instr list;
}

type tfunc = tfunc' Source.phrase
and tfunc' =
{
  tftype : idx;
  locals : local list;
  tbody : instr list;
}


(* Tables & Memories *)

type table = table' Source.phrase
and table' =
{
  ttype : table_type;
  tinit : const;
}

type ttable = ttable' Source.phrase
and ttable' =
{
  tttype : ttable_type;
  ttinit : const;
}

type memory = memory' Source.phrase
and memory' =
{
  mtype : memory_type;
}

type tmemory = tmemory' Source.phrase
and tmemory' =
{
  tmtype : tmemory_type;
}

type segment_mode = segment_mode' Source.phrase
and segment_mode' =
  | Passive
  | Active of {index : idx; offset : const}
  | Declarative

type elem_segment = elem_segment' Source.phrase
and elem_segment' =
{
  etype : ref_type;
  einit : const list;
  emode : segment_mode;
}

type telem_segment = telem_segment' Source.phrase
and telem_segment' =
{
  tetype : tref_type;
  teinit : const list;
  temode : segment_mode;
}

type data_segment = data_segment' Source.phrase
and data_segment' =
{
  dinit : string;
  dmode : segment_mode;
}

type tdata_segment = tdata_segment' Source.phrase
and tdata_segment' =
{
  tdinit : string;
  tdmode : segment_mode;
}


(* Modules *)

type type_ = rec_type Source.phrase

type export_desc = export_desc' Source.phrase
and export_desc' =
  | FuncExport of idx
  | TableExport of idx
  | MemoryExport of idx
  | GlobalExport of idx

type export = export' Source.phrase
and export' =
{
  name : name;
  edesc : export_desc;
}

type texport_desc = texport_desc' Source.phrase
and texport_desc' =
  | TFuncExport of idx
  | TTableExport of idx
  | TMemoryExport of idx
  | TGlobalExport of idx

type texport = texport' Source.phrase
and texport' =
{
  name : name;
  tedesc : texport_desc;
}

type import_desc = import_desc' Source.phrase
and import_desc' =
  | FuncImport of idx
  | TableImport of table_type
  | MemoryImport of memory_type
  | GlobalImport of global_type

type import = import' Source.phrase
and import' =
{
  module_name : name;
  item_name : name;
  idesc : import_desc;
}

type timport_desc = timport_desc' Source.phrase
and timport_desc' =
  | TFuncImport of idx
  | TTableImport of ttable_type
  | TMemoryImport of tmemory_type
  | TGlobalImport of tglobal_type

type timport = timport' Source.phrase
and timport' =
{
  module_name : name;
  titem_name : name;
  tidesc : timport_desc;
}

type start = start' Source.phrase
and start' =
{
  sfunc : idx;
}

type tstart = tstart' Source.phrase
and tstart' =
{
  tsfunc : idx;
}

type module_ = module_' Source.phrase
and module_' =
{
  types : type_ list;
  globals : global list;
  tglobals : tglobal list;
  tables : table list;
  ttables : ttable list;
  memories : memory list;
  tmemories : tmemory list;
  funcs : func list;
  tfuncs : tfunc list;
  start  : start  option;
  tstart : tstart option;
  elems : elem_segment list;
  telems : telem_segment list;
  datas : data_segment list;
  tdatas : tdata_segment list;
  imports : import list;
  exports : export list;
  timports : timport list;
  texports : texport list;
}


(* Auxiliary functions *)

let empty_module =
{
  types = [];
  globals = [];
  tglobals = [];
  tables = [];
  ttables = [];
  memories = [];
  tmemories = [];
  funcs = [];
  tfuncs = [];
  start  = None;
  tstart = None;
  elems = [];
  telems = [];
  datas = [];
  tdatas = [];
  imports = [];
  exports = [];
  timports = [];
  texports = [];
}

open Source

let def_types_of (m : module_) : def_type list =
  let rts = List.map Source.it m.it.types in
  List.fold_left (fun dts rt ->
    let x = Lib.List32.length dts in
    dts @ List.map (subst_def_type (subst_of dts)) (roll_def_types x rt)
  ) [] rts

let import_type_of (m : module_) (im : import) : import_type =
  let {idesc; module_name; item_name} = im.it in
  let dts = def_types_of m in
  let et =
    match idesc.it with
    | FuncImport x -> ExternFuncT (Lib.List32.nth dts x.it)
    | TableImport tt -> ExternTableT tt
    | MemoryImport mt -> ExternMemoryT mt
    | GlobalImport gt -> ExternGlobalT gt
  in ImportT (subst_extern_type (subst_of dts) et, module_name, item_name)

let timport_type_of (m : module_) (im : timport) : timport_type =
  let {tidesc; module_name; titem_name} = im.it in
  let dts = def_types_of m in
  let et =
    match tidesc.it with
    | TFuncImport x -> ExternTFuncT (Lib.List32.nth dts x.it)
    | TTableImport tt -> ExternTTableT tt
    | TMemoryImport mt -> ExternTMemoryT mt
    | TGlobalImport gt -> ExternTGlobalT gt
  in TImportT (subst_textern_type (subst_of dts) et, module_name, titem_name)

let export_type_of (m : module_) (ex : export) : export_type =
  let {edesc; name} = ex.it in
  let dts = def_types_of m in
  let its = List.map (import_type_of m) m.it.imports in
  let ets = List.map extern_type_of_import_type its in
  let et =
    match edesc.it with
    | FuncExport x ->
      let dts = funcs ets @ List.map (fun f ->
        Lib.List32.nth dts f.it.ftype.it) m.it.funcs in
      ExternFuncT (Lib.List32.nth dts x.it)
    | TableExport x ->
      let tts = tables ets @ List.map (fun t -> t.it.ttype) m.it.tables in
      ExternTableT (Lib.List32.nth tts x.it)
    | MemoryExport x ->
      let mts = memories ets @ List.map (fun m -> m.it.mtype) m.it.memories in
      ExternMemoryT (Lib.List32.nth mts x.it)
    | GlobalExport x ->
      let gts = globals ets @ List.map (fun g -> g.it.gtype) m.it.globals in
      ExternGlobalT (Lib.List32.nth gts x.it)
  in ExportT (subst_extern_type (subst_of dts) et, name)

let texport_type_of (m : module_) (ex : texport) : texport_type =
  let {tedesc; name} = ex.it in
  let dts = def_types_of m in
  let its = List.map (timport_type_of m) m.it.timports in
  let ets = List.map textern_type_of_timport_type its in
  let et =
    match tedesc.it with
    | TFuncExport x ->
      let dts = tfuncs ets @ List.map (fun f ->
        Lib.List32.nth dts f.it.tftype.it) m.it.tfuncs in
      ExternTFuncT (Lib.List32.nth dts x.it)
    | TTableExport x ->
      let tts = ttables ets @ List.map (fun t -> t.it.tttype) m.it.ttables in
      ExternTTableT (Lib.List32.nth tts x.it)
    | TMemoryExport x ->
      let mts = tmemories ets @ List.map (fun m -> m.it.tmtype) m.it.tmemories in
      ExternTMemoryT (Lib.List32.nth mts x.it)
    | TGlobalExport x ->
      let gts = tglobals ets @ List.map (fun g -> g.it.tgtype) m.it.tglobals in
      ExternTGlobalT (Lib.List32.nth gts x.it)
  in TExportT (subst_textern_type (subst_of dts) et, name)

let module_type_of (m : module_) : module_type =
  let its = List.map (import_type_of m) m.it.imports in
  let ets = List.map (export_type_of m) m.it.exports in
  let tits = List.map (timport_type_of m) m.it.timports in
  let tets = List.map (texport_type_of m) m.it.texports in
  ModuleT (its, ets, tits, tets)
