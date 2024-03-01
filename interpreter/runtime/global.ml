open Types
open Value

type global = {ty : global_type; mutable content : value}
type t = global

type tglobal = {tty : global_type; mutable tcontent : value; ginfo : granule_info}
type tt = tglobal

exception Type
exception NotMutable

let alloc (GlobalT (_mut, t, kind) as ty) v =
  assert (kind = BaseGlobal);
  assert Free.((val_type t).types = Set.empty);
  if not (Match.match_val_type [] (type_of_value v) t) then raise Type;
  {ty; content = v}

let talloc (GlobalT (_mut, t, kind) as tty) v =
  assert (kind = TxnGlobal);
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
  let GlobalT (mut, t, kind) = glob.ty in
  assert (kind = BaseGlobal);
  if mut <> Var then raise NotMutable;
  if not (Match.match_val_type [] (type_of_value v) t) then raise Type;
  glob.content <- v

let tstore glob v =
  let GlobalT (mut, t, kind) = glob.tty in
  assert (kind = TxnGlobal);
  if mut <> Var then raise NotMutable;
  if not (Match.match_val_type [] (type_of_value v) t) then raise Type;
  glob.tcontent <- v

