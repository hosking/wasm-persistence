;; Tfunctions

(module $Mf
  (tfunc (export "tcall") (result i32) (tcall $g))
  (tfunc $g (result i32) (i32.const 2))
)
(register "Mf" $Mf)

(module $Nf
  (tfunc $f (import "Mf" "tcall") (result i32))
  (export "Mf.tcall" (tfunc $f))
  (tfunc (export "tcall Mf.tcall") (result i32) (tcall $f))
  (tfunc (export "tcall") (result i32) (tcall $g))
  (tfunc $g (result i32) (i32.const 3))
)

(assert_return (tinvoke $Mf "tcall") (i32.const 2))
(assert_return (tinvoke $Nf "Mf.tcall") (i32.const 2))
(assert_return (tinvoke $Nf "tcall") (i32.const 3))
(assert_return (tinvoke $Nf "tcall Mf.tcall") (i32.const 2))

(module
  (import "spectest" "tprint_i32" (tfunc $f (param i32)))
  (export "tprint" (tfunc $f))
)
(register "reexport_f")
(assert_unlinkable
  (module (import "reexport_f" "tprint" (tfunc (param i64))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "reexport_f" "tprint" (tfunc (param i32) (result i32))))
  "incompatible import type"
)


;; Globals

(module $Mg
  (tglobal $glob (export "glob") i32 (i32.const 42))
  (tfunc (export "get") (result i32) (tglobal.get $glob))

  ;; texport mutable tglobals
  (tglobal $mut_glob (export "mut_glob") (mut i32) (i32.const 142))
  (tfunc (export "get_mut") (result i32) (tglobal.get $mut_glob))
  (tfunc (export "set_mut") (param i32) (tglobal.set $mut_glob (local.get 0)))
)
(register "Mg" $Mg)

(module $Ng
  (tglobal $x (import "Mg" "glob") i32)
  (tglobal $mut_glob (import "Mg" "mut_glob") (mut i32))
  (tfunc $f (import "Mg" "get") (result i32))
  (tfunc $get_mut (import "Mg" "get_mut") (result i32))
  (tfunc $set_mut (import "Mg" "set_mut") (param i32))

  (export "Mg.glob" (tglobal $x))
  (export "Mg.get" (tfunc $f))
  (tglobal $glob (export "glob") i32 (i32.const 43))
  (tfunc (export "get") (result i32) (tglobal.get $glob))

  (export "Mg.mut_glob" (tglobal $mut_glob))
  (export "Mg.get_mut" (tfunc $get_mut))
  (export "Mg.set_mut" (tfunc $set_mut))
)

(assert_return (tget $Mg "glob") (i32.const 42))
(assert_return (tget $Ng "Mg.glob") (i32.const 42))
(assert_return (tget $Ng "glob") (i32.const 43))
(assert_return (tinvoke $Mg "get") (i32.const 42))
(assert_return (tinvoke $Ng "Mg.get") (i32.const 42))
(assert_return (tinvoke $Ng "get") (i32.const 43))

(assert_return (tget $Mg "mut_glob") (i32.const 142))
(assert_return (tget $Ng "Mg.mut_glob") (i32.const 142))
(assert_return (tinvoke $Mg "get_mut") (i32.const 142))
(assert_return (tinvoke $Ng "Mg.get_mut") (i32.const 142))

(assert_return (tinvoke $Mg "set_mut" (i32.const 241)))
(assert_return (tget $Mg "mut_glob") (i32.const 241))
(assert_return (tget $Ng "Mg.mut_glob") (i32.const 241))
(assert_return (tinvoke $Mg "get_mut") (i32.const 241))
(assert_return (tinvoke $Ng "Mg.get_mut") (i32.const 241))


(assert_unlinkable
  (module (import "Mg" "mut_glob" (tglobal i32)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "Mg" "glob" (tglobal (mut i32))))
  "incompatible import type"
)


