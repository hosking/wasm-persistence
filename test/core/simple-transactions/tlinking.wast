;; Tfunctions

(module $Mf
  (tfunc (texport "tcall") (result i32) (tcall $g))
  (tfunc $g (result i32) (i32.const 2))
)
(tregister "Mf" $Mf)

(module $Nf
  (tfunc $f (timport "Mf" "tcall") (result i32))
  (texport "Mf.tcall" (tfunc $f))
  (tfunc (texport "tcall Mf.tcall") (result i32) (tcall $f))
  (tfunc (texport "tcall") (result i32) (tcall $g))
  (tfunc $g (result i32) (i32.const 3))
)

(assert_return (tinvoke $Mf "tcall") (i32.const 2))
(assert_return (tinvoke $Nf "Mf.tcall") (i32.const 2))
(assert_return (tinvoke $Nf "tcall") (i32.const 3))
(assert_return (tinvoke $Nf "tcall Mf.tcall") (i32.const 2))

(module
  (timport "spectest" "tprint_i32" (tfunc $f (param i32)))
  (texport "tprint" (tfunc $f))
)
(tregister "reexport_f")
(assert_unlinkable
  (module (timport "reexport_f" "tprint" (tfunc (param i64))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "reexport_f" "tprint" (tfunc (param i32) (result i32))))
  "incompatible timport type"
)


;; Globals

(module $Mg
  (tglobal $glob (texport "glob") i32 (i32.const 42))
  (tfunc (texport "get") (result i32) (tglobal.get $glob))

  ;; texport mutable tglobals
  (tglobal $mut_glob (texport "mut_glob") (mut i32) (i32.const 142))
  (tfunc (texport "get_mut") (result i32) (tglobal.get $mut_glob))
  (tfunc (texport "set_mut") (param i32) (tglobal.set $mut_glob (local.get 0)))
)
(tregister "Mg" $Mg)

(module $Ng
  (tglobal $x (timport "Mg" "glob") i32)
  (tglobal $mut_glob (timport "Mg" "mut_glob") (mut i32))
  (tfunc $f (timport "Mg" "get") (result i32))
  (tfunc $get_mut (timport "Mg" "get_mut") (result i32))
  (tfunc $set_mut (timport "Mg" "set_mut") (param i32))

  (texport "Mg.glob" (tglobal $x))
  (texport "Mg.get" (tfunc $f))
  (tglobal $glob (texport "glob") i32 (i32.const 43))
  (tfunc (texport "get") (result i32) (tglobal.get $glob))

  (texport "Mg.mut_glob" (tglobal $mut_glob))
  (texport "Mg.get_mut" (tfunc $get_mut))
  (texport "Mg.set_mut" (tfunc $set_mut))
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
  (module (timport "Mg" "mut_glob" (tglobal i32)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "Mg" "glob" (tglobal (mut i32))))
  "incompatible timport type"
)


(module $Mref_ex
  (type $t (tfunc))
  (tfunc $f) (telem declare tfunc $f)
  (tglobal (texport "g-const-tfuncnull") (tref null tfunc) (tref.null tfunc))
  (tglobal (texport "g-const-tfunc") (tref tfunc) (tref.tfunc $f))
  (tglobal (texport "g-const-refnull") (tref null $t) (tref.null $t))
  (tglobal (texport "g-const-ref") (tref $t) (tref.tfunc $f))
  (tglobal (texport "g-const-extern") texterntref (tref.null textern))
  (tglobal (texport "g-var-tfuncnull") (mut (tref null tfunc)) (tref.null tfunc))
  (tglobal (texport "g-var-tfunc") (mut (tref tfunc)) (tref.tfunc $f))
  (tglobal (texport "g-var-refnull") (mut (tref null $t)) (tref.null $t))
  (tglobal (texport "g-var-ref") (mut (tref $t)) (tref.tfunc $f))
  (tglobal (texport "g-var-extern") (mut texterntref) (tref.null textern))
)
(tregister "Mref_ex" $Mref_ex)

