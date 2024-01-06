(module
  (ttable $t2 1 texterntref)
  (ttable $t3 2 tfuncref)
  (telem (ttable $t3) (i32.const 1) tfunc $dummy)
  (tfunc $dummy)

  (tfunc (texport "get-texterntref") (param $i i32) (result texterntref)
    (ttable.get $t2 (local.get $i))
  )
  (tfunc $f3 (texport "get-tfuncref") (param $i i32) (result tfuncref)
    (ttable.get $t3 (local.get $i))
  )

  (tfunc (texport "set-texterntref") (param $i i32) (param $r texterntref)
    (ttable.set (local.get $i) (local.get $r))
  )
  (tfunc (texport "set-tfuncref") (param $i i32) (param $r tfuncref)
    (ttable.set $t3 (local.get $i) (local.get $r))
  )
  (tfunc (texport "set-tfuncref-from") (param $i i32) (param $j i32)
    (ttable.set $t3 (local.get $i) (ttable.get $t3 (local.get $j)))
  )

  (tfunc (texport "is_null-tfuncref") (param $i i32) (result i32)
    (tref.is_null (tcall $f3 (local.get $i)))
  )
)

(assert_return (tinvoke "get-texterntref" (i32.const 0)) (tref.null textern))
(assert_return (tinvoke "set-texterntref" (i32.const 0) (tref.textern 1)))
(assert_return (tinvoke "get-texterntref" (i32.const 0)) (tref.textern 1))
(assert_return (tinvoke "set-texterntref" (i32.const 0) (tref.null textern)))
(assert_return (tinvoke "get-texterntref" (i32.const 0)) (tref.null textern))

(assert_return (tinvoke "get-tfuncref" (i32.const 0)) (tref.null tfunc))
(assert_return (tinvoke "set-tfuncref-from" (i32.const 0) (i32.const 1)))
(assert_return (tinvoke "is_null-tfuncref" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "set-tfuncref" (i32.const 0) (tref.null tfunc)))
(assert_return (tinvoke "get-tfuncref" (i32.const 0)) (tref.null tfunc))

(assert_trap (tinvoke "set-texterntref" (i32.const 2) (tref.null textern)) "out of bounds ttable access")
(assert_trap (tinvoke "set-tfuncref" (i32.const 3) (tref.null tfunc)) "out of bounds ttable access")
(assert_trap (tinvoke "set-texterntref" (i32.const -1) (tref.null textern)) "out of bounds ttable access")
(assert_trap (tinvoke "set-tfuncref" (i32.const -1) (tref.null tfunc)) "out of bounds ttable access")

(assert_trap (tinvoke "set-texterntref" (i32.const 2) (tref.textern 0)) "out of bounds ttable access")
(assert_trap (tinvoke "set-tfuncref-from" (i32.const 3) (i32.const 1)) "out of bounds ttable access")
(assert_trap (tinvoke "set-texterntref" (i32.const -1) (tref.textern 0)) "out of bounds ttable access")
(assert_trap (tinvoke "set-tfuncref-from" (i32.const -1) (i32.const 1)) "out of bounds ttable access")


;; Type errors

(assert_invalid
  (module
    (ttable $t 10 texterntref)
    (tfunc $type-index-value-empty-vs-i32-texterntref
      (ttable.set $t)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 10 texterntref)
    (tfunc $type-index-empty-vs-i32
      (ttable.set $t (tref.null textern))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 10 texterntref)
    (tfunc $type-value-empty-vs-texterntref
      (ttable.set $t (i32.const 1))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 10 texterntref)
    (tfunc $type-size-f32-vs-i32
      (ttable.set $t (f32.const 1) (tref.null textern))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 10 tfuncref)
    (tfunc $type-value-texterntref-vs-tfuncref (param $r texterntref)
      (ttable.set $t (i32.const 1) (local.get $r))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (ttable $t1 1 texterntref)
    (ttable $t2 1 tfuncref)
    (tfunc $type-value-texterntref-vs-tfuncref-multi (param $r texterntref)
      (ttable.set $t2 (i32.const 0) (local.get $r))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (ttable $t 10 texterntref)
    (tfunc $type-result-empty-vs-num (result i32)
      (ttable.set $t (i32.const 0) (tref.null textern))
    )
  )
  "type mismatch"
)