(module $Mref_ex
  (type $t (tfunc))
  (tfunc $f) (elem declare tfunc $f)
  (tglobal (export "g-const-tfuncnull") (tref null tfunc) (tref.null tfunc))
  (tglobal (export "g-const-tfunc") (tref tfunc) (tref.tfunc $f))
  (tglobal (export "g-const-refnull") (tref null $t) (tref.null $t))
  (tglobal (export "g-const-ref") (tref $t) (tref.tfunc $f))
  (tglobal (export "g-const-extern") texterntref (tref.null textern))
  (tglobal (export "g-var-tfuncnull") (mut (tref null tfunc)) (tref.null tfunc))
  (tglobal (export "g-var-tfunc") (mut (tref tfunc)) (tref.tfunc $f))
  (tglobal (export "g-var-refnull") (mut (tref null $t)) (tref.null $t))
  (tglobal (export "g-var-ref") (mut (tref $t)) (tref.tfunc $f))
  (tglobal (export "g-var-extern") (mut texterntref) (tref.null textern))
)
(register "Mref_ex" $Mref_ex)

(module $Mref_im
  (type $t (tfunc))
  (tglobal (import "Mref_ex" "g-const-tfuncnull") (tref null tfunc))
  (tglobal (import "Mref_ex" "g-const-tfunc") (tref null tfunc))
  (tglobal (import "Mref_ex" "g-const-refnull") (tref null tfunc))
  (tglobal (import "Mref_ex" "g-const-ref") (tref null tfunc))
  (tglobal (import "Mref_ex" "g-const-tfunc") (tref tfunc))
  (tglobal (import "Mref_ex" "g-const-ref") (tref tfunc))
  (tglobal (import "Mref_ex" "g-const-refnull") (tref null $t))
  (tglobal (import "Mref_ex" "g-const-ref") (tref null $t))
  (tglobal (import "Mref_ex" "g-const-ref") (tref $t))
  (tglobal (import "Mref_ex" "g-const-extern") texterntref)

  (tglobal (import "Mref_ex" "g-var-tfuncnull") (mut (tref null tfunc)))
  (tglobal (import "Mref_ex" "g-var-tfunc") (mut (tref tfunc)))
  (tglobal (import "Mref_ex" "g-var-refnull") (mut (tref null $t)))
  (tglobal (import "Mref_ex" "g-var-ref") (mut (tref $t)))
  (tglobal (import "Mref_ex" "g-var-extern") (mut texterntref))
)

(assert_unlinkable
  (module (tglobal (import "Mref_ex" "g-const-extern") (tref null tfunc)))
  "incompatible import type"
)

(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-const-tfuncnull") (tref tfunc)))
  "incompatible import type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-const-refnull") (tref tfunc)))
  "incompatible import type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-const-extern") (tref tfunc)))
  "incompatible import type"
)

(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-const-tfuncnull") (tref null $t)))
  "incompatible import type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-const-tfunc") (tref null $t)))
  "incompatible import type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-const-extern") (tref null $t)))
  "incompatible import type"
)

(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-const-tfuncnull") (tref $t)))
  "incompatible import type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-const-tfunc") (tref $t)))
  "incompatible import type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-const-refnull") (tref $t)))
  "incompatible import type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-const-extern") (tref $t)))
  "incompatible import type"
)


(assert_unlinkable
  (module (tglobal (import "Mref_ex" "g-var-tfunc") (mut (tref null tfunc))))
  "incompatible import type"
)
(assert_unlinkable
  (module (tglobal (import "Mref_ex" "g-var-refnull") (mut (tref null tfunc))))
  "incompatible import type"
)
(assert_unlinkable
  (module (tglobal (import "Mref_ex" "g-var-ref") (mut (tref null tfunc))))
  "incompatible import type"
)
(assert_unlinkable
  (module (tglobal (import "Mref_ex" "g-var-extern") (mut (tref null tfunc))))
  "incompatible import type"
)

