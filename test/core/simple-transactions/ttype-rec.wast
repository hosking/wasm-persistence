;; Static matching of recursive types

(module
  (rec (type $f1 (tfunc)) (type (tstruct (field (tref $f1)))))
  (rec (type $f2 (tfunc)) (type (tstruct (field (tref $f2)))))
  (tfunc $f (type $f2))
  (tglobal (tref $f1) (tref.tfunc $f))
)

(module
  (rec (type $f1 (tfunc)) (type (tstruct (field (tref $f1)))))
  (rec (type $f2 (tfunc)) (type (tstruct (field (tref $f2)))))
  (rec
    (type $g1 (tfunc))
    (type (tstruct (field (tref $f1) (tref $f1) (tref $f2) (tref $f2) (tref $g1))))
  )
  (rec
    (type $g2 (tfunc))
    (type (tstruct (field (tref $f1) (tref $f2) (tref $f1) (tref $f2) (tref $g2))))
  )
  (tfunc $g (type $g2))
  (tglobal (tref $g1) (tref.tfunc $g))
)

(assert_invalid
  (module
    (rec (type $f1 (tfunc)) (type (tstruct (field (tref $f1)))))
    (rec (type $f2 (tfunc)) (type (tstruct (field (tref $f1)))))
    (tfunc $f (type $f2))
    (tglobal (tref $f1) (tref.tfunc $f))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (rec (type $f0 (tfunc)) (type (tstruct (field (tref $f0)))))
    (rec (type $f1 (tfunc)) (type (tstruct (field (tref $f0)))))
    (rec (type $f2 (tfunc)) (type (tstruct (field (tref $f1)))))
    (tfunc $f (type $f2))
    (tglobal (tref $f1) (tref.tfunc $f))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (rec (type $f1 (tfunc)) (type (tstruct)))
    (rec (type (tstruct)) (type $f2 (tfunc)))
    (tglobal (tref $f1) (tref.tfunc $f))
    (tfunc $f (type $f2))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (rec (type $f1 (tfunc)) (type (tstruct)))
    (rec (type $f2 (tfunc)) (type (tstruct)) (type (tfunc)))
    (tglobal (tref $f1) (tref.tfunc $f))
    (tfunc $f (type $f2))
  )
  "type mismatch"
)


;; Link-time matching of recursive tfunction types

(module $M
  (rec (type $f1 (tfunc)) (type (tstruct)))
  (tfunc (texport "f") (type $f1))
)
(tregister "M" $M)

(module
  (rec (type $f2 (tfunc)) (type (tstruct)))
  (tfunc (timport "M" "f") (type $f2))
)

(assert_unlinkable
  (module
    (rec (type (tstruct)) (type $f2 (tfunc)))
    (tfunc (timport "M" "f") (type $f2))
  )
  "incompatible timport type"
)

(assert_unlinkable
  (module
    (rec (type $f2 (tfunc)))
    (tfunc (timport "M" "f") (type $f2))
  )
  "incompatible timport type"
)


;; Dynamic matching of recursive tfunction types

(module
  (rec (type $f1 (tfunc)) (type (tstruct)))
  (rec (type $f2 (tfunc)) (type (tstruct)))
  (ttable tfuncref (telem $f1))
  (tfunc $f1 (type $f1))
  (tfunc (texport "run") (tcall_indirect (type $f2) (i32.const 0)))
)
(assert_return (tinvoke "run"))

(module
  (rec (type $f1 (tfunc)) (type (tstruct)))
  (rec (type (tstruct)) (type $f2 (tfunc)))
  (ttable tfuncref (telem $f1))
  (tfunc $f1 (type $f1))
  (tfunc (texport "run") (tcall_indirect (type $f2) (i32.const 0)))
)
(assert_trap (tinvoke "run") "indirect tcall type mismatch")

(module
  (rec (type $f1 (tfunc)) (type (tstruct)))
  (rec (type $f2 (tfunc)))
  (ttable tfuncref (telem $f1))
  (tfunc $f1 (type $f1))
  (tfunc (texport "run") (tcall_indirect (type $f2) (i32.const 0)))
)
(assert_trap (tinvoke "run") "indirect tcall type mismatch")


;; Implicit tfunction types never pick up non-singleton recursive types

(module
  (rec (type $s (tstruct)))
  (rec (type $t (tfunc (param (tref $s)))))
  (tfunc $f (param (tref $s)))  ;; okay, type is equivalent to $t
  (tglobal (tref $t) (tref.tfunc $f))
)

(assert_invalid
  (module
    (rec
      (type $s (tstruct))
      (type $t (tfunc (param (tref $s))))
    )
    (tfunc $f (param (tref $s)))  ;; type is not equivalent to $t
    (tglobal (tref $t) (tref.tfunc $f))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (rec
      (type (tstruct))
      (type $t (tfunc))
    )
    (tfunc $f)  ;; type is not equivalent to $t
    (tglobal (tref $t) (tref.tfunc $f))
  )
  "type mismatch"
)
