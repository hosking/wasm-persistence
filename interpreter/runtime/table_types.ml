open Types
open Value

exception SizeOverflow
exception OutOfMemory

type size = int32
type index = int32
type count = int32

type table = {mutable ty : table_type; mutable content : ref_ array}
type t = table

type ttable = {mutable ty : table_type; mutable tcontent : tref_ array;
               mutable ginfo : granule_info_array; sz_ginfo : granule_info}
type tt = ttable

let ttable_gsize = !Flags.ttable_granule

let ttable_gidx idx = Int32.of_int (idx / ttable_gsize)
let ttable_base_idx gidx = Int32.mul gidx (Int32.of_int ttable_gsize)

let tsize tab =
  Lib.Array32.length tab.tcontent

type granule += GranuleTable of ttable * int32

type granule += GranuleTableSize of ttable

let create size r =
  try Lib.Array32.make size r
  with Out_of_memory | Invalid_argument _ -> raise OutOfMemory

let trestore tab old_size r =
  let TableT (lim, t) = (tab : ttable).ty in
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
  tab.ty <- TableT (lim', t);
  tab.tcontent <- after;
  tab.ginfo <- gafter

let ttable_set_granule_data tab gidx data =
  let base = ttable_base_idx gidx in
  Lib.Array32.blit data 0l
                   tab.tcontent base
                   (Lib.Array32.length data)

type undo += UndoTable of ttable * int32 * tref_ array

type undo += UndoTableSize of ttable * int32 * tref_