(assert_unlinkable
  (module (tglobal (import "Mref_ex" "g-var-tfuncnull") (mut (tref tfunc))))
  "incompatible import type"
)
(assert_unlinkable
  (module (tglobal (import "Mref_ex" "g-var-refnull") (mut (tref tfunc))))
  "incompatible import type"
)
(assert_unlinkable
  (module (tglobal (import "Mref_ex" "g-var-ref") (mut (tref tfunc))))
  "incompatible import type"
)
(assert_unlinkable
  (module (tglobal (import "Mref_ex" "g-var-extern") (mut (tref tfunc))))
  "incompatible import type"
)

(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-var-tfuncnull") (mut (tref null $t))))
  "incompatible import type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-var-tfunc") (mut (tref null $t))))
  "incompatible import type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-var-ref") (mut (tref null $t))))
  "incompatible import type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-var-extern") (mut (tref null $t))))
  "incompatible import type"
)

(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-var-tfuncnull") (mut (tref $t))))
  "incompatible import type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-var-tfunc") (mut (tref $t))))
  "incompatible import type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-var-refnull") (mut (tref $t))))
  "incompatible import type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (import "Mref_ex" "g-var-extern") (mut (tref $t))))
  "incompatible import type"
)

(assert_unlinkable
  (module (tglobal (import "Mref_ex" "g-var-tfuncnull") (mut texterntref)))
  "incompatible import type"
)
(assert_unlinkable
  (module (tglobal (import "Mref_ex" "g-var-tfunc") (mut texterntref)))
  "incompatible import type"
)
(assert_unlinkable
  (module (tglobal (import "Mref_ex" "g-var-refnull") (mut texterntref)))
  "incompatible import type"
)
(assert_unlinkable
  (module (tglobal (import "Mref_ex" "g-var-ref") (mut texterntref)))
  "incompatible import type"
)


;; Ttables

(module $Mt
  (type (tfunc (result i32)))
  (type (tfunc))

  (table (export "tab") 10 tfuncref)
  (elem (i32.const 2) tfunc $g $g $g $g)
  (tfunc $g (result i32) (i32.const 4))
  (tfunc (export "h") (result i32) (i32.const -4))

  (tfunc (export "tcall") (param i32) (result i32)
    (tcall_indirect (type 0) (local.get 0))
  )
)
(register "Mt" $Mt)

(module $Nt
  (type (tfunc))
  (type (tfunc (result i32)))

  (tfunc $f (import "Mt" "tcall") (param i32) (result i32))
  (tfunc $h (import "Mt" "h") (result i32))

  (table tfuncref (elem $g $g $g $h $f))
  (tfunc $g (result i32) (i32.const 5))

  (export "Mt.tcall" (tfunc $f))
  (tfunc (export "tcall Mt.tcall") (param i32) (result i32)
    (tcall $f (local.get 0))
  )
  (tfunc (export "tcall") (param i32) (result i32)
    (tcall_indirect (type 1) (local.get 0))
  )
)

(assert_return (tinvoke $Mt "tcall" (i32.const 2)) (i32.const 4))
(assert_return (tinvoke $Nt "Mt.tcall" (i32.const 2)) (i32.const 4))
(assert_return (tinvoke $Nt "tcall" (i32.const 2)) (i32.const 5))
(assert_return (tinvoke $Nt "tcall Mt.tcall" (i32.const 2)) (i32.const 4))

(assert_trap (tinvoke $Mt "tcall" (i32.const 1)) "uninitialized telement")
(assert_trap (tinvoke $Nt "Mt.tcall" (i32.const 1)) "uninitialized telement")
(assert_return (tinvoke $Nt "tcall" (i32.const 1)) (i32.const 5))
(assert_trap (tinvoke $Nt "tcall Mt.tcall" (i32.const 1)) "uninitialized telement")

(assert_trap (tinvoke $Mt "tcall" (i32.const 0)) "uninitialized telement")
(assert_trap (tinvoke $Nt "Mt.tcall" (i32.const 0)) "uninitialized telement")
(assert_return (tinvoke $Nt "tcall" (i32.const 0)) (i32.const 5))
(assert_trap (tinvoke $Nt "tcall Mt.tcall" (i32.const 0)) "uninitialized telement")

