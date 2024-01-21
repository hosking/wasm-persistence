;; Bulk instructions

;; invalid uses

(assert_invalid
  (module
    (type $a (tarray tfuncref))

    (telem $e1 tfuncref)

    (tfunc (texport "tarray.init_elem-immutable") (param $1 (tref $a))
      (tarray.init_elem $a $e1 (local.get $1) (i32.const 0) (i32.const 0) (i32.const 0))
    )
  )
  "tarray is immutable"
)

(assert_invalid
  (module
    (type $a (tarray (mut i8)))

    (telem $e1 tfuncref)

    (tfunc (texport "tarray.init_elem-invalid-1") (param $1 (tref $a))
      (tarray.init_elem $a $e1 (local.get $1) (i32.const 0) (i32.const 0) (i32.const 0))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type $a (tarray (mut tfuncref)))

    (telem $e1 texterntref)

    (tfunc (texport "tarray.init_elem-invalid-2") (param $1 (ref $a))
      (tarray.init_elem $a $e1 (local.get $1) (i32.const 0) (i32.const 0) (i32.const 0))
    )
  )
  "type mismatch"
)

(module
  (type $t_f (tfunc))
  (type $arrref (tarray (tref $t_f)))
  (type $arrref_mut (tarray (mut tfuncref)))

  (tglobal $g_arrref (tref $arrref) (tarray.new $arrref (tref.tfunc $dummy) (i32.const 12)))
  (tglobal $g_arrref_mut (tref $arrref_mut) (tarray.new_default $arrref_mut (i32.const 12)))

  (ttable $t 1 tfuncref)

  (telem $e1 tfunc $dummy $dummy $dummy $dummy $dummy $dummy $dummy $dummy $dummy $dummy $dummy $dummy)

  (tfunc $dummy
  )

  (tfunc (texport "tarray_call_nth") (param $1 i32)
    (ttable.set $t (i32.const 0) (tarray.get $arrref_mut (tref.cast_read (tglobal.get $g_arrref_mut)) (local.get $1)))
    (tcall_indirect $t (i32.const 0))
  )

  (tfunc (texport "tarray_init_elem-null")
    (tarray.init_elem $arrref_mut $e1 (tref.cast_write (tref.null $arrref_mut)) (i32.const 0) (i32.const 0) (i32.const 0))
  )

  (tfunc (texport "tarray_init_elem") (param $1 i32) (param $2 i32) (param $3 i32)
    (tarray.init_elem $arrref_mut $e1 (tref.cast_write (tglobal.get $g_arrref_mut)) (local.get $1) (local.get $2) (local.get $3))
  )

  (tfunc (texport "drop_segs")
    (telem.drop $e1)
  )
)

;; null tarray argument traps
(assert_trap (tinvoke "tarray_init_elem-null") "null tarray reference")

;; OOB initial index traps
(assert_trap (tinvoke "tarray_init_elem" (i32.const 13) (i32.const 0) (i32.const 0)) "out of bounds tarray access")
(assert_trap (tinvoke "tarray_init_elem" (i32.const 0) (i32.const 13) (i32.const 0)) "out of bounds ttable access")

;; OOB length traps
(assert_trap (tinvoke "tarray_init_elem" (i32.const 0) (i32.const 0) (i32.const 13)) "out of bounds tarray access")
(assert_trap (tinvoke "tarray_init_elem" (i32.const 0) (i32.const 0) (i32.const 13)) "out of bounds tarray access")

;; start index = tarray size, len = 0 doesn't trap
(assert_return (tinvoke "tarray_init_elem" (i32.const 12) (i32.const 0) (i32.const 0)))
(assert_return (tinvoke "tarray_init_elem" (i32.const 0) (i32.const 12) (i32.const 0)))

;; check tarrays were not modified
(assert_trap (tinvoke "tarray_call_nth" (i32.const 0)) "uninitialized telement")
(assert_trap (tinvoke "tarray_call_nth" (i32.const 5)) "uninitialized telement")
(assert_trap (tinvoke "tarray_call_nth" (i32.const 11)) "uninitialized telement")
(assert_trap (tinvoke "tarray_call_nth" (i32.const 12)) "out of bounds tarray access")

;; normal cases
(assert_return (tinvoke "tarray_init_elem" (i32.const 2) (i32.const 3) (i32.const 2)))
(assert_trap (tinvoke "tarray_call_nth" (i32.const 1)) "uninitialized telement")
(assert_return (tinvoke "tarray_call_nth" (i32.const 2)))
(assert_return (tinvoke "tarray_call_nth" (i32.const 3)))
(assert_trap (tinvoke "tarray_call_nth" (i32.const 4)) "uninitialized telement")

;; init_data/elem with dropped segments traps for non-zero length
(assert_return (tinvoke "drop_segs"))
(assert_return (tinvoke "tarray_init_elem" (i32.const 0) (i32.const 0) (i32.const 0)))
(assert_trap (tinvoke "tarray_init_elem" (i32.const 0) (i32.const 0) (i32.const 1)) "out of bounds ttable access")
