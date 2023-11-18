open Types


(* Context *)

type context = def_type list


(* Extremas *)

val top_of_heap_type : context -> heap_type -> heap_type
val bot_of_heap_type : context -> heap_type -> heap_type
val top_of_str_type : context -> str_type -> heap_type
val bot_of_str_type : context -> str_type -> heap_type

val top_of_theap_type : context -> theap_type -> theap_type
val bot_of_theap_type : context -> theap_type -> theap_type
val top_of_tstr_type : context -> tstr_type -> theap_type
val bot_of_tstr_type : context -> tstr_type -> theap_type

(*
val top_of_all_heap_type : context -> all_heap_type -> all_heap_type
val bot_of_all_heap_type : context -> all_heap_type -> all_heap_type
*)

(* Subtyping *)

val match_num_type : context -> num_type -> num_type -> bool
val match_ref_type : context -> ref_type -> ref_type -> bool
val match_val_type : context -> val_type -> val_type -> bool

val match_tref_type : context -> tref_type -> tref_type -> bool

val match_result_type : context -> result_type -> result_type -> bool

val match_storage_type : context -> storage_type -> storage_type -> bool

val match_str_type  : context -> str_type  -> str_type  -> bool
val match_tstr_type : context -> tstr_type -> tstr_type -> bool

val match_all_str_type : context -> all_str_type -> all_str_type -> bool

val match_def_type  : context -> def_type  -> def_type  -> bool

val match_func_type  : context -> func_type  -> func_type  -> bool
val match_tfunc_type : context -> tfunc_type -> tfunc_type -> bool

val match_table_type  : context -> table_type  -> table_type  -> bool
val match_memory_type : context -> memory_type -> memory_type -> bool
val match_global_type : context -> global_type -> global_type -> bool

val match_extern_type : context -> extern_type -> extern_type -> bool

val match_ttable_type  : context -> ttable_type  -> ttable_type  -> bool
val match_tmemory_type : context -> tmemory_type -> tmemory_type -> bool
val match_tglobal_type : context -> tglobal_type -> tglobal_type -> bool

val match_textern_type : context -> textern_type -> textern_type -> bool
