open Types
open Value

type size = int32
type index = int32
type count = int32

type table = {mutable ty : table_type; mutable content : ref_ array}
type t = table

type ttable = {mutable tty : ttable_type; mutable tcontent : tref_ array}
type tt = ttable

exception Type
exception Bounds
exception SizeOverflow
exception SizeLimit
exception OutOfMemory

let valid_limits {min; max} =
  match max with
  | None -> true
  | Some m -> I32.le_u min m

let create size r =
  try Lib.Array32.make size r
  with Out_of_memory | Invalid_argument _ -> raise OutOfMemory

let alloc (TableT (lim, t) as ty) r =
  assert Free.((ref_type t).types = Set.empty);
  if not (valid_limits lim) then raise Type;
  {ty; content = create lim.min r}

let talloc (TTableT (lim, t) as tty) r =
  assert Free.((tref_type t).types = Set.empty);
  if not (valid_limits lim) then raise Type;
  {tty; tcontent = create lim.min r}

let size tab =
  Lib.Array32.length tab.content

let tsize tab =
  Lib.Array32.length tab.tcontent

let type_of tab =
  tab.ty

let ttype_of tab =
  tab.tty

let grow tab delta r =
  let TableT (lim, t) = tab.ty in
  assert (lim.min = size tab);
  let old_size = lim.min in
  let new_size = Int32.add old_size delta in
  if I32.gt_u old_size new_size then raise SizeOverflow else
  let lim' = {lim with min = new_size} in
  if not (valid_limits lim') then raise SizeLimit else
  let after = create new_size r in
  Array.blit tab.content 0 after 0 (Array.length tab.content);
  tab.ty <- TableT (lim', t);
  tab.content <- after

let tgrow tab delta r =
  let TTableT (lim, t) = tab.tty in
  assert (lim.min = tsize tab);
  let old_size = lim.min in
  let new_size = Int32.add old_size delta in
  if I32.gt_u old_size new_size then raise SizeOverflow else
  let lim' = {lim with min = new_size} in
  if not (valid_limits lim') then raise SizeLimit else
  let after = create new_size r in
  Array.blit tab.tcontent 0 after 0 (Array.length tab.tcontent);
  tab.tty <- TTableT (lim', t);
  tab.tcontent <- after

let load tab i =
  if i < 0l || i >= Lib.Array32.length tab.content then raise Bounds;
  Lib.Array32.get tab.content i

let tload tab i =
  if i < 0l || i >= Lib.Array32.length tab.tcontent then raise Bounds;
  Lib.Array32.get tab.tcontent i

let store tab i r =
  let TableT (lim, t) = tab.ty in
  if not (Match.match_ref_type [] (type_of_ref r) t) then raise Type;
  if i < 0l || i >= Lib.Array32.length tab.content then raise Bounds;
  Lib.Array32.set tab.content i r

let tstore tab i r =
  let TTableT (lim, t) = tab.tty in
  if not (Match.match_tref_type [] (type_of_tref r) t) then raise Type;
  if i < 0l || i >= Lib.Array32.length tab.tcontent then raise Bounds;
  Lib.Array32.set tab.tcontent i r

let blit tab offset rs =
  let data = Array.of_list rs in
  let len = Lib.Array32.length data in
  if offset < 0l || offset > Int32.sub (Lib.Array32.length tab.content) len then raise Bounds;
  Lib.Array32.blit data 0l tab.content offset len
