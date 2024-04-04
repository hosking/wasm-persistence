open Value
open Instance
open Types

exception Link of Source.region * string
exception Trap of Source.region * string
exception Crash of Source.region * string
exception Exhaustion of Source.region * string

type 'a stack = 'a list
type admin_instr

type frame =
{
  inst : module_inst;
  locals : value option ref list;
  local_types : val_type list;
}
type code = value stack * admin_instr list
type config =
{
  frame : frame;
  code : code;
  budget : int;  (* to model stack overflow *)
  tid : int;  (* transaction id; 0 means none *)
}


val init : Ast.module_ -> extern list -> module_inst (* raises Link, Trap *)
val invoke  : func_inst -> value list -> value list (* raises Trap *)
val tinvoke : func_inst -> value list -> int -> value list (* raises Trap *)
val config : module_inst -> value stack -> admin_instr list -> int -> config
val eval : config -> value stack