(assert_trap (tinvoke $Mt "tcall" (i32.const 20)) "undefined telement")
(assert_trap (tinvoke $Nt "Mt.tcall" (i32.const 20)) "undefined telement")
(assert_trap (tinvoke $Nt "tcall" (i32.const 7)) "undefined telement")
(assert_trap (tinvoke $Nt "tcall Mt.tcall" (i32.const 20)) "undefined telement")

(assert_return (tinvoke $Nt "tcall" (i32.const 3)) (i32.const -4))
(assert_trap (tinvoke $Nt "tcall" (i32.const 4)) "indirect tcall type mismatch")

(module $Ot
  (type (tfunc (result i32)))

  (tfunc $h (import "Mt" "h") (result i32))
  (table (import "Mt" "tab") 5 tfuncref)
  (elem (i32.const 1) tfunc $i $h)
  (tfunc $i (result i32) (i32.const 6))

  (tfunc (export "tcall") (param i32) (result i32)
    (tcall_indirect (type 0) (local.get 0))
  )
)

(assert_return (tinvoke $Mt "tcall" (i32.const 3)) (i32.const 4))
(assert_return (tinvoke $Nt "Mt.tcall" (i32.const 3)) (i32.const 4))
(assert_return (tinvoke $Nt "tcall Mt.tcall" (i32.const 3)) (i32.const 4))
(assert_return (tinvoke $Ot "tcall" (i32.const 3)) (i32.const 4))

(assert_return (tinvoke $Mt "tcall" (i32.const 2)) (i32.const -4))
(assert_return (tinvoke $Nt "Mt.tcall" (i32.const 2)) (i32.const -4))
(assert_return (tinvoke $Nt "tcall" (i32.const 2)) (i32.const 5))
(assert_return (tinvoke $Nt "tcall Mt.tcall" (i32.const 2)) (i32.const -4))
(assert_return (tinvoke $Ot "tcall" (i32.const 2)) (i32.const -4))

(assert_return (tinvoke $Mt "tcall" (i32.const 1)) (i32.const 6))
(assert_return (tinvoke $Nt "Mt.tcall" (i32.const 1)) (i32.const 6))
(assert_return (tinvoke $Nt "tcall" (i32.const 1)) (i32.const 5))
(assert_return (tinvoke $Nt "tcall Mt.tcall" (i32.const 1)) (i32.const 6))
(assert_return (tinvoke $Ot "tcall" (i32.const 1)) (i32.const 6))

(assert_trap (tinvoke $Mt "tcall" (i32.const 0)) "uninitialized telement")
(assert_trap (tinvoke $Nt "Mt.tcall" (i32.const 0)) "uninitialized telement")
(assert_return (tinvoke $Nt "tcall" (i32.const 0)) (i32.const 5))
(assert_trap (tinvoke $Nt "tcall Mt.tcall" (i32.const 0)) "uninitialized telement")
(assert_trap (tinvoke $Ot "tcall" (i32.const 0)) "uninitialized telement")

(assert_trap (tinvoke $Ot "tcall" (i32.const 20)) "undefined telement")

(module
  (table (import "Mt" "tab") 0 tfuncref)
  (elem (i32.const 9) tfunc $f)
  (tfunc $f)
)

(module $G1 (tglobal (export "g") i32 (i32.const 5)))
(register "G1" $G1)
(module $G2
  (tglobal (import "G1" "g") i32)
  (tglobal (export "g") i32 (tglobal.get 0))
)
(assert_return (tget $G2 "g") (i32.const 5))

(assert_trap
  (module
    (table (import "Mt" "tab") 0 tfuncref)
    (elem (i32.const 10) tfunc $f)
    (tfunc $f)
  )
  "out of bounds ttable access"
)

(assert_unlinkable
  (module
    (table (import "Mt" "tab") 10 tfuncref)
    (tmemory (import "Mt" "mem") 1)  ;; does not exist
    (tfunc $f (result i32) (i32.const 0))
    (elem (i32.const 7) tfunc $f)
    (elem (i32.const 9) tfunc $f)
  )
  "unknown import"
)
(assert_trap (tinvoke $Mt "tcall" (i32.const 7)) "uninitialized telement")

