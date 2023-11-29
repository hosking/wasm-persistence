type elem = Value.ref_ list ref
type t = elem

type telem = Value.tref_ list ref
type tt = telem

exception Bounds

let alloc  rs = ref rs
let talloc rs = ref rs

let size  seg = Lib.List32.length !seg
let tsize seg = Lib.List32.length !seg

let load seg i =
  if i < 0l || i >= Lib.List32.length !seg then raise Bounds;
  Lib.List32.nth !seg i

let tload seg i =
  if i < 0l || i >= Lib.List32.length !seg then raise Bounds;
  Lib.List32.nth !seg i

let drop seg = seg := []

let tdrop seg = seg := []
