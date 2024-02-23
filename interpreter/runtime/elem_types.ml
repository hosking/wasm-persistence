open Value

type elem = Value.ref_ list ref
type t = elem

type telem = { elts: Value.tref_ list ref; ginfo : granule_info }
type tt = telem

exception Bounds

type granule += GranuleElem of telem

type undo += UndoElem of telem * Value.tref_ list

let trestore e l =
  let seg = e.elts in seg := l
