;; Bulk instructions

;; invalid uses

(assert_invalid
  (module
    (type $a (tarray i8))

    (tfunc (texport "tarray.fill-immutable") (param $1 (ref $a)) (param $2 i32)
      (tarray.fill $a (local.get $1) (i32.const 0) (local.get $2) (i32.const 0))
    )
  )
  "tarray is immutable"
)

(assert_invalid
  (module
    (type $a (tarray (mut i8)))

    (tfunc (texport "tarray.fill-invalid-1") (param $1 (ref $a)) (param $2 tfuncref)
      (tarray.fill $a (local.get $1) (i32.const 0) (local.get $2) (i32.const 0))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type $b (tarray (mut tfuncref)))

    (tfunc (texport "tarray.fill-invalid-1") (param $1 (tref $b)) (param $2 i32)
      (tarray.fill $b (local.get $1) (i32.const 0) (local.get $2) (i32.const 0))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type $b (tarray (mut i8)))

    (tfunc (texport "tarray.fill-perm-1") (param $1 (tref $b)) (param $2 i32)
      (tarray.fill $b (local.get $1) (i32.const 0) (local.get $2) (i32.const 0))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type $b (tarray (mut i8)))

    (tfunc (texport "tarray.fill-perm-2") (param $1 (tref $b)) (param $2 i32)
      (tarray.fill $b (tref.cast_read (local.get $1)) (i32.const 0) (local.get $2) (i32.const 0))
    )
  )
  "type mismatch"
)

(module
  (type $arr8 (tarray i8))
  (type $arr8_mut (tarray (mut i8)))

  (tglobal $g_arr8 (tref $arr8) (tarray.new $arr8 (i32.const 10) (i32.const 12)))
  (tglobal $g_arr8_mut (mut (tref $arr8_mut)) (tarray.new_default $arr8_mut (i32.const 12)))

  (tfunc (texport "tarray_get_nth") (param $1 i32) (result i32)
    (tarray.get_u $arr8_mut (tref.cast_write (tglobal.get $g_arr8_mut)) (local.get $1))
  )

  (tfunc (texport "tarray_fill-null")
    (tarray.fill $arr8_mut (tref.cast_write (tref.null $arr8_mut)) (i32.const 0) (i32.const 0) (i32.const 0))
  )

  (tfunc (texport "tarray_fill") (param $1 i32) (param $2 i32) (param $3 i32)
    (tarray.fill $arr8_mut (tref.cast_write (tglobal.get $g_arr8_mut)) (local.get $1) (local.get $2) (local.get $3))
  )
)

;; null tarray argument traps
(assert_trap (tinvoke "tarray_fill-null") "null tarray reference")

;; OOB initial index traps
(assert_trap (tinvoke "tarray_fill" (i32.const 13) (i32.const 0) (i32.const 0)) "out of bounds tarray access")

;; OOB length traps
(assert_trap (tinvoke "tarray_fill" (i32.const 0) (i32.const 0) (i32.const 13)) "out of bounds tarray access")

;; start index = tarray size, len = 0 doesn't trap
(assert_return (tinvoke "tarray_fill" (i32.const 12) (i32.const 0) (i32.const 0)))

;; check tarrays were not modified
(assert_return (tinvoke "tarray_get_nth" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "tarray_get_nth" (i32.const 5)) (i32.const 0))
(assert_return (tinvoke "tarray_get_nth" (i32.const 11)) (i32.const 0))
(assert_trap (tinvoke "tarray_get_nth" (i32.const 12)) "out of bounds tarray access")

;; normal case
(assert_return (tinvoke "tarray_fill" (i32.const 2) (i32.const 11) (i32.const 2)))
(assert_return (tinvoke "tarray_get_nth" (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "tarray_get_nth" (i32.const 2)) (i32.const 11))
(assert_return (tinvoke "tarray_get_nth" (i32.const 3)) (i32.const 11))
(assert_return (tinvoke "tarray_get_nth" (i32.const 4)) (i32.const 0))
