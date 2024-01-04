(module
  (tmemory 0)
  (tfunc (texport "size") (result i32) (tmemory.size))
  (tfunc (texport "grow") (param $sz i32) (drop (tmemory.grow (local.get $sz))))
)

(assert_return (tinvoke "size") (i32.const 0))
(assert_return (tinvoke "grow" (i32.const 1)))
(assert_return (tinvoke "size") (i32.const 1))
(assert_return (tinvoke "grow" (i32.const 4)))
(assert_return (tinvoke "size") (i32.const 5))
(assert_return (tinvoke "grow" (i32.const 0)))
(assert_return (tinvoke "size") (i32.const 5))

(module
  (tmemory 1)
  (tfunc (texport "size") (result i32) (tmemory.size))
  (tfunc (texport "grow") (param $sz i32) (drop (tmemory.grow (local.get $sz))))
)

(assert_return (tinvoke "size") (i32.const 1))
(assert_return (tinvoke "grow" (i32.const 1)))
(assert_return (tinvoke "size") (i32.const 2))
(assert_return (tinvoke "grow" (i32.const 4)))
(assert_return (tinvoke "size") (i32.const 6))
(assert_return (tinvoke "grow" (i32.const 0)))
(assert_return (tinvoke "size") (i32.const 6))

(module
  (tmemory 0 2)
  (tfunc (texport "size") (result i32) (tmemory.size))
  (tfunc (texport "grow") (param $sz i32) (drop (tmemory.grow (local.get $sz))))
)

(assert_return (tinvoke "size") (i32.const 0))
(assert_return (tinvoke "grow" (i32.const 3)))
(assert_return (tinvoke "size") (i32.const 0))
(assert_return (tinvoke "grow" (i32.const 1)))
(assert_return (tinvoke "size") (i32.const 1))
(assert_return (tinvoke "grow" (i32.const 0)))
(assert_return (tinvoke "size") (i32.const 1))
(assert_return (tinvoke "grow" (i32.const 4)))
(assert_return (tinvoke "size") (i32.const 1))
(assert_return (tinvoke "grow" (i32.const 1)))
(assert_return (tinvoke "size") (i32.const 2))

(module
  (tmemory 3 8)
  (tfunc (texport "size") (result i32) (tmemory.size))
  (tfunc (texport "grow") (param $sz i32) (drop (tmemory.grow (local.get $sz))))
)

(assert_return (tinvoke "size") (i32.const 3))
(assert_return (tinvoke "grow" (i32.const 1)))
(assert_return (tinvoke "size") (i32.const 4))
(assert_return (tinvoke "grow" (i32.const 3)))
(assert_return (tinvoke "size") (i32.const 7))
(assert_return (tinvoke "grow" (i32.const 0)))
(assert_return (tinvoke "size") (i32.const 7))
(assert_return (tinvoke "grow" (i32.const 2)))
(assert_return (tinvoke "size") (i32.const 7))
(assert_return (tinvoke "grow" (i32.const 1)))
(assert_return (tinvoke "size") (i32.const 8))


;; Type errors

(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-result-i32-vs-empty
      (tmemory.size)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-result-i32-vs-f32 (result f32)
      (tmemory.size)
    )
  )
  "type mismatch"
)
