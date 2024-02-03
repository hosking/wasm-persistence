open Types
open Bigarray
open Lib.Bigarray
open Value
open Memory_types

module MemConflict = Error.Make ()

exception MemConflict = MemConflict.Error

(*
type size = int32  (* number of pages *)
type address = int64
type offset = int32
type count = int32

type memory' = (int, int8_unsigned_elt, c_layout) Array1.t
type memory = {mutable ty : memory_type; mutable content : memory'}
type t = memory

type tmemory = {mutable tty : tmemory_type; mutable tcontent : memory';
                mutable ginfo : granule_info_array; sz_ginfo : granule_info}
type tt = tmemory
*)

(*
let tmemory_gsize = !Flags.tmemory_granule

let tmemory_gidx idx = idx / tmemory_gsize
let tmemory_base_idx gidx = Int64.of_int (gidx * tmemory_gsize)
*)

exception Type = Value.Type
exception Bounds
(*
exception SizeOverflow
exception SizeLimit
exception OutOfMemory
*)

(*
let page_size = 0x10000L (* 64 KiB *)
*)

(*
let valid_limits {min; max} =
  match max with
  | None -> true
  | Some m -> I32.le_u min m
*)

(*
let create n =
  if I32.gt_u n 0x10000l then raise SizeOverflow else
  try
    let size = Int64.(mul (of_int32 n) page_size) in
    let mem = Array1_64.create Int8_unsigned C_layout size in
    Array1.fill mem 0;
    mem
  with Out_of_memory -> raise OutOfMemory
*)

let alloc (MemoryT lim as ty) =
  assert Free.((memory_type ty).types = Set.empty);
  if not (valid_limits lim) then raise Type;
  {ty; content = create lim.min}

let talloc (TMemoryT lim as tty) =
  assert Free.((tmemory_type tty).types = Set.empty);
  if not (valid_limits lim) then raise Type;
  let ginfo = new_granule_info_array ((Int32.to_int lim.min) * (Int64.to_int page_size)) tmemory_gsize in
  let sz_ginfo = new_granule_info () in
  {tty; tcontent = create lim.min; ginfo; sz_ginfo}

let bound mem =
  Array1_64.dim mem.content

(*
let tbound mem =
  Array1_64.dim mem.tcontent
*)

let size mem =
  Int64.(to_int32 (div (bound mem) page_size))

(*
let tsize mem =
  Int64.(to_int32 (div (tbound mem) page_size))
*)

let type_of mem =
  mem.ty

let ttype_of mem =
  mem.tty

let grow mem delta =
  let MemoryT lim = mem.ty in
  assert (lim.min = size mem);
  let old_size = lim.min in
  let new_size = Int32.add old_size delta in
  if I32.gt_u old_size new_size then raise SizeOverflow else
  let lim' = {lim with min = new_size} in
  if not (valid_limits lim') then raise SizeLimit else
  let after = create new_size in
  let dim = Array1_64.dim mem.content in
  Array1.blit (Array1_64.sub mem.content 0L dim) (Array1_64.sub after 0L dim);
  mem.ty <- MemoryT lim';
  mem.content <- after

let tgrow mem delta =
  let TMemoryT lim = mem.tty in
  assert (lim.min = tsize mem);
  let old_size = lim.min in
  let new_size = Int32.add old_size delta in
  if I32.gt_u old_size new_size then raise SizeOverflow else
  let lim' = {lim with min = new_size} in
  if not (valid_limits lim') then raise SizeLimit else
  let after = create new_size in
  let dim = Array1_64.dim mem.tcontent in
  Array1.blit (Array1_64.sub mem.tcontent 0L dim) (Array1_64.sub after 0L dim);
  let gafter = new_granule_info_array (Int64.to_int (Array1_64.dim after)) tmemory_gsize in
  let gdim = Array.length mem.ginfo in
  Array.blit mem.ginfo 0 gafter 0 gdim;
  mem.tty <- TMemoryT lim';
  mem.tcontent <- after;
  mem.ginfo <- gafter

(*
let trestore mem old_size =
  let TMemoryT lim = mem.tty in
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
*)

let tmemory_ginfo mem idx =
  Array.get mem.ginfo (tmemory_gidx idx)

let tmemory_sz_ginfo mem = mem.sz_ginfo

let tmemory_get_granule_data mem gidx =
  let base = tmemory_base_idx gidx in
  (* formula below is careful about the size of the last granule *)
  Array1_64.init Int8_unsigned C_layout
    (Int64.min (Int64.of_int tmemory_gsize) (Int64.sub (tbound mem) base))
    (fun i -> Array1_64.get mem.tcontent (Int64.add base (Int64.of_int i)))

(*
let tmemory_set_granule_data mem gidx data =
  let base = tmemory_base_idx gidx in
  let dim = Array1_64.dim data in
  Array1.blit (Array1_64.sub data 0L dim)
              (Array1_64.sub mem.tcontent base dim)
*)

(*
type granule += GranuleMemory of tmemory * int
*)

let granule_of_tmemory mem idx =
  GranuleMemory (mem, tmemory_gidx idx)

(*
type granule += GranuleMemorySize of tmemory
*)

let granule_of_tmemory_size mem = GranuleMemorySize mem

(*
type undo += UndoMemory of tmemory * int * memory'
*)

let undo_of_memory mem idx =
  let gidx = tmemory_gidx idx in
  UndoMemory (mem, gidx, tmemory_get_granule_data mem gidx)

(*
type undo += UndoMemorySize of tmemory * int32
*)

let undo_of_memory_size mem =
  UndoMemorySize (mem, tsize mem)


let load_byte mem a =
  if a < 0L || a >= Array1_64.dim mem.content then raise Bounds;
  Array1_64.get mem.content a

let tload_byte mem a at tid =
  if a < 0L || a >= Array1_64.dim mem.tcontent then raise Bounds;
  let ai = Int64.to_int a in
  let gr = granule_of_tmemory mem ai in
  let gi = tmemory_ginfo mem ai in
  let uf = (fun () -> Option.none) in
  if tid >= 0 && Txns.denied_granule at tid gr gi !gi uf then MemConflict.error at "tload_byte";
  Array1_64.get mem.tcontent a

let store_byte mem a b =
  if a < 0L || a >= Array1_64.dim mem.content then raise Bounds;
  Array1_64.set mem.content a b

let tstore_byte mem a b at tid =
  if a < 0L || a >= Array1_64.dim mem.tcontent then raise Bounds;
  let ai = Int64.to_int a in
  let gr = granule_of_tmemory mem ai in
  let gi = tmemory_ginfo mem ai in
  let uf = (fun () -> Option.some (undo_of_memory mem ai)) in
  if tid >= 0 &&  Txns.denied_granule at tid gr gi (-1) uf then MemConflict.error at "tstore_byte";
  Array1_64.set mem.tcontent a b

let load_bytes mem a n =
  let buf = Buffer.create n in
  for i = 0 to n - 1 do
    Buffer.add_char buf (Char.chr (load_byte mem Int64.(add a (of_int i))))
  done;
  Buffer.contents buf

let tload_bytes mem a n at tid =
  let buf = Buffer.create n in
  for i = 0 to n - 1 do
    Buffer.add_char buf (Char.chr (tload_byte mem Int64.(add a (of_int i)) at tid))
  done;
  Buffer.contents buf

let store_bytes mem a bs =
  for i = String.length bs - 1 downto 0 do
    store_byte mem Int64.(add a (of_int i)) (Char.code bs.[i])
  done

let tstore_bytes mem a bs at tid =
  for i = String.length bs - 1 downto 0 do
    tstore_byte mem Int64.(add a (of_int i)) (Char.code bs.[i]) at tid
  done

(* Typed accessors *)

let effective_address a o =
  let ea = Int64.(add a (of_int32 o)) in
  if I64.lt_u ea a then raise Bounds;
  ea

let load_num mem a o nt =
  let bs = load_bytes mem (effective_address a o) (Types.num_size nt) in
  Value.num_of_bits nt bs

let tload_num mem a o nt at tid =
  let bs = tload_bytes mem (effective_address a o) (Types.num_size nt) at tid in
  Value.num_of_bits nt bs

let store_num mem a o n =
  let bs = Value.bits_of_num n in
  store_bytes mem (effective_address a o) bs

let tstore_num mem a o n at tid =
  let bs = Value.bits_of_num n in
    tstore_bytes mem (effective_address a o) bs at tid

let load_num_packed sz ext mem a o nt =
  let bs = load_bytes mem (effective_address a o) (Pack.packed_size sz) in
  Value.num_of_packed_bits nt sz ext bs

let tload_num_packed sz ext mem a o nt at tid =
  let bs = tload_bytes mem (effective_address a o) (Pack.packed_size sz) at tid in
  Value.num_of_packed_bits nt sz ext bs

let store_num_packed sz mem a o n =
  let bs = Value.packed_bits_of_num sz n in
  store_bytes mem (effective_address a o) bs

let tstore_num_packed sz mem a o n at tid =
  let bs = Value.packed_bits_of_num sz n in
    tstore_bytes mem (effective_address a o) bs at tid

let load_vec mem a o vt =
  let bs = load_bytes mem (effective_address a o) (Types.vec_size vt) in
  Value.vec_of_bits vt bs

let tload_vec mem a o vt at tid =
  let bs = tload_bytes mem (effective_address a o) (Types.vec_size vt) at tid in
  Value.vec_of_bits vt bs

let store_vec mem a o v =
  let bs = Value.bits_of_vec v in
  store_bytes mem (effective_address a o) bs

let tstore_vec mem a o v at tid =
  let bs = Value.bits_of_vec v in
    tstore_bytes mem (effective_address a o) bs at tid

let load_vec_packed sz ext mem a o t =
  let bs = load_bytes mem (effective_address a o) (Pack.packed_size sz) in
  Value.vec_of_packed_bits t sz ext bs

let tload_vec_packed sz ext mem a o t at tid =
  let bs = tload_bytes mem (effective_address a o) (Pack.packed_size sz) at tid in
  Value.vec_of_packed_bits t sz ext bs

let load_val mem a o t =
  let bs = load_bytes mem (effective_address a o) (Types.val_size t) in
  Value.val_of_bits t bs

let tload_val mem a o t at tid =
  let bs = tload_bytes mem (effective_address a o) (Types.val_size t) at tid in
  Value.val_of_bits t bs

let store_val mem a o v =
  let bs = Value.bits_of_val v in
  store_bytes mem (effective_address a o) bs

let tstore_val mem a o v at tid =
  let bs = Value.bits_of_val v in
    tstore_bytes mem (effective_address a o) bs at tid

let load_val_storage mem a o st =
  let bs = load_bytes mem (effective_address a o) (Types.storage_size st) in
  Value.val_of_storage_bits st bs

let tload_val_storage mem a o st at tid =
  let bs = tload_bytes mem (effective_address a o) (Types.storage_size st) at tid in
  Value.val_of_storage_bits st bs

let store_val_storage mem a o st v =
  let bs = Value.storage_bits_of_val st v in
  store_bytes mem (effective_address a o) bs

let tstore_val_storage mem a o st v at tid =
  let bs = Value.storage_bits_of_val st v in
    tstore_bytes mem (effective_address a o) bs at tid
