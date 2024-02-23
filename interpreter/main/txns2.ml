open Aggr
open Global
open Table_types
open Memory_types
open Data_types

let run_undo u =
  match u with
  | UndoStruct (TStructRef (TStruct (_, flds, _)), oflds)
  | UndoArray  (TArrayRef  (TArray  (_, flds, _)), oflds) ->
    restore_fields flds oflds
  | UndoGlobal (gl, v) -> tglobal_set_granule_data gl v
  | UndoTable (tab, gidx, refs) -> Table_types.ttable_set_granule_data tab gidx refs
  | UndoTableSize (tab, osize, r) -> Table_types.trestore tab osize r
  | UndoMemory (mem, gidx, data) -> Memory_types.tmemory_set_granule_data mem gidx data
  | UndoMemorySize (mem, osize) -> Memory_types.trestore mem osize
  | UndoData (d, s) -> Data_types.trestore d s
  | _ -> ()  (* TODO: throw an error *)

let granules_equal g1 g2 =
  match (g1, g2) with
  | (GranuleStruct r1, GranuleStruct r2)
  | (GranuleArray  r1, GranuleArray  r2) -> r1 == r2
  | (GranuleGlobal gg1, GranuleGlobal gg2) -> gg1 == gg2
  | (GranuleTable (t1, i1), GranuleTable (t2, i2)) -> t1 == t2 && i1 = i2
  | (GranuleTableSize t1, GranuleTableSize t2) -> t1 == t2
  | (GranuleMemory (m1, i1), GranuleMemory (m2, i2)) -> m1 == m2 && i1 = i2
  | (GranuleMemorySize m1, GranuleMemorySize m2) -> m1 == m2
  | (GranuleData d1, GranuleData d2) -> d1 == d2
  | _ -> false