;; Unlike in the v1 spec, active telement segments stored before an
;; out-of-bounds access persist after the instantiation failure.
(assert_trap
  (module
    (table (import "Mt" "tab") 10 tfuncref)
    (tfunc $f (result i32) (i32.const 0))
    (elem (i32.const 7) tfunc $f)
    (elem (i32.const 8) tfunc $f $f $f $f $f)  ;; (partially) out of bounds
  )
  "out of bounds ttable access"
)
(assert_return (tinvoke $Mt "tcall" (i32.const 7)) (i32.const 0))
(assert_trap (tinvoke $Mt "tcall" (i32.const 8)) "uninitialized telement")

(assert_trap
  (module
    (table (import "Mt" "tab") 10 tfuncref)
    (tfunc $f (result i32) (i32.const 0))
    (elem (i32.const 7) tfunc $f)
    (tmemory 1)
    (tdata (i32.const 0x10000) "d")  ;; out of bounds
  )
  "out of bounds tmemory access"
)
(assert_return (tinvoke $Mt "tcall" (i32.const 7)) (i32.const 0))


(module $Mttable_ex
  (type $t (tfunc))
  (table (export "t-tfuncnull") 1 (tref null tfunc))
  (table (export "t-refnull") 1 (tref null $t))
  (table (export "t-extern") 1 texterntref)
)
(register "Mttable_ex" $Mttable_ex)

(module
  (type $t (tfunc))
  (table (import "Mttable_ex" "t-tfuncnull") 1 (tref null tfunc))
  (table (import "Mttable_ex" "t-refnull") 1 (tref null $t))
  (table (import "Mttable_ex" "t-extern") 1 texterntref)
)

(assert_unlinkable
  (module (table (import "Mttable_ex" "t-refnull") 1 (tref null tfunc)))
  "incompatible import type"
)
(assert_unlinkable
  (module (table (import "Mttable_ex" "t-extern") 1 (tref null tfunc)))
  "incompatible import type"
)

(assert_unlinkable
  (module (type $t (tfunc)) (table (import "Mttable_ex" "t-tfuncnull") 1 (tref null $t)))
  "incompatible import type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (table (import "Mttable_ex" "t-extern") 1 (tref null $t)))
  "incompatible import type"
)

(assert_unlinkable
  (module (table (import "Mttable_ex" "t-tfuncnull") 1 texterntref))
  "incompatible import type"
)
(assert_unlinkable
  (module (table (import "Mttable_ex" "t-refnull") 1 texterntref))
  "incompatible import type"
)


;; Tmemories

(module $Mm
  (tmemory (export "mem") 1 5)
  (tdata (i32.const 10) "\00\01\02\03\04\05\06\07\08\09")

  (tfunc (export "tload") (param $a i32) (result i32)
    (i32.tload8_u (local.get 0))
  )
)
(register "Mm" $Mm)

(module $Nm
  (tfunc $tloadM (import "Mm" "tload") (param i32) (result i32))

  (tmemory 1)
  (tdata (i32.const 10) "\f0\f1\f2\f3\f4\f5")

  (export "Mm.tload" (tfunc $tloadM))
  (tfunc (export "tload") (param $a i32) (result i32)
    (i32.tload8_u (local.get 0))
  )
)

(assert_return (tinvoke $Mm "tload" (i32.const 12)) (i32.const 2))
(assert_return (tinvoke $Nm "Mm.tload" (i32.const 12)) (i32.const 2))
(assert_return (tinvoke $Nm "tload" (i32.const 12)) (i32.const 0xf2))

(module $Om
  (tmemory (import "Mm" "mem") 1)
  (tdata (i32.const 5) "\a0\a1\a2\a3\a4\a5\a6\a7")

  (tfunc (export "tload") (param $a i32) (result i32)
    (i32.tload8_u (local.get 0))
  )
)