(module $Mref_im
  (type $t (tfunc))
  (tglobal (timport "Mref_ex" "g-const-tfuncnull") (tref null tfunc))
  (tglobal (timport "Mref_ex" "g-const-tfunc") (tref null tfunc))
  (tglobal (timport "Mref_ex" "g-const-refnull") (tref null tfunc))
  (tglobal (timport "Mref_ex" "g-const-ref") (tref null tfunc))
  (tglobal (timport "Mref_ex" "g-const-tfunc") (tref tfunc))
  (tglobal (timport "Mref_ex" "g-const-ref") (tref tfunc))
  (tglobal (timport "Mref_ex" "g-const-refnull") (tref null $t))
  (tglobal (timport "Mref_ex" "g-const-ref") (tref null $t))
  (tglobal (timport "Mref_ex" "g-const-ref") (tref $t))
  (tglobal (timport "Mref_ex" "g-const-extern") texterntref)

  (tglobal (timport "Mref_ex" "g-var-tfuncnull") (mut (tref null tfunc)))
  (tglobal (timport "Mref_ex" "g-var-tfunc") (mut (tref tfunc)))
  (tglobal (timport "Mref_ex" "g-var-refnull") (mut (tref null $t)))
  (tglobal (timport "Mref_ex" "g-var-ref") (mut (tref $t)))
  (tglobal (timport "Mref_ex" "g-var-extern") (mut texterntref))
)

(assert_unlinkable
  (module (tglobal (timport "Mref_ex" "g-const-extern") (tref null tfunc)))
  "incompatible timport type"
)

(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-const-tfuncnull") (tref tfunc)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-const-refnull") (tref tfunc)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-const-extern") (tref tfunc)))
  "incompatible timport type"
)

(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-const-tfuncnull") (tref null $t)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-const-tfunc") (tref null $t)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-const-extern") (tref null $t)))
  "incompatible timport type"
)

(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-const-tfuncnull") (tref $t)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-const-tfunc") (tref $t)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-const-refnull") (tref $t)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-const-extern") (tref $t)))
  "incompatible timport type"
)


