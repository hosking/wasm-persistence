open Types
open Bigarray
open Lib.Bigarray
open Value

exception SizeOverflow
exception SizeLimit
exception OutOfMemory

type size = int32  (* number of pages *)
type address = int64
type offset = int32
type count = int32

type memory' = (int, int8_unsigned_elt, c_layout) Array1.t
type memory = {mutable ty : memory_type; mutable content : memory'}
type t = memory

type tmemory = {mutable tty : memory_type; mutable tcontent : memory';
                mutable ginfo : granule_info_array; sz_ginfo : granule_info}
type tt = tmemory

type granule += GranuleMemory of tmemory * int
type granule += GranuleMemorySize of tmemory

type undo += UndoMemory of tmemory * int * memory'
type undo += UndoMemorySize of tmemory * int32

let tmemory_gsize = !Flags.tmemory_granule

let tmemory_gidx idx = idx / tmemory_gsize
let tmemory_base_idx gidx = Int64.of_int (gidx * tmemory_gsize)

let tbound mem =
  Array1_64.dim mem.tcontent

let page_size = 0x10000L (* 64 KiB *)

let valid_limits {min; max} =
  match max with
  | None -> true
  | Some m -> I32.le_u min m

let create n =
  if I32.gt_u n 0x10000l then raise SizeOverflow else
  try
    let size = Int64.(mul (of_int32 n) page_size) in
    let mem = Array1_64.create Int8_unsigned C_layout size in
    Array1.fill mem 0;
    mem
  with Out_of_memory -> raise OutOfMemory

let tsize mem =
  Int64.(to_int32 (div (tbound mem) page_size))

let tmemory_set_granule_data mem gidx data =
  let base = tmemory_base_idx gidx in
  let dim = Array1_64.dim data in
  Array1.blit (Array1_64.sub data 0L dim)
              (Array1_64.sub mem.tcontent base dim)

let trestore mem old_size =
  let lim = (match mem.tty with
    | TMemoryT lim -> lim
    | _ -> assert false) in
  assert (lim.min = tsize mem);
  let curr_size = lim.min in
  (* TODO: use a more sensible error in the line below *)
  if I32.gt_u old_size curr_size then raise SizeOverflow else
  let lim' = {lim with min = old_size} in
  if not (valid_limits lim') then raise SizeLimit else
  let after = create old_size in
  let dim = Array1_64.dim after in
  Array1.blit (Array1_64.sub mem.tcontent 0L dim) (Array1_64.sub after 0L dim);
  let gafter = new_granule_info_array (Int64.to_int dim) tmemory_gsize in
  let gdim = Array.length gafter in
  Array.blit mem.ginfo 0 gafter 0 gdim;
  mem.tty <- TMemoryT lim';
  mem.tcontent <- after;
  mem.ginfo <- gafter

