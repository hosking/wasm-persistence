%{
open Source
open Types
open Ast
open Operators
open Script


(* Error handling *)

let error at msg = raise (Script.Syntax (at, msg))

let parse_error msg =
  error Source.no_region
    (if msg = "syntax error" then "unexpected token" else msg)


(* Position handling *)

let position_to_pos position =
  { file = position.Lexing.pos_fname;
    line = position.Lexing.pos_lnum;
    column = position.Lexing.pos_cnum - position.Lexing.pos_bol
  }

let positions_to_region position1 position2 =
  { left = position_to_pos position1;
    right = position_to_pos position2
  }

let at () =
  positions_to_region (Parsing.symbol_start_pos ()) (Parsing.symbol_end_pos ())
let ati i =
  positions_to_region (Parsing.rhs_start_pos i) (Parsing.rhs_end_pos i)


(* Literals *)

let num f s =
  try f s with Failure _ -> error s.at "constant out of range"

let vec f shape ss at =
  try f shape ss at with
  | Failure _ -> error at "constant out of range"
  | Invalid_argument _ -> error at "wrong number of lane literals"

let vec_lane_nan shape l at =
  let open Value in
  match shape with
  | V128.F32x4 () -> NanPat (F32 l @@ at)
  | V128.F64x2 () -> NanPat (F64 l @@ at)
  | _ -> error at "invalid vector constant"

let vec_lane_lit shape l at =
  let open Value in
  match shape with
  | V128.I8x16 () -> NumPat (I32 (I8.of_string l) @@ at)
  | V128.I16x8 () -> NumPat (I32 (I16.of_string l) @@ at)
  | V128.I32x4 () -> NumPat (I32 (I32.of_string l) @@ at)
  | V128.I64x2 () -> NumPat (I64 (I64.of_string l) @@ at)
  | V128.F32x4 () -> NumPat (F32 (F32.of_string l) @@ at)
  | V128.F64x2 () -> NumPat (F64 (F64.of_string l) @@ at)

let vec_lane_index s at =
  match int_of_string s with
  | n when 0 <= n && n < 256 -> n
  | _ | exception Failure _ -> error at "malformed lane index"

let shuffle_lit ss at =
  if not (List.length ss = 16) then
    error at "invalid lane length";
  List.map (fun s -> vec_lane_index s.it s.at) ss

let nanop f nan =
  let open Source in
  let open Value in
  match snd (f ("0" @@ no_region)) with
  | F32 _ -> F32 nan.it @@ nan.at
  | F64 _ -> F64 nan.it @@ nan.at
  | I32 _ | I64 _ -> error nan.at "NaN pattern with non-float type"

let nat s at =
  try
    let n = int_of_string s in
    if n >= 0 then n else raise (Failure "")
  with Failure _ -> error at "integer constant out of range"

let nat32 s at =
  try I32.of_string_u s with Failure _ -> error at "i32 constant out of range"

let name s at =
  try Utf8.decode s with Utf8.Utf8 -> error at "malformed UTF-8 encoding"


(* Symbolic variables *)

module VarMap = Map.Make(String)

type space = {mutable map : int32 VarMap.t; mutable count : int32}
let empty () = {map = VarMap.empty; count = 0l}

let shift category at n i =
  let i' = Int32.add i n in
  if I32.lt_u i' n then
    error at ("too many " ^ category ^ " bindings");
  i'

let bind category space n at =
  let i = space.count in
  space.count <- shift category at n i;
  i

let scoped category n space at =
  {map = VarMap.map (shift category at n) space.map; count = space.count}


type types =
  { space : space;
    mutable fields : space list;
    mutable list : type_ list;
    mutable ctx : def_type list;
  }
let empty_types () = {space = empty (); fields = []; list = []; ctx = []}

type context =
  { types : types; tables : space; memories : space;
    funcs : space; locals : space; globals : space;
    datas : space; elems : space; labels : space;
    deferred_locals : (unit -> unit) list ref;
    ttables : space; tmemories : space;
    tfuncs : space; tglobals : space;
    tdatas : space; telems : space
  }

let empty_context () =
  { types = empty_types (); tables = empty (); memories = empty ();
    funcs = empty (); locals = empty (); globals = empty ();
    datas = empty (); elems = empty (); labels = empty ();
    deferred_locals = ref [];
    ttables = empty (); tmemories = empty ();
    tfuncs = empty (); tglobals = empty ();
    tdatas = empty (); telems = empty ()
  }

let enter_block (c : context) at = {c with labels = scoped "label" 1l c.labels at}
let enter_let (c : context) at = {c with locals  = empty (); deferred_locals  = ref []}
let enter_func (c : context) at = {(enter_let c at) with labels = empty ()}

let enter_tlet (c : context) at = {c with locals  = empty (); deferred_locals  = ref []}
let enter_tfunc (c : context) at = {(enter_tlet c at) with labels = empty ()}

let defer_locals (c : context) f =
  c.deferred_locals := (fun () -> ignore (f ())) :: !(c.deferred_locals)

let force_locals (c : context) =
  List.fold_right Stdlib.(@@) !(c.deferred_locals) ();
  c.deferred_locals := []


let lookup category space x =
  try VarMap.find x.it space.map
  with Not_found -> error x.at ("unknown " ^ category ^ " " ^ x.it)

let type_ (c : context) x = lookup "type" c.types.space x
let func (c : context) x = lookup "function" c.funcs x
let local (c : context) x = lookup "local" c.locals x
let global  (c : context) x = lookup "global"  c.globals  x
let table (c : context) x = lookup "table" c.tables x
let memory (c : context) x = lookup "memory" c.memories x
let data (c : context) x = lookup "data segment" c.datas x
let elem (c : context) x = lookup "elem segment" c.elems x
let tfunc (c : context) x = lookup "tfunction" c.tfuncs x
let tglobal (c : context) x = lookup "tglobal" c.tglobals x
let ttable (c : context) x = lookup "ttable" c.ttables x
let tmemory (c : context) x = lookup "tmemory" c.tmemories x
let tdata (c : context) x = lookup "tdata segment" c.tdatas x
let telem (c : context) x = lookup "telem segment" c.telems x
let label (c : context) x = lookup "label " c.labels x
let field x (c : context) y =
  lookup "field " (Lib.List32.nth c.types.fields x) y

let func_type (c : context) x =
  match expand_def_type (Lib.List32.nth c.types.ctx x.it) with
  | ST (DefFuncT ft) -> ft
  | _ -> error x.at ("non-function type " ^ Int32.to_string x.it)
  | exception Failure _ -> error x.at ("unknown type " ^ Int32.to_string x.it)

let tfunc_type (c : context) x =
  match expand_def_type (Lib.List32.nth c.types.ctx x.it) with
  | TST (DefTFuncT ft) -> ft
  | _ -> error x.at ("non-function type " ^ Int32.to_string x.it)
  | exception Failure _ -> error x.at ("unknown type " ^ Int32.to_string x.it)


let bind_abs category space x =
  if VarMap.mem x.it space.map then
    error x.at ("duplicate " ^ category ^ " " ^ x.it);
  let i = bind category space 1l x.at in
  space.map <- VarMap.add x.it i space.map;
  i

let bind_rel category space x =
  ignore (bind category space 1l x.at);
  space.map <- VarMap.add x.it 0l space.map;
  0l

let new_fields (c : context) =
  c.types.fields <- c.types.fields @ [empty ()]

let bind_type (c : context) x = new_fields c; bind_abs "type" c.types.space x
let bind_func (c : context) x = bind_abs "function" c.funcs x
let bind_local (c : context) x = force_locals c; bind_abs "local" c.locals x
let bind_global (c : context) x = bind_abs "global" c.globals x
let bind_table (c : context) x = bind_abs "table" c.tables x
let bind_memory (c : context) x = bind_abs "memory" c.memories x
let bind_elem (c : context) x = bind_abs "elem segment" c.elems x
let bind_data (c : context) x = bind_abs "data segment" c.datas x
let bind_tfunc (c : context) x = bind_abs "tfunction" c.tfuncs x
let bind_tglobal (c : context) x = bind_abs "tglobal" c.tglobals x
let bind_ttable (c : context) x = bind_abs "ttable" c.ttables x
let bind_tmemory (c : context) x = bind_abs "tmemory" c.tmemories x
let bind_telem (c : context) x = bind_abs "telem segment" c.telems x
let bind_tdata (c : context) x = bind_abs "tdata segment" c.tdatas x
let bind_label (c : context) x = bind_rel "label" c.labels x
let bind_field (c : context) x y =
  bind_abs "field" (Lib.List32.nth c.types.fields x) y

let define_type (c : context) (ty : type_) =
  c.types.list <- c.types.list @ [ty]

let define_def_type (c : context) (dt : def_type) =
  assert (c.types.space.count > Lib.List32.length c.types.ctx);
  c.types.ctx <- c.types.ctx @ [dt]

let anon_type (c : context) at = new_fields c; bind "type" c.types.space 1l at
let anon_func (c : context) at = bind "function" c.funcs 1l at
let anon_locals (c : context) n at =
  defer_locals c (fun () -> bind "local" c.locals n at)
let anon_global (c : context) at = bind "global" c.globals 1l at
let anon_table (c : context) at = bind "table" c.tables 1l at
let anon_memory (c : context) at = bind "memory" c.memories 1l at
let anon_elem (c : context) at = bind "elem segment" c.elems 1l at
let anon_data (c : context) at = bind "data segment" c.datas 1l at
let anon_tfunc (c : context) at = bind "tfunction" c.tfuncs 1l at
let anon_tglobal (c : context) at = bind "tglobal" c.tglobals 1l at
let anon_ttable (c : context) at = bind "ttable" c.ttables 1l at
let anon_tmemory (c : context) at = bind "tmemory" c.tmemories 1l at
let anon_telem (c : context) at = bind "telem segment" c.telems 1l at
let anon_tdata (c : context) at = bind "tdata segment" c.tdatas 1l at
let anon_label (c : context) at = bind "label" c.labels 1l at
let anon_fields (c : context) x n at =
  bind "field" (Lib.List32.nth c.types.fields x) n at


let inline_func_type (c : context) ft at =
  let st = SubT (Final, [], ST (DefFuncT ft)) in
  match
    Lib.List.index_where (function
      | DefT (RecT [st'], 0l) -> st = st'
      | _ -> false
      ) c.types.ctx
  with
  | Some i -> Int32.of_int i @@ at
  | None ->
    let i = anon_type c at in
    define_type c (RecT [st] @@ at);
    define_def_type c (DefT (RecT [st], 0l));
    i @@ at

let inline_func_type_explicit (c : context) x ft at =
  if ft = FuncT ([], []) then
    (* Deferring ensures that type lookup is only triggered when
       symbolic identifiers are used, and not for desugared functions *)
    defer_locals c (fun () ->
      let FuncT (ts1, _ts2) = func_type c x in
      bind "local" c.locals (Lib.List32.length ts1) at
    )
  else if ft <> func_type c x then
    error at "inline function type does not match explicit type";
  x

let inline_tfunc_type (c : context) ft at =
  let st = SubT (Final, [], TST (DefTFuncT ft)) in
  match
    Lib.List.index_where (function
      | DefT (RecT [st'], 0l) -> st = st'
      | _ -> false
      ) c.types.ctx
  with
  | Some i -> Int32.of_int i @@ at
  | None ->
    let i = anon_type c at in
    define_type c (RecT [st] @@ at);
    define_def_type c (DefT (RecT [st], 0l));
    i @@ at

let inline_tfunc_type_explicit (c : context) x ft at =
  if ft = TFuncT ([], []) then
    (* Deferring ensures that type lookup is only triggered when
       symbolic identifiers are used, and not for desugared functions *)
    defer_locals c (fun () ->
      let TFuncT (ts1, _ts2) = tfunc_type c x in
      bind "local" c.locals (Lib.List32.length ts1) at
    )
  else if ft <> tfunc_type c x then
    error at "inline tfunction type does not match explicit type";
  x

%}

%token LPAR RPAR
%token<string> NAT INT FLOAT STRING VAR
%token<Types.num_type> NUM_TYPE
%token<Types.vec_type> VEC_TYPE
%token<Pack.pack_size> PACK_TYPE
%token<V128.shape> VEC_SHAPE
%token ANYREF NULLREF EQREF I31REF STRUCTREF ARRAYREF
%token FUNCREF NULLFUNCREF EXTERNREF NULLEXTERNREF
%token ANY NONE EQ I31 REF NOFUNC EXTERN NOEXTERN NULL
%token MUT FIELD STRUCT ARRAY SUB FINAL REC
%token TANYREF TNULLREF TEQREF TI31REF TSTRUCTREF TARRAYREF
%token TFUNCREF TNULLFUNCREF TEXTERNTREF TNULLEXTERNTREF
%token TANY TNONE TEQ TI31 TREF TNOFUNC TEXTERN TNOEXTERN TNULL
%token TSTRUCT TARRAY
%token READ WRITE
%token UNREACHABLE NOP DROP SELECT
%token BLOCK END IF THEN ELSE LOOP
%token BR BR_IF BR_TABLE
%token<Ast.idx -> Ast.instr'> BR_ON_NULL BR_ON_TNULL
%token<Ast.idx -> Types.ref_type -> Types.ref_type -> Ast.instr'> BR_ON_CAST
%token<Ast.idx -> Types.tref_type -> Types.tref_type -> Ast.instr'> BR_ON_TCAST
%token CALL TCALL CALL_REF TCALL_REF CALL_INDIRECT TCALL_INDIRECT
%token RETURN RETURN_CALL RETURN_TCALL RETURN_CALL_REF RETURN_TCALL_REF
%token RETURN_CALL_INDIRECT RETURN_TCALL_INDIRECT
%token TFAIL TTRY TBLOCK
%token LOCAL_GET LOCAL_SET LOCAL_TEE GLOBAL_GET TGLOBAL_GET GLOBAL_SET TGLOBAL_SET
%token TABLE_GET TTABLE_GET TABLE_SET TTABLE_SET
%token TABLE_SIZE TTABLE_SIZE TABLE_GROW TTABLE_GROW TABLE_FILL TTABLE_FILL
%token TABLE_COPY TTABLE_COPY TABLE_INIT TTABLE_INIT ELEM_DROP TELEM_DROP
%token MEMORY_SIZE TMEMORY_SIZE MEMORY_GROW TMEMORY_GROW MEMORY_FILL TMEMORY_FILL
%token MEMORY_COPY TMEMORY_COPY MEMORY_INIT TMEMORY_INIT DATA_DROP TDATA_DROP
%token<int option -> Memory_types.offset -> Ast.instr'> LOAD TLOAD STORE TSTORE
%token<string> OFFSET_EQ_NAT ALIGN_EQ_NAT
%token<string Source.phrase -> Ast.instr' * Value.num> CONST
%token<Ast.instr'> UNARY BINARY TEST COMPARE CONVERT
%token REF_NULL TREF_NULL REF_FUNC TREF_TFUNC REF_I31 TREF_TI31
%token REF_STRUCT TREF_TSTRUCT REF_ARRAY TREF_TARRAY REF_EXTERN TREF_TEXTERN REF_HOST TREF_HOST
%token REF_EQ TREF_EQ TREF_TEQ REF_IS_NULL TREF_IS_NULL REF_AS_NON_NULL TREF_AS_NON_NULL
%token REF_TEST TREF_TEST REF_CAST TREF_CAST
%token TREF_CAST_READ TREF_CAST_WRITE
%token<Ast.instr'> I31_GET TI31_GET
%token<Ast.idx -> Ast.instr'> STRUCT_NEW TSTRUCT_NEW ARRAY_NEW TARRAY_NEW ARRAY_GET TARRAY_GET
%token STRUCT_SET TSTRUCT_SET
%token<Ast.idx -> Ast.idx -> Ast.instr'> STRUCT_GET TSTRUCT_GET
%token ARRAY_NEW TARRAY_NEW ARRAY_NEW_FIXED TARRAY_NEW_FIXED
%token ARRAY_NEW_ELEM TARRAY_NEW_ELEM ARRAY_NEW_DATA TARRAY_NEW_DATA
%token ARRAY_SET TARRAY_SET ARRAY_LEN TARRAY_LEN
%token ARRAY_COPY TARRAY_COPY ARRAY_FILL TARRAY_FILL
%token ARRAY_INIT_DATA TARRAY_INIT_DATA ARRAY_INIT_ELEM TARRAY_INIT_ELEM
%token<Ast.instr'> EXTERN_CONVERT TEXTERN_CONVERT
%token<int option -> Memory_types.offset -> Ast.instr'> VEC_LOAD TVEC_LOAD VEC_STORE TVEC_STORE
%token<int option -> Memory_types.offset -> int -> Ast.instr'> VEC_LOAD_LANE TVEC_LOAD_LANE VEC_STORE_LANE TVEC_STORE_LANE
%token<V128.shape -> string Source.phrase list -> Source.region -> Ast.instr' * Value.vec> VEC_CONST
%token<Ast.instr'> VEC_UNARY VEC_BINARY VEC_TERNARY VEC_TEST
%token<Ast.instr'> VEC_SHIFT VEC_BITMASK VEC_SPLAT
%token VEC_SHUFFLE
%token<int -> Ast.instr'> VEC_EXTRACT VEC_REPLACE
%token FUNC TFUNC START TSTART TYPE PARAM RESULT LOCAL GLOBAL TGLOBAL
%token TABLE TTABLE ELEM TELEM MEMORY TMEMORY DATA TDATA DECLARE OFFSET ITEM TITEM IMPORT TIMPORT EXPORT TEXPORT
%token MODULE BIN QUOTE
%token SCRIPT REGISTER TREGISTER INVOKE TINVOKE GET TGET
%token ASSERT_MALFORMED ASSERT_INVALID ASSERT_UNLINKABLE
%token ASSERT_RETURN ASSERT_TRAP ASSERT_EXHAUSTION
%token<Script.nan> NAN
%token INPUT OUTPUT
%token EOF

%start script script1 module1
%type<Script.script> script
%type<Script.script> script1
%type<Script.var option * Script.definition> module1

%%

/* Auxiliaries */

name :
  | STRING { name $1 (at ()) }

string_list :
  | /* empty */ { "" }
  | string_list STRING { $1 ^ $2 }


/* Types */

null_opt :
  | /* empty */ { NoNull }
  | NULL { Null }

perm_opt :
  | /* empty */ { TPermNone }
  | NONE  { TPermNone  }
  | READ  { TPermRead  }
  | WRITE { TPermWrite }

heap_type :
  | ANY { fun c -> AnyHT }
  | NONE { fun c -> NoneHT }
  | EQ { fun c -> EqHT }
  | I31 { fun c -> I31HT }
  | STRUCT { fun c -> StructHT }
  | ARRAY { fun c -> ArrayHT }
  | FUNC { fun c -> FuncHT }
  | NOFUNC { fun c -> NoFuncHT }
  | EXTERN { fun c -> ExternHT }
  | NOEXTERN { fun c -> NoExternHT }
  | var { fun c -> IHT (VarHT (StatX ($1 c type_).it)) }
/* EBM: Above is not quite right yet ... */

theap_type :
  | TANY { fun c -> TAnyHT }
  | TNONE { fun c -> TNoneHT }
  | TEQ { fun c -> TEqHT }
  | TI31 { fun c -> TI31HT }
  | TSTRUCT { fun c -> TStructHT }
  | TARRAY { fun c -> TArrayHT }
  | TFUNC { fun c -> TFuncHT }
  | TNOFUNC { fun c -> TNoFuncHT }
  | TEXTERN { fun c -> TExternHT }
  | TNOEXTERN { fun c -> TNoExternHT }
  | var { fun c -> TIHT (VarHT (StatX ($1 c type_).it)) }
/* EBM: Above is not quite right yet ... */

ref_type :
  | LPAR REF null_opt heap_type RPAR { fun c -> ($3, $4 c) }
  | ANYREF { fun c -> (Null, AnyHT) }  /* Sugar */
  | NULLREF { fun c -> (Null, NoneHT) }  /* Sugar */
  | EQREF { fun c -> (Null, EqHT) }  /* Sugar */
  | I31REF { fun c -> (Null, I31HT) }  /* Sugar */
  | STRUCTREF { fun c -> (Null, StructHT) }  /* Sugar */
  | ARRAYREF { fun c -> (Null, ArrayHT) }  /* Sugar */
  | FUNCREF { fun c -> (Null, FuncHT) }  /* Sugar */
  | NULLFUNCREF { fun c -> (Null, NoFuncHT) }  /* Sugar */
  | EXTERNREF { fun c -> (Null, ExternHT) }  /* Sugar */
  | NULLEXTERNREF { fun c -> (Null, NoExternHT) }  /* Sugar */

tref_type :
  | LPAR TREF null_opt perm_opt theap_type RPAR { fun c -> ($3, $4, $5 c) }
  | TANYREF { fun c -> (Null, TPermNone, TAnyHT) }  /* Sugar */
  | TNULLREF { fun c -> (Null, TPermNone, TNoneHT) }  /* Sugar */
  | TEQREF { fun c -> (Null, TPermNone, TEqHT) }  /* Sugar */
  | TI31REF { fun c -> (Null, TPermNone, TI31HT) }  /* Sugar */
  | TSTRUCTREF { fun c -> (Null, TPermNone, TStructHT) }  /* Sugar */
  | TARRAYREF { fun c -> (Null, TPermNone, TArrayHT) }  /* Sugar */
  | TFUNCREF { fun c -> (Null, TPermNone, TFuncHT) }  /* Sugar */
  | TNULLFUNCREF { fun c -> (Null, TPermNone, TNoFuncHT) }  /* Sugar */
  | TEXTERNTREF { fun c -> (Null, TPermNone, TExternHT) }  /* Sugar */
  | TNULLEXTERNTREF { fun c -> (Null, TPermNone, TNoExternHT) }  /* Sugar */

val_type :
  | NUM_TYPE { fun c -> NumT $1 }
  | VEC_TYPE { fun c -> VecT $1 }
  | ref_type  { fun c -> RefT  ($1 c) }
  | tref_type { fun c -> TRefT ($1 c) }

val_type_list :
  | /* empty */ { 0l, fun c -> [] }
  | val_type val_type_list { I32.add (fst $2) 1l, fun c -> $1 c :: snd $2 c }

global_type :
  | val_type { fun c -> GlobalT (Cons, $1 c, BaseGlobal) }
  | LPAR MUT val_type RPAR { fun c -> GlobalT (Var, $3 c, BaseGlobal) }

tglobal_type :
  | val_type { fun c -> GlobalT (Cons, $1 c, TxnGlobal) }
  | LPAR MUT val_type RPAR { fun c -> GlobalT (Var, $3 c, TxnGlobal) }

storage_type :
  | val_type { fun c -> ValStorageT ($1 c) }
  | PACK_TYPE { fun c -> PackStorageT $1 }

field_type :
  | storage_type { fun c -> FieldT (Cons, $1 c) }
  | LPAR MUT storage_type RPAR { fun c -> FieldT (Var, $3 c) }

field_type_list :
  | /* empty */ { fun c -> [] }
  | field_type field_type_list { fun c -> $1 c :: $2 c }

struct_field_list :
  | /* empty */ { fun c x -> [] }
  | LPAR FIELD field_type_list RPAR struct_field_list
    { let at3 = ati 3 in
      fun c x -> let fts = $3 c in
      ignore (anon_fields c x (Lib.List32.length fts) at3); fts @ $5 c x }
  | LPAR FIELD bind_var field_type RPAR struct_field_list
    { fun c x -> ignore (bind_field c x $3); $4 c :: $6 c x }

struct_type :
  | struct_field_list { fun c x -> StructT ($1 c x) }

tstruct_type :
  | struct_field_list { fun c x -> TStructT ($1 c x) }

array_type :
  | field_type { fun c -> ArrayT ($1 c) }

tarray_type :
  | field_type { fun c -> TArrayT ($1 c) }

func_type :
  | func_type_result
    { fun c -> FuncT ([], $1 c) }
  | LPAR PARAM val_type_list RPAR func_type
    { fun c -> let FuncT (ts1, ts2) = $5 c in
      FuncT (snd $3 c @ ts1, ts2) }
  | LPAR PARAM bind_var val_type RPAR func_type  /* Sugar */
    { fun c -> let FuncT (ts1, ts2) = $6 c in
      FuncT ($4 c :: ts1, ts2) }

tfunc_type :
  | func_type_result
    { fun c -> TFuncT ([], $1 c) }
  | LPAR PARAM val_type_list RPAR tfunc_type
    { fun c -> let TFuncT (ts1, ts2) = $5 c in
      TFuncT (snd $3 c @ ts1, ts2) }
  | LPAR PARAM bind_var val_type RPAR tfunc_type  /* Sugar */
    { fun c -> let TFuncT (ts1, ts2) = $6 c in
      TFuncT ($4 c :: ts1, ts2) }

func_type_result :
  | /* empty */
    { fun c -> [] }
  | LPAR RESULT val_type_list RPAR func_type_result
    { fun c -> snd $3 c @ $5 c }

str_type :
  | LPAR STRUCT struct_type RPAR { fun c x -> DefStructT ($3 c x) }
  | LPAR ARRAY array_type RPAR { fun c x -> DefArrayT ($3 c) }
  | LPAR FUNC func_type RPAR { fun c x -> DefFuncT ($3 c) }

tstr_type :
  | LPAR TSTRUCT tstruct_type RPAR { fun c x -> DefTStructT ($3 c x) }
  | LPAR TARRAY tarray_type RPAR { fun c x -> DefTArrayT ($3 c) }
  | LPAR TFUNC tfunc_type RPAR { fun c x -> DefTFuncT ($3 c) }

sub_type :
  | str_type  { fun c x -> SubT (Final, [], ST  ($1 c x)) }
  | tstr_type { fun c x -> SubT (Final, [], TST ($1 c x)) }
  | LPAR SUB var_list str_type RPAR
    { fun c x -> SubT (NoFinal,
        List.map (fun y -> XHT (VarHT (StatX y.it))) ($3 c type_), ST ($4 c x)) }
  | LPAR SUB FINAL var_list str_type RPAR
    { fun c x -> SubT (Final,
        List.map (fun y -> XHT (VarHT (StatX y.it))) ($4 c type_), ST ($5 c x)) }
  | LPAR SUB var_list tstr_type RPAR
    { fun c x -> SubT (NoFinal,
        List.map (fun y -> THT (TIHT (VarHT (StatX y.it)))) ($3 c type_), TST ($4 c x)) }
  | LPAR SUB FINAL var_list tstr_type RPAR
    { fun c x -> SubT (Final,
        List.map (fun y -> THT (TIHT (VarHT (StatX y.it)))) ($4 c type_), TST ($5 c x)) }

table_type :
  | limits ref_type { fun c -> TableT ($1, $2 c) }

ttable_type :
  | limits tref_type { fun c -> TTableT ($1, $2 c) }

memory_type :
  | limits { fun c -> MemoryT $1 }

tmemory_type :
  | limits { fun c -> TMemoryT $1 }

limits :
  | NAT { {min = nat32 $1 (ati 1); max = None} }
  | NAT NAT { {min = nat32 $1 (ati 1); max = Some (nat32 $2 (ati 2))} }

type_use :
  | LPAR TYPE var RPAR { fun c -> $3 c type_ }


/* Immediates */

nat32 :
  | NAT { nat32 $1 (at ()) }

num :
  | NAT { $1 @@ at () }
  | INT { $1 @@ at () }
  | FLOAT { $1 @@ at () }

num_list:
  | /* empty */ { [] }
  | num num_list { $1 :: $2 }

var :
  | NAT { let at = at () in fun c lookup -> nat32 $1 at @@ at }
  | VAR { let at = at () in fun c lookup -> lookup c ($1 @@ at) @@ at }

var_list :
  | /* empty */ { fun c lookup -> [] }
  | var var_list { fun c lookup -> $1 c lookup :: $2 c lookup }

bind_var_opt :
  | /* empty */ { let at = at () in fun c anon bind -> anon c at }
  | bind_var { fun c anon bind -> bind c $1 }  /* Sugar */

bind_var :
  | VAR { $1 @@ at () }

labeling_opt :
  | /* empty */
    { let at = at () in
      fun c xs ->
      List.iter (fun x -> error x.at "mismatching label") xs;
      let c' = enter_block c at in ignore (anon_label c' at); c' }
  | bind_var
    { let at = at () in
      fun c xs ->
      List.iter
        (fun x -> if x.it <> $1.it then error x.at "mismatching label") xs;
      let c' = enter_block c at in ignore (bind_label c' $1); c' }

labeling_end_opt :
  | /* empty */ { [] }
  | bind_var { [$1] }

offset_opt :
  | /* empty */ { 0l }
  | OFFSET_EQ_NAT { nat32 $1 (at ()) }

align_opt :
  | /* empty */ { None }
  | ALIGN_EQ_NAT
    { let n = nat $1 (at ()) in
      if not (Lib.Int.is_power_of_two n) then
        error (at ()) "alignment must be a power of two";
      Some (Lib.Int.log2 n) }


/* Instructions & Expressions */

instr_list :
  | /* empty */ { fun c -> [] }
  | instr1 instr_list { fun c -> $1 c @ $2 c }
  | select_instr_instr_list { $1 }
  | call_instr_instr_list  { $1 }
  | tcall_instr_instr_list { $1 }

instr1 :
  | plain_instr { let at = at () in fun c -> [$1 c @@ at] }
  | block_instr { let at = at () in fun c -> [$1 c @@ at] }
  | expr { $1 }  /* Sugar */

plain_instr :
  | UNREACHABLE { fun c -> unreachable }
  | NOP { fun c -> nop }
  | DROP { fun c -> drop }
  | BR var { fun c -> br ($2 c label) }
  | BR_IF var { fun c -> br_if ($2 c label) }
  | BR_TABLE var var_list
    { fun c -> let xs, x = Lib.List.split_last ($2 c label :: $3 c label) in
      br_table xs x }
  | BR_ON_NULL  var { fun c -> $1 ($2 c label) }
  | BR_ON_TNULL var { fun c -> $1 ($2 c label) }
  | BR_ON_CAST  var ref_type  ref_type  { fun c -> $1 ($2 c label) ($3 c) ($4 c) }
  | BR_ON_TCAST var tref_type tref_type { fun c -> $1 ($2 c label) ($3 c) ($4 c) }
  | RETURN { fun c -> return }
  | CALL  var { fun c -> call  ($2 c func ) }
  | TCALL var { fun c -> tcall ($2 c tfunc) }
  | CALL_REF  var { fun c -> call_ref  ($2 c type_) }
  | TCALL_REF var { fun c -> tcall_ref ($2 c type_) }
  | RETURN_CALL  var { fun c -> return_call  ($2 c func ) }
  | RETURN_TCALL var { fun c -> return_tcall ($2 c tfunc) }
  | RETURN_CALL_REF  var { fun c -> return_call_ref  ($2 c type_) }
  | RETURN_TCALL_REF var { fun c -> return_tcall_ref ($2 c type_) }
  | TFAIL { fun c -> tfail }
  | LOCAL_GET var { fun c -> local_get ($2 c local) }
  | LOCAL_SET var { fun c -> local_set ($2 c local) }
  | LOCAL_TEE var { fun c -> local_tee ($2 c local) }
  | GLOBAL_GET  var { fun c -> global_get  ($2 c global ) }
  | TGLOBAL_GET var { fun c -> tglobal_get ($2 c tglobal) }
  | GLOBAL_SET  var { fun c -> global_set  ($2 c global ) }
  | TGLOBAL_SET var { fun c -> tglobal_set ($2 c tglobal) }
  | TABLE_GET  var { fun c -> table_get  ($2 c table ) }
  | TTABLE_GET var { fun c -> ttable_get ($2 c ttable) }
  | TABLE_SET  var { fun c -> table_set  ($2 c table ) }
  | TTABLE_SET var { fun c -> ttable_set ($2 c ttable) }
  | TABLE_SIZE  var { fun c -> table_size  ($2 c table ) }
  | TTABLE_SIZE var { fun c -> ttable_size ($2 c ttable) }
  | TABLE_GROW  var { fun c -> table_grow  ($2 c table ) }
  | TTABLE_GROW var { fun c -> ttable_grow ($2 c ttable) }
  | TABLE_FILL  var { fun c -> table_fill  ($2 c table ) }
  | TTABLE_FILL var { fun c -> ttable_fill ($2 c ttable) }
  | TABLE_COPY  var var { fun c -> table_copy  ($2 c table ) ($3 c table ) }
  | TTABLE_COPY var var { fun c -> ttable_copy ($2 c ttable) ($3 c ttable) }
  | TABLE_INIT  var var { fun c -> table_init  ($2 c table ) ($3 c elem ) }
  | TTABLE_INIT var var { fun c -> ttable_init ($2 c ttable) ($3 c telem) }
  | TABLE_GET  { let at = at () in fun c -> table_get  (0l @@ at) }  /* Sugar */
  | TTABLE_GET { let at = at () in fun c -> ttable_get (0l @@ at) }  /* Sugar */
  | TABLE_SET  { let at = at () in fun c -> table_set  (0l @@ at) }  /* Sugar */
  | TTABLE_SET { let at = at () in fun c -> ttable_set (0l @@ at) }  /* Sugar */
  | TABLE_SIZE  { let at = at () in fun c -> table_size  (0l @@ at) }  /* Sugar */
  | TTABLE_SIZE { let at = at () in fun c -> ttable_size (0l @@ at) }  /* Sugar */
  | TABLE_GROW  { let at = at () in fun c -> table_grow  (0l @@ at) }  /* Sugar */
  | TTABLE_GROW { let at = at () in fun c -> ttable_grow (0l @@ at) }  /* Sugar */
  | TABLE_FILL  { let at = at () in fun c -> table_fill  (0l @@ at) }  /* Sugar */
  | TTABLE_FILL { let at = at () in fun c -> ttable_fill (0l @@ at) }  /* Sugar */
  | TABLE_COPY  /* Sugar */
    { let at = at () in fun c -> table_copy (0l @@ at) (0l @@ at) }
  | TTABLE_COPY  /* Sugar */
    { let at = at () in fun c -> ttable_copy (0l @@ at) (0l @@ at) }
  | TABLE_INIT var  /* Sugar */
    { let at = at () in fun c -> table_init (0l @@ at) ($2 c elem) }
  | TTABLE_INIT var  /* Sugar */
    { let at = at () in fun c -> ttable_init (0l @@ at) ($2 c telem) }
  | ELEM_DROP  var { fun c -> elem_drop  ($2 c elem ) }
  | TELEM_DROP var { fun c -> telem_drop ($2 c telem) }
  | LOAD  offset_opt align_opt { fun c -> $1 $3 $2 }
  | TLOAD offset_opt align_opt { fun c -> $1 $3 $2 }
  | STORE  offset_opt align_opt { fun c -> $1 $3 $2 }
  | TSTORE offset_opt align_opt { fun c -> $1 $3 $2 }
  | VEC_LOAD  offset_opt align_opt { fun c -> $1 $3 $2 }
  | TVEC_LOAD offset_opt align_opt { fun c -> $1 $3 $2 }
  | VEC_STORE  offset_opt align_opt { fun c -> $1 $3 $2 }
  | TVEC_STORE offset_opt align_opt { fun c -> $1 $3 $2 }
  | VEC_LOAD_LANE offset_opt align_opt NAT
    { let at = at () in fun c -> $1 $3 $2 (vec_lane_index $4 at) }
  | TVEC_LOAD_LANE offset_opt align_opt NAT
    { let at = at () in fun c -> $1 $3 $2 (vec_lane_index $4 at) }
  | VEC_STORE_LANE offset_opt align_opt NAT
    { let at = at () in fun c -> $1 $3 $2 (vec_lane_index $4 at) }
  | TVEC_STORE_LANE offset_opt align_opt NAT
    { let at = at () in fun c -> $1 $3 $2 (vec_lane_index $4 at) }
  | MEMORY_SIZE  { fun c -> memory_size  }
  | TMEMORY_SIZE { fun c -> tmemory_size }
  | MEMORY_GROW  { fun c -> memory_grow  }
  | TMEMORY_GROW { fun c -> tmemory_grow }
  | MEMORY_FILL  { fun c -> memory_fill  }
  | TMEMORY_FILL { fun c -> tmemory_fill }
  | MEMORY_COPY  { fun c -> memory_copy  }
  | TMEMORY_COPY { fun c -> tmemory_copy }
  | MEMORY_INIT  var { fun c -> memory_init  ($2 c data ) }
  | TMEMORY_INIT var { fun c -> tmemory_init ($2 c tdata) }
  | DATA_DROP  var { fun c -> data_drop  ($2 c data ) }
  | TDATA_DROP var { fun c -> tdata_drop ($2 c tdata) }
  | REF_NULL  heap_type  { fun c -> ref_null  ($2 c) }
  | TREF_NULL theap_type { fun c -> tref_null ($2 c) }
  | REF_FUNC   var { fun c -> ref_func   ($2 c func ) }
  | TREF_TFUNC var { fun c -> tref_tfunc ($2 c tfunc) }
  | REF_IS_NULL  { fun c -> ref_is_null  }
  | TREF_IS_NULL { fun c -> tref_is_null }
  | REF_AS_NON_NULL  { fun c -> ref_as_non_null  }
  | TREF_AS_NON_NULL { fun c -> tref_as_non_null }
  | REF_TEST  ref_type  { fun c -> ref_test  ($2 c) }
  | TREF_TEST tref_type { fun c -> tref_test ($2 c) }
  | REF_CAST  ref_type  { fun c -> ref_cast  ($2 c) }
  | TREF_CAST tref_type { fun c -> tref_cast ($2 c) }
  | TREF_CAST_READ  { fun c -> tref_cast_read  }
  | TREF_CAST_WRITE { fun c -> tref_cast_write }
  | REF_EQ  { fun c -> ref_eq  }
  | TREF_EQ { fun c -> tref_eq }
  | REF_I31   { fun c -> ref_i31   }
  | TREF_TI31 { fun c -> tref_ti31 }
  | I31_GET  { fun c -> $1 }
  | TI31_GET { fun c -> $1 }
  | STRUCT_NEW  var { fun c -> $1 ($2 c type_) }
  | TSTRUCT_NEW var { fun c -> $1 ($2 c type_) }
  | STRUCT_GET  var var { fun c -> let x = $2 c type_ in $1 x ($3 c (field x.it)) }
  | TSTRUCT_GET var var { fun c -> let x = $2 c type_ in $1 x ($3 c (field x.it)) }
  | STRUCT_SET  var var { fun c -> let x = $2 c type_ in struct_set  x ($3 c (field x.it)) }
  | TSTRUCT_SET var var { fun c -> let x = $2 c type_ in tstruct_set x ($3 c (field x.it)) }
  | ARRAY_NEW  var { fun c -> $1 ($2 c type_) }
  | TARRAY_NEW var { fun c -> $1 ($2 c type_) }
  | ARRAY_NEW_FIXED  var nat32 { fun c -> array_new_fixed  ($2 c type_) $3 }
  | TARRAY_NEW_FIXED var nat32 { fun c -> tarray_new_fixed ($2 c type_) $3 }
  | ARRAY_NEW_ELEM  var var { fun c -> array_new_elem  ($2 c type_) ($3 c elem ) }
  | TARRAY_NEW_ELEM var var { fun c -> tarray_new_elem ($2 c type_) ($3 c telem) }
  | ARRAY_NEW_DATA  var var { fun c -> array_new_data  ($2 c type_) ($3 c data ) }
  | TARRAY_NEW_DATA var var { fun c -> tarray_new_data ($2 c type_) ($3 c tdata) }
  | ARRAY_GET  var { fun c -> $1 ($2 c type_) }
  | TARRAY_GET var { fun c -> $1 ($2 c type_) }
  | ARRAY_SET  var { fun c -> array_set  ($2 c type_) }
  | TARRAY_SET var { fun c -> tarray_set ($2 c type_) }
  | ARRAY_LEN  { fun c -> array_len  }
  | TARRAY_LEN { fun c -> tarray_len }
  | ARRAY_COPY  var var { fun c -> array_copy  ($2 c type_) ($3 c type_) }
  | TARRAY_COPY var var { fun c -> tarray_copy ($2 c type_) ($3 c type_) }
  | ARRAY_FILL  var { fun c -> array_fill  ($2 c type_) }
  | TARRAY_FILL var { fun c -> tarray_fill ($2 c type_) }
  | ARRAY_INIT_DATA  var var { fun c -> array_init_data  ($2 c type_) ($3 c data ) }
  | TARRAY_INIT_DATA var var { fun c -> tarray_init_data ($2 c type_) ($3 c tdata) }
  | ARRAY_INIT_ELEM  var var { fun c -> array_init_elem  ($2 c type_) ($3 c elem ) }
  | TARRAY_INIT_ELEM var var { fun c -> tarray_init_elem ($2 c type_) ($3 c telem) }
  | EXTERN_CONVERT  { fun c -> $1 }
  | TEXTERN_CONVERT { fun c -> $1 }
  | CONST num { fun c -> fst (num $1 $2) }
  | TEST { fun c -> $1 }
  | COMPARE { fun c -> $1 }
  | UNARY { fun c -> $1 }
  | BINARY { fun c -> $1 }
  | CONVERT { fun c -> $1 }
  | VEC_CONST VEC_SHAPE num_list { let at = at () in fun c -> fst (vec $1 $2 $3 at) }
  | VEC_UNARY { fun c -> $1 }
  | VEC_BINARY { fun c -> $1 }
  | VEC_TERNARY { fun c -> $1 }
  | VEC_TEST { fun c -> $1 }
  | VEC_SHIFT { fun c -> $1 }
  | VEC_BITMASK { fun c -> $1 }
  | VEC_SHUFFLE num_list { let at = at () in fun c -> i8x16_shuffle (shuffle_lit $2 at) }
  | VEC_SPLAT { fun c -> $1 }
  | VEC_EXTRACT NAT { let at = at () in fun c -> $1 (vec_lane_index $2 at) }
  | VEC_REPLACE NAT { let at = at () in fun c -> $1 (vec_lane_index $2 at) }


select_instr_instr_list :
  | SELECT select_instr_results_instr_list
    { let at1 = ati 1 in
      fun c -> let b, ts, es = $2 c in
      (select (if b then (Some ts) else None) @@ at1) :: es }

select_instr_results_instr_list :
  | LPAR RESULT val_type_list RPAR select_instr_results_instr_list
    { fun c -> let _, ts, es = $5 c in true, snd $3 c @ ts, es }
  | instr_list
    { fun c -> false, [], $1 c }


call_instr_instr_list :
  | CALL_INDIRECT var call_instr_type_instr_list
    { let at1 = ati 1 in
      fun c -> let x, es = $3 c in
      (call_indirect ($2 c table) x @@ at1) :: es }
  | CALL_INDIRECT call_instr_type_instr_list  /* Sugar */
    { let at1 = ati 1 in
      fun c -> let x, es = $2 c in
      (call_indirect (0l @@ at1) x @@ at1) :: es }
  | RETURN_CALL_INDIRECT var call_instr_type_instr_list
    { let at1 = ati 1 in
      fun c -> let x, es = $3 c in
      (return_call_indirect ($2 c table) x @@ at1) :: es }
  | RETURN_CALL_INDIRECT call_instr_type_instr_list  /* Sugar */
    { let at1 = ati 1 in
      fun c -> let x, es = $2 c in
      (return_call_indirect (0l @@ at1) x @@ at1) :: es }

tcall_instr_instr_list :
  | TCALL_INDIRECT var tcall_instr_type_instr_list
    { let at1 = ati 1 in
      fun c -> let x, es = $3 c in
      (tcall_indirect ($2 c ttable) x @@ at1) :: es }
  | TCALL_INDIRECT tcall_instr_type_instr_list  /* Sugar */
    { let at1 = ati 1 in
      fun c -> let x, es = $2 c in
      (tcall_indirect (0l @@ at1) x @@ at1) :: es }
  | RETURN_TCALL_INDIRECT var tcall_instr_type_instr_list
    { let at1 = ati 1 in
      fun c -> let x, es = $3 c in
      (return_tcall_indirect ($2 c ttable) x @@ at1) :: es }
  | RETURN_TCALL_INDIRECT tcall_instr_type_instr_list  /* Sugar */
    { let at1 = ati 1 in
      fun c -> let x, es = $2 c in
      (return_tcall_indirect (0l @@ at1) x @@ at1) :: es }

call_instr_type_instr_list :
  | type_use call_instr_params_instr_list
    { let at1 = ati 1 in
      fun c ->
      match $2 c with
      | FuncT ([], []), es -> $1 c, es
      | ft, es -> inline_func_type_explicit c ($1 c) ft at1, es }
  | call_instr_params_instr_list
    { let at = at () in
      fun c -> let ft, es = $1 c in inline_func_type c ft at, es }

tcall_instr_type_instr_list :
  | type_use tcall_instr_params_instr_list
    { let at1 = ati 1 in
      fun c ->
      match $2 c with
      | TFuncT ([], []), es -> $1 c, es
      | ft, es -> inline_tfunc_type_explicit c ($1 c) ft at1, es }
  | tcall_instr_params_instr_list
    { let at = at () in
      fun c -> let ft, es = $1 c in inline_tfunc_type c ft at, es }

call_instr_params_instr_list :
  | LPAR PARAM val_type_list RPAR call_instr_params_instr_list
    { fun c -> let FuncT (ts1, ts2), es = $5 c in
      FuncT (snd $3 c @ ts1, ts2), es }
  | call_instr_results_instr_list
    { fun c -> let ts, es = $1 c in FuncT ([], ts), es }

tcall_instr_params_instr_list :
  | LPAR PARAM val_type_list RPAR tcall_instr_params_instr_list
    { fun c -> let TFuncT (ts1, ts2), es = $5 c in
      TFuncT (snd $3 c @ ts1, ts2), es }
  | tcall_instr_results_instr_list
    { fun c -> let ts, es = $1 c in TFuncT ([], ts), es }

call_instr_results_instr_list :
  | LPAR RESULT val_type_list RPAR call_instr_results_instr_list
    { fun c -> let ts, es = $5 c in snd $3 c @ ts, es }
  | instr_list
    { fun c -> [], $1 c }

tcall_instr_results_instr_list :
  | LPAR RESULT val_type_list RPAR tcall_instr_results_instr_list
    { fun c -> let ts, es = $5 c in snd $3 c @ ts, es }
  | instr_list
    { fun c -> [], $1 c }


block_instr :
  | BLOCK labeling_opt block END labeling_end_opt
    { fun c -> let c' = $2 c $5 in let bt, es = $3 c' in block bt es }
  | LOOP labeling_opt block END labeling_end_opt
    { fun c -> let c' = $2 c $5 in let bt, es = $3 c' in loop bt es }
  | IF labeling_opt block END labeling_end_opt
    { fun c -> let c' = $2 c $5 in let bt, es = $3 c' in if_ bt es [] }
  | IF labeling_opt block ELSE labeling_end_opt instr_list END labeling_end_opt
    { fun c -> let c' = $2 c ($5 @ $8) in
      let ts, es1 = $3 c' in if_ ts es1 ($6 c') }
  | TTRY labeling_opt block END labeling_end_opt
    { fun c -> let c' = $2 c $5 in let bt, es = $3 c' in ttry bt es [drop @@ (ati 4)] }
  | TTRY labeling_opt block ELSE labeling_end_opt instr_list END labeling_end_opt
    { fun c -> let c' = $2 c ($5 @ $8) in
      let ts, es1 = $3 c' in ttry ts es1 ($6 c') }
  | TBLOCK labeling_opt block END labeling_end_opt
    { fun c -> let c' = $2 c $5 in let bt, es = $3 c' in tblock bt es [drop @@ (ati 4)] }
  | TBLOCK labeling_opt block ELSE labeling_end_opt instr_list END labeling_end_opt
    { fun c -> let c' = $2 c ($5 @ $8) in
      let ts, es1 = $3 c' in tblock ts es1 ($6 c') }

block :
  | type_use block_param_body
    { let at1 = ati 1 in
      fun c -> let ft, es = $2 c in
      let x = inline_func_type_explicit c ($1 c) ft at1 in
      VarBlockType x, es }
  | block_param_body  /* Sugar */
    { let at = at () in
      fun c -> let ft, es = $1 c in
      let bt =
        match ft with
        | FuncT ([], []) -> ValBlockType None
        | FuncT ([], [t]) -> ValBlockType (Some t)
        | ft ->  VarBlockType (inline_func_type c ft at)
      in bt, es }

block_param_body :
  | block_result_body { $1 }
  | LPAR PARAM val_type_list RPAR block_param_body
    { fun c -> let FuncT (ts1, ts2), es = $5 c in
      FuncT (snd $3 c @ ts1, ts2), es }

block_result_body :
  | instr_list { fun c -> FuncT ([], []), $1 c }
  | LPAR RESULT val_type_list RPAR block_result_body
    { fun c -> let FuncT (ts1, ts2), es = $5 c in
      FuncT (ts1, snd $3 c @ ts2), es }


expr :  /* Sugar */
  | LPAR expr1 RPAR
    { let at = at () in fun c -> let es, e' = $2 c in es @ [e' @@ at] }

