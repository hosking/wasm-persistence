open Types
open Value

type field =
  | ValField of value ref
  | PackField of Pack.pack_size * int ref

let copy_field = function
  | ValField vr -> ValField (ref !vr)
  | PackField (sz, ri) -> PackField (sz, ref !ri)

let restore_field fld saved =
  match (fld, saved) with
  | (ValField vr), (ValField vr') -> vr := !vr'
  | (PackField (sz,ri)), (PackField (sz',ri')) -> ri := !ri'
  | _ -> ()  (* TODO: throw an error! *)

let restore_fields flds saved_flds =
  List.iteri (fun idx fld -> restore_field fld (List.nth saved_flds idx)) flds

type struct_  = Struct  of def_type * field list
type tstruct_ = TStruct of def_type * field list * granule_info
type array_  = Array  of def_type * field list
type tarray_ = TArray of def_type * field list * granule_info

type ref_ += StructRef of struct_
type ref_ += ArrayRef of array_

type tref_ += TStructRef of tstruct_
type tref_ += TArrayRef of tarray_

type granule += GranuleStruct of tref_
type granule += GranuleArray  of tref_

let granule_of_struct = function
  | ((TStructRef s) as r) -> GranuleStruct r
  | _ -> GranuleNone  (* TODO: throw error *)

let granule_of_array = function
  | ((TArrayRef s) as r) -> GranuleArray r
  | _ -> GranuleNone  (* TODO: throw error *)

let tref_version tr =
  match tr with
  | TStructRef (TStruct (dt, flds, v)) -> !v
  | TArrayRef  (TArray  (dt, flds, v)) -> !v
  | _ -> -2  (* TODO put something more reasonable here *)

type undo += UndoStruct of tref_ * field list
type undo += UndoArray  of tref_ * field list

let undo_of_struct = function
  | ((TStructRef (TStruct (dt, flds, gi))) as r) ->
    UndoStruct (r, List.map (fun fld -> copy_field fld) flds)
  | _ -> UndoNone  (* TODO: throw error *)

let undo_of_array = function
  | ((TArrayRef (TArray (dt, flds, gi))) as r) ->
    UndoArray (r, List.map (fun fld -> copy_field fld) flds)
  | _ -> UndoNone  (* TODO: throw error *)

let gap sz = 32 - 8 * Pack.packed_size sz
let wrap sz i = Int32.(to_int (logand i (shift_right_logical (-1l) (gap sz))))
let extend_u sz i = Int32.of_int i
let extend_s sz i = Int32.(shift_right (shift_left (of_int i) (gap sz)) (gap sz))

let alloc_field ft v =
  let FieldT (_mut, st) = ft in
  match st, v with
  | ValStorageT _, v -> ValField (ref v)
  | PackStorageT sz, Num (I32 i) -> PackField (sz, ref (wrap sz i))
  | _, _ -> failwith "alloc_field"

let write_field fld v =
  match fld, v with
  | ValField vr, v -> vr := v
  | PackField (sz, ir), Num (I32 i) -> ir := wrap sz i
  | _, _ -> failwith "write_field"

let twrite_field fld v =
  match fld, v with
  | ValField vr, v -> vr := v
  | PackField (sz, ir), Num (I32 i) -> ir := wrap sz i
  | _, _ -> failwith "twrite_field"

let read_field fld exto =
  match fld, exto with
  | ValField vr, None -> !vr
  | PackField (sz, ir), Some Pack.ZX -> Num (I32 (extend_u sz !ir))
  | PackField (sz, ir), Some Pack.SX -> Num (I32 (extend_s sz !ir))
  | _, _ -> failwith "read_field"

let tread_field fld exto =
  match fld, exto with
  | ValField vr, None -> !vr
  | PackField (sz, ir), Some Pack.ZX -> Num (I32 (extend_u sz !ir))
  | PackField (sz, ir), Some Pack.SX -> Num (I32 (extend_s sz !ir))
  | _, _ -> failwith "read_field"

let array_length  (Array  (_, fs)) = Lib.List32.length fs
let tarray_length (TArray (_, fs, _)) = Lib.List32.length fs


let alloc_struct dt vs =
  assert Free.((def_type dt).types = Set.empty);
  let StructT fts = as_struct_str_type (as_str_type (expand_def_type dt)) in
  Struct (dt, List.map2 alloc_field fts vs)

let alloc_tstruct dt vs =
  assert Free.((def_type dt).types = Set.empty);
  let TStructT fts = as_tstruct_str_type (as_tstr_type (expand_def_type dt)) in
  TStruct (dt, List.map2 alloc_field fts vs, new_granule_info ())

let alloc_array dt vs =
  assert Free.((def_type dt).types = Set.empty);
  let ArrayT ft = as_array_str_type (as_str_type (expand_def_type dt)) in
  Array (dt, List.map (alloc_field ft) vs)

let alloc_tarray dt vs =
  assert Free.((def_type dt).types = Set.empty);
  let TArrayT ft = as_tarray_str_type (as_tstr_type (expand_def_type dt)) in
  TArray (dt, List.map (alloc_field ft) vs, new_granule_info ())


let type_of_struct (Struct (dt, _)) = dt
let type_of_array  (Array  (dt, _)) = dt

let () =
  let type_of_ref' = !Value.type_of_ref' in
  Value.type_of_ref' := function
    | StructRef s -> IHT (DefHT (type_of_struct s))
    | ArrayRef a -> IHT (DefHT (type_of_array a))
    | r -> type_of_ref' r


let type_of_tstruct (TStruct (dt, _, _)) = dt
let type_of_tarray  (TArray  (dt, _, _)) = dt

let () =
  let type_of_tref' = !Value.type_of_tref' in
  Value.type_of_tref' := function
    | TStructRef s -> TIHT (DefHT (type_of_tstruct s))
    | TArrayRef a -> TIHT (DefHT (type_of_tarray a))
    | r -> type_of_tref' r


let string_of_field = function
  | ValField vr -> string_of_value !vr
  | PackField (_, ir) -> string_of_int !ir

let string_of_fields nest fs =
  if fs = [] then "" else
  if !nest > 0 then " ..." else
  let fs', ell =
    if List.length fs > 5
    then Lib.List.take 5 fs, ["..."]
    else fs, []
  in " " ^ String.concat " " (List.map string_of_field fs' @ ell)

let string_of_opt_ti = function
  | Some version -> "(" ^ string_of_int !version ^ ")"
  | None -> ""

let string_of_aggr name nest fs opt_ti =
  Fun.protect (fun () -> incr nest; "(" ^ name ^ string_of_fields nest fs ^ string_of_opt_ti opt_ti ^ ")")
    ~finally:(fun () -> decr nest)

let () =
  let string_of_ref' = !Value.string_of_ref' in
  let nest = ref 0 in
  Value.string_of_ref' := function
    | StructRef (Struct (_, fs)) -> string_of_aggr "struct" nest fs None
    | ArrayRef (Array (_, fs)) -> string_of_aggr "array" nest fs None
    | r -> string_of_ref' r

let () =
  let string_of_tref' = !Value.string_of_tref' in
  let nest = ref 0 in
  Value.string_of_tref' := function
    | TStructRef (TStruct (_, fs, ti)) -> string_of_aggr "tstruct" nest fs (Some ti)
    | TArrayRef (TArray (_, fs, ti)) -> string_of_aggr "tarray" nest fs (Some ti)
    | r -> string_of_tref' r
