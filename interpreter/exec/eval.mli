open Value
open Instance

exception Link of Source.region * string
exception Trap of Source.region * string
exception Crash of Source.region * string
exception Exhaustion of Source.region * string

type 'a stack = 'a list
type admin_instr
type config

val init : Ast.module_ -> extern list -> textern list -> module_inst (* raises Link, Trap *)
val invoke  : func_inst  -> value list -> value list (* raises Trap *)
val tinvoke : tfunc_inst -> value list -> value list (* raises Trap *)
val config : module_inst -> value stack -> admin_instr list -> int -> config
val eval : config -> value stack
