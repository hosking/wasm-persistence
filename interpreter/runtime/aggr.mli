open Types
open Value

type field =
  | ValField of value ref
  | PackField of Pack.pack_size * int ref

val restore_fields : field list -> field list -> unit

type struct_ = Struct of def_type * field list
type array_ = Array of def_type * field list

type tstruct_ = TStruct of def_type * field list * granule_info
type tarray_ = TArray of def_type * field list * granule_info

type ref_ += StructRef of struct_
type ref_ += ArrayRef of array_

type tref_ += TStructRef of tstruct_
type tref_ += TArrayRef of tarray_

type granule += GranuleStruct of tref_
type granule += GranuleArray  of tref_

val tref_version : tref_ -> int

type undo += UndoStruct of tref_ * field list
type undo += UndoArray  of tref_ * field list

val undo_of_struct : tref_ -> undo
val undo_of_array  : tref_ -> undo

val granule_of_struct : tref_ -> granule
val granule_of_array  : tref_ -> granule

val alloc_struct : def_type -> value list -> struct_
val alloc_array : def_type -> value list -> array_

val alloc_tstruct : def_type -> value list -> tstruct_
val alloc_tarray : def_type -> value list -> tarray_

val type_of_struct : struct_ -> def_type
val type_of_array : array_ -> def_type

val type_of_tstruct : tstruct_ -> def_type
val type_of_tarray : tarray_ -> def_type

val read_field  : field -> Pack.extension option -> value  (* raises Failure *)
val tread_field : field -> Pack.extension option -> value  (* raises Failure *)
val write_field  : field -> value -> unit  (* raises Falure *)
val twrite_field : field -> value -> unit  (* raises Falure *)

val array_length  : array_  -> int32
val tarray_length : tarray_ -> int32
