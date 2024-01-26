open Types
open Value

type global = {ty : global_type; mutable content : value}
type t = global

type tglobal = {tty : tglobal_type; mutable tcontent : value; ginfo : granule_info}
type tt = tglobal

exception Type
exception NotMutable

let alloc (GlobalT (_mut, t) as ty) v =
  assert Free.((val_type t).types = Set.empty);
  if not (Match.match_val_type [] (type_of_value v) t) then raise Type;
  {ty; content = v}

let talloc (TGlobalT (_mut, t) as tty) v =
  assert Free.((val_type t).types = Set.empty);
  if not (Match.match_val_type [] (type_of_value v) t) then raise Type;
  let ginfo = new_granule_info () in
  {tty; tcontent = v; ginfo = ginfo}

let type_of glob =
  glob.ty

let ttype_of glob =
  glob.tty

let tglobal_ginfo tg = tg.ginfo

let tglobal_get_granule_data tg = tg.tcontent
let tglobal_set_granule_data tg v = tg.tcontent <- v

type granule += GranuleGlobal of tglobal

let granule_of_tglobal tg = GranuleGlobal tg

type undo += UndoGlobal of tglobal * value

let undo_of_global tg = UndoGlobal (tg, tg.tcontent)

let load glob =
  glob.content

let tload glob =
  glob.tcontent

let store glob v =
  let GlobalT (mut, t) = glob.ty in
  if mut <> Var then raise NotMutable;
  if not (Match.match_val_type [] (type_of_value v) t) then raise Type;
  glob.content <- v

let tstore glob v =
  let TGlobalT (mut, t) = glob.tty in
  if mut <> Var then raise NotMutable;
  if not (Match.match_val_type [] (type_of_value v) t) then raise Type;
  glob.tcontent <- v

