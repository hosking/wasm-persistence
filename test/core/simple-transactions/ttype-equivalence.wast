;; Syntactic types (validation time)

;; Simple types.

(module
  (type $t1 (tfunc (param f32 f32) (result f32)))
  (type $t2 (tfunc (param $x f32) (param $y f32) (result f32)))

  (tfunc $f1 (param $r (tref $t1)) (tcall $f2 (local.get $r)))
  (tfunc $f2 (param $r (tref $t2)) (tcall $f1 (local.get $r)))
)


;; Indirect types.

(module
  (type $s0 (tfunc (param i32) (result f32)))
  (type $s1 (tfunc (param i32 (tref $s0)) (result (tref $s0))))
  (type $s2 (tfunc (param i32 (tref $s0)) (result (tref $s0))))
  (type $t1 (tfunc (param (tref $s1)) (result (tref $s2))))
  (type $t2 (tfunc (param (tref $s2)) (result (tref $s1))))

  (tfunc $f1 (param $r (tref $t1)) (tcall $f2 (local.get $r)))
  (tfunc $f2 (param $r (tref $t2)) (tcall $f1 (local.get $r)))
)


;; Recursive types.

(module
  (rec (type $t1 (tfunc (param i32 (tref $t1)))))
  (rec (type $t2 (tfunc (param i32 (tref $t2)))))

  (tfunc $f1 (param $r (tref $t1)) (tcall $f2 (local.get $r)))
  (tfunc $f2 (param $r (tref $t2)) (tcall $f1 (local.get $r)))
)

(module
  (type $t1 (tfunc (param i32 (tref $t1))))
  (type $t2 (tfunc (param i32 (tref $t2))))

  (tfunc $f1 (param $r (tref $t1)) (tcall $f2 (local.get $r)))
  (tfunc $f2 (param $r (tref $t2)) (tcall $f1 (local.get $r)))
)


;; Isomorphic recursive types.

(module
  (rec
    (type $t0 (tfunc (param i32 (tref $t1))))
    (type $t1 (tfunc (param i32 (tref $t0))))
  )
  (rec
    (type $t2 (tfunc (param i32 (tref $t3))))
    (type $t3 (tfunc (param i32 (tref $t2))))
  )

  (tfunc $f0 (param $r (tref $t0))
    (tcall $f2 (local.get $r))
  )
  (tfunc $f1 (param $r (tref $t1))
    (tcall $f3 (local.get $r))
  )
  (tfunc $f2 (param $r (tref $t2))
    (tcall $f0 (local.get $r))
  )
  (tfunc $f3 (param $r (tref $t3))
    (tcall $f1 (local.get $r))
  )
)


;; Invalid recursion.

(assert_invalid
  (module
    (type $t1 (tfunc (param (tref $t2))))
    (type $t2 (tfunc (param (tref $t1))))
  )
  "unknown type"
)


;; Semantic types (run time)

;; Simple types.

(module
  (type $t1 (tfunc (param f32 f32)))
  (type $t2 (tfunc (param $x f32) (param $y f32)))

  (tfunc $f1 (type $t1))
  (tfunc $f2 (type $t2))
  (ttable tfuncref (telem $f1 $f2))

  (tfunc (texport "run")
    (tcall_indirect (type $t1) (f32.const 1) (f32.const 2) (i32.const 1))
    (tcall_indirect (type $t2) (f32.const 1) (f32.const 2) (i32.const 0))
  )
)
(assert_return (tinvoke "run"))


;; Indirect types.

(module
  (type $s0 (tfunc (param i32)))
  (type $s1 (tfunc (param i32 (tref $s0))))
  (type $s2 (tfunc (param i32 (tref $s0))))
  (type $t1 (tfunc (param (tref $s1))))
  (type $t2 (tfunc (param (tref $s2))))

  (tfunc $s1 (type $s1))
  (tfunc $s2 (type $s2))
  (tfunc $f1 (type $t1))
  (tfunc $f2 (type $t2))
  (ttable tfuncref (telem $f1 $f2 $s1 $s2))

  (tfunc (texport "run")
    (tcall_indirect (type $t1) (tref.tfunc $s1) (i32.const 0))
    (tcall_indirect (type $t1) (tref.tfunc $s1) (i32.const 1))
    (tcall_indirect (type $t1) (tref.tfunc $s2) (i32.const 0))
    (tcall_indirect (type $t1) (tref.tfunc $s2) (i32.const 1))
    (tcall_indirect (type $t2) (tref.tfunc $s1) (i32.const 0))
    (tcall_indirect (type $t2) (tref.tfunc $s1) (i32.const 1))
    (tcall_indirect (type $t2) (tref.tfunc $s2) (i32.const 0))
    (tcall_indirect (type $t2) (tref.tfunc $s2) (i32.const 1))
  )
)
(assert_return (tinvoke "run"))


