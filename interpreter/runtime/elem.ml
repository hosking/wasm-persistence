open Elem_types
open Value

module ElemConflict = Error.Make ()

exception Bounds

let alloc  rs = ref rs
let talloc rs =
  let elts = ref rs in
  let ginfo = new_granule_info () in
  {elts; ginfo}

let size  seg = Lib.List32.length !seg
let tsize e at tid =
  let seg = e.elts in
  let gr = GranuleElem e in
  let gi = e.ginfo in
  let uf = (fun () -> Option.none) in
  if tid >= 0 && Txns.denied_granule at tid gr gi Read uf then ElemConflict.error at "tsize";
  Lib.List32.length !seg

let load seg i =
  if i < 0l || i >= Lib.List32.length !seg then raise Bounds;
  Lib.List32.nth !seg i

let tload e i at tid =
  let seg = e.elts in
  if i < 0l || i >= Lib.List32.length !seg then raise Bounds;
  let gr = GranuleElem e in
  let gi = e.ginfo in
  let uf = (fun () -> Option.none) in
  if tid >= 0 && Txns.denied_granule at tid gr gi Read uf then ElemConflict.error at "tload";
  Lib.List32.nth !seg i

let drop seg = seg := []

let tdrop e at tid =
  let seg = e.elts in
  let gr = GranuleElem e in
  let gi = e.ginfo in
  let uf = (fun () -> Option.some (UndoElem (e, !seg))) in
  if tid >= 0 && Txns.denied_granule at tid gr gi Write uf then ElemConflict.error at "tdrop";
  seg := []
