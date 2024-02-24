open Data_types
open Value

module DataConflict = Error.Make ()

exception DataConflict = DataConflict.Error

let alloc  bs = ref bs
let talloc bs =
  let seg = ref bs in
  let ginfo = new_granule_info () in
  {seg; ginfo}

let size  seg = I64.of_int_u (String.length !seg)
let tsize td at tid =
  let seg = td.seg in
  let gr = GranuleData td in
  let gi = td.ginfo in
  let uf = (fun () -> Option.none) in
  if tid >= 0 && Txns.denied_granule at tid gr gi Read uf then DataConflict.error at "tsize";
  I64.of_int_u (String.length !seg)

let drop  seg = seg := ""
let tdrop td at tid =
  let seg = td.seg in
  let gr = GranuleData td in
  let gi = td.ginfo in
  let uf = (fun () -> Option.some (UndoData (td, !seg))) in
  if tid >= 0 && Txns.denied_granule at tid gr gi Write uf then DataConflict.error at "tdrop";
  seg := ""

let load_byte seg a =
  let i = Int64.to_int a in
  if i < 0 || i >= String.length !seg then raise Bounds;
  !seg.[i]

let tload_byte td a at tid =
  let seg = td.seg in
  let i = Int64.to_int a in
  if i < 0 || i >= String.length !seg then raise Bounds;
  let gr = GranuleData td in
  let gi = td.ginfo in
  let uf = (fun () -> Option.none) in
  if tid >= 0 && Txns.denied_granule at tid gr gi Read uf then DataConflict.error at "tload_byte";
  !seg.[i]

let load_bytes seg a n =
  let i = Int64.to_int a in
  if i < 0 || i + n < 0 || i + n > String.length !seg then raise Bounds;
  String.sub !seg i n

let tload_bytes td a n at tid =
  let seg = td.seg in
  let i = Int64.to_int a in
  if i < 0 || i + n < 0 || i + n > String.length !seg then raise Bounds;
  let gr = GranuleData td in
  let gi = td.ginfo in
  let uf = (fun () -> Option.none) in
  if tid >= 0 && Txns.denied_granule at tid gr gi Write uf then DataConflict.error at "tload_bytes";
  String.sub !seg i n


(* Typed accessors *)

let load_num seg a nt =
  let bs = load_bytes seg a (Types.num_size nt) in
  Value.num_of_bits nt bs

let load_num_packed sz ext seg a nt =
  let bs = load_bytes seg a (Pack.packed_size sz) in
  Value.num_of_packed_bits nt sz ext bs

let load_vec seg a vt =
  let bs = load_bytes seg a (Types.vec_size vt) in
  Value.vec_of_bits vt bs

let load_vec_packed sz ext seg a t =
  let bs = load_bytes seg a (Pack.packed_size sz) in
  Value.vec_of_packed_bits t sz ext bs

let load_val seg a t =
  let bs = load_bytes seg a (Types.val_size t) in
  Value.val_of_bits t bs

let load_val_storage seg a st =
  let bs = load_bytes seg a (Types.storage_size st) in
  Value.val_of_storage_bits st bs

let tload_val_storage td a st at tid =
  let bs = tload_bytes td a (Types.storage_size st) at tid in
  Value.val_of_storage_bits st bs
