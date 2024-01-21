open Types
open Value

type size = int32
type index = int32
type count = int32

type table = {mutable ty : table_type; mutable content : ref_ array}
type t = table

type ttable = {mutable tty : ttable_type; mutable tcontent : tref_ array;
               mutable ginfo : granule_info_array; sz_ginfo : granule_info}
type tt = ttable

let ttable_gsize = !Flags.ttable_granule

let ttable_gidx idx = Int32.of_int (idx / ttable_gsize)
let ttable_base_idx gidx = Int32.mul gidx (Int32.of_int ttable_gsize)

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
  let ginfo = new_granule_info_array (Int32.to_int lim.min) ttable_gsize in
  let sz_ginfo = new_granule_info () in
  {tty; tcontent = create lim.min r; ginfo; sz_ginfo}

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
  let gafter = new_granule_info_array (Int32.to_int new_size) ttable_gsize in
  let gdim = Array.length tab.ginfo in
  Array.blit tab.ginfo 0 gafter 0 gdim;
  tab.tty <- TTableT (lim', t);
  tab.tcontent <- after;
  tab.ginfo <- gafter

let trestore tab old_size r =
  let TTableT (lim, t) = tab.tty in
  assert (lim.min = tsize tab);
  let curr_size = Array.length tab.tcontent in
  (* TODO: change error below to something else *)
  if I32.gt_u old_size (Int32.of_int curr_size) then raise SizeOverflow else
  let lim' = {lim with min = old_size} in
  let after = create old_size r in
  Array.blit tab.tcontent 0 after 0 (Int32.to_int old_size);
  let gafter = new_granule_info_array (Int32.to_int old_size) ttable_gsize in
  let gdim = Array.length gafter in
  Array.blit tab.ginfo 0 gafter 0 gdim;
  tab.tty <- TTableT (lim', t);
  tab.tcontent <- after;
  tab.ginfo <- gafter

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

let ttable_ginfo tab idx =
  Array.get tab.ginfo (Int32.to_int (ttable_gidx idx))

let ttable_sz_ginfo tab = tab.sz_ginfo

let ttable_get_granule_data tab gidx =
  let base = ttable_base_idx gidx in
  (* formula below is careful about the size of the last granule *)
  Lib.Array32.init (Int32.min (Int32.of_int ttable_gsize) (Int32.sub (tsize tab) base))
    (fun i -> Lib.Array32.get tab.tcontent (Int32.add base (Int32.of_int i)))

let ttable_set_granule_data tab gidx data =
  let base = ttable_base_idx gidx in
  Lib.Array32.blit data 0l
                   tab.tcontent base
                   (Lib.Array32.length data)

type granule += GranuleTable of ttable * int32

let granule_of_ttable tab idx =
  GranuleTable (tab, ttable_gidx idx)

type granule += GranuleTableSize of ttable

let granule_of_ttable_size tab = GranuleTableSize tab

type undo += UndoTable of ttable * int32 * tref_ array

let undo_of_table tab idx =
  let gidx = ttable_gidx idx in
  UndoTable (tab, gidx, ttable_get_granule_data tab gidx)

type undo += UndoTableSize of ttable * int32 * tref_

let undo_of_table_size tab r =
  UndoTableSize (tab, tsize tab, r)
