open Types
open Value
open Table_types

exception Type
exception Bounds
exception SizeLimit

let valid_limits {min; max} =
  match max with
  | None -> true
  | Some m -> I32.le_u min m

let alloc (TableT (lim, t) as ty) r =
  assert Free.((ref_type (val_as_ref_type t)).types = Set.empty);
  if not (valid_limits lim) then raise Type;
  {ty; content = create lim.min r}

let talloc (TableT (lim, t) as ty) r =
  assert Free.((tref_type (val_as_tref_type t)).types = Set.empty);
  if not (valid_limits lim) then raise Type;
  let ginfo = new_granule_info_array (Int32.to_int lim.min) ttable_gsize in
  let sz_ginfo = new_granule_info () in
  {ty; tcontent = create lim.min r; ginfo; sz_ginfo}

let size tab =
  Lib.Array32.length tab.content

let type_of (tab : table) =
  tab.ty

let ttype_of (tab : ttable) =
  tab.ty

let granule_of_ttable tab idx =
  GranuleTable (tab, ttable_gidx idx)

let granule_of_ttable_size tab = GranuleTableSize tab

let grow (tab : table) delta r =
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

let tgrow (tab : ttable) delta r tid =
  let TableT (lim, t) = tab.ty in
  assert (lim.min = tsize tab);
  let old_size = lim.min in
  let new_size = Int32.add old_size delta in
  if I32.gt_u old_size new_size then raise SizeOverflow else
  let lim' = {lim with min = new_size} in
  if not (valid_limits lim') then raise SizeLimit else
  let after = create new_size r in
  Array.blit tab.tcontent 0 after 0 (Array.length tab.tcontent);
  let gafter = new_granule_info_array (Int32.to_int new_size) ttable_gsize in
  let ngs = Array.length gafter in
  let gdim = Array.length tab.ginfo in
  Array.blit tab.ginfo 0 gafter 0 gdim;
  for gidx = gdim to (ngs - 1) do
    let gr = Array.get gafter gidx in
    let tok = mk_cc_token Write gr in
    Txns.add_granule_direct (GranuleTable (tab, (Int32.of_int gidx))) tid tok (Array.get gafter gidx)
  done;
  tab.ty <- TableT (lim', t);
  tab.tcontent <- after;
  tab.ginfo <- gafter

let load tab i =
  if i < 0l || i >= Lib.Array32.length tab.content then raise Bounds;
  Lib.Array32.get tab.content i

let tload tab i =
  if i < 0l || i >= Lib.Array32.length tab.tcontent then raise Bounds;
  Lib.Array32.get tab.tcontent i

let store (tab : table) i r =
  let TableT (lim, t) = tab.ty in
  if not (val_is_ref_type t) then raise Type;
  if not (Match.match_ref_type [] (type_of_ref r) (val_as_ref_type t)) then raise Type;
  if i < 0l || i >= Lib.Array32.length tab.content then raise Bounds;
  Lib.Array32.set tab.content i r

let tstore (tab : ttable) i r =
  let TableT (lim, t) = tab.ty in
  if not (val_is_tref_type t) then raise Type;
  if not (Match.match_tref_type [] (type_of_tref r) (val_as_tref_type t)) then raise Type;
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

let undo_of_table tab idx =
  let gidx = ttable_gidx idx in
  UndoTable (tab, gidx, ttable_get_granule_data tab gidx)

let undo_of_table_size tab r =
  UndoTableSize (tab, tsize tab, r)
