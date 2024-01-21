;; Bulk instructions

;; invalid uses

(assert_invalid
  (module
    (type $a (tarray i8))

    (tdata $d1 "a")

    (tfunc (texport "tarray.init_data-immutable") (param $1 (tref $a))
      (tarray.init_data $a $d1 (local.get $1) (i32.const 0) (i32.const 0) (i32.const 0))
    )
  )
  "tarray is immutable"
)

(assert_invalid
  (module
    (type $a (tarray (mut tfuncref)))

    (tdata $d1 "a")

    (tfunc (texport "tarray.init_data-invalid-1") (param $1 (tref $a))
      (tarray.init_data $a $d1 (local.get $1) (i32.const 0) (i32.const 0) (i32.const 0))
    )
  )
  "tarray type is not numeric or vector"
)

(module
  (type $arr8 (tarray i8))
  (type $arr8_mut (tarray (mut i8)))
  (type $arr16_mut (tarray (mut i16)))

  (tglobal $g_arr8 (tref $arr8) (tarray.new $arr8 (i32.const 10) (i32.const 12)))
  (tglobal $g_arr8_mut (mut (tref $arr8_mut)) (tarray.new_default $arr8_mut (i32.const 12)))
  (tglobal $g_arr16_mut (tref $arr16_mut) (tarray.new_default $arr16_mut (i32.const 6)))

  (tdata $d1 "abcdefghijkl")

  (tfunc (texport "tarray_get_nth") (param $1 i32) (result i32)
    (tarray.get_u $arr8_mut (tref.cast_read (tglobal.get $g_arr8_mut)) (local.get $1))
  )

  (tfunc (texport "tarray_get_nth_i16") (param $1 i32) (result i32)
    (tarray.get_u $arr16_mut (tref.cast_read (tglobal.get $g_arr16_mut)) (local.get $1))
  )

  (tfunc (texport "tarray_init_data-null")
    (tarray.init_data $arr8_mut $d1 (tref.cast_write (tref.null $arr8_mut)) (i32.const 0) (i32.const 0) (i32.const 0))
  )

  (tfunc (texport "tarray_init_data") (param $1 i32) (param $2 i32) (param $3 i32)
    (tarray.init_data $arr8_mut $d1 (tref.cast_write (tglobal.get $g_arr8_mut)) (local.get $1) (local.get $2) (local.get $3))
  )

  (tfunc (texport "tarray_init_data_i16") (param $1 i32) (param $2 i32) (param $3 i32)
    (tarray.init_data $arr16_mut $d1 (tref.cast_write (tglobal.get $g_arr16_mut)) (local.get $1) (local.get $2) (local.get $3))
  )

  (tfunc (texport "drop_segs")
    (tdata.drop $d1)
  )
)

;; null tarray argument traps
(assert_trap (tinvoke "tarray_init_data-null") "null tarray reference")

;; OOB initial index traps
(assert_trap (tinvoke "tarray_init_data" (i32.const 13) (i32.const 0) (i32.const 0)) "out of bounds tarray access")
(assert_trap (tinvoke "tarray_init_data" (i32.const 0) (i32.const 13) (i32.const 0)) "out of bounds tmemory access")

;; OOB length traps
(assert_trap (tinvoke "tarray_init_data" (i32.const 0) (i32.const 0) (i32.const 13)) "out of bounds tarray access")
(assert_trap (tinvoke "tarray_init_data" (i32.const 0) (i32.const 0) (i32.const 13)) "out of bounds tarray access")
(assert_trap (tinvoke "tarray_init_data_i16" (i32.const 0) (i32.const 0) (i32.const 7)) "out of bounds tarray access")

;; start index = tarray size, len = 0 doesn't trap
(assert_return (tinvoke "tarray_init_data" (i32.const 12) (i32.const 0) (i32.const 0)))
(assert_return (tinvoke "tarray_init_data" (i32.const 0) (i32.const 12) (i32.const 0)))
(assert_return (tinvoke "tarray_init_data_i16" (i32.const 0) (i32.const 6) (i32.const 0)))

;; check tarrays were not modified
(assert_return (tinvoke "tarray_get_nth" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "tarray_get_nth" (i32.const 5)) (i32.const 0))
(assert_return (tinvoke "tarray_get_nth" (i32.const 11)) (i32.const 0))
(assert_trap (tinvoke "tarray_get_nth" (i32.const 12)) "out of bounds tarray access")
(assert_return (tinvoke "tarray_get_nth_i16" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "tarray_get_nth_i16" (i32.const 2)) (i32.const 0))
(assert_return (tinvoke "tarray_get_nth_i16" (i32.const 5)) (i32.const 0))
(assert_trap (tinvoke "tarray_get_nth_i16" (i32.const 6)) "out of bounds tarray access")

;; normal cases
(assert_return (tinvoke "tarray_init_data" (i32.const 4) (i32.const 2) (i32.const 2)))
(assert_return (tinvoke "tarray_get_nth" (i32.const 3)) (i32.const 0))
(assert_return (tinvoke "tarray_get_nth" (i32.const 4)) (i32.const 99))
(assert_return (tinvoke "tarray_get_nth" (i32.const 5)) (i32.const 100))
(assert_return (tinvoke "tarray_get_nth" (i32.const 6)) (i32.const 0))

(assert_return (tinvoke "tarray_init_data_i16" (i32.const 2) (i32.const 5) (i32.const 2)))
(assert_return (tinvoke "tarray_get_nth_i16" (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "tarray_get_nth_i16" (i32.const 2)) (i32.const 0x6766))
(assert_return (tinvoke "tarray_get_nth_i16" (i32.const 3)) (i32.const 0x6968))
(assert_return (tinvoke "tarray_get_nth_i16" (i32.const 4)) (i32.const 0))

;; init_data/elem with dropped segments traps for non-zero length
(assert_return (tinvoke "drop_segs"))
(assert_return (tinvoke "tarray_init_data" (i32.const 0) (i32.const 0) (i32.const 0)))
(assert_trap (tinvoke "tarray_init_data" (i32.const 0) (i32.const 0) (i32.const 1)) "out of bounds tmemory access")
