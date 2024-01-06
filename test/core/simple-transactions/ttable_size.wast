(module
  (ttable $t0 0 texterntref)
  (ttable $t1 1 texterntref)
  (ttable $t2 0 2 texterntref)
  (ttable $t3 3 8 texterntref)

  (tfunc (texport "size-t0") (result i32) ttable.size)
  (tfunc (texport "size-t1") (result i32) (ttable.size $t1))
  (tfunc (texport "size-t2") (result i32) (ttable.size $t2))
  (tfunc (texport "size-t3") (result i32) (ttable.size $t3))

  (tfunc (texport "grow-t0") (param $sz i32)
    (drop (ttable.grow $t0 (tref.null textern) (local.get $sz)))
  )
  (tfunc (texport "grow-t1") (param $sz i32)
    (drop (ttable.grow $t1 (tref.null textern) (local.get $sz)))
  )
  (tfunc (texport "grow-t2") (param $sz i32)
    (drop (ttable.grow $t2 (tref.null textern) (local.get $sz)))
  )
  (tfunc (texport "grow-t3") (param $sz i32)
    (drop (ttable.grow $t3 (tref.null textern) (local.get $sz)))
  )
)

(assert_return (tinvoke "size-t0") (i32.const 0))
(assert_return (tinvoke "grow-t0" (i32.const 1)))
(assert_return (tinvoke "size-t0") (i32.const 1))
(assert_return (tinvoke "grow-t0" (i32.const 4)))
(assert_return (tinvoke "size-t0") (i32.const 5))
(assert_return (tinvoke "grow-t0" (i32.const 0)))
(assert_return (tinvoke "size-t0") (i32.const 5))

(assert_return (tinvoke "size-t1") (i32.const 1))
(assert_return (tinvoke "grow-t1" (i32.const 1)))
(assert_return (tinvoke "size-t1") (i32.const 2))
(assert_return (tinvoke "grow-t1" (i32.const 4)))
(assert_return (tinvoke "size-t1") (i32.const 6))
(assert_return (tinvoke "grow-t1" (i32.const 0)))
(assert_return (tinvoke "size-t1") (i32.const 6))

(assert_return (tinvoke "size-t2") (i32.const 0))
(assert_return (tinvoke "grow-t2" (i32.const 3)))
(assert_return (tinvoke "size-t2") (i32.const 0))
(assert_return (tinvoke "grow-t2" (i32.const 1)))
(assert_return (tinvoke "size-t2") (i32.const 1))
(assert_return (tinvoke "grow-t2" (i32.const 0)))
(assert_return (tinvoke "size-t2") (i32.const 1))
(assert_return (tinvoke "grow-t2" (i32.const 4)))
(assert_return (tinvoke "size-t2") (i32.const 1))
(assert_return (tinvoke "grow-t2" (i32.const 1)))
(assert_return (tinvoke "size-t2") (i32.const 2))

(assert_return (tinvoke "size-t3") (i32.const 3))
(assert_return (tinvoke "grow-t3" (i32.const 1)))
(assert_return (tinvoke "size-t3") (i32.const 4))
(assert_return (tinvoke "grow-t3" (i32.const 3)))
(assert_return (tinvoke "size-t3") (i32.const 7))
(assert_return (tinvoke "grow-t3" (i32.const 0)))
(assert_return (tinvoke "size-t3") (i32.const 7))
(assert_return (tinvoke "grow-t3" (i32.const 2)))
(assert_return (tinvoke "size-t3") (i32.const 7))
(assert_return (tinvoke "grow-t3" (i32.const 1)))
(assert_return (tinvoke "size-t3") (i32.const 8))


;; Type errors

(assert_invalid
  (module
    (ttable $t 1 texterntref)
    (tfunc $type-result-i32-vs-empty
      (ttable.size $t)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 1 texterntref)
    (tfunc $type-result-i32-vs-f32 (result f32)
      (ttable.size $t)
    )
  )
  "type mismatch"
)
