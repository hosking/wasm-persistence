(module

  (type $ts (tstruct (field (mut i32) (mut i32))))
  (type $ta (tarray  (mut i32)))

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

  (tfunc $three-sets-global (param i32 i32)
    (tcall $set-g (i32.const 1))
    (tcall $maybe-fail (local.get 0))
    (tcall $set-g (i32.const 2))
    (tcall $maybe-fail (local.get 1))
    (tcall $set-g (i32.const 3))
   )

  (func (export "try-global") (param i32 i32) (result i32)
    (local i32)
    (tcall $set-g (i32.const 0))
    (ttry ((tcall $three-sets-global (local.get 0) (local.get 1))))
    (tcall $get-g)
  )

  (tfunc $make-struct (param i32 i32) (result (tref $ts))
    (tstruct.new $ts (local.get 0) (local.get 1))
  )

  (tfunc $set-st-0 (param (tref $ts) i32)
    (tstruct.set $ts 0 (tref.cast_write (local.get 0)) (local.get 1))
  )

  (tfunc $set-st-1 (param (tref $ts) i32)
    (tstruct.set $ts 1 (tref.cast_write (local.get 0)) (local.get 1))
  )

  (tfunc $get-st-0 (param (tref $ts)) (result i32)
    (tstruct.get $ts 0 (tref.cast_read (local.get 0)))
  )

  (tfunc $get-st-1 (param (tref $ts)) (result i32)
    (tstruct.get $ts 1 (tref.cast_read (local.get 0)))
  )

  (tfunc $three-sets-struct (param i32 i32 (tref $ts))
    (tcall $set-st-0 (local.get 2) (i32.const 1))
    (tcall $maybe-fail (local.get 0))
    (tcall $set-st-1 (local.get 2) (i32.const 2))
    (tcall $maybe-fail (local.get 1))
    (tcall $set-st-0 (local.get 2) (i32.const 3))
   )

  (tfunc $add-struct-fields (param (tref $ts)) (result i32)
    (tcall $get-st-0 (local.get 0))
    (tcall $get-st-1 (local.get 0))
    (i32.add)
  )

  (func (export "try-struct") (param i32 i32) (result i32)
    (local (tref $ts))
    (local.set 2 (tcall $make-struct (i32.const 0) (i32.const 0)))
    (ttry ((tcall $three-sets-struct (local.get 0) (local.get 1) (local.get 2))))
    (tcall $add-struct-fields (local.get 2))
  )

  (tfunc $make-array (param i32 i32) (result (tref $ta))
    (tarray.new_fixed $ta 2 (local.get 0) (local.get 1))
  )

  (tfunc $set-array-0 (param (tref $ta) i32)
    (tarray.set $ta (tref.cast_write (local.get 0)) (i32.const 0) (local.get 1))
  )

  (tfunc $set-array-1 (param (tref $ta) i32)
    (tarray.set $ta (tref.cast_write (local.get 0)) (i32.const 1) (local.get 1))
  )

  (tfunc $get-array-0 (param (tref $ta)) (result i32)
    (tarray.get $ta (tref.cast_read (local.get 0)) (i32.const 0))
  )

  (tfunc $get-array-1 (param (tref $ta)) (result i32)
    (tarray.get $ta (tref.cast_read (local.get 0)) (i32.const 1))
  )

  (tfunc $three-sets-array (param i32 i32 (tref $ta))
    (tcall $set-array-0 (local.get 2) (i32.const 1))
    (tcall $maybe-fail (local.get 0))
    (tcall $set-array-1 (local.get 2) (i32.const 2))
    (tcall $maybe-fail (local.get 1))
    (tcall $set-array-0 (local.get 2) (i32.const 3))
   )

  (tfunc $add-array-fields (param (tref $ta)) (result i32)
    (tcall $get-array-0 (local.get 0))
    (tcall $get-array-1 (local.get 0))
    (i32.add)
  )

  (func (export "try-array") (param i32 i32) (result i32)
    (local (tref $ta))
    (local.set 2 (tcall $make-array (i32.const 0) (i32.const 0)))
    (ttry ((tcall $three-sets-array (local.get 0) (local.get 1) (local.get 2))))
    (tcall $add-array-fields (local.get 2))
  )

)

(assert_return (invoke "try-global" (i32.const 0) (i32.const 0)) (i32.const 3))
(assert_return (invoke "try-global" (i32.const 1) (i32.const 0)) (i32.const 0))
(assert_return (invoke "try-global" (i32.const 0) (i32.const 1)) (i32.const 0))
(assert_return (invoke "try-global" (i32.const 1) (i32.const 1)) (i32.const 0))

(assert_return (invoke "try-struct" (i32.const 0) (i32.const 0)) (i32.const 5))
(assert_return (invoke "try-struct" (i32.const 1) (i32.const 0)) (i32.const 0))
(assert_return (invoke "try-struct" (i32.const 0) (i32.const 1)) (i32.const 0))
(assert_return (invoke "try-struct" (i32.const 1) (i32.const 1)) (i32.const 0))

(assert_return (invoke "try-array" (i32.const 0) (i32.const 0)) (i32.const 5))
(assert_return (invoke "try-array" (i32.const 1) (i32.const 0)) (i32.const 0))
(assert_return (invoke "try-array" (i32.const 0) (i32.const 1)) (i32.const 0))
(assert_return (invoke "try-array" (i32.const 1) (i32.const 1)) (i32.const 0))