(assert_unlinkable
  (module (tglobal (timport "Mref_ex" "g-var-tfunc") (mut (tref null tfunc))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (tglobal (timport "Mref_ex" "g-var-refnull") (mut (tref null tfunc))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (tglobal (timport "Mref_ex" "g-var-ref") (mut (tref null tfunc))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (tglobal (timport "Mref_ex" "g-var-extern") (mut (tref null tfunc))))
  "incompatible timport type"
)

(assert_unlinkable
  (module (tglobal (timport "Mref_ex" "g-var-tfuncnull") (mut (tref tfunc))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (tglobal (timport "Mref_ex" "g-var-refnull") (mut (tref tfunc))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (tglobal (timport "Mref_ex" "g-var-ref") (mut (tref tfunc))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (tglobal (timport "Mref_ex" "g-var-extern") (mut (tref tfunc))))
  "incompatible timport type"
)

(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-var-tfuncnull") (mut (tref null $t))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-var-tfunc") (mut (tref null $t))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-var-ref") (mut (tref null $t))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-var-extern") (mut (tref null $t))))
  "incompatible timport type"
)

(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-var-tfuncnull") (mut (tref $t))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-var-tfunc") (mut (tref $t))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-var-refnull") (mut (tref $t))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (tglobal (timport "Mref_ex" "g-var-extern") (mut (tref $t))))
  "incompatible timport type"
)

(assert_unlinkable
  (module (tglobal (timport "Mref_ex" "g-var-tfuncnull") (mut texterntref)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (tglobal (timport "Mref_ex" "g-var-tfunc") (mut texterntref)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (tglobal (timport "Mref_ex" "g-var-refnull") (mut texterntref)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (tglobal (timport "Mref_ex" "g-var-ref") (mut texterntref)))
  "incompatible timport type"
)


;; Ttables

(module $Mt
  (type (tfunc (result i32)))
  (type (tfunc))

  (ttable (texport "tab") 10 tfuncref)
  (telem (i32.const 2) $g $g $g $g)
  (tfunc $g (result i32) (i32.const 4))
  (tfunc (texport "h") (result i32) (i32.const -4))

  (tfunc (texport "tcall") (param i32) (result i32)
    (tcall_indirect (type 0) (local.get 0))
  )
)
(tregister "Mt" $Mt)

(module $Nt
  (type (tfunc))
  (type (tfunc (result i32)))

  (tfunc $f (timport "Mt" "tcall") (param i32) (result i32))
  (tfunc $h (timport "Mt" "h") (result i32))

  (ttable tfuncref (telem $g $g $g $h $f))
  (tfunc $g (result i32) (i32.const 5))

  (texport "Mt.tcall" (tfunc $f))
  (tfunc (texport "tcall Mt.tcall") (param i32) (result i32)
    (tcall $f (local.get 0))
  )
  (tfunc (texport "tcall") (param i32) (result i32)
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

  (tfunc $h (timport "Mt" "h") (result i32))
  (ttable (timport "Mt" "tab") 5 tfuncref)
  (telem (i32.const 1) $i $h)
  (tfunc $i (result i32) (i32.const 6))

  (tfunc (texport "tcall") (param i32) (result i32)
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
  (ttable (timport "Mt" "tab") 0 tfuncref)
  (telem (i32.const 9) $f)
  (tfunc $f)
)

(module $G1 (tglobal (texport "g") i32 (i32.const 5)))
(tregister "G1" $G1)
(module $G2
  (tglobal (timport "G1" "g") i32)
  (tglobal (texport "g") i32 (tglobal.get 0))
)
(assert_return (tget $G2 "g") (i32.const 5))

(assert_trap
  (module
    (ttable (timport "Mt" "tab") 0 tfuncref)
    (telem (i32.const 10) $f)
    (tfunc $f)
  )
  "out of bounds ttable access"
)

(assert_unlinkable
  (module
    (ttable (timport "Mt" "tab") 10 tfuncref)
    (tmemory (timport "Mt" "mem") 1)  ;; does not exist
    (tfunc $f (result i32) (i32.const 0))
    (telem (i32.const 7) $f)
    (telem (i32.const 9) $f)
  )
  "unknown timport"
)
(assert_trap (tinvoke $Mt "tcall" (i32.const 7)) "uninitialized telement")

;; Unlike in the v1 spec, active telement segments stored before an
;; out-of-bounds access persist after the instantiation failure.
(assert_trap
  (module
    (ttable (timport "Mt" "tab") 10 tfuncref)
    (tfunc $f (result i32) (i32.const 0))
    (telem (i32.const 7) $f)
    (telem (i32.const 8) $f $f $f $f $f)  ;; (partially) out of bounds
  )
  "out of bounds ttable access"
)
(assert_return (tinvoke $Mt "tcall" (i32.const 7)) (i32.const 0))
(assert_trap (tinvoke $Mt "tcall" (i32.const 8)) "uninitialized telement")

(assert_trap
  (module
    (ttable (timport "Mt" "tab") 10 tfuncref)
    (tfunc $f (result i32) (i32.const 0))
    (telem (i32.const 7) $f)
    (tmemory 1)
    (tdata (i32.const 0x10000) "d")  ;; out of bounds
  )
  "out of bounds tmemory access"
)
(assert_return (tinvoke $Mt "tcall" (i32.const 7)) (i32.const 0))


(module $Mttable_ex
  (type $t (tfunc))
  (ttable (texport "t-tfuncnull") 1 (tref null tfunc))
  (ttable (texport "t-refnull") 1 (tref null $t))
  (ttable (texport "t-extern") 1 texterntref)
)
(tregister "Mttable_ex" $Mttable_ex)

(module
  (type $t (tfunc))
  (ttable (timport "Mttable_ex" "t-tfuncnull") 1 (tref null tfunc))
  (ttable (timport "Mttable_ex" "t-refnull") 1 (tref null $t))
  (ttable (timport "Mttable_ex" "t-extern") 1 texterntref)
)

(assert_unlinkable
  (module (ttable (timport "Mttable_ex" "t-refnull") 1 (tref null tfunc)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (ttable (timport "Mttable_ex" "t-extern") 1 (tref null tfunc)))
  "incompatible timport type"
)

(assert_unlinkable
  (module (type $t (tfunc)) (ttable (timport "Mttable_ex" "t-tfuncnull") 1 (tref null $t)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (type $t (tfunc)) (ttable (timport "Mttable_ex" "t-extern") 1 (tref null $t)))
  "incompatible timport type"
)

(assert_unlinkable
  (module (ttable (timport "Mttable_ex" "t-tfuncnull") 1 texterntref))
  "incompatible timport type"
)
(assert_unlinkable
  (module (ttable (timport "Mttable_ex" "t-refnull") 1 texterntref))
  "incompatible timport type"
)


;; Tmemories

(module $Mm
  (tmemory (texport "mem") 1 5)
  (tdata (i32.const 10) "\00\01\02\03\04\05\06\07\08\09")

  (tfunc (texport "tload") (param $a i32) (result i32)
    (i32.tload8_u (local.get 0))
  )
)
(tregister "Mm" $Mm)

(module $Nm
  (tfunc $tloadM (timport "Mm" "tload") (param i32) (result i32))

  (tmemory 1)
  (tdata (i32.const 10) "\f0\f1\f2\f3\f4\f5")

  (texport "Mm.tload" (tfunc $tloadM))
  (tfunc (texport "tload") (param $a i32) (result i32)
    (i32.tload8_u (local.get 0))
  )
)

(assert_return (tinvoke $Mm "tload" (i32.const 12)) (i32.const 2))
(assert_return (tinvoke $Nm "Mm.tload" (i32.const 12)) (i32.const 2))
(assert_return (tinvoke $Nm "tload" (i32.const 12)) (i32.const 0xf2))

(module $Om
  (tmemory (timport "Mm" "mem") 1)
  (tdata (i32.const 5) "\a0\a1\a2\a3\a4\a5\a6\a7")

  (tfunc (texport "tload") (param $a i32) (result i32)
    (i32.tload8_u (local.get 0))
  )
)

(assert_return (tinvoke $Mm "tload" (i32.const 12)) (i32.const 0xa7))
(assert_return (tinvoke $Nm "Mm.tload" (i32.const 12)) (i32.const 0xa7))
(assert_return (tinvoke $Nm "tload" (i32.const 12)) (i32.const 0xf2))
(assert_return (tinvoke $Om "tload" (i32.const 12)) (i32.const 0xa7))

(module
  (tmemory (timport "Mm" "mem") 0)
  (tdata (i32.const 0xffff) "a")
)

(assert_trap
  (module
    (tmemory (timport "Mm" "mem") 0)
    (tdata (i32.const 0x10000) "a")
  )
  "out of bounds tmemory access"
)

(module $Pm
  (tmemory (timport "Mm" "mem") 1 8)

  (tfunc (texport "grow") (param $a i32) (result i32)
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
    (tfunc $host (timport "spectest" "tprint"))
    (tmemory (timport "Mm" "mem") 1)
    (ttable (timport "Mm" "tab") 0 tfuncref)  ;; does not exist
    (tdata (i32.const 0) "abc")
  )
  "unknown timport"
)
(assert_return (tinvoke $Mm "tload" (i32.const 0)) (i32.const 0))

;; Unlike in v1 spec, active tdata segments written before an
;; out-of-bounds access persist after the instantiation failure.
(assert_trap
  (module
    ;; Note: the tmemory is 5 pages large by the time we get here.
    (tmemory (timport "Mm" "mem") 1)
    (tdata (i32.const 0) "abc")
    (tdata (i32.const 327670) "zzzzzzzzzzzzzzzzzz") ;; (partially) out of bounds
  )
  "out of bounds tmemory access"
)
(assert_return (tinvoke $Mm "tload" (i32.const 0)) (i32.const 97))
(assert_return (tinvoke $Mm "tload" (i32.const 327670)) (i32.const 0))

(assert_trap
  (module
    (tmemory (timport "Mm" "mem") 1)
    (tdata (i32.const 0) "abc")
    (ttable 0 tfuncref)
    (tfunc)
    (telem (i32.const 0) 0)  ;; out of bounds
  )
  "out of bounds ttable access"
)
(assert_return (tinvoke $Mm "tload" (i32.const 0)) (i32.const 97))

;; Store is modified if the start tfunction traps.
(module $Ms
  (type $t (tfunc (result i32)))
  (tmemory (texport "tmemory") 1)
  (ttable (texport "ttable") 1 tfuncref)
  (tfunc (texport "get tmemory[0]") (type $t)
    (i32.tload8_u (i32.const 0))
  )
  (tfunc (texport "get ttable[0]") (type $t)
    (tcall_indirect (type $t) (i32.const 0))
  )
)
(tregister "Ms" $Ms)

(assert_trap
  (module
    (timport "Ms" "tmemory" (tmemory 1))
    (timport "Ms" "ttable" (ttable 1 tfuncref))
    (tdata (i32.const 0) "hello")
    (telem (i32.const 0) $f)
    (tfunc $f (result i32)
      (i32.const 0xdead)
    )
    (tfunc $main
      (unreachable)
    )
    (tstart $main)
  )
  "unreachable"
)

(assert_return (tinvoke $Ms "get tmemory[0]") (i32.const 104))  ;; 'h'
(assert_return (tinvoke $Ms "get ttable[0]") (i32.const 0xdead))
