open Types
open Value

type field =
  | ValField of value ref
  | PackField of Pack.pack_size * int ref

type struct_ = Struct of def_type * field list
type array = Array of def_type * field list

type txn_info

type tstruct_ = TStruct of def_type * field list * txn_info
type tarray = TArray of def_type * field list * txn_info

type ref_ += StructRef of struct_
type ref_ += ArrayRef of array

type tref_ += TStructRef of tstruct_
type tref_ += TArrayRef of tarray

val alloc_struct : def_type -> value list -> struct_
val alloc_array : def_type -> value list -> array

val alloc_tstruct : def_type -> value list -> tstruct_
val alloc_tarray : def_type -> value list -> tarray

val type_of_struct : struct_ -> def_type
val type_of_array : array -> def_type

val type_of_tstruct : tstruct_ -> def_type
val type_of_tarray : tarray -> def_type

val read_field  : field -> Pack.extension option -> value  (* raises Failure *)
val tread_field : field -> Pack.extension option -> value  (* raises Failure *)
val write_field  : field -> value -> unit  (* raises Falure *)
val twrite_field : field -> value -> unit  (* raises Falure *)

val array_length  : array  -> int32
val tarray_length : tarray -> int32
