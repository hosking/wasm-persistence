open Value

type extern = ref_
type t = extern

type ref_ += ExternRef of extern

type textern = tref_
type tt = textern

type tref_ += ExternTRef of textern
