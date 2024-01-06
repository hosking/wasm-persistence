(module
  (ttable $t2 2 texterntref)
  (ttable $t3 3 tfuncref)
  (telem (ttable $t3) (i32.const 1) tfunc $dummy)
  (tfunc $dummy)

  (tfunc (texport "init") (param $r texterntref)
    (ttable.set $t2 (i32.const 1) (local.get $r))
    (ttable.set $t3 (i32.const 2) (ttable.get $t3 (i32.const 1)))
  )

  (tfunc (texport "get-texterntref") (param $i i32) (result texterntref)
    (ttable.get (local.get $i))
  )
  (tfunc $f3 (texport "get-tfuncref") (param $i i32) (result tfuncref)
    (ttable.get $t3 (local.get $i))
  )

  (tfunc (texport "is_null-tfuncref") (param $i i32) (result i32)
    (tref.is_null (tcall $f3 (local.get $i)))
  )
)

(tinvoke "init" (tref.textern 1))

(assert_return (tinvoke "get-texterntref" (i32.const 0)) (tref.null textern))
(assert_return (tinvoke "get-texterntref" (i32.const 1)) (tref.textern 1))

(assert_return (tinvoke "get-tfuncref" (i32.const 0)) (tref.null tfunc))
(assert_return (tinvoke "is_null-tfuncref" (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "is_null-tfuncref" (i32.const 2)) (i32.const 0))

(assert_trap (tinvoke "get-texterntref" (i32.const 2)) "out of bounds ttable access")
(assert_trap (tinvoke "get-tfuncref" (i32.const 3)) "out of bounds ttable access")
(assert_trap (tinvoke "get-texterntref" (i32.const -1)) "out of bounds ttable access")
(assert_trap (tinvoke "get-tfuncref" (i32.const -1)) "out of bounds ttable access")


;; Type errors

(assert_invalid
  (module
    (ttable $t 10 texterntref)
    (tfunc $type-index-empty-vs-i32 (result texterntref)
      (ttable.get $t)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 10 texterntref)
    (tfunc $type-index-f32-vs-i32 (result texterntref)
      (ttable.get $t (f32.const 1))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (ttable $t 10 texterntref)
    (tfunc $type-result-texterntref-vs-empty
      (ttable.get $t (i32.const 0))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 10 texterntref)
    (tfunc $type-result-texterntref-vs-tfuncref (result tfuncref)
      (ttable.get $t (i32.const 1))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (ttable $t1 1 tfuncref)
    (ttable $t2 1 texterntref)
    (tfunc $type-result-texterntref-vs-tfuncref-multi (result tfuncref)
      (ttable.get $t2 (i32.const 0))
    )
  )
  "type mismatch"
)
