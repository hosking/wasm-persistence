(module

  (tfunc $maybe-fail (param i32 i32)
    (if (local.get 0) (then (tfail (local.get 1))))
  )

  (func (export "try2") (param i32 i32 i32 i32) (result i32)
    (local i32 i32)
    (local.set 4 (i32.const 0))
    (local.set 5 (i32.const 0))
    (ttry ((tcall $maybe-fail (local.get 0) (local.get 1))
           (local.set 4 (i32.const 1))
           (tcall $maybe-fail (local.get 2) (local.get 3))
           (local.set 4 (i32.const 2)))
        (else (local.set 5)))
    (i32.add (local.get 4) (local.get 5))
  )
)

(assert_return (invoke "try2" (i32.const 0) (i32.const 10) (i32.const 0) (i32.const 20)) (i32.const 2))
(assert_return (invoke "try2" (i32.const 1) (i32.const 10) (i32.const 0) (i32.const 20)) (i32.const 10))
(assert_return (invoke "try2" (i32.const 0) (i32.const 10) (i32.const 1) (i32.const 20)) (i32.const 21))
