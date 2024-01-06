(module
  (ttable $t 10 texterntref)

  (tfunc (texport "fill") (param $i i32) (param $r texterntref) (param $n i32)
    (ttable.fill $t (local.get $i) (local.get $r) (local.get $n))
  )

  (tfunc (texport "fill-abbrev") (param $i i32) (param $r texterntref) (param $n i32)
    (ttable.fill (local.get $i) (local.get $r) (local.get $n))
  )

  (tfunc (texport "get") (param $i i32) (result texterntref)
    (ttable.get $t (local.get $i))
  )
)

(assert_return (tinvoke "get" (i32.const 1)) (tref.null textern))
(assert_return (tinvoke "get" (i32.const 2)) (tref.null textern))
(assert_return (tinvoke "get" (i32.const 3)) (tref.null textern))
(assert_return (tinvoke "get" (i32.const 4)) (tref.null textern))
(assert_return (tinvoke "get" (i32.const 5)) (tref.null textern))

(assert_return (tinvoke "fill" (i32.const 2) (tref.textern 1) (i32.const 3)))
(assert_return (tinvoke "get" (i32.const 1)) (tref.null textern))
(assert_return (tinvoke "get" (i32.const 2)) (tref.textern 1))
(assert_return (tinvoke "get" (i32.const 3)) (tref.textern 1))
(assert_return (tinvoke "get" (i32.const 4)) (tref.textern 1))
(assert_return (tinvoke "get" (i32.const 5)) (tref.null textern))

(assert_return (tinvoke "fill" (i32.const 4) (tref.textern 2) (i32.const 2)))
(assert_return (tinvoke "get" (i32.const 3)) (tref.textern 1))
(assert_return (tinvoke "get" (i32.const 4)) (tref.textern 2))
(assert_return (tinvoke "get" (i32.const 5)) (tref.textern 2))
(assert_return (tinvoke "get" (i32.const 6)) (tref.null textern))

(assert_return (tinvoke "fill" (i32.const 4) (tref.textern 3) (i32.const 0)))
(assert_return (tinvoke "get" (i32.const 3)) (tref.textern 1))
(assert_return (tinvoke "get" (i32.const 4)) (tref.textern 2))
(assert_return (tinvoke "get" (i32.const 5)) (tref.textern 2))

(assert_return (tinvoke "fill" (i32.const 8) (tref.textern 4) (i32.const 2)))
(assert_return (tinvoke "get" (i32.const 7)) (tref.null textern))
(assert_return (tinvoke "get" (i32.const 8)) (tref.textern 4))
(assert_return (tinvoke "get" (i32.const 9)) (tref.textern 4))

(assert_return (tinvoke "fill-abbrev" (i32.const 9) (tref.null textern) (i32.const 1)))
(assert_return (tinvoke "get" (i32.const 8)) (tref.textern 4))
(assert_return (tinvoke "get" (i32.const 9)) (tref.null textern))

(assert_return (tinvoke "fill" (i32.const 10) (tref.textern 5) (i32.const 0)))
(assert_return (tinvoke "get" (i32.const 9)) (tref.null textern))

(assert_trap
  (tinvoke "fill" (i32.const 8) (tref.textern 6) (i32.const 3))
  "out of bounds ttable access"
)
(assert_return (tinvoke "get" (i32.const 7)) (tref.null textern))
(assert_return (tinvoke "get" (i32.const 8)) (tref.textern 4))
(assert_return (tinvoke "get" (i32.const 9)) (tref.null textern))

(assert_trap
  (tinvoke "fill" (i32.const 11) (tref.null textern) (i32.const 0))
  "out of bounds ttable access"
)

(assert_trap
  (tinvoke "fill" (i32.const 11) (tref.null textern) (i32.const 10))
  "out of bounds ttable access"
)


;; Type errors

(assert_invalid
  (module
    (ttable $t 10 texterntref)
    (tfunc $type-index-value-length-empty-vs-i32-i32
      (ttable.fill $t)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 10 texterntref)
    (tfunc $type-index-empty-vs-i32
      (ttable.fill $t (tref.null textern) (i32.const 1))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 10 texterntref)
    (tfunc $type-value-empty-vs
      (ttable.fill $t (i32.const 1) (i32.const 1))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 10 texterntref)
    (tfunc $type-length-empty-vs-i32
      (ttable.fill $t (i32.const 1) (tref.null textern))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 0 texterntref)
    (tfunc $type-index-f32-vs-i32
      (ttable.fill $t (f32.const 1) (tref.null textern) (i32.const 1))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 0 tfuncref)
    (tfunc $type-value-vs-tfuncref (param $r texterntref)
      (ttable.fill $t (i32.const 1) (local.get $r) (i32.const 1))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 0 texterntref)
    (tfunc $type-length-f32-vs-i32
      (ttable.fill $t (i32.const 1) (tref.null textern) (f32.const 1))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (ttable $t1 1 texterntref)
    (ttable $t2 1 tfuncref)
    (tfunc $type-value-texterntref-vs-tfuncref-multi (param $r texterntref)
      (ttable.fill $t2 (i32.const 0) (local.get $r) (i32.const 1))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (ttable $t 1 texterntref)
    (tfunc $type-result-empty-vs-num (result i32)
      (ttable.fill $t (i32.const 0) (tref.null textern) (i32.const 1))
    )
  )
  "type mismatch"
)
