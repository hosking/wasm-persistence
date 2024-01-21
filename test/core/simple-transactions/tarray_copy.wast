;; Bulk instructions

;; invalid uses

(assert_invalid
  (module
    (type $a (tarray i8))
    (type $b (tarray (mut i8)))

    (tfunc (texport "tarray.copy-immutable") (param $1 (tref $a)) (param $2 (tref $b))
      (tarray.copy $a $b (local.get $1) (i32.const 0) (local.get $2) (i32.const 0) (i32.const 0))
    )
  )
  "destination tarray is immutable"
)

(assert_invalid
  (module
    (type $a (tarray (mut i8)))
    (type $b (tarray i16))

    (tfunc (texport "tarray.copy-packed-invalid") (param $1 (tref $a)) (param $2 (tref $b))
      (tarray.copy $a $b (local.get $1) (i32.const 0) (local.get $2) (i32.const 0) (i32.const 0))
    )
  )
  "tarray types do not match"
)

(assert_invalid
  (module
    (type $a (tarray (mut i8)))
    (type $b (tarray (mut (ref $a))))

    (tfunc (texport "tarray.copy-ref-invalid-1") (param $1 (tref $a)) (param $2 (tref $b))
      (tarray.copy $a $b (local.get $1) (i32.const 0) (local.get $2) (i32.const 0) (i32.const 0))
    )
  )
  "tarray types do not match"
)

(assert_invalid
  (module
    (type $a (tarray (mut i8)))
    (type $b (tarray (mut (ref $a))))
    (type $c (tarray (mut (ref $b))))

    (tfunc (texport "tarray.copy-ref-invalid-1") (param $1 (tref $b)) (param $2 (tref $c))
      (tarray.copy $b $c (local.get $1) (i32.const 0) (local.get $2) (i32.const 0) (i32.const 0))
    )
  )
  "tarray types do not match"
)

(assert_invalid
  (module
    (type $a (tarray (mut i8)))

    (tfunc (texport "tarray.copy-perm-invalid-1") (param $1 (tref $a)) (param $2 (tref $a))
      (tarray.copy $a $a (local.get $1) (i32.const 0) (local.get $2) (i32.const 0) (i32.const 0))
    )
  )
  "type mismatch: instruction requires [(tref null write (tarray (mut i8))) i32 (tref null read (tarray (mut i8))) i32 i32] but stack has [(tref 0) i32 (tref 0) i32 i32]"
)

(assert_invalid
  (module
    (type $a (tarray (mut i8)))

    (tfunc (texport "tarray.copy-perm-invalid-2") (param $1 (tref $a)) (param $2 (tref $a))
      (tarray.copy $a $a (tref.cast_read (local.get $1)) (i32.const 0) (local.get $2) (i32.const 0) (i32.const 0))
    )
  )
  "type mismatch: instruction requires [(tref null write (tarray (mut i8))) i32 (tref null read (tarray (mut i8))) i32 i32] but stack has [(tref read 0) i32 (tref 0) i32 i32]"
)

(assert_invalid
  (module
    (type $a (tarray (mut i8)))

    (tfunc (texport "tarray.copy-perm-invalid-3") (param $1 (tref $a)) (param $2 (tref $a))
      (tarray.copy $a $a (tref.cast_write (local.get $1)) (i32.const 0) (local.get $2) (i32.const 0) (i32.const 0))
    )
  )
  "type mismatch: instruction requires [(tref null write (tarray (mut i8))) i32 (tref null read (tarray (mut i8))) i32 i32] but stack has [(tref write 0) i32 (tref 0) i32 i32]"
)

(assert_invalid
  (module
    (type $a (tarray (mut i8)))

    (tfunc (texport "tarray.copy-perm-invalid-4") (param $1 (tref $a)) (param $2 (tref $a))
      (tarray.copy $a $a (local.get $1) (i32.const 0) (tref.cast_read (local.get $2)) (i32.const 0) (i32.const 0))
    )
  )
  "type mismatch: instruction requires [(tref null write (tarray (mut i8))) i32 (tref null read (tarray (mut i8))) i32 i32] but stack has [(tref 0) i32 (tref read 0) i32 i32]"
)

(assert_invalid
  (module
    (type $a (tarray (mut i8)))

    (tfunc (texport "tarray.copy-perm-invalid-5") (param $1 (tref $a)) (param $2 (tref $a))
      (tarray.copy $a $a (local.get $1) (i32.const 0) (tref.cast_write (local.get $2)) (i32.const 0) (i32.const 0))
    )
  )
  "type mismatch: instruction requires [(tref null write (tarray (mut i8))) i32 (tref null read (tarray (mut i8))) i32 i32] but stack has [(tref 0) i32 (tref write 0) i32 i32]"
)

(assert_invalid
  (module
    (type $a (tarray (mut i8)))

    (tfunc (texport "tarray.copy-perm-invalid-6") (param $1 (tref $a)) (param $2 (tref $a))
      (tarray.copy $a $a (tref.cast_read (local.get $1)) (i32.const 0)
                         (tref.cast_read (local.get $2)) (i32.const 0) (i32.const 0))
    )
  )
  "type mismatch: instruction requires [(tref null write (tarray (mut i8))) i32 (tref null read (tarray (mut i8))) i32 i32] but stack has [(tref read 0) i32 (tref read 0) i32 i32]"
)

(module
  (type $a (tarray (mut i8)))

  (tfunc (texport "tarray.copy-perm-valid") (param $1 (tref $a)) (param $2 (tref $a))
    (tarray.copy $a $a (tref.cast_write (local.get $1)) (i32.const 0)
                       (tref.cast_write (local.get $2)) (i32.const 0) (i32.const 0))
  )
)