;; Recursive types.

(module
  (rec (type $t1 (tfunc (result (tref null $t1)))))
  (rec (type $t2 (tfunc (result (tref null $t2)))))

  (tfunc $f1 (type $t1) (tref.null $t1))
  (tfunc $f2 (type $t2) (tref.null $t2))
  (ttable tfuncref (telem $f1 $f2))

  (tfunc (texport "run")
    (block (result (tref null $t1)) (tcall_indirect (type $t1) (i32.const 0)))
    (block (result (tref null $t1)) (tcall_indirect (type $t2) (i32.const 0)))
    (block (result (tref null $t2)) (tcall_indirect (type $t1) (i32.const 0)))
    (block (result (tref null $t2)) (tcall_indirect (type $t2) (i32.const 0)))
    (block (result (tref null $t1)) (tcall_indirect (type $t1) (i32.const 1)))
    (block (result (tref null $t1)) (tcall_indirect (type $t2) (i32.const 1)))
    (block (result (tref null $t2)) (tcall_indirect (type $t1) (i32.const 1)))
    (block (result (tref null $t2)) (tcall_indirect (type $t2) (i32.const 1)))
    (br 0)
  )
)
(assert_return (tinvoke "run"))


;; Isomorphic recursive types.

(module
  (rec
    (type $t1 (tfunc (param i32 (tref $t1))))
    (type $t2 (tfunc (param i32 (tref $t3))))
    (type $t3 (tfunc (param i32 (tref $t2))))
  )

  (rec
    (type $u1 (tfunc (param i32 (tref $u1))))
    (type $u2 (tfunc (param i32 (tref $u3))))
    (type $u3 (tfunc (param i32 (tref $u2))))
  )

  (tfunc $f1 (type $t1))
  (tfunc $f2 (type $t2))
  (tfunc $f3 (type $t3))
  (ttable tfuncref (telem $f1 $f2 $f3))

  (tfunc (texport "run")
    (tcall_indirect (type $t1) (i32.const 1) (tref.tfunc $f1) (i32.const 0))
    (tcall_indirect (type $t2) (i32.const 1) (tref.tfunc $f3) (i32.const 1))
    (tcall_indirect (type $t3) (i32.const 1) (tref.tfunc $f2) (i32.const 2))
    (tcall_indirect (type $u1) (i32.const 1) (tref.tfunc $f1) (i32.const 0))
    (tcall_indirect (type $u2) (i32.const 1) (tref.tfunc $f3) (i32.const 1))
    (tcall_indirect (type $u3) (i32.const 1) (tref.tfunc $f2) (i32.const 2))
  )
)
(assert_return (tinvoke "run"))


;; Semantic types (link time)

;; Simple types.

(module
  (type $t1 (tfunc (param f32 f32) (result f32)))
  (tfunc (texport "f") (param (tref $t1)))
)
(tregister "M")
(module
  (type $t2 (tfunc (param $x f32) (param $y f32) (result f32)))
  (tfunc (timport "M" "f") (param (tref $t2)))
)


;; Indirect types.

