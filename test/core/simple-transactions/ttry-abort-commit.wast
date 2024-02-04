(module

  (tfunc (result i32)  ;; index 0
    (i32.const 1)
  )
  (tfunc (result i32)  ;; index 1
    (i32.const 2)
  )
  (ttable $tab0 2 2 tfuncref)
  (telem (ttable $tab0) (i32.const 0) tfunc 0 1)

  (tmemory 1)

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

  (type $dummy (tfunc (result i32)))

  (ttable $tab1 10 (tref null $dummy))

  (tfunc $set-table (param (tref null $dummy) i32)
    (ttable.set $tab1 (local.get 1) (local.get 0))
  )

  (tfunc $get-table (param i32) (result (tref null $dummy))
    (ttable.get $tab1 (local.get 0))
  )

  (tfunc $get-table-value (param i32) (result i32)
    (local (tref null $dummy))
    (tcall $get-table (local.get 0))
    (local.tee 1)
    (if (result i32) (tref.is_null)
      (then (i32.const 0))
      (else (local.get 1) (tcall_ref $dummy)))
  )

  (tfunc $two-sets-table (param i32 i32 i32 (tref null $dummy) i32 (tref null $dummy))
    (tcall $set-table (local.get 3) (local.get 2))
    (tcall $maybe-fail (local.get 0))
    (tcall $set-table (local.get 5) (local.get 4))
    (tcall $maybe-fail (local.get 1))
   )

  (tfunc $add-table-elements (param i32 i32 i32) (result i32)
    (tcall $get-table-value (local.get 0))
    (tcall $get-table-value (local.get 1))
    (tcall $get-table-value (local.get 2))
    (i32.add)
    (i32.add)
  )

  (func (export "try-table") (param i32 i32) (result i32)
    (tcall $set-table (tref.null $dummy) (i32.const 0))
    (tcall $set-table (tref.null $dummy) (i32.const 4))
    (tcall $set-table (tref.null $dummy) (i32.const 8))
    (ttry ((tcall $two-sets-table (local.get 0) (local.get 1)
                                  (i32.const 4) (tref.tfunc 0)
                                  (i32.const 8) (tref.tfunc 1))))
    (tcall $add-table-elements (i32.const 0) (i32.const 4) (i32.const 8))
  )

  (tfunc $get-table-size (result i32)
    (ttable.size $tab1)
  )

  (tfunc $table-grow (param i32)
    (ttable.grow $tab1 (tref.null $dummy) (local.get 0))
    (drop)
  )

  (tfunc $table-grow-twice (param i32 i32 i32 i32)
    (tcall $table-grow (local.get 2))
    (tcall $maybe-fail (local.get 0))
    (tcall $table-grow (local.get 3))
    (tcall $maybe-fail (local.get 1))
   )

  (func (export "try-table-grow") (param i32 i32) (result i32)
    (ttry ((tcall $table-grow-twice (local.get 0) (local.get 1)
                                    (i32.const 2) (i32.const 4))))
    (tcall $get-table-size)
  )

  (tfunc $set-memory (param i32 i32)
    (i32.tstore (local.get 0) (local.get 1))
  )

  (tfunc $get-memory (param i32) (result i32)
    (i32.tload (local.get 0))
  )

  (tfunc $two-sets-memory (param i32 i32 i32 i32 i32 i32)
    (tcall $set-memory (local.get 2) (local.get 3))
    (tcall $maybe-fail (local.get 0))
    (tcall $set-memory (local.get 4) (local.get 5))
    (tcall $maybe-fail (local.get 1))
   )

  (tfunc $add-memory-elements (param i32 i32 i32) (result i32)
    (tcall $get-memory (local.get 0))
    (tcall $get-memory (local.get 1))
    (tcall $get-memory (local.get 2))
    (i32.add)
    (i32.add)
  )

  (func (export "try-memory") (param i32 i32) (result i32)
    (tcall $set-memory (i32.const   0) (i32.const 0))
    (tcall $set-memory (i32.const  64) (i32.const 0))
    (tcall $set-memory (i32.const 128) (i32.const 0))
    (ttry ((tcall $two-sets-memory (local.get 0) (local.get 1)
                                   (i32.const  64) (i32.const 17)
                                   (i32.const 128) (i32.const 31))))
    (tcall $add-memory-elements (i32.const 0) (i32.const 64) (i32.const 128))
  )

  (tfunc $get-memory-size (result i32)
    (tmemory.size)
  )

  (tfunc $memory-grow (param i32)
    (tmemory.grow (local.get 0))
    (drop)
  )

  (tfunc $memory-grow-twice (param i32 i32 i32 i32)
    (tcall $memory-grow (local.get 2))
    (tcall $maybe-fail (local.get 0))
    (tcall $memory-grow (local.get 3))
    (tcall $maybe-fail (local.get 1))
   )

  (func (export "try-memory-grow") (param i32 i32) (result i32)
    (ttry ((tcall $memory-grow-twice (local.get 0) (local.get 1)
                                     (i32.const 2) (i32.const 4))))
    (tcall $get-memory-size)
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

(assert_return (invoke "try-table" (i32.const 0) (i32.const 0)) (i32.const 3))
(assert_return (invoke "try-table" (i32.const 1) (i32.const 0)) (i32.const 0))
(assert_return (invoke "try-table" (i32.const 0) (i32.const 1)) (i32.const 0))
(assert_return (invoke "try-table" (i32.const 1) (i32.const 1)) (i32.const 0))

(assert_return (invoke "try-table-grow" (i32.const 1) (i32.const 1)) (i32.const 10))
(assert_return (invoke "try-table-grow" (i32.const 0) (i32.const 1)) (i32.const 10))
(assert_return (invoke "try-table-grow" (i32.const 1) (i32.const 0)) (i32.const 10))
(assert_return (invoke "try-table-grow" (i32.const 0) (i32.const 0)) (i32.const 16))

(assert_return (invoke "try-memory" (i32.const 0) (i32.const 0)) (i32.const 48))
(assert_return (invoke "try-memory" (i32.const 1) (i32.const 0)) (i32.const  0))
(assert_return (invoke "try-memory" (i32.const 0) (i32.const 1)) (i32.const  0))
(assert_return (invoke "try-memory" (i32.const 1) (i32.const 1)) (i32.const  0))

(assert_return (invoke "try-memory-grow" (i32.const 1) (i32.const 1)) (i32.const 1))
(assert_return (invoke "try-memory-grow" (i32.const 0) (i32.const 1)) (i32.const 1))
(assert_return (invoke "try-memory-grow" (i32.const 1) (i32.const 0)) (i32.const 1))
(assert_return (invoke "try-memory-grow" (i32.const 0) (i32.const 0)) (i32.const 7))