(module
  (type $arr8 (tarray i8))
  (type $arr8_mut (tarray (mut i8)))

  (tglobal $g_arr8 (tref $arr8) (tarray.new $arr8 (i32.const 10) (i32.const 12)))
  (tglobal $g_arr8_mut (mut (tref $arr8_mut)) (tarray.new_default $arr8_mut (i32.const 12)))

  (tdata $d1 "abcdefghijkl")

  (tfunc (texport "tarray_get_nth") (param $1 i32) (result i32)
    (tarray.get_u $arr8_mut (tref.cast_read (tglobal.get $g_arr8_mut)) (local.get $1))
  )

  (tfunc (texport "tarray_copy-null-left")
    (tarray.copy $arr8_mut $arr8 (tref.cast_write (tref.null $arr8_mut)) (i32.const 0)
                                 (tref.cast_read (tglobal.get $g_arr8)) (i32.const 0) (i32.const 0))
  )

  (tfunc (texport "tarray_copy-null-right")
    (tarray.copy $arr8_mut $arr8 (tref.cast_write (tglobal.get $g_arr8_mut)) (i32.const 0)
                                 (tref.cast_read (tref.null $arr8)) (i32.const 0) (i32.const 0))
  )

  (tfunc (texport "tarray_copy") (param $1 i32) (param $2 i32) (param $3 i32)
    (tarray.copy $arr8_mut $arr8 (tref.cast_write (tglobal.get $g_arr8_mut)) (local.get $1)
                                 (tref.cast_read (tglobal.get $g_arr8)) (local.get $2) (local.get $3))
  )

  (tfunc (texport "tarray_copy_overlap_test-1")
    (local $1 (tref $arr8_mut))
    (tarray.new_data $arr8_mut $d1 (i32.const 0) (i32.const 12))
    (local.set $1)
    (tarray.copy $arr8_mut $arr8_mut (tref.cast_write (local.get $1)) (i32.const 1)
                                     (tref.cast_read (local.get $1)) (i32.const 0) (i32.const 11))
    (tglobal.set $g_arr8_mut (local.get $1))
  )

  (tfunc (texport "tarray_copy_overlap_test-2")
    (local $1 (tref $arr8_mut))
    (tarray.new_data $arr8_mut $d1 (i32.const 0) (i32.const 12))
    (local.set $1)
    (tarray.copy $arr8_mut $arr8_mut (tref.cast_write (local.get $1)) (i32.const 0)
                                     (tref.cast_read (local.get $1)) (i32.const 1) (i32.const 11))
    (tglobal.set $g_arr8_mut (local.get $1))
  )
)

;; null array argument traps
(assert_trap (tinvoke "tarray_copy-null-left") "null tarray reference")
(assert_trap (tinvoke "tarray_copy-null-right") "null tarray reference")

;; OOB initial index traps
(assert_trap (tinvoke "tarray_copy" (i32.const 13) (i32.const 0) (i32.const 0)) "out of bounds tarray access")
(assert_trap (tinvoke "tarray_copy" (i32.const 0) (i32.const 13) (i32.const 0)) "out of bounds tarray access")

;; OOB length traps
(assert_trap (tinvoke "tarray_copy" (i32.const 0) (i32.const 0) (i32.const 13)) "out of bounds tarray access")
(assert_trap (tinvoke "tarray_copy" (i32.const 0) (i32.const 0) (i32.const 13)) "out of bounds tarray access")

;; start index = array size, len = 0 doesn't trap
(assert_return (tinvoke "tarray_copy" (i32.const 12) (i32.const 0) (i32.const 0)))
(assert_return (tinvoke "tarray_copy" (i32.const 0) (i32.const 12) (i32.const 0)))

;; check arrays were not modified
(assert_return (tinvoke "tarray_get_nth" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "tarray_get_nth" (i32.const 5)) (i32.const 0))
(assert_return (tinvoke "tarray_get_nth" (i32.const 11)) (i32.const 0))
(assert_trap (tinvoke "tarray_get_nth" (i32.const 12)) "out of bounds tarray access")

;; normal case
(assert_return (tinvoke "tarray_copy" (i32.const 0) (i32.const 0) (i32.const 2)))
(assert_return (tinvoke "tarray_get_nth" (i32.const 0)) (i32.const 10))
(assert_return (tinvoke "tarray_get_nth" (i32.const 1)) (i32.const 10))
(assert_return (tinvoke "tarray_get_nth" (i32.const 2)) (i32.const 0))

;; test that overlapping tarray.copy works as if intermediate copy taken
(assert_return (tinvoke "tarray_copy_overlap_test-1"))
(assert_return (tinvoke "tarray_get_nth" (i32.const 0)) (i32.const 97))
(assert_return (tinvoke "tarray_get_nth" (i32.const 1)) (i32.const 97))
(assert_return (tinvoke "tarray_get_nth" (i32.const 2)) (i32.const 98))
(assert_return (tinvoke "tarray_get_nth" (i32.const 5)) (i32.const 101))
(assert_return (tinvoke "tarray_get_nth" (i32.const 10)) (i32.const 106))
(assert_return (tinvoke "tarray_get_nth" (i32.const 11)) (i32.const 107))

(assert_return (tinvoke "tarray_copy_overlap_test-2"))
(assert_return (tinvoke "tarray_get_nth" (i32.const 0)) (i32.const 98))
(assert_return (tinvoke "tarray_get_nth" (i32.const 1)) (i32.const 99))
(assert_return (tinvoke "tarray_get_nth" (i32.const 5)) (i32.const 103))
(assert_return (tinvoke "tarray_get_nth" (i32.const 9)) (i32.const 107))
(assert_return (tinvoke "tarray_get_nth" (i32.const 10)) (i32.const 108))
(assert_return (tinvoke "tarray_get_nth" (i32.const 11)) (i32.const 108))