(module
  (type $s0 (tfunc (param i32) (result f32)))
  (type $s1 (tfunc (param i32 (tref $s0)) (result (tref $s0))))
  (type $s2 (tfunc (param i32 (tref $s0)) (result (tref $s0))))
  (type $t1 (tfunc (param (tref $s1)) (result (tref $s2))))
  (type $t2 (tfunc (param (tref $s2)) (result (tref $s1))))
  (tfunc (texport "f1") (param (tref $t1)))
  (tfunc (texport "f2") (param (tref $t1)))
)
(tregister "N")
(module
  (type $s0 (tfunc (param i32) (result f32)))
  (type $s1 (tfunc (param i32 (tref $s0)) (result (tref $s0))))
  (type $s2 (tfunc (param i32 (tref $s0)) (result (tref $s0))))
  (type $t1 (tfunc (param (tref $s1)) (result (tref $s2))))
  (type $t2 (tfunc (param (tref $s2)) (result (tref $s1))))
  (tfunc (timport "N" "f1") (param (tref $t1)))
  (tfunc (timport "N" "f1") (param (tref $t2)))
  (tfunc (timport "N" "f2") (param (tref $t1)))
  (tfunc (timport "N" "f2") (param (tref $t1)))
)


;; Recursive types.

(module
  (rec (type $t1 (tfunc (param i32 (tref $t1)))))
  (tfunc (texport "f") (param (tref $t1)))
)
(tregister "Mr1")
(module
  (rec (type $t2 (tfunc (param i32 (tref $t2)))))
  (tfunc (timport "Mr1" "f") (param (tref $t2)))
)


;; Isomorphic recursive types.

(module
  (rec
    (type $t1 (tfunc (param i32 (tref $t1))))
    (type $t2 (tfunc (param i32 (tref $t3))))
    (type $t3 (tfunc (param i32 (tref $t2))))
  )
  (tfunc (texport "f1") (param (tref $t1)))
  (tfunc (texport "f2") (param (tref $t2)))
  (tfunc (texport "f3") (param (tref $t3)))
)
(tregister "Mr2")
(module
  (rec
    (type $t1 (tfunc (param i32 (tref $t1))))
    (type $t2 (tfunc (param i32 (tref $t3))))
    (type $t3 (tfunc (param i32 (tref $t2))))
  )
  (tfunc (timport "Mr2" "f1") (param (tref $t1)))
  (tfunc (timport "Mr2" "f2") (param (tref $t2)))
  (tfunc (timport "Mr2" "f3") (param (tref $t3)))
)

(module
  (rec
    (type $t1 (tfunc (param i32 (tref $t3))))
    (type $t2 (tfunc (param i32 (tref $t1))))
    (type $t3 (tfunc (param i32 (tref $t2))))
  )
  (tfunc (texport "f1") (param (tref $t1)))
  (tfunc (texport "f2") (param (tref $t2)))
  (tfunc (texport "f3") (param (tref $t3)))
)
(tregister "Mr3")
(module
  (rec
    (type $t1 (tfunc (param i32 (tref $t3))))
    (type $t2 (tfunc (param i32 (tref $t1))))
    (type $t3 (tfunc (param i32 (tref $t2))))
  )
  (tfunc (timport "Mr3" "f1") (param (tref $t1)))
  (tfunc (timport "Mr3" "f2") (param (tref $t2)))
  (tfunc (timport "Mr3" "f3") (param (tref $t3)))
)

(module
  (rec
    (type $t1 (tfunc (param i32 (tref $u1))))
    (type $u1 (tfunc (param f32 (tref $t1))))
  )

  (rec
    (type $t2 (tfunc (param i32 (tref $u3))))
    (type $u2 (tfunc (param f32 (tref $t3))))
    (type $t3 (tfunc (param i32 (tref $u2))))
    (type $u3 (tfunc (param f32 (tref $t2))))
  )

  (tfunc (texport "f1") (param (tref $t1)))
  (tfunc (texport "f2") (param (tref $t2)))
  (tfunc (texport "f3") (param (tref $t3)))
)
(tregister "Mr4")
(module
  (rec
    (type $t1 (tfunc (param i32 (tref $u1))))
    (type $u1 (tfunc (param f32 (tref $t1))))
  )

  (rec
    (type $t2 (tfunc (param i32 (tref $u3))))
    (type $u2 (tfunc (param f32 (tref $t3))))
    (type $t3 (tfunc (param i32 (tref $u2))))
    (type $u3 (tfunc (param f32 (tref $t2))))
  )

  (tfunc (timport "Mr4" "f1") (param (tref $t1)))
  (tfunc (timport "Mr4" "f2") (param (tref $t2)))
  (tfunc (timport "Mr4" "f3") (param (tref $t3)))
)