(assert_return (tinvoke $Mm "tload" (i32.const 12)) (i32.const 0xa7))
(assert_return (tinvoke $Nm "Mm.tload" (i32.const 12)) (i32.const 0xa7))
(assert_return (tinvoke $Nm "tload" (i32.const 12)) (i32.const 0xf2))
(assert_return (tinvoke $Om "tload" (i32.const 12)) (i32.const 0xa7))

(module
  (tmemory (import "Mm" "mem") 0)
  (tdata (i32.const 0xffff) "a")
)

(assert_trap
  (module
    (tmemory (import "Mm" "mem") 0)
    (tdata (i32.const 0x10000) "a")
  )
  "out of bounds tmemory access"
)

(module $Pm
  (tmemory (import "Mm" "mem") 1 8)

  (tfunc (export "grow") (param $a i32) (result i32)
    (tmemory.grow (local.get 0))
  )
)

(assert_return (tinvoke $Pm "grow" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke $Pm "grow" (i32.const 2)) (i32.const 1))
(assert_return (tinvoke $Pm "grow" (i32.const 0)) (i32.const 3))
(assert_return (tinvoke $Pm "grow" (i32.const 1)) (i32.const 3))
(assert_return (tinvoke $Pm "grow" (i32.const 1)) (i32.const 4))
(assert_return (tinvoke $Pm "grow" (i32.const 0)) (i32.const 5))
(assert_return (tinvoke $Pm "grow" (i32.const 1)) (i32.const -1))
(assert_return (tinvoke $Pm "grow" (i32.const 0)) (i32.const 5))

(assert_unlinkable
  (module
    (tfunc $host (import "spectest" "tprint"))
    (tmemory (import "Mm" "mem") 1)
    (table (import "Mm" "tab") 0 tfuncref)  ;; does not exist
    (tdata (i32.const 0) "abc")
  )
  "unknown import"
)
(assert_return (tinvoke $Mm "tload" (i32.const 0)) (i32.const 0))

;; Unlike in v1 spec, active tdata segments written before an
;; out-of-bounds access persist after the instantiation failure.
(assert_trap
  (module
    ;; Note: the tmemory is 5 pages large by the time we get here.
    (tmemory (import "Mm" "mem") 1)
    (tdata (i32.const 0) "abc")
    (tdata (i32.const 327670) "zzzzzzzzzzzzzzzzzz") ;; (partially) out of bounds
  )
  "out of bounds tmemory access"
)
(assert_return (tinvoke $Mm "tload" (i32.const 0)) (i32.const 97))
(assert_return (tinvoke $Mm "tload" (i32.const 327670)) (i32.const 0))

(assert_trap
  (module
    (tmemory (import "Mm" "mem") 1)
    (tdata (i32.const 0) "abc")
    (table 0 tfuncref)
    (tfunc)
    (elem (i32.const 0) tfunc 0)  ;; out of bounds
  )
  "out of bounds ttable access"
)
(assert_return (tinvoke $Mm "tload" (i32.const 0)) (i32.const 97))

;; Store is modified if the start tfunction traps.
(module $Ms
  (type $t (tfunc (result i32)))
  (tmemory (export "tmemory") 1)
  (table (export "ttable") 1 tfuncref)
  (tfunc (export "get tmemory[0]") (type $t)
    (i32.tload8_u (i32.const 0))
  )
  (tfunc (export "get ttable[0]") (type $t)
    (tcall_indirect (type $t) (i32.const 0))
  )
)
(register "Ms" $Ms)

(assert_trap
  (module
    (import "Ms" "tmemory" (tmemory 1))
    (import "Ms" "ttable" (table 1 tfuncref))
    (tdata (i32.const 0) "hello")
    (elem (i32.const 0) tfunc $f)
    (tfunc $f (result i32)
      (i32.const 0xdead)
    )
    (tfunc $main
      (unreachable)
    )
    (start $main)
  )
  "unreachable"
)

(assert_return (tinvoke $Ms "get tmemory[0]") (i32.const 104))  ;; 'h'
(assert_return (tinvoke $Ms "get ttable[0]") (i32.const 0xdead))
