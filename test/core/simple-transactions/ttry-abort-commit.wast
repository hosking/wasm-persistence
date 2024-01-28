(module

  (tfunc $maybe-fail (param i32)
    (if (local.get 0) (then (tfail (i32.const 100))))
  )

  (tglobal $g (mut i32) (i32.const -1))

  (tfunc $set-g (param i32)
    (tglobal.set $g (local.get 0))
  )

  (tfunc $get-g (result i32)
    (tglobal.get $g)
  )

  (tfunc $three-sets (param i32 i32)
    (tcall $set-g (i32.const 1))
    (tcall $maybe-fail (local.get 0))
    (tcall $set-g (i32.const 2))
    (tcall $maybe-fail (local.get 1))
    (tcall $set-g (i32.const 3))
   )

  (func (export "try-global") (param i32 i32) (result i32)
    (local i32)
    ;;(tcall $set-g (i32.const 0))
    (ttry ((tcall $three-sets (local.get 0) (local.get 1))))
    (local.set 2 (tcall $get-g))
    (local.get 2)
  )
)

;;(assert_return (invoke "try-global" (i32.const 0) (i32.const 0)) (i32.const 3))
(assert_return (invoke "try-global" (i32.const 1) (i32.const 0)) (i32.const 0))
;;(assert_return (invoke "try-global" (i32.const 0) (i32.const 1)) (i32.const 0))
;;(assert_return (invoke "try-global" (i32.const 1) (i32.const 1)) (i32.const 0))
