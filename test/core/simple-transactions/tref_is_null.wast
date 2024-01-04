(module
  (type $t (tfunc))
  (tfunc $dummy)

  (tfunc $f1 (texport "tfuncref") (param $x tfuncref) (result i32)
    (tref.is_null (local.get $x))
  )
  (tfunc $f2 (texport "texterntref") (param $x texterntref) (result i32)
    (tref.is_null (local.get $x))
  )
  (tfunc $f3 (param $x (tref null $t)) (result i32)
    (tref.is_null (local.get $x))
  )
  (tfunc $f3' (texport "tref-null") (result i32)
    (tcall $f3 (tref.null $t))
  )

  (ttable $t1 2 tfuncref)
  (ttable $t2 2 texterntref)
  (ttable $t3 2 (tref null $t))
  (telem (ttable $t1) (i32.const 1) tfunc $dummy)
  (telem (ttable $t3) (i32.const 1) (tref $t) (tref.tfunc $dummy))

  (tfunc (texport "init") (param $r texterntref)
    (ttable.set $t2 (i32.const 1) (local.get $r))
  )
  (tfunc (texport "deinit")
    (ttable.set $t1 (i32.const 1) (tref.null tfunc))
    (ttable.set $t2 (i32.const 1) (tref.null textern))
    (ttable.set $t3 (i32.const 1) (tref.null $t))
  )

  (tfunc (texport "tfuncref-telem") (param $x i32) (result i32)
    (tcall $f1 (ttable.get $t1 (local.get $x)))
  )
  (tfunc (texport "texterntref-telem") (param $x i32) (result i32)
    (tcall $f2 (ttable.get $t2 (local.get $x)))
  )
  (tfunc (texport "tref-telem") (param $x i32) (result i32)
    (tcall $f3 (ttable.get $t3 (local.get $x)))
  )
)

(assert_return (tinvoke "tfuncref" (tref.null tfunc)) (i32.const 1))
(assert_return (tinvoke "texterntref" (tref.null textern)) (i32.const 1))
(assert_return (tinvoke "tref-null") (i32.const 1))

(assert_return (tinvoke "texterntref" (tref.textern 1)) (i32.const 0))

(tinvoke "init" (tref.textern 0))

(assert_return (tinvoke "tfuncref-telem" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "texterntref-telem" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "tref-telem" (i32.const 0)) (i32.const 1))

(assert_return (tinvoke "tfuncref-telem" (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "texterntref-telem" (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "tref-telem" (i32.const 1)) (i32.const 0))

(tinvoke "deinit")

(assert_return (tinvoke "tfuncref-telem" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "texterntref-telem" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "tref-telem" (i32.const 0)) (i32.const 1))

(assert_return (tinvoke "tfuncref-telem" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "texterntref-telem" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "tref-telem" (i32.const 1)) (i32.const 1))


(module
  (type $t (tfunc))
  (tfunc (param $r (tref $t)) (drop (tref.is_null (local.get $r))))
  (tfunc (param $r (tref tfunc)) (drop (tref.is_null (local.get $r))))
  (tfunc (param $r (tref textern)) (drop (tref.is_null (local.get $r))))
)

(assert_invalid
  (module (tfunc $ref-vs-num (param i32) (tref.is_null (local.get 0))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $ref-vs-empty (tref.is_null)))
  "type mismatch"
)
