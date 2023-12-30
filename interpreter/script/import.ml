open Source
open Ast
open Types

module Unknown = Error.Make ()
exception Unknown = Unknown.Error  (* indicates unknown import name *)

module Registry = Map.Make(struct type t = Ast.name let compare = compare end)
let registry  = ref Registry.empty
let tregistry = ref Registry.empty

let register  name lookup = registry  := Registry.add name lookup !registry
let tregister name lookup = tregistry := Registry.add name lookup !tregistry

let lookup (ImportT (et, module_name, item_name)) at : Instance.extern =
  try Registry.find module_name !registry item_name et with Not_found ->
    Unknown.error at
      ("unknown import \"" ^ Types.string_of_name module_name ^
        "\".\"" ^ Types.string_of_name item_name ^ "\"")

let tlookup (TImportT (tet, module_name, titem_name)) at : Instance.textern =
  try Registry.find module_name !tregistry titem_name tet with Not_found ->
    Unknown.error at
      ("unknown timport \"" ^ Types.string_of_name module_name ^
        "\".\"" ^ Types.string_of_name titem_name ^ "\"")

let link m =
  let ModuleT (its, _, _, _) = module_type_of m in
  List.map2 lookup its (List.map Source.at m.it.imports)

let tlink m =
  let ModuleT (_, _, tits, _) = module_type_of m in
  List.map2 tlookup tits (List.map Source.at m.it.timports)
