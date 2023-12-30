;; Definitions

(module
  (type $e0 (sub (tarray i32)))
  (type $e1 (sub $e0 (tarray i32)))

  (type $e2 (sub (tarray tanyref)))
  (type $e3 (sub (tarray (tref null $e0))))
  (type $e4 (sub (tarray (tref $e1))))

  (type $m1 (sub (tarray (mut i32))))
  (type $m2 (sub $m1 (tarray (mut i32))))
)

(module
  (type $e0 (sub (tstruct)))
  (type $e1 (sub $e0 (tstruct)))
  (type $e2 (sub $e1 (tstruct (field i32))))
  (type $e3 (sub $e2 (tstruct (field i32 (tref null $e0)))))
  (type $e4 (sub $e3 (tstruct (field i32 (tref $e0) (mut i64)))))
  (type $e5 (sub $e4 (tstruct (field i32 (tref $e1) (mut i64)))))
)

(module
  (type $s (sub (tstruct)))
  (type $s' (sub $s (tstruct)))

  (type $f1 (sub (tfunc (param (tref $s')) (result tanyref))))
  (type $f2 (sub $f1 (tfunc (param (tref $s)) (result (tref tany)))))
  (type $f3 (sub $f2 (tfunc (param (tref null $s)) (result (tref $s)))))
  (type $f4 (sub $f3 (tfunc (param (tref null tstruct)) (result (tref $s')))))
)


;; Recursive definitions

(module
  (type $t (sub (tstruct (field tanyref))))
  (rec (type $r (sub $t (tstruct (field (tref $r))))))
  (type $t' (sub $r (tstruct (field (tref $r) i32))))
)

(module
  (rec
    (type $r1 (sub (tstruct (field i32 (tref $r1)))))
  )
  (rec
    (type $r2 (sub $r1 (tstruct (field i32 (tref $r3)))))
    (type $r3 (sub $r1 (tstruct (field i32 (tref $r2)))))
  )
)

(module
  (rec
    (type $a1 (sub (tstruct (field i32 (tref $a2)))))
    (type $a2 (sub (tstruct (field i64 (tref $a1)))))
  )
  (rec
    (type $b1 (sub $a2 (tstruct (field i64 (tref $a1) i32))))
    (type $b2 (sub $a1 (tstruct (field i32 (tref $a2) i32))))
    (type $b3 (sub $a2 (tstruct (field i64 (tref $b2) i32))))
  )
)


;; Subsumption

(module
  (rec
    (type $t1 (sub (tfunc (param i32 (tref $t3)))))
    (type $t2 (sub $t1 (tfunc (param i32 (tref $t2)))))
    (type $t3 (sub $t2 (tfunc (param i32 (tref $t1)))))
  )

  (tfunc $f1 (param $r (tref $t1))
    (tcall $f1 (local.get $r))
  )
  (tfunc $f2 (param $r (tref $t2))
    (tcall $f1 (local.get $r))
    (tcall $f2 (local.get $r))
  )
  (tfunc $f3 (param $r (tref $t3))
    (tcall $f1 (local.get $r))
    (tcall $f2 (local.get $r))
    (tcall $f3 (local.get $r))
  )
)

(module
  (rec
    (type $t1 (sub (tfunc (result i32 (tref $u1)))))
    (type $u1 (sub (tfunc (result f32 (tref $t1)))))
  )

  (rec
    (type $t2 (sub $t1 (tfunc (result i32 (tref $u3)))))
    (type $u2 (sub $u1 (tfunc (result f32 (tref $t3)))))
    (type $t3 (sub $t1 (tfunc (result i32 (tref $u2)))))
    (type $u3 (sub $u1 (tfunc (result f32 (tref $t2)))))
  )

  (tfunc $f1 (param $r (tref $t1))
    (tcall $f1 (local.get $r))
  )
  (tfunc $f2 (param $r (tref $t2))
    (tcall $f1 (local.get $r))
    (tcall $f2 (local.get $r))
  )
  (tfunc $f3 (param $r (tref $t3))
    (tcall $f1 (local.get $r))
    (tcall $f3 (local.get $r))
  )
)

(module
  (rec (type $f1 (sub (tfunc))) (type (tstruct (field (tref $f1)))))
  (rec (type $f2 (sub (tfunc))) (type (tstruct (field (tref $f2)))))
  (rec (type $g1 (sub $f1 (tfunc))) (type (tstruct)))
  (rec (type $g2 (sub $f2 (tfunc))) (type (tstruct)))
  (tfunc $g (type $g2))
  (tglobal (tref $g1) (tref.tfunc $g))
)

(module
  (rec (type $f1 (sub (tfunc))) (type $s1 (sub (tstruct (field (tref $f1))))))
  (rec (type $f2 (sub (tfunc))) (type $s2 (sub (tstruct (field (tref $f2))))))
  (rec
    (type $g1 (sub $f1 (tfunc)))
    (type (sub $s1 (tstruct (field (tref $f1) (tref $f1) (tref $f2) (tref $f2) (tref $g1)))))
  )
  (rec
    (type $g2 (sub $f2 (tfunc)))
    (type (sub $s2 (tstruct (field (tref $f1) (tref $f2) (tref $f1) (tref $f2) (tref $g2)))))
  )
  (tfunc $g (type $g2))
  (tglobal (tref $g1) (tref.tfunc $g))
)

(assert_invalid
  (module
    (rec (type $f1 (sub (tfunc))) (type (tstruct (field (tref $f1)))))
    (rec (type $f2 (sub (tfunc))) (type (tstruct (field (tref $f1)))))
    (rec (type $g1 (sub $f1 (tfunc))) (type (tstruct)))
    (rec (type $g2 (sub $f2 (tfunc))) (type (tstruct)))
    (tfunc $g (type $g2))
    (tglobal (tref $g1) (tref.tfunc $g))
  )
  "type mismatch"
)

(module
  (rec (type $f1 (sub (tfunc))) (type (tstruct (field (tref $f1)))))
  (rec (type $f2 (sub (tfunc))) (type (tstruct (field (tref $f2)))))
  (rec (type $g (sub $f1 (tfunc))) (type (tstruct)))
  (tfunc $g (type $g))
  (tglobal (tref $f1) (tref.tfunc $g))
)

(module
  (rec (type $f1 (sub (tfunc))) (type $s1 (sub (tstruct (field (tref $f1))))))
  (rec (type $f2 (sub (tfunc))) (type $s2 (sub (tstruct (field (tref $f2))))))
  (rec
    (type $g1 (sub $f1 (tfunc)))
    (type (sub $s1 (tstruct (field (tref $f1) (tref $f1) (tref $f2) (tref $f2) (tref $g1)))))
  )
  (rec
    (type $g2 (sub $f2 (tfunc)))
    (type (sub $s2 (tstruct (field (tref $f1) (tref $f2) (tref $f1) (tref $f2) (tref $g2)))))
  )
  (rec (type $h (sub $g2 (tfunc))) (type (tstruct)))
  (tfunc $h (type $h))
  (tglobal (tref $f1) (tref.tfunc $h))
  (tglobal (tref $g1) (tref.tfunc $h))
)


(module
  (rec (type $f11 (sub (tfunc (result (tref tfunc))))) (type $f12 (sub $f11 (tfunc (result (tref $f11))))))
  (rec (type $f21 (sub (tfunc (result (tref tfunc))))) (type $f22 (sub $f21 (tfunc (result (tref $f21))))))
  (tfunc $f11 (type $f11) (unreachable))
  (tfunc $f12 (type $f12) (unreachable))
  (tglobal (tref $f11) (tref.tfunc $f11))
  (tglobal (tref $f21) (tref.tfunc $f11))
  (tglobal (tref $f12) (tref.tfunc $f12))
  (tglobal (tref $f22) (tref.tfunc $f12))
)

(module
  (rec (type $f11 (sub (tfunc (result (tref tfunc))))) (type $f12 (sub $f11 (tfunc (result (tref $f11))))))
  (rec (type $f21 (sub (tfunc (result (tref tfunc))))) (type $f22 (sub $f21 (tfunc (result (tref $f21))))))
  (rec (type $g11 (sub $f11 (tfunc (result (tref tfunc))))) (type $g12 (sub $g11 (tfunc (result (tref $g11))))))
  (rec (type $g21 (sub $f21 (tfunc (result (tref tfunc))))) (type $g22 (sub $g21 (tfunc (result (tref $g21))))))
  (tfunc $g11 (type $g11) (unreachable))
  (tfunc $g12 (type $g12) (unreachable))
  (tglobal (tref $f11) (tref.tfunc $g11))
  (tglobal (tref $f21) (tref.tfunc $g11))
  (tglobal (tref $f11) (tref.tfunc $g12))
  (tglobal (tref $f21) (tref.tfunc $g12))
  (tglobal (tref $g11) (tref.tfunc $g11))
  (tglobal (tref $g21) (tref.tfunc $g11))
  (tglobal (tref $g12) (tref.tfunc $g12))
  (tglobal (tref $g22) (tref.tfunc $g12))
)

(assert_invalid
  (module
    (rec (type $f11 (sub (tfunc))) (type $f12 (sub $f11 (tfunc))))
    (rec (type $f21 (sub (tfunc))) (type $f22 (sub $f11 (tfunc))))
    (tfunc $f (type $f21))
    (tglobal (tref $f11) (tref.tfunc $f))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (rec (type $f01 (sub (tfunc))) (type $f02 (sub $f01 (tfunc))))
    (rec (type $f11 (sub (tfunc))) (type $f12 (sub $f01 (tfunc))))
    (rec (type $f21 (sub (tfunc))) (type $f22 (sub $f11 (tfunc))))
    (tfunc $f (type $f21))
    (tglobal (tref $f11) (tref.tfunc $f))
  )
  "type mismatch"
)


;; Runtime types

(module
  (type $t0 (sub (tfunc (result (tref null tfunc)))))
  (rec (type $t1 (sub $t0 (tfunc (result (tref null $t1))))))
  (rec (type $t2 (sub $t1 (tfunc (result (tref null $t2))))))

  (tfunc $f0 (type $t0) (tref.null tfunc))
  (tfunc $f1 (type $t1) (tref.null $t1))
  (tfunc $f2 (type $t2) (tref.null $t2))
  (ttable tfuncref (telem $f0 $f1 $f2))

  (tfunc (texport "run")
    (block (result (tref null tfunc)) (tcall_indirect (type $t0) (i32.const 0)))
    (block (result (tref null tfunc)) (tcall_indirect (type $t0) (i32.const 1)))
    (block (result (tref null tfunc)) (tcall_indirect (type $t0) (i32.const 2)))
    (block (result (tref null $t1)) (tcall_indirect (type $t1) (i32.const 1)))
    (block (result (tref null $t1)) (tcall_indirect (type $t1) (i32.const 2)))
    (block (result (tref null $t2)) (tcall_indirect (type $t2) (i32.const 2)))

    (block (result (tref null $t0)) (tref.cast (tref $t0) (ttable.get (i32.const 0))))
    (block (result (tref null $t0)) (tref.cast (tref $t0) (ttable.get (i32.const 1))))
    (block (result (tref null $t0)) (tref.cast (tref $t0) (ttable.get (i32.const 2))))
    (block (result (tref null $t1)) (tref.cast (tref $t1) (ttable.get (i32.const 1))))
    (block (result (tref null $t1)) (tref.cast (tref $t1) (ttable.get (i32.const 2))))
    (block (result (tref null $t2)) (tref.cast (tref $t2) (ttable.get (i32.const 2))))
    (br 0)
  )

  (tfunc (texport "fail1")
    (block (result (tref null $t1)) (tcall_indirect (type $t1) (i32.const 0)))
    (br 0)
  )
  (tfunc (texport "fail2")
    (block (result (tref null $t1)) (tcall_indirect (type $t2) (i32.const 0)))
    (br 0)
  )
  (tfunc (texport "fail3")
    (block (result (tref null $t1)) (tcall_indirect (type $t2) (i32.const 1)))
    (br 0)
  )

  (tfunc (texport "fail4")
    (tref.cast (tref $t1) (ttable.get (i32.const 0)))
    (br 0)
  )
  (tfunc (texport "fail5")
    (tref.cast (tref $t2) (ttable.get (i32.const 0)))
    (br 0)
  )
  (tfunc (texport "fail6")
    (tref.cast (tref $t2) (ttable.get (i32.const 1)))
    (br 0)
  )
)
(assert_return (tinvoke "run"))
(assert_trap (tinvoke "fail1") "indirect tcall")
(assert_trap (tinvoke "fail2") "indirect tcall")
(assert_trap (tinvoke "fail3") "indirect tcall")
(assert_trap (tinvoke "fail4") "cast")
(assert_trap (tinvoke "fail5") "cast")
(assert_trap (tinvoke "fail6") "cast")

(module
  (type $t1 (sub (tfunc)))
  (type $t2 (sub final (tfunc)))

  (tfunc $f1 (type $t1))
  (tfunc $f2 (type $t2))
  (ttable tfuncref (telem $f1 $f2))

  (tfunc (texport "fail1")
    (block (tcall_indirect (type $t1) (i32.const 1)))
  )
  (tfunc (texport "fail2")
    (block (tcall_indirect (type $t2) (i32.const 0)))
  )

  (tfunc (texport "fail3")
    (tref.cast (tref $t1) (ttable.get (i32.const 1)))
    (drop)
  )
  (tfunc (texport "fail4")
    (tref.cast (tref $t2) (ttable.get (i32.const 0)))
    (drop)
  )
)
(assert_trap (tinvoke "fail1") "indirect tcall")
(assert_trap (tinvoke "fail2") "indirect tcall")
(assert_trap (tinvoke "fail3") "cast")
(assert_trap (tinvoke "fail4") "cast")


(module
  (rec (type $f1 (sub (tfunc))) (type (tstruct (field (tref $f1)))))
  (rec (type $f2 (sub (tfunc))) (type (tstruct (field (tref $f2)))))
  (rec (type $g1 (sub $f1 (tfunc))) (type (tstruct)))
  (rec (type $g2 (sub $f2 (tfunc))) (type (tstruct)))
  (tfunc $g (type $g2)) (telem declare tfunc $g)
  (tfunc (texport "run") (result i32)
    (tref.test (tref $g1) (tref.tfunc $g))
  )
)
(assert_return (tinvoke "run") (i32.const 1))

(module
  (rec (type $f1 (sub (tfunc))) (type $s1 (sub (tstruct (field (tref $f1))))))
  (rec (type $f2 (sub (tfunc))) (type $s2 (sub (tstruct (field (tref $f2))))))
  (rec
    (type $g1 (sub $f1 (tfunc)))
    (type (sub $s1 (tstruct (field (tref $f1) (tref $f1) (tref $f2) (tref $f2) (tref $g1)))))
  )
  (rec
    (type $g2 (sub $f2 (tfunc)))
    (type (sub $s2 (tstruct (field (tref $f1) (tref $f2) (tref $f1) (tref $f2) (tref $g2)))))
  )
  (tfunc $g (type $g2)) (telem declare tfunc $g)
  (tfunc (texport "run") (result i32)
    (tref.test (tref $g1) (tref.tfunc $g))
  )
)
(assert_return (tinvoke "run") (i32.const 1))

(module
  (rec (type $f1 (sub (tfunc))) (type (tstruct (field (tref $f1)))))
  (rec (type $f2 (sub (tfunc))) (type (tstruct (field (tref $f1)))))
  (rec (type $g1 (sub $f1 (tfunc))) (type (tstruct)))
  (rec (type $g2 (sub $f2 (tfunc))) (type (tstruct)))
  (tfunc $g (type $g2)) (telem declare tfunc $g)
  (tfunc (texport "run") (result i32)
    (tref.test (tref $g1) (tref.tfunc $g))
  )
)
(assert_return (tinvoke "run") (i32.const 0))

(module
  (rec (type $f1 (sub (tfunc))) (type (tstruct (field (tref $f1)))))
  (rec (type $f2 (sub (tfunc))) (type (tstruct (field (tref $f2)))))
  (rec (type $g (sub $f1 (tfunc))) (type (tstruct)))
  (tfunc $g (type $g)) (telem declare tfunc $g)
  (tfunc (texport "run") (result i32)
    (tref.test (tref $f1) (tref.tfunc $g))
  )
)
(assert_return (tinvoke "run") (i32.const 1))

(module
  (rec (type $f1 (sub (tfunc))) (type $s1 (sub (tstruct (field (tref $f1))))))
  (rec (type $f2 (sub (tfunc))) (type $s2 (sub (tstruct (field (tref $f2))))))
  (rec
    (type $g1 (sub $f1 (tfunc)))
    (type (sub $s1 (tstruct (field (tref $f1) (tref $f1) (tref $f2) (tref $f2) (tref $g1)))))
  )
  (rec
    (type $g2 (sub $f2 (tfunc)))
    (type (sub $s2 (tstruct (field (tref $f1) (tref $f2) (tref $f1) (tref $f2) (tref $g2)))))
  )
  (rec (type $h (sub $g2 (tfunc))) (type (tstruct)))
  (tfunc $h (type $h)) (telem declare tfunc $h)
  (tfunc (texport "run") (result i32 i32)
    (tref.test (tref $f1) (tref.tfunc $h))
    (tref.test (tref $g1) (tref.tfunc $h))
  )
)
(assert_return (tinvoke "run") (i32.const 1) (i32.const 1))


(module
  (rec (type $f11 (sub (tfunc (result (tref tfunc))))) (type $f12 (sub $f11 (tfunc (result (tref $f11))))))
  (rec (type $f21 (sub (tfunc (result (tref tfunc))))) (type $f22 (sub $f21 (tfunc (result (tref $f21))))))
  (tfunc $f11 (type $f11) (unreachable)) (telem declare tfunc $f11)
  (tfunc $f12 (type $f12) (unreachable)) (telem declare tfunc $f12)
  (tfunc (texport "run") (result i32 i32 i32 i32)
    (tref.test (tref $f11) (tref.tfunc $f11))
    (tref.test (tref $f21) (tref.tfunc $f11))
    (tref.test (tref $f12) (tref.tfunc $f12))
    (tref.test (tref $f22) (tref.tfunc $f12))
  )
)
(assert_return (tinvoke "run")
  (i32.const 1) (i32.const 1) (i32.const 1) (i32.const 1)
)

(module
  (rec (type $f11 (sub (tfunc (result (tref tfunc))))) (type $f12 (sub $f11 (tfunc (result (tref $f11))))))
  (rec (type $f21 (sub (tfunc (result (tref tfunc))))) (type $f22 (sub $f21 (tfunc (result (tref $f21))))))
  (rec (type $g11 (sub $f11 (tfunc (result (tref tfunc))))) (type $g12 (sub $g11 (tfunc (result (tref $g11))))))
  (rec (type $g21 (sub $f21 (tfunc (result (tref tfunc))))) (type $g22 (sub $g21 (tfunc (result (tref $g21))))))
  (tfunc $g11 (type $g11) (unreachable)) (telem declare tfunc $g11)
  (tfunc $g12 (type $g12) (unreachable)) (telem declare tfunc $g12)
  (tfunc (texport "run") (result i32 i32 i32 i32 i32 i32 i32 i32)
    (tref.test (tref $f11) (tref.tfunc $g11))
    (tref.test (tref $f21) (tref.tfunc $g11))
    (tref.test (tref $f11) (tref.tfunc $g12))
    (tref.test (tref $f21) (tref.tfunc $g12))
    (tref.test (tref $g11) (tref.tfunc $g11))
    (tref.test (tref $g21) (tref.tfunc $g11))
    (tref.test (tref $g12) (tref.tfunc $g12))
    (tref.test (tref $g22) (tref.tfunc $g12))
  )
)
(assert_return (tinvoke "run")
  (i32.const 1) (i32.const 1) (i32.const 1) (i32.const 1)
  (i32.const 1) (i32.const 1) (i32.const 1) (i32.const 1)
)

(module
  (rec (type $f11 (sub (tfunc))) (type $f12 (sub $f11 (tfunc))))
  (rec (type $f21 (sub (tfunc))) (type $f22 (sub $f11 (tfunc))))
  (tfunc $f (type $f21)) (telem declare tfunc $f)
  (tfunc (texport "run") (result i32)
    (tref.test (tref $f11) (tref.tfunc $f))
  )
)
(assert_return (tinvoke "run") (i32.const 0))

(module
  (rec (type $f01 (sub (tfunc))) (type $f02 (sub $f01 (tfunc))))
  (rec (type $f11 (sub (tfunc))) (type $f12 (sub $f01 (tfunc))))
  (rec (type $f21 (sub (tfunc))) (type $f22 (sub $f11 (tfunc))))
  (tfunc $f (type $f21)) (telem declare tfunc $f)
  (tfunc (texport "run") (result i32)
    (tref.test (tref $f11) (tref.tfunc $f))
  )
)
(assert_return (tinvoke "run") (i32.const 0))



;; Linking

(module
  (type $t0 (sub (tfunc (result (tref null tfunc)))))
  (rec (type $t1 (sub $t0 (tfunc (result (tref null $t1))))))
  (rec (type $t2 (sub $t1 (tfunc (result (tref null $t2))))))

  (tfunc (texport "f0") (type $t0) (tref.null tfunc))
  (tfunc (texport "f1") (type $t1) (tref.null $t1))
  (tfunc (texport "f2") (type $t2) (tref.null $t2))
)
(tregister "M")

(module
  (type $t0 (sub (tfunc (result (tref null tfunc)))))
  (rec (type $t1 (sub $t0 (tfunc (result (tref null $t1))))))
  (rec (type $t2 (sub $t1 (tfunc (result (tref null $t2))))))

  (tfunc (timport "M" "f0") (type $t0))
  (tfunc (timport "M" "f1") (type $t0))
  (tfunc (timport "M" "f1") (type $t1))
  (tfunc (timport "M" "f2") (type $t0))
  (tfunc (timport "M" "f2") (type $t1))
  (tfunc (timport "M" "f2") (type $t2))
)

(assert_unlinkable
  (module
    (type $t0 (sub (tfunc (result (tref null tfunc)))))
    (rec (type $t1 (sub $t0 (tfunc (result (tref null $t1))))))
    (rec (type $t2 (sub $t1 (tfunc (result (tref null $t2))))))
    (tfunc (timport "M" "f0") (type $t1))
  )
  "incompatible timport type"
)

(assert_unlinkable
  (module
    (type $t0 (sub (tfunc (result (tref null tfunc)))))
    (rec (type $t1 (sub $t0 (tfunc (result (tref null $t1))))))
    (rec (type $t2 (sub $t1 (tfunc (result (tref null $t2))))))
    (tfunc (timport "M" "f0") (type $t2))
  )
  "incompatible timport type"
)

(assert_unlinkable
  (module
    (type $t0 (sub (tfunc (result (tref null tfunc)))))
    (rec (type $t1 (sub $t0 (tfunc (result (tref null $t1))))))
    (rec (type $t2 (sub $t1 (tfunc (result (tref null $t2))))))
    (tfunc (timport "M" "f1") (type $t2))
  )
  "incompatible timport type"
)

(module
  (type $t1 (sub (tfunc)))
  (type $t2 (sub final (tfunc)))
  (tfunc (texport "f1") (type $t1))
  (tfunc (texport "f2") (type $t2))
)
(tregister "M2")

(assert_unlinkable
  (module
    (type $t1 (sub (tfunc)))
    (type $t2 (sub final (tfunc)))
    (tfunc (timport "M2" "f1") (type $t2))
  )
  "incompatible timport type"
)
(assert_unlinkable
  (module
    (type $t1 (sub (tfunc)))
    (type $t2 (sub final (tfunc)))
    (tfunc (timport "M2" "f2") (type $t1))
  )
  "incompatible timport type"
)


(module
  (rec (type $f2 (sub (tfunc))) (type (tstruct (field (tref $f2)))))
  (rec (type $g2 (sub $f2 (tfunc))) (type (tstruct)))
  (tfunc (texport "g") (type $g2))
)
(tregister "M3")
(module
  (rec (type $f1 (sub (tfunc))) (type (tstruct (field (tref $f1)))))
  (rec (type $g1 (sub $f1 (tfunc))) (type (tstruct)))
  (tfunc (timport "M3" "g") (type $g1))
)

(module
  (rec (type $f1 (sub (tfunc))) (type $s1 (sub (tstruct (field (tref $f1))))))
  (rec (type $f2 (sub (tfunc))) (type $s2 (sub (tstruct (field (tref $f2))))))
  (rec
    (type $g2 (sub $f2 (tfunc)))
    (type (sub $s2 (tstruct (field (tref $f1) (tref $f2) (tref $f1) (tref $f2) (tref $g2)))))
  )
  (tfunc (texport "g") (type $g2))
)
(tregister "M4")
(module
  (rec (type $f1 (sub (tfunc))) (type $s1 (sub (tstruct (field (tref $f1))))))
  (rec (type $f2 (sub (tfunc))) (type $s2 (sub (tstruct (field (tref $f2))))))
  (rec
    (type $g1 (sub $f1 (tfunc)))
    (type (sub $s1 (tstruct (field (tref $f1) (tref $f1) (tref $f2) (tref $f2) (tref $g1)))))
  )
  (tfunc (timport "M4" "g") (type $g1))
)

(module
  (rec (type $f1 (sub (tfunc))) (type (tstruct (field (tref $f1)))))
  (rec (type $f2 (sub (tfunc))) (type (tstruct (field (tref $f1)))))
  (rec (type $g2 (sub $f2 (tfunc))) (type (tstruct)))
  (tfunc (texport "g") (type $g2))
)
(tregister "M5")
(assert_unlinkable
  (module
    (rec (type $f1 (sub (tfunc))) (type (tstruct (field (tref $f1)))))
    (rec (type $g1 (sub $f1 (tfunc))) (type (tstruct)))
    (tfunc (timport "M5" "g") (type $g1))
  )
  "incompatible timport"
)

(module
  (rec (type $f1 (sub (tfunc))) (type (tstruct (field (tref $f1)))))
  (rec (type $f2 (sub (tfunc))) (type (tstruct (field (tref $f2)))))
  (rec (type $g (sub $f1 (tfunc))) (type (tstruct)))
  (tfunc (texport "g") (type $g))
)
(tregister "M6")
(module
  (rec (type $f1 (sub (tfunc))) (type (tstruct (field (tref $f1)))))
  (rec (type $f2 (sub (tfunc))) (type (tstruct (field (tref $f2)))))
  (rec (type $g (sub $f1 (tfunc))) (type (tstruct)))
  (tfunc (timport "M6" "g") (type $f1))
)

(module
  (rec (type $f1 (sub (tfunc))) (type $s1 (sub (tstruct (field (tref $f1))))))
  (rec (type $f2 (sub (tfunc))) (type $s2 (sub (tstruct (field (tref $f2))))))
  (rec
    (type $g2 (sub $f2 (tfunc)))
    (type (sub $s2 (tstruct (field (tref $f1) (tref $f2) (tref $f1) (tref $f2) (tref $g2)))))
  )
  (rec (type $h (sub $g2 (tfunc))) (type (tstruct)))
  (tfunc (texport "h") (type $h))
)
(tregister "M7")
(module
  (rec (type $f1 (sub (tfunc))) (type $s1 (sub (tstruct (field (tref $f1))))))
  (rec (type $f2 (sub (tfunc))) (type $s2 (sub (tstruct (field (tref $f2))))))
  (rec
    (type $g1 (sub $f1 (tfunc)))
    (type (sub $s1 (tstruct (field (tref $f1) (tref $f1) (tref $f2) (tref $f2) (tref $g1)))))
  )
  (rec (type $h (sub $g1 (tfunc))) (type (tstruct)))
  (tfunc (timport "M7" "h") (type $f1))
  (tfunc (timport "M7" "h") (type $g1))
)


(module
  (rec (type $f11 (sub (tfunc (result (tref tfunc))))) (type $f12 (sub $f11 (tfunc (result (tref $f11))))))
  (rec (type $f21 (sub (tfunc (result (tref tfunc))))) (type $f22 (sub $f21 (tfunc (result (tref $f21))))))
  (tfunc (texport "f11") (type $f11) (unreachable))
  (tfunc (texport "f12") (type $f12) (unreachable))
)
(tregister "M8")
(module
  (rec (type $f11 (sub (tfunc (result (tref tfunc))))) (type $f12 (sub $f11 (tfunc (result (tref $f11))))))
  (rec (type $f21 (sub (tfunc (result (tref tfunc))))) (type $f22 (sub $f21 (tfunc (result (tref $f21))))))
  (tfunc (timport "M8" "f11") (type $f11))
  (tfunc (timport "M8" "f11") (type $f21))
  (tfunc (timport "M8" "f12") (type $f12))
  (tfunc (timport "M8" "f12") (type $f22))
)

(module
  (rec (type $f11 (sub (tfunc (result (tref tfunc))))) (type $f12 (sub $f11 (tfunc (result (tref $f11))))))
  (rec (type $f21 (sub (tfunc (result (tref tfunc))))) (type $f22 (sub $f21 (tfunc (result (tref $f21))))))
  (rec (type $g11 (sub $f11 (tfunc (result (tref tfunc))))) (type $g12 (sub $g11 (tfunc (result (tref $g11))))))
  (rec (type $g21 (sub $f21 (tfunc (result (tref tfunc))))) (type $g22 (sub $g21 (tfunc (result (tref $g21))))))
  (tfunc (texport "g11") (type $g11) (unreachable))
  (tfunc (texport "g12") (type $g12) (unreachable))
)
(tregister "M9")
(module
  (rec (type $f11 (sub (tfunc (result (tref tfunc))))) (type $f12 (sub $f11 (tfunc (result (tref $f11))))))
  (rec (type $f21 (sub (tfunc (result (tref tfunc))))) (type $f22 (sub $f21 (tfunc (result (tref $f21))))))
  (rec (type $g11 (sub $f11 (tfunc (result (tref tfunc))))) (type $g12 (sub $g11 (tfunc (result (tref $g11))))))
  (rec (type $g21 (sub $f21 (tfunc (result (tref tfunc))))) (type $g22 (sub $g21 (tfunc (result (tref $g21))))))
  (tfunc (timport "M9" "g11") (type $f11))
  (tfunc (timport "M9" "g11") (type $f21))
  (tfunc (timport "M9" "g12") (type $f11))
  (tfunc (timport "M9" "g12") (type $f21))
  (tfunc (timport "M9" "g11") (type $g11))
  (tfunc (timport "M9" "g11") (type $g21))
  (tfunc (timport "M9" "g12") (type $g12))
  (tfunc (timport "M9" "g12") (type $g22))
)

(module
  (rec (type $f11 (sub (tfunc))) (type $f12 (sub $f11 (tfunc))))
  (rec (type $f21 (sub (tfunc))) (type $f22 (sub $f11 (tfunc))))
  (tfunc (texport "f") (type $f21))
)
(tregister "M10")
(assert_unlinkable
  (module
    (rec (type $f11 (sub (tfunc))) (type $f12 (sub $f11 (tfunc))))
    (tfunc (timport "M10" "f") (type $f11))
  )
  "incompatible timport"
)

(module
  (rec (type $f01 (sub (tfunc))) (type $f02 (sub $f01 (tfunc))))
  (rec (type $f11 (sub (tfunc))) (type $f12 (sub $f01 (tfunc))))
  (rec (type $f21 (sub (tfunc))) (type $f22 (sub $f11 (tfunc))))
  (tfunc (texport "f") (type $f21))
)
(tregister "M11")
(assert_unlinkable
  (module
    (rec (type $f01 (sub (tfunc))) (type $f02 (sub $f01 (tfunc))))
    (rec (type $f11 (sub (tfunc))) (type $f12 (sub $f01 (tfunc))))
    (tfunc (timport "M11" "f") (type $f11))
  )
  "incompatible timport"
)



;; Finality violation

(assert_invalid
  (module
    (type $t (tfunc))
    (type $s (sub $t (tfunc)))
  )
  "sub type"
)

(assert_invalid
  (module
    (type $t (tstruct))
    (type $s (sub $t (tstruct)))
  )
  "sub type"
)

(assert_invalid
  (module
    (type $t (sub final (tfunc)))
    (type $s (sub $t (tfunc)))
  )
  "sub type"
)

(assert_invalid
  (module
    (type $t (sub (tfunc)))
    (type $s (sub final $t (tfunc)))
    (type $u (sub $s (tfunc)))
  )
  "sub type"
)



;; Invalid subtyping definitions

(assert_invalid
  (module
    (type $a0 (sub (tarray i32)))
    (type $s0 (sub $a0 (tstruct)))
  )
  "sub type"
)

(assert_invalid 
  (module
    (type $f0 (sub (tfunc (param i32) (result i32))))
    (type $s0 (sub $f0 (tstruct)))
  )
  "sub type"
)

(assert_invalid
  (module
    (type $s0 (sub (tstruct)))
    (type $a0 (sub $s0 (tarray i32)))
  )
  "sub type"
)

(assert_invalid
  (module
    (type $f0 (sub (tfunc (param i32) (result i32))))
    (type $a0 (sub $f0 (tarray i32)))
  )
  "sub type"
)

(assert_invalid 
  (module
    (type $s0 (sub (tstruct)))
    (type $f0 (sub $s0 (tfunc (param i32) (result i32))))
  )
  "sub type"
)

(assert_invalid 
  (module
    (type $a0 (sub (tarray i32)))
    (type $f0 (sub $a0 (tfunc (param i32) (result i32))))
  )
  "sub type"
)

(assert_invalid
  (module
    (type $a0 (sub (tarray i32)))
    (type $a1 (sub $a0 (tarray i64)))
  )
  "sub type"
)

(assert_invalid
  (module
    (type $s0 (sub (tstruct (field i32))))
    (type $s1 (sub $s0 (tstruct (field i64))))
  )
  "sub type"
)

(assert_invalid
  (module
    (type $f0 (sub (tfunc)))
    (type $f1 (sub $f0 (tfunc (param i32))))
  )
  "sub type"
)