expr1 :  /* Sugar */
  | plain_instr expr_list { fun c -> $2 c, $1 c }
  | SELECT select_expr_results
    { fun c -> let b, ts, es = $2 c in es, select (if b then (Some ts) else None) }
  | CALL_INDIRECT var call_expr_type
    { fun c -> let x, es = $3 c in es, call_indirect ($2 c table) x }
  | CALL_INDIRECT call_expr_type  /* Sugar */
    { let at1 = ati 1 in
      fun c -> let x, es = $2 c in es, call_indirect (0l @@ at1) x }
  | TCALL_INDIRECT var tcall_expr_type
    { fun c -> let x, es = $3 c in es, tcall_indirect ($2 c ttable) x }
  | TCALL_INDIRECT tcall_expr_type  /* Sugar */
    { let at1 = ati 1 in
      fun c -> let x, es = $2 c in es, tcall_indirect (0l @@ at1) x }
  | RETURN_CALL_INDIRECT var call_expr_type
    { fun c -> let x, es = $3 c in es, return_call_indirect ($2 c table) x }
  | RETURN_CALL_INDIRECT call_expr_type  /* Sugar */
    { let at1 = ati 1 in
      fun c -> let x, es = $2 c in es, return_call_indirect (0l @@ at1) x }
  | RETURN_TCALL_INDIRECT var tcall_expr_type
    { fun c -> let x, es = $3 c in es, return_tcall_indirect ($2 c ttable) x }
  | RETURN_TCALL_INDIRECT tcall_expr_type  /* Sugar */
    { let at1 = ati 1 in
      fun c -> let x, es = $2 c in es, return_tcall_indirect (0l @@ at1) x }
  | BLOCK labeling_opt block
    { fun c -> let c' = $2 c [] in let bt, es = $3 c' in [], block bt es }
  | LOOP labeling_opt block
    { fun c -> let c' = $2 c [] in let bt, es = $3 c' in [], loop bt es }
  | IF labeling_opt if_block
    { fun c -> let c' = $2 c [] in
      let bt, (es, es1, es2) = $3 c c' in es, if_ bt es1 es2 }
  | TTRY labeling_opt ttry_block
    { fun c -> let c' = $2 c [] in
      let bt, (es1, es2) = $3 c c' in [], ttry bt es1 es2 }
  | TBLOCK labeling_opt tblock_block
    { fun c -> let c' = $2 c [] in
      let bt, (es1, es2) = $3 c c' in [], tblock bt es1 es2 }

select_expr_results :
  | LPAR RESULT val_type_list RPAR select_expr_results
    { fun c -> let _, ts, es = $5 c in true, snd $3 c @ ts, es }
  | expr_list
    { fun c -> false, [], $1 c }

call_expr_type :
  | type_use call_expr_params
    { let at1 = ati 1 in
      fun c ->
      match $2 c with
      | FuncT ([], []), es -> $1 c, es
      | ft, es -> inline_func_type_explicit c ($1 c) ft at1, es }
  | call_expr_params
    { let at1 = ati 1 in
      fun c -> let ft, es = $1 c in inline_func_type c ft at1, es }

call_expr_params :
  | LPAR PARAM val_type_list RPAR call_expr_params
    { fun c -> let FuncT (ts1, ts2), es = $5 c in
      FuncT (snd $3 c @ ts1, ts2), es }
  | call_expr_results
    { fun c -> let ts, es = $1 c in FuncT ([], ts), es }

call_expr_results :
  | LPAR RESULT val_type_list RPAR call_expr_results
    { fun c -> let ts, es = $5 c in snd $3 c @ ts, es }
  | expr_list
    { fun c -> [], $1 c }

tcall_expr_type :
  | type_use tcall_expr_params
    { let at1 = ati 1 in
      fun c ->
      match $2 c with
      | TFuncT ([], []), es -> $1 c, es
      | ft, es -> inline_tfunc_type_explicit c ($1 c) ft at1, es }
  | tcall_expr_params
    { let at1 = ati 1 in
      fun c -> let ft, es = $1 c in inline_tfunc_type c ft at1, es }

tcall_expr_params :
  | LPAR PARAM val_type_list RPAR tcall_expr_params
    { fun c -> let TFuncT (ts1, ts2), es = $5 c in
      TFuncT (snd $3 c @ ts1, ts2), es }
  | tcall_expr_results
    { fun c -> let ts, es = $1 c in TFuncT ([], ts), es }

tcall_expr_results :  
| LPAR RESULT val_type_list RPAR tcall_expr_results
    { fun c -> let ts, es = $5 c in snd $3 c @ ts, es }
  | expr_list
    { fun c -> [], $1 c }


if_block :
  | type_use if_block_param_body
    { let at = at () in
      fun c c' -> let ft, es = $2 c c' in
      let x = inline_func_type_explicit c ($1 c) ft at in
      VarBlockType x, es }
  | if_block_param_body  /* Sugar */
    { let at = at () in
      fun c c' -> let ft, es = $1 c c' in
      let bt =
        match ft with
        | FuncT ([], []) -> ValBlockType None
        | FuncT ([], [t]) -> ValBlockType (Some t)
        | ft ->  VarBlockType (inline_func_type c ft at)
      in bt, es }

if_block_param_body :
  | if_block_result_body { $1 }
  | LPAR PARAM val_type_list RPAR if_block_param_body
    { fun c c' -> let FuncT (ts1, ts2), es = $5 c c' in
      FuncT (snd $3 c @ ts1, ts2), es }

if_block_result_body :
  | if_ { fun c c' -> FuncT ([], []), $1 c c' }
  | LPAR RESULT val_type_list RPAR if_block_result_body
    { fun c c' -> let FuncT (ts1, ts2), es = $5 c c' in
      FuncT (ts1, snd $3 c @ ts2), es }

if_ :
  | expr if_
    { fun c c' -> let es = $1 c in let es0, es1, es2 = $2 c c' in
      es @ es0, es1, es2 }
  | LPAR THEN instr_list RPAR LPAR ELSE instr_list RPAR  /* Sugar */
    { fun c c' -> [], $3 c', $7 c' }
  | LPAR THEN instr_list RPAR  /* Sugar */
    { fun c c' -> [], $3 c', [] }

ttry_block :
  | type_use ttry_block_param_body
    { let at = at () in
      fun c c' -> let ft, es = $2 c c' in
      let x = inline_func_type_explicit c ($1 c) ft at in
      VarBlockType x, es }
  | ttry_block_param_body  /* Sugar */
    { let at = at () in
      fun c c' -> let ft, es = $1 c c' in
      let bt =
        match ft with
        | FuncT ([], []) -> ValBlockType None
        | FuncT ([], [t]) -> ValBlockType (Some t)
        | ft ->  VarBlockType (inline_func_type c ft at)
      in bt, es }

ttry_block_param_body :
  | ttry_block_result_body { $1 }
  | LPAR PARAM val_type_list RPAR ttry_block_param_body
    { fun c c' -> let FuncT (ts1, ts2), es = $5 c c' in
      FuncT (snd $3 c @ ts1, ts2), es }

ttry_block_result_body :
  | ttry { fun c c' -> FuncT ([], []), $1 c c' }
  | LPAR RESULT val_type_list RPAR ttry_block_result_body
    { fun c c' -> let FuncT (ts1, ts2), es = $5 c c' in
      FuncT (ts1, snd $3 c @ ts2), es }

ttry :
  | LPAR instr_list RPAR LPAR ELSE instr_list RPAR  /* Sugar */
    { fun c c' -> $2 c', $6 c' }
  | LPAR instr_list RPAR  /* Sugar */
    { fun c c' -> $2 c', [drop @@ (ati 3)] }

tblock_block :
  | type_use tblock_param_body
    { let at = at () in
      fun c c' -> let ft, es = $2 c c' in
      let x = inline_func_type_explicit c ($1 c) ft at in
      VarBlockType x, es }
  | tblock_param_body  /* Sugar */
    { let at = at () in
      fun c c' -> let ft, es = $1 c c' in
      let bt =
        match ft with
        | FuncT ([], []) -> ValBlockType None
        | FuncT ([], [t]) -> ValBlockType (Some t)
        | ft ->  VarBlockType (inline_func_type c ft at)
      in bt, es }

tblock_param_body :
  | tblock_result_body { $1 }
  | LPAR PARAM val_type_list RPAR tblock_param_body
    { fun c c' -> let FuncT (ts1, ts2), es = $5 c c' in
      FuncT (snd $3 c @ ts1, ts2), es }

tblock_result_body :
  | tblock { fun c c' -> FuncT ([], []), $1 c c' }
  | LPAR RESULT val_type_list RPAR tblock_result_body
    { fun c c' -> let FuncT (ts1, ts2), es = $5 c c' in
      FuncT (ts1, snd $3 c @ ts2), es }

tblock :
  | LPAR instr_list RPAR LPAR ELSE instr_list RPAR  /* Sugar */
    { fun c c' -> $2 c', $6 c' }
  | LPAR instr_list RPAR  /* Sugar */
    { fun c c' -> $2 c', [drop @@ (ati 3)] }

expr_list :
  | /* empty */ { fun c -> [] }
  | expr expr_list { fun c -> $1 c @ $2 c }

const_expr :
  | instr_list { let at = at () in fun c -> $1 c @@ at }

const_expr1 :
  | instr1 instr_list { let at = at () in fun c -> ($1 c @ $2 c) @@ at }


/* Functions */

func :
  | LPAR FUNC bind_var_opt func_fields RPAR
    { let at = at () in
      fun c -> let x = $3 c anon_func bind_func @@ at in fun () -> $4 c x at }

func_fields :
  | type_use func_fields_body
    { fun c x at ->
      let c' = enter_func c at in
      let y = inline_func_type_explicit c' ($1 c') (fst $2 c') at in
      [{(snd $2 c') with ftype = y} @@ at], [], [] }
  | func_fields_body  /* Sugar */
    { fun c x at ->
      let c' = enter_func c at in
      let y = inline_func_type c' (fst $1 c') at in
      [{(snd $1 c') with ftype = y} @@ at], [], [] }
  | inline_import type_use func_fields_import  /* Sugar */
    { fun c x at ->
      let y = inline_func_type_explicit c ($2 c) ($3 c) at in
      [],
      [{ module_name = fst $1; item_name = snd $1;
         idesc = FuncImport y @@ at } @@ at ], [] }
  | inline_import func_fields_import  /* Sugar */
    { fun c x at ->
      let y = inline_func_type c ($2 c) at in
      [],
      [{ module_name = fst $1; item_name = snd $1;
         idesc = FuncImport y @@ at } @@ at ], [] }
  | inline_export func_fields  /* Sugar */
    { fun c x at ->
      let fns, ims, exs = $2 c x at in fns, ims, $1 (FuncExport x) c :: exs }

func_fields_import :  /* Sugar */
  | func_fields_import_result { $1 }
  | LPAR PARAM val_type_list RPAR func_fields_import
    { fun c -> let FuncT (ts1, ts2) = $5 c in FuncT (snd $3 c @ ts1, ts2) }
  | LPAR PARAM bind_var val_type RPAR func_fields_import  /* Sugar */
    { fun c -> let FuncT (ts1, ts2) = $6 c in FuncT ($4 c :: ts1, ts2) }

func_fields_import_result :  /* Sugar */
  | /* empty */ { fun c -> FuncT ([], []) }
  | LPAR RESULT val_type_list RPAR func_fields_import_result
    { fun c -> let FuncT (ts1, ts2) = $5 c in FuncT (ts1, snd $3 c @ ts2) }

func_fields_body :
  | func_result_body { $1 }
  | LPAR PARAM val_type_list RPAR func_fields_body
    { let at3 = ati 3 in
      (fun c -> let FuncT (ts1, ts2) = fst $5 c in
        FuncT (snd $3 c @ ts1, ts2)),
      (fun c -> anon_locals c (fst $3) at3; snd $5 c) }
  | LPAR PARAM bind_var val_type RPAR func_fields_body  /* Sugar */
    { (fun c -> let FuncT (ts1, ts2) = fst $6 c in
        FuncT ($4 c :: ts1, ts2)),
      (fun c -> ignore (bind_local c $3); snd $6 c) }

func_result_body :
  | func_body { (fun c -> FuncT ([], [])), $1 }
  | LPAR RESULT val_type_list RPAR func_result_body
    { (fun c -> let FuncT (ts1, ts2) = fst $5 c in
        FuncT (ts1, snd $3 c @ ts2)),
      snd $5 }

func_body :
  | instr_list
    { let at = at () in
      fun c -> ignore (anon_label c at);
      {ftype = -1l @@ at; locals = []; body = $1 c} }
  | LPAR LOCAL local_type_list RPAR func_body
    { let at3 = ati 3 in
      fun c -> anon_locals c (fst $3) at3; let f = $5 c in
      {f with locals = snd $3 c @ f.locals} }
  | LPAR LOCAL bind_var local_type RPAR func_body  /* Sugar */
    { fun c -> ignore (bind_local c $3); let f = $6 c in
      {f with locals = $4 c :: f.locals} }

local_type :
  | val_type { let at = at () in fun c -> {ltype = $1 c} @@ at }

local_type_list :
  | /* empty */ { 0l, fun c -> [] }
  | local_type local_type_list { I32.add (fst $2) 1l, fun c -> $1 c :: snd $2 c }


tfunc :
  | LPAR TFUNC bind_var_opt tfunc_fields RPAR
    { let at = at () in
      fun c -> let x = $3 c anon_tfunc bind_tfunc @@ at in fun () -> $4 c x at }

tfunc_fields :
  | type_use tfunc_fields_body
    { fun c x at ->
      let c' = enter_tfunc c at in
      let y = inline_tfunc_type_explicit c' ($1 c') (fst $2 c') at in
      [{(snd $2 c') with tftype = y} @@ at], [], [] }
  | tfunc_fields_body  /* Sugar */
    { fun c x at ->
      let c' = enter_tfunc c at in
      let y = inline_tfunc_type c' (fst $1 c') at in
      [{(snd $1 c') with tftype = y} @@ at], [], [] }
  | inline_timport type_use tfunc_fields_import  /* Sugar */
    { fun c x at ->
      let y = inline_tfunc_type_explicit c ($2 c) ($3 c) at in
      [],
      [{ module_name = fst $1; titem_name = snd $1;
         tidesc = TFuncImport y @@ at } @@ at ], [] }
  | inline_timport tfunc_fields_import  /* Sugar */
    { fun c x at ->
      let y = inline_tfunc_type c ($2 c) at in
      [],
      [{ module_name = fst $1; titem_name = snd $1;
         tidesc = TFuncImport y @@ at } @@ at ], [] }
  | inline_texport tfunc_fields  /* Sugar */
    { fun c x at ->
      let fns, tims, texs = $2 c x at in fns, tims, $1 (TFuncExport x) c :: texs }

tfunc_fields_import :  /* Sugar */
  | tfunc_fields_import_result { $1 }
  | LPAR PARAM val_type_list RPAR tfunc_fields_import
    { fun c -> let TFuncT (ts1, ts2) = $5 c in TFuncT (snd $3 c @ ts1, ts2) }
  | LPAR PARAM bind_var val_type RPAR tfunc_fields_import  /* Sugar */
    { fun c -> let TFuncT (ts1, ts2) = $6 c in TFuncT ($4 c :: ts1, ts2) }

tfunc_fields_import_result :  /* Sugar */
  | /* empty */ { fun c -> TFuncT ([], []) }
  | LPAR RESULT val_type_list RPAR tfunc_fields_import_result
    { fun c -> let TFuncT (ts1, ts2) = $5 c in TFuncT (ts1, snd $3 c @ ts2) }

tfunc_fields_body :
  | tfunc_result_body { $1 }
  | LPAR PARAM val_type_list RPAR tfunc_fields_body
    { let at3 = ati 3 in
      (fun c -> let TFuncT (ts1, ts2) = fst $5 c in
        TFuncT (snd $3 c @ ts1, ts2)),
      (fun c -> anon_locals c (fst $3) at3; snd $5 c) }
  | LPAR PARAM bind_var val_type RPAR tfunc_fields_body  /* Sugar */
    { (fun c -> let TFuncT (ts1, ts2) = fst $6 c in
        TFuncT ($4 c :: ts1, ts2)),
      (fun c -> ignore (bind_local c $3); snd $6 c) }

tfunc_result_body :
  | tfunc_body { (fun c -> TFuncT ([], [])), $1 }
  | LPAR RESULT val_type_list RPAR tfunc_result_body
    { (fun c -> let TFuncT (ts1, ts2) = fst $5 c in
        TFuncT (ts1, snd $3 c @ ts2)),
      snd $5 }

tfunc_body :
  | instr_list
    { let at = at () in
      fun c -> ignore (anon_label c at);
      {tftype = -1l @@ at; locals = []; tbody = $1 c} }
  | LPAR LOCAL local_type_list RPAR tfunc_body
    { let at3 = ati 3 in
      fun c -> anon_locals c (fst $3) at3; let f = $5 c in
      {f with locals = snd $3 c @ f.locals} }
  | LPAR LOCAL bind_var local_type RPAR tfunc_body  /* Sugar */
    { fun c -> ignore (bind_local c $3); let f = $6 c in
      {f with locals = $4 c :: f.locals} }


/* Tables, Memories & Globals */

table_use :
  | LPAR TABLE var RPAR { fun c -> $3 c }

ttable_use :
  | LPAR TTABLE var RPAR { fun c -> $3 c }

memory_use :
  | LPAR MEMORY var RPAR { fun c -> $3 c }

tmemory_use :
  | LPAR TMEMORY var RPAR { fun c -> $3 c }

offset :
  | LPAR OFFSET const_expr RPAR { $3 }
  | expr { let at = at () in fun c -> $1 c @@ at }  /* Sugar */

elem_kind :
  | FUNC { (NoNull, FuncHT) }

elem_expr :
  | LPAR ITEM const_expr RPAR { $3 }
  | expr { let at = at () in fun c -> $1 c @@ at }  /* Sugar */

elem_expr_list :
  | /* empty */ { fun c -> [] }
  | elem_expr elem_expr_list { fun c -> $1 c :: $2 c }

elem_var_list :
  | var_list
    { let f = function {at; _} as x -> [ref_func x @@ at] @@ at in
      fun c -> List.map f ($1 c func) }

elem_list :
  | elem_kind elem_var_list
    { fun c -> $1, $2 c }
  | ref_type elem_expr_list
    { fun c -> $1 c, $2 c }


elem :
  | LPAR ELEM bind_var_opt elem_list RPAR
    { let at = at () in
      fun c -> ignore ($3 c anon_elem bind_elem);
      fun () -> let etype, einit = $4 c in
      { etype; einit; emode = Passive @@ at } @@ at }
  | LPAR ELEM bind_var_opt table_use offset elem_list RPAR
    { let at = at () in
      fun c -> ignore ($3 c anon_elem bind_elem);
      fun () -> let etype, einit = $6 c in
      { etype; einit;
        emode = Active {index = $4 c table; offset = $5 c} @@ at } @@ at }
  | LPAR ELEM bind_var_opt DECLARE elem_list RPAR
    { let at = at () in
      fun c -> ignore ($3 c anon_elem bind_elem);
      fun () -> let etype, einit = $5 c in
      { etype; einit; emode = Declarative @@ at } @@ at }
  | LPAR ELEM bind_var_opt offset elem_list RPAR  /* Sugar */
    { let at = at () in
      fun c -> ignore ($3 c anon_elem bind_elem);
      fun () -> let etype, einit = $5 c in
      { etype; einit;
        emode = Active {index = 0l @@ at; offset = $4 c} @@ at } @@ at }
  | LPAR ELEM bind_var_opt offset elem_var_list RPAR  /* Sugar */
    { let at = at () in
      fun c -> ignore ($3 c anon_elem bind_elem);
      fun () ->
      { etype = (NoNull, FuncHT); einit = $5 c;
        emode = Active {index = 0l @@ at; offset = $4 c} @@ at } @@ at }

telem_kind :
  | TFUNC { (NoNull, TPermNone, TFuncHT) }

telem_expr :
  | LPAR TITEM const_expr RPAR { $3 }
  | expr { let at = at () in fun c -> $1 c @@ at }  /* Sugar */

telem_expr_list :
  | /* empty */ { fun c -> [] }
  | telem_expr telem_expr_list { fun c -> $1 c :: $2 c }

telem_var_list :
  | var_list
    { let f = function {at; _} as x -> [tref_tfunc x @@ at] @@ at in
      fun c -> List.map f ($1 c tfunc) }

telem_list :
  | telem_kind telem_var_list
    { fun c -> $1, $2 c }
  | tref_type telem_expr_list
    { fun c -> $1 c, $2 c }


telem :
  | LPAR TELEM bind_var_opt telem_list RPAR
    { let at = at () in
      fun c -> ignore ($3 c anon_telem bind_telem);
      fun () -> let tetype, teinit = $4 c in
      { tetype; teinit; temode = Passive @@ at } @@ at }
  | LPAR TELEM bind_var_opt ttable_use offset telem_list RPAR
    { let at = at () in
      fun c -> ignore ($3 c anon_telem bind_telem);
      fun () -> let tetype, teinit = $6 c in
      { tetype; teinit;
        temode = Active {index = $4 c ttable; offset = $5 c} @@ at } @@ at }
  | LPAR TELEM bind_var_opt DECLARE telem_list RPAR
    { let at = at () in
      fun c -> ignore ($3 c anon_telem bind_telem);
      fun () -> let tetype, teinit = $5 c in
      { tetype; teinit; temode = Declarative @@ at } @@ at }
  | LPAR TELEM bind_var_opt offset telem_list RPAR  /* Sugar */
    { let at = at () in
      fun c -> ignore ($3 c anon_telem bind_telem);
      fun () -> let tetype, teinit = $5 c in
      { tetype; teinit;
        temode = Active {index = 0l @@ at; offset = $4 c} @@ at } @@ at }
  | LPAR TELEM bind_var_opt offset telem_var_list RPAR  /* Sugar */
    { let at = at () in
      fun c -> ignore ($3 c anon_telem bind_telem);
      fun () ->
      { tetype = (NoNull, TPermNone, TFuncHT); teinit = $5 c;
        temode = Active {index = 0l @@ at; offset = $4 c} @@ at } @@ at }

table :
  | LPAR TABLE bind_var_opt table_fields RPAR
    { let at = at () in
      fun c -> let x = $3 c anon_table bind_table @@ at in
      fun () -> $4 c x at }

table_fields :
  | table_type const_expr1
    { fun c x at -> [{ttype = $1 c; tinit = $2 c} @@ at], [], [], [] }
  | table_type  /* Sugar */
    { fun c x at -> let TableT (_, (_, ht)) as ttype = $1 c in
      [{ttype; tinit = [RefNull ht @@ at] @@ at} @@ at], [], [], [] }
  | inline_import table_type  /* Sugar */
    { fun c x at ->
      [], [],
      [{ module_name = fst $1; item_name = snd $1;
        idesc = TableImport ($2 c) @@ at } @@ at], [] }
  | inline_export table_fields  /* Sugar */
    { fun c x at -> let tabs, elems, ims, exs = $2 c x at in
      tabs, elems, ims, $1 (TableExport x) c :: exs }
  | ref_type LPAR ELEM elem_expr elem_expr_list RPAR  /* Sugar */
    { fun c x at ->
      let offset = [i32_const (0l @@ at) @@ at] @@ at in
      let einit = $4 c :: $5 c in
      let size = Lib.List32.length einit in
      let emode = Active {index = x; offset} @@ at in
      let (_, ht) as etype = $1 c in
      let tinit = [RefNull ht @@ at] @@ at in
      [{ttype = TableT ({min = size; max = Some size}, etype); tinit} @@ at],
      [{etype; einit; emode} @@ at],
      [], [] }
  | ref_type LPAR ELEM elem_var_list RPAR  /* Sugar */
    { fun c x at ->
      let offset = [i32_const (0l @@ at) @@ at] @@ at in
      let einit = $4 c in
      let size = Lib.List32.length einit in
      let emode = Active {index = x; offset} @@ at in
      let (_, ht) as etype = $1 c in
      let tinit = [RefNull ht @@ at] @@ at in
      [{ttype = TableT ({min = size; max = Some size}, etype); tinit} @@ at],
      [{etype; einit; emode} @@ at],
      [], [] }

ttable :
  | LPAR TTABLE bind_var_opt ttable_fields RPAR
    { let at = at () in
      fun c -> let x = $3 c anon_ttable bind_ttable @@ at in
      fun () -> $4 c x at }

ttable_fields :
  | ttable_type const_expr1
    { fun c x at -> [{tttype = $1 c; ttinit = $2 c} @@ at], [], [], [] }
  | ttable_type  /* Sugar */
    { fun c x at -> let TTableT (_, (_, _, ht)) as tttype = $1 c in
      [{tttype; ttinit = [TRefNull ht @@ at] @@ at} @@ at], [], [], [] }
  | inline_timport ttable_type  /* Sugar */
    { fun c x at ->
      [], [],
      [{ module_name = fst $1; titem_name = snd $1;
        tidesc = TTableImport ($2 c) @@ at } @@ at], [] }
  | inline_texport ttable_fields  /* Sugar */
    { fun c x at -> let ttabs, telems, tims, texs = $2 c x at in
      ttabs, telems, tims, $1 (TTableExport x) c :: texs }
  | tref_type LPAR TELEM telem_expr telem_expr_list RPAR  /* Sugar */
    { fun c x at ->
      let offset = [i32_const (0l @@ at) @@ at] @@ at in
      let teinit = $4 c :: $5 c in
      let size = Lib.List32.length teinit in
      let temode = Active {index = x; offset} @@ at in
      let (_, _, ht) as tetype = $1 c in
      let ttinit = [TRefNull ht @@ at] @@ at in
      [{tttype = TTableT ({min = size; max = Some size}, tetype); ttinit} @@ at],
      [{tetype; teinit; temode} @@ at],
      [], [] }
  | tref_type LPAR TELEM telem_var_list RPAR  /* Sugar */
    { fun c x at ->
      let offset = [i32_const (0l @@ at) @@ at] @@ at in
      let teinit = $4 c in
      let size = Lib.List32.length teinit in
      let temode = Active {index = x; offset} @@ at in
      let (_, _, ht) as tetype = $1 c in
      let ttinit = [TRefNull ht @@ at] @@ at in
      [{tttype = TTableT ({min = size; max = Some size}, tetype); ttinit} @@ at],
      [{tetype; teinit; temode} @@ at],
      [], [] }

data :
  | LPAR DATA bind_var_opt string_list RPAR
    { let at = at () in
      fun c -> ignore ($3 c anon_data bind_data);
      fun () -> {dinit = $4; dmode = Passive @@ at} @@ at }
  | LPAR DATA bind_var_opt memory_use offset string_list RPAR
    { let at = at () in
      fun c -> ignore ($3 c anon_data bind_data);
      fun () ->
      {dinit = $6; dmode = Active {index = $4 c memory; offset = $5 c} @@ at} @@ at }
  | LPAR DATA bind_var_opt offset string_list RPAR  /* Sugar */
    { let at = at () in
      fun c -> ignore ($3 c anon_data bind_data);
      fun () ->
      {dinit = $5; dmode = Active {index = 0l @@ at; offset = $4 c} @@ at} @@ at }

tdata :
  | LPAR TDATA bind_var_opt string_list RPAR
    { let at = at () in
      fun c -> ignore ($3 c anon_tdata bind_tdata);
      fun () -> {tdinit = $4; tdmode = Passive @@ at} @@ at }
  | LPAR TDATA bind_var_opt tmemory_use offset string_list RPAR
    { let at = at () in
      fun c -> ignore ($3 c anon_tdata bind_tdata);
      fun () ->
      {tdinit = $6; tdmode = Active {index = $4 c tmemory; offset = $5 c} @@ at} @@ at }
  | LPAR TDATA bind_var_opt offset string_list RPAR  /* Sugar */
    { let at = at () in
      fun c -> ignore ($3 c anon_tdata bind_tdata);
      fun () ->
      {tdinit = $5; tdmode = Active {index = 0l @@ at; offset = $4 c} @@ at} @@ at }

memory :
  | LPAR MEMORY bind_var_opt memory_fields RPAR
    { let at = at () in
      fun c -> let x = $3 c anon_memory bind_memory @@ at in
      fun () -> $4 c x at }

memory_fields :
  | memory_type
    { fun c x at -> [{mtype = $1 c} @@ at], [], [], [] }
  | inline_import memory_type  /* Sugar */
    { fun c x at ->
      [], [],
      [{ module_name = fst $1; item_name = snd $1;
         idesc = MemoryImport ($2 c) @@ at } @@ at], [] }
  | inline_export memory_fields  /* Sugar */
    { fun c x at -> let mems, data, ims, exs = $2 c x at in
      mems, data, ims, $1 (MemoryExport x) c :: exs }
  | LPAR DATA string_list RPAR  /* Sugar */
    { fun c x at ->
      let offset = [i32_const (0l @@ at) @@ at] @@ at in
      let size = Int32.(div (add (of_int (String.length $3)) 65535l) 65536l) in
      [{mtype = MemoryT {min = size; max = Some size}} @@ at],
      [{dinit = $3; dmode = Active {index = x; offset} @@ at} @@ at],
      [], [] }

tmemory :
  | LPAR TMEMORY bind_var_opt tmemory_fields RPAR
    { let at = at () in
      fun c -> let x = $3 c anon_tmemory bind_tmemory @@ at in
      fun () -> $4 c x at }

tmemory_fields :
  | tmemory_type
    { fun c x at -> [{tmtype = $1 c} @@ at], [], [], [] }
  | inline_timport tmemory_type  /* Sugar */
    { fun c x at ->
      [], [],
      [{ module_name = fst $1; titem_name = snd $1;
         tidesc = TMemoryImport ($2 c) @@ at } @@ at], [] }
  | inline_texport tmemory_fields  /* Sugar */
    { fun c x at -> let tmems, tdata, tims, texs = $2 c x at in
      tmems, tdata, tims, $1 (TMemoryExport x) c :: texs }
  | LPAR TDATA string_list RPAR  /* Sugar */
    { fun c x at ->
      let offset = [i32_const (0l @@ at) @@ at] @@ at in
      let size = Int32.(div (add (of_int (String.length $3)) 65535l) 65536l) in
      [{tmtype = TMemoryT {min = size; max = Some size}} @@ at],
      [{tdinit = $3; tdmode = Active {index = x; offset} @@ at} @@ at],
      [], [] }

global :
  | LPAR GLOBAL bind_var_opt global_fields RPAR
    { let at = at () in
      fun c -> let x = $3 c anon_global bind_global @@ at in
      fun () -> $4 c x at }

global_fields :
  | global_type const_expr
    { fun c x at -> [{gtype = $1 c; ginit = $2 c} @@ at], [], [], [], [] }
  | inline_import global_type  /* Sugar */
    { fun c x at ->
      [],
      [{ module_name = fst $1; item_name = snd $1;
         idesc = GlobalImport ($2 c) @@ at } @@ at], [], [], [] }
  | inline_export global_fields  /* Sugar */
    { fun c x at -> let globs, ims, exs, tims, texs = $2 c x at in
      globs, ims, $1 (GlobalExport x) c :: exs, tims, texs }

tglobal :
  | LPAR TGLOBAL bind_var_opt tglobal_fields RPAR
    { let at = at () in
      fun c -> let x = $3 c anon_tglobal bind_tglobal @@ at in
      fun () -> $4 c x at }

tglobal_fields :
  | tglobal_type const_expr
    { fun c x at -> [{gtype = $1 c; ginit = $2 c} @@ at], [], [], [], [] }
  | inline_timport tglobal_type  /* Sugar */
    { fun c x at ->
      [],
      [], [],
      [{ module_name = fst $1; titem_name = snd $1;
         tidesc = TGlobalImport ($2 c) @@ at } @@ at], [] }
  | inline_texport tglobal_fields  /* Sugar */
    { fun c x at -> let tglobs, ims, exs, tims, texs = $2 c x at in
      tglobs, ims, exs, tims, $1 (TGlobalExport x) c :: texs }


/* Imports & Exports */

import_desc :
  | LPAR FUNC bind_var_opt type_use RPAR
    { fun c -> ignore ($3 c anon_func bind_func);
      fun () -> FuncImport ($4 c) }
  | LPAR FUNC bind_var_opt func_type RPAR  /* Sugar */
    { let at4 = ati 4 in
      fun c -> ignore ($3 c anon_func bind_func);
      fun () -> FuncImport (inline_func_type c ($4 c) at4) }
  | LPAR TABLE bind_var_opt table_type RPAR
    { fun c -> ignore ($3 c anon_table bind_table);
      fun () -> TableImport ($4 c) }
  | LPAR MEMORY bind_var_opt memory_type RPAR
    { fun c -> ignore ($3 c anon_memory bind_memory);
      fun () -> MemoryImport ($4 c) }
  | LPAR GLOBAL bind_var_opt global_type RPAR
    { fun c -> ignore ($3 c anon_global bind_global);
      fun () -> GlobalImport ($4 c) }

import :
  | LPAR IMPORT name name import_desc RPAR
    { let at = at () and at5 = ati 5 in
      fun c -> let df = $5 c in
      fun () -> {module_name = $3; item_name = $4; idesc = df () @@ at5} @@ at }

inline_import :
  | LPAR IMPORT name name RPAR { $3, $4 }

export_desc :
  | LPAR FUNC var RPAR { fun c -> FuncExport ($3 c func) }
  | LPAR TABLE var RPAR { fun c -> TableExport ($3 c table) }
  | LPAR MEMORY var RPAR { fun c -> MemoryExport ($3 c memory) }
  | LPAR GLOBAL var RPAR { fun c -> GlobalExport ($3 c global) }

export :
  | LPAR EXPORT name export_desc RPAR
    { let at = at () and at4 = ati 4 in
      fun c -> {name = $3; edesc = $4 c @@ at4} @@ at }

inline_export :
  | LPAR EXPORT name RPAR
    { let at = at () in fun d c -> {name = $3; edesc = d @@ at} @@ at }

timport_desc :
  | LPAR TFUNC bind_var_opt type_use RPAR
    { fun c -> ignore ($3 c anon_tfunc bind_tfunc);
      fun () -> TFuncImport ($4 c) }
  | LPAR TFUNC bind_var_opt tfunc_type RPAR  /* Sugar */
    { let at4 = ati 4 in
      fun c -> ignore ($3 c anon_tfunc bind_tfunc);
      fun () -> TFuncImport (inline_tfunc_type c ($4 c) at4) }
  | LPAR TTABLE bind_var_opt ttable_type RPAR
    { fun c -> ignore ($3 c anon_ttable bind_ttable);
      fun () -> TTableImport ($4 c) }
  | LPAR TMEMORY bind_var_opt tmemory_type RPAR
    { fun c -> ignore ($3 c anon_tmemory bind_tmemory);
      fun () -> TMemoryImport ($4 c) }
  | LPAR TGLOBAL bind_var_opt tglobal_type RPAR
    { fun c -> ignore ($3 c anon_tglobal bind_tglobal);
      fun () -> TGlobalImport ($4 c) }

timport :
  | LPAR TIMPORT name name timport_desc RPAR
    { let at = at () and at5 = ati 5 in
      fun c -> let df = $5 c in
      fun () -> {module_name = $3; titem_name = $4; tidesc = df () @@ at5} @@ at }

inline_timport :
  | LPAR TIMPORT name name RPAR { $3, $4 }

texport_desc :
  | LPAR TFUNC var RPAR { fun c -> TFuncExport ($3 c tfunc) }
  | LPAR TTABLE var RPAR { fun c -> TTableExport ($3 c ttable) }
  | LPAR TMEMORY var RPAR { fun c -> TMemoryExport ($3 c tmemory) }
  | LPAR TGLOBAL var RPAR { fun c -> TGlobalExport ($3 c tglobal) }

texport :
  | LPAR TEXPORT name texport_desc RPAR
    { let at = at () and at4 = ati 4 in
      fun c -> {name = $3; tedesc = $4 c @@ at4} @@ at }

inline_texport :
  | LPAR TEXPORT name RPAR
    { let at = at () in fun d c -> {name = $3; tedesc = d @@ at} @@ at }


/* Modules */

type_def :
  | LPAR TYPE sub_type RPAR
    { let at = at () in
      fun c -> let x = anon_type c at in fun () -> $3 c x }
  | LPAR TYPE bind_var sub_type RPAR  /* Sugar */
    { fun c -> let x = bind_type c $3 in fun () -> $4 c x }

type_def_list :
  | /* empty */ { fun c () -> [] }
  | type_def type_def_list
    { fun c -> let tf = $1 c in let tsf = $2 c in fun () ->
      let st = tf () and sts = tsf () in st::sts }

rec_type :
  | type_def
    { fun c -> let tf = $1 c in fun () ->
      let st = tf () in
      define_def_type c (DefT (RecT [st], 0l));
      RecT [st] }
  | LPAR REC type_def_list RPAR
    { fun c -> let tf = $3 c in fun () ->
      let sts = tf () in
      Lib.List32.iteri (fun i _ -> define_def_type c (DefT (RecT sts, i))) sts;
      RecT sts }

type_ :
  | rec_type
    { let at = at () in
      fun c -> let tf = $1 c in fun () -> define_type c (tf () @@ at) }

start :
  | LPAR START var RPAR
    { let at = at () in fun c -> {sfunc = $3 c func } @@ at }

tstart :
  | LPAR TSTART var RPAR
    { let at = at () in fun c -> {tsfunc = $3 c tfunc} @@ at }

module_fields :
  | /* empty */
    { fun (c : context) () () -> {empty_module with types = c.types.list} }
  | module_fields1 { $1 }

module_fields1 :
  | type_ module_fields
    { fun c -> let tf = $1 c in let mff = $2 c in
      fun () -> tf (); mff () }
  | global module_fields
    { fun c -> let gf = $1 c in let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let globs, ims, exs, tims, texs = gf () in let m = mf () in
      if globs <> [] && m.imports <> [] then
        error (List.hd m.imports).at "import after global definition";
      if globs <> [] && m.timports <> [] then
        error (List.hd m.timports).at "timport after global definition";
      { m with globals = globs @ m.globals;
        imports = ims @ m.imports; exports = exs @ m.exports;
        timports = tims @ m.timports; texports = texs @ m.texports } }
  | tglobal module_fields
    { fun c -> let gf = $1 c in let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let tglobs, ims, exs, tims, texs = gf () in let m = mf () in
      if tglobs <> [] && m.imports <> [] then
        error (List.hd m.imports).at "import after tglobal definition";
      if tglobs <> [] && m.timports <> [] then
        error (List.hd m.timports).at "timport after tglobal definition";
      { m with tglobals = tglobs @ m.tglobals;
        imports = ims @ m.imports; exports = exs @ m.exports;
        timports = tims @ m.timports; texports = texs @ m.texports} }
  | table module_fields
    { fun c -> let tf = $1 c in let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let tabs, elems, ims, exs = tf () in let m = mf () in
      if tabs <> [] && m.imports <> [] then
        error (List.hd m.imports).at "import after table definition";
      { m with tables = tabs @ m.tables; elems = elems @ m.elems;
        imports = ims @ m.imports; exports = exs @ m.exports } }
  | ttable module_fields
    { fun c -> let tf = $1 c in let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let ttabs, telems, tims, texs = tf () in let m = mf () in
      if ttabs <> [] && m.imports <> [] then
        error (List.hd m.imports).at "import after ttable definition";
      if ttabs <> [] && m.timports <> [] then
        error (List.hd m.timports).at "timport after ttable definition";
      { m with ttables = ttabs @ m.ttables; telems = telems @ m.telems;
        timports = tims @ m.timports; texports = texs @ m.texports} }
  | memory module_fields
    { fun c -> let mmf = $1 c in let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let mems, data, ims, exs = mmf () in let m = mf () in
      if mems <> [] && m.imports <> [] then
        error (List.hd m.imports).at "import after memory definition";
      if mems <> [] && m.timports <> [] then
        error (List.hd m.timports).at "timport after memory definition";
      { m with memories = mems @ m.memories; datas = data @ m.datas;
        imports = ims @ m.imports; exports = exs @ m.exports } }
  | tmemory module_fields
    { fun c -> let mmf = $1 c in let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let tmems, tdata, tims, texs = mmf () in let m = mf () in
      if tmems <> [] && m.imports <> [] then
        error (List.hd m.imports).at "import after tmemory definition";
      if tmems <> [] && m.timports <> [] then
        error (List.hd m.timports).at "timport after tmemory definition";
      { m with tmemories = tmems @ m.tmemories; tdatas = tdata @ m.tdatas;
        timports = tims @ m.timports; texports = texs @ m.texports } }
  | func module_fields
    { fun c -> let ff = $1 c in let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let funcs, ims, exs = ff () in let m = mf () in
      if funcs <> [] && m.imports <> [] then
        error (List.hd m.imports).at "import after function definition";
      { m with funcs = funcs @ m.funcs;
        imports = ims @ m.imports; exports = exs @ m.exports } }
  | tfunc module_fields
    { fun c -> let ff = $1 c in let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let tfuncs, tims, texs = ff () in let m = mf () in
      if tfuncs <> [] && m.imports <> [] then
        error (List.hd m.imports).at "import after tfunction definition";
      if tfuncs <> [] && m.timports <> [] then
        error (List.hd m.timports).at "timport after tfunction definition";
      { m with tfuncs = tfuncs @ m.tfuncs;
        timports = tims @ m.timports; texports = texs @ m.texports} }
  | elem module_fields
    { fun c -> let ef = $1 c in let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let elems = ef () in let m = mf () in
      {m with elems = elems :: m.elems} }
  | telem module_fields
    { fun c -> let ef = $1 c in let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let telems = ef () in let m = mf () in
      {m with telems = telems :: m.telems} }
  | data module_fields
    { fun c -> let df = $1 c in let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let data = df () in let m = mf () in
      {m with datas = data :: m.datas} }
  | tdata module_fields
    { fun c -> let df = $1 c in let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let tdata = df () in let m = mf () in
      {m with tdatas = tdata :: m.tdatas} }
  | start module_fields
    { fun c -> let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let m = mf () in
      let x = $1 c in
      match (m.start, m.tstart) with
      | (None, None) -> {m with start = Some x}
      | _ -> error x.at "multiple start/tstart sections" }
  | tstart module_fields
    { fun c -> let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let m = mf () in
      let x = $1 c in
      match (m.start, m.tstart) with
      | (None, None) -> {m with tstart = Some x}
      | _ -> error x.at "multiple start/tstart sections" }
  | import module_fields
    { fun c -> let imf = $1 c in let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let im = imf () in let m = mf () in
      {m with imports = im :: m.imports} }
  | timport module_fields
    { fun c -> let imf = $1 c in let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let im = imf () in let m = mf () in
      {m with timports = im :: m.timports} }
  | export module_fields
    { fun c -> let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let m = mf () in
      {m with exports = $1 c :: m.exports} }
  | texport module_fields
    { fun c -> let mff = $2 c in
      fun () -> let mf = mff () in
      fun () -> let m = mf () in
      {m with texports = $1 c :: m.texports} }

module_var_opt :
  | /* empty */ { None }
  | VAR { Some ($1 @@ at ()) }  /* Sugar */

module_ :
  | LPAR MODULE module_var_opt module_fields RPAR
    { $3, Textual ($4 (empty_context ()) () () @@ at ()) @@ at () }

inline_module :  /* Sugar */
  | module_fields { Textual ($1 (empty_context ()) () () @@ at ()) @@ at () }

inline_module1 :  /* Sugar */
  | module_fields1 { Textual ($1 (empty_context ()) () () @@ at ()) @@ at () }


/* Scripts */

script_var_opt :
  | /* empty */ { None }
  | VAR { Some ($1 @@ at ()) }  /* Sugar */

script_module :
  | module_ { $1 }
  | LPAR MODULE module_var_opt BIN string_list RPAR
    { $3, Encoded ("binary:" ^ string_of_pos (at()).left, $5) @@ at() }
  | LPAR MODULE module_var_opt QUOTE string_list RPAR
    { $3, Quoted ("quote:" ^ string_of_pos (at()).left, $5) @@ at() }

action :
  | LPAR INVOKE module_var_opt name literal_list RPAR
    { Invoke ($3, $4, $5) @@ at () }
  | LPAR TINVOKE module_var_opt name literal_list RPAR
    { TInvoke ($3, $4, $5) @@ at () }
  | LPAR GET module_var_opt name RPAR
    { Get ($3, $4) @@ at() }
  | LPAR TGET module_var_opt name RPAR
    { TGet ($3, $4) @@ at() }

assertion :
  | LPAR ASSERT_MALFORMED script_module STRING RPAR
    { AssertMalformed (snd $3, $4) @@ at () }
  | LPAR ASSERT_INVALID script_module STRING RPAR
    { AssertInvalid (snd $3, $4) @@ at () }
  | LPAR ASSERT_UNLINKABLE script_module STRING RPAR
    { AssertUnlinkable (snd $3, $4) @@ at () }
  | LPAR ASSERT_TRAP script_module STRING RPAR
    { AssertUninstantiable (snd $3, $4) @@ at () }
  | LPAR ASSERT_RETURN action result_list RPAR { AssertReturn ($3, $4) @@ at () }
  | LPAR ASSERT_TRAP action STRING RPAR { AssertTrap ($3, $4) @@ at () }
  | LPAR ASSERT_EXHAUSTION action STRING RPAR { AssertExhaustion ($3, $4) @@ at () }

cmd :
  | action { Action $1 @@ at () }
  | assertion { Assertion $1 @@ at () }
  | script_module { Module (fst $1, snd $1) @@ at () }
  | LPAR REGISTER  name module_var_opt RPAR { Register  ($3, $4) @@ at () }
  | LPAR TREGISTER name module_var_opt RPAR { TRegister ($3, $4) @@ at () }
  | meta { Meta $1 @@ at () }

cmd_list :
  | /* empty */ { [] }
  | cmd cmd_list { $1 :: $2 }

meta :
  | LPAR SCRIPT script_var_opt cmd_list RPAR { Script ($3, $4) @@ at () }
  | LPAR INPUT script_var_opt STRING RPAR { Input ($3, $4) @@ at () }
  | LPAR OUTPUT script_var_opt STRING RPAR { Output ($3, Some $4) @@ at () }
  | LPAR OUTPUT script_var_opt RPAR { Output ($3, None) @@ at () }

literal_num :
  | LPAR CONST num RPAR { snd (num $2 $3) }

literal_vec :
  | LPAR VEC_CONST VEC_SHAPE num_list RPAR { snd (vec $2 $3 $4 (at ())) }

literal_ref :
  | LPAR REF_NULL heap_type RPAR { Value.NullRef ($3 (empty_context ())) }
  | LPAR REF_HOST NAT RPAR { Script.HostRef (nat32 $3 (ati 3)) }
  | LPAR REF_EXTERN NAT RPAR { Extern.ExternRef  (Script.HostRef (nat32 $3 (ati 3))) }

literal_tref :
  | LPAR TREF_NULL theap_type RPAR { Value.NullTRef ($3 (empty_context ())) }
  | LPAR TREF_HOST NAT RPAR { Script.HostTRef (TPermNone, (nat32 $3 (ati 3))) }
  | LPAR TREF_TEXTERN NAT RPAR { Extern.ExternTRef (Script.HostTRef (TPermNone, (nat32 $3 (ati 3)))) }

literal :
  | literal_num  { Value.Num  $1 @@ at () }
  | literal_vec  { Value.Vec  $1 @@ at () }
  | literal_ref  { Value.Ref  $1 @@ at () }
  | literal_tref { Value.TRef $1 @@ at () }

literal_list :
  | /* empty */ { [] }
  | literal literal_list { $1 :: $2 }

numpat :
  | num { fun sh -> vec_lane_lit sh $1.it $1.at }
  | NAN { fun sh -> vec_lane_nan sh $1 (ati 3) }

numpat_list:
  | /* empty */ { [] }
  | numpat numpat_list { $1 :: $2 }

result :
  | literal_num { NumResult (NumPat ($1 @@ at())) @@ at () }
  | LPAR CONST NAN RPAR { NumResult (NanPat (nanop $2 ($3 @@ ati 3))) @@ at () }
  | literal_ref  { RefResult  (RefPat  ($1 @@ at ())) @@ at () }
  | literal_tref { TRefResult (TRefPat ($1 @@ at ())) @@ at () }
  | LPAR REF RPAR { RefResult (RefTypePat AnyHT) @@ at () }
  | LPAR REF_EQ   RPAR { RefResult  (RefTypePat  EqHT ) @@ at () }
  | LPAR TREF_TEQ RPAR { TRefResult (TRefTypePat (TPermNone, TEqHT)) @@ at () }
  | LPAR REF_I31 RPAR { RefResult (RefTypePat I31HT) @@ at () }
  | LPAR TREF_TI31 RPAR { TRefResult (TRefTypePat (TPermNone, TI31HT)) @@ at () }
  | LPAR REF_STRUCT   RPAR { RefResult  (RefTypePat StructHT) @@ at () }
  | LPAR TREF_TSTRUCT RPAR { TRefResult (TRefTypePat (TPermNone, TStructHT)) @@ at () }
  | LPAR REF_ARRAY   RPAR { RefResult  (RefTypePat   ArrayHT) @@ at () }
  | LPAR TREF_TARRAY RPAR { TRefResult (TRefTypePat (TPermNone, TArrayHT)) @@ at () }
  | LPAR REF_NULL  RPAR { RefResult  NullPat  @@ at () }
  | LPAR TREF_NULL RPAR { TRefResult TNullPat @@ at () }
  | LPAR REF_FUNC   RPAR { RefResult  (RefTypePat  FuncHT ) @@ at () }
  | LPAR TREF_TFUNC RPAR { TRefResult (TRefTypePat (TPermNone, TFuncHT)) @@ at () }
  | LPAR REF_EXTERN   RPAR { RefResult  (RefTypePat  ExternHT ) @@ at () }
  | LPAR TREF_TEXTERN RPAR { TRefResult (TRefTypePat (TPermNone, TExternHT)) @@ at () }
  | LPAR VEC_CONST VEC_SHAPE numpat_list RPAR
    { if V128.num_lanes $3 <> List.length $4 then
        error (at ()) "wrong number of lane literals";
      VecResult (VecPat (Value.V128 ($3, List.map (fun lit -> lit $3) $4))) @@ at () }

result_list :
  | /* empty */ { [] }
  | result result_list { $1 :: $2 }

script :
  | cmd_list EOF { $1 }
  | inline_module1 EOF { [Module (None, $1) @@ at ()] }  /* Sugar */

script1 :
  | cmd { [$1] }

module1 :
  | module_ EOF { $1 }
  | inline_module EOF { None, $1 }  /* Sugar */
%%
