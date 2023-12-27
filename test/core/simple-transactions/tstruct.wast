;; Type syntax

(module
  (type (tstruct))
  (type (tstruct (field)))
  (type (tstruct (field i8)))
  (type (tstruct (field i8 i8 i8 i8)))
  (type (tstruct (field $x1 i32) (field $y1 i32)))
  (type (tstruct (field i8 i16 i32 i64 f32 f64 tanyref tfuncref (tref 0) (tref null 1))))
  (type (tstruct (field i32 i64 i8) (field) (field) (field (tref null ti31) tanyref)))
  (type (tstruct (field $x2 i32) (field f32 f64) (field $y2 i32)))
)


(assert_malformed
  (module quote
    "(type (tstruct (field $x i32) (field $x i32)))"
  )
  "duplicate field"
)


;; Binding tstructure

(module
  (rec
    (type $s0 (tstruct (field (tref 0) (tref 1) (tref $s0) (tref $s1))))
    (type $s1 (tstruct (field (tref 0) (tref 1) (tref $s0) (tref $s1))))
  )

  (tfunc (param (tref $forward)))

  (type $forward (tstruct))
)

(assert_invalid
  (module (type (tstruct (field (tref 1)))))
  "unknown type"
)
(assert_invalid
  (module (type (tstruct (field (mut (tref 1))))))
  "unknown type"
)


;; Field names

(module
  (type (tstruct (field $x i32)))
  (type $t1 (tstruct (field i32) (field $x f32)))
  (type $t2 (tstruct (field i32 i32) (field $x i64)))

  (tfunc (param (tref 0)) (result i32) (tstruct.get 0 $x (tref.cast_read (local.get 0))))
  (tfunc (param (tref $t1)) (result f32) (tstruct.get 1 $x (tref.cast_read (local.get 0))))
  (tfunc (param (tref $t2)) (result i64) (tstruct.get $t2 $x (tref.cast_read (local.get 0))))
)

(assert_invalid
  (module
    (type (tstruct (field $x i64)))
    (type $t (tstruct (field $x i32)))
    (tfunc (param (tref 0)) (result i32) (tstruct.get 0 $x (local.get 0)))
  )
  "type mismatch"
)


;; Basic instructions

(module
  (type $vec (tstruct (field f32) (field $y (mut f32)) (field $z f32)))

  (tglobal (tref $vec) (tstruct.new $vec (f32.const 1) (f32.const 2) (f32.const 3)))
  (tglobal (tref $vec) (tstruct.new_default $vec))

  (tfunc (texport "new") (result tanyref)
    (tstruct.new_default $vec)
  )

  (tfunc $get_0_0 (param $v (tref $vec)) (result f32)
    (tstruct.get 0 0 (tref.cast_read (local.get $v)))
  )
  (tfunc (texport "get_0_0") (result f32)
    (tcall $get_0_0 (tstruct.new_default $vec))
  )
  (tfunc $get_vec_0 (param $v (tref $vec)) (result f32)
    (tstruct.get $vec 0 (tref.cast_read (local.get $v)))
  )
  (tfunc (texport "get_vec_0") (result f32)
    (tcall $get_vec_0 (tstruct.new_default $vec))
  )
  (tfunc $get_0_y (param $v (tref $vec)) (result f32)
    (tstruct.get 0 $y (tref.cast_read (local.get $v)))
  )
  (tfunc (texport "get_0_y") (result f32)
    (tcall $get_0_y (tstruct.new_default $vec))
  )
  (tfunc $get_vec_y (param $v (tref $vec)) (result f32)
    (tstruct.get $vec $y (tref.cast_read (local.get $v)))
  )
  (tfunc (texport "get_vec_y") (result f32)
    (tcall $get_vec_y (tstruct.new_default $vec))
  )

  (tfunc $set_get_y (param $v (tref $vec)) (param $y f32) (result f32)
    (tstruct.set $vec $y (tref.cast_write (local.get $v)) (local.get $y))
    (tstruct.get $vec $y (tref.cast_read (local.get $v)))
  )
  (tfunc (texport "set_get_y") (param $y f32) (result f32)
    (tcall $set_get_y (tstruct.new_default $vec) (local.get $y))
  )

  (tfunc $set_get_1 (param $v (tref $vec)) (param $y f32) (result f32)
    (tstruct.set $vec 1 (tref.cast_write (local.get $v)) (local.get $y))
    (tstruct.get $vec $y (tref.cast_read (local.get $v)))
  )
  (tfunc (texport "set_get_1") (param $y f32) (result f32)
    (tcall $set_get_1 (tstruct.new_default $vec) (local.get $y))
  )
)

(assert_return (tinvoke "new") (tref.tstruct))

(assert_return (tinvoke "get_0_0") (f32.const 0))
(assert_return (tinvoke "get_vec_0") (f32.const 0))
(assert_return (tinvoke "get_0_y") (f32.const 0))
(assert_return (tinvoke "get_vec_y") (f32.const 0))

(assert_return (tinvoke "set_get_y" (f32.const 7)) (f32.const 7))
(assert_return (tinvoke "set_get_1" (f32.const 7)) (f32.const 7))

(assert_invalid
  (module
    (type $s (tstruct (field i64)))
    (tfunc (texport "tstruct.set-immutable") (param $s (tref $s))
      (tstruct.set $s 0 (tref.cast_write (local.get $s)) (i64.const 1))
    )
  )
  "field is immutable"
)


;; Null dereference

(module
  (type $t (tstruct (field i32 (mut i32))))
  (tfunc (texport "tstruct.get-null")
    (local (tref null $t)) (drop (tstruct.get $t 1 (tref.cast_read (local.get 0))))
  )
  (tfunc (texport "tstruct.set-null")
    (local (tref null $t)) (tstruct.set $t 1 (tref.cast_write (local.get 0)) (i32.const 0))
  )
)

(assert_trap (tinvoke "tstruct.get-null") "null tstructure")
(assert_trap (tinvoke "tstruct.set-null") "null tstructure")

;; Packed field instructions

(module
  (type $s (tstruct (field i8) (field (mut i8)) (field i16) (field (mut i16))))

  (tglobal (texport "g0") (tref $s) (tstruct.new $s (i32.const 0) (i32.const 1) (i32.const 2) (i32.const 3)))
  (tglobal (texport "g1") (tref $s) (tstruct.new $s (i32.const 254) (i32.const 255) (i32.const 65534) (i32.const 65535)))

  (tfunc (texport "get_packed_g0_0") (result i32 i32)
    (tstruct.get_s 0 0 (tref.cast_read (tglobal.get 0)))
    (tstruct.get_u 0 0 (tref.cast_read (tglobal.get 0)))
  )

  (tfunc (texport "get_packed_g1_0") (result i32 i32)
    (tstruct.get_s 0 0 (tref.cast_read (tglobal.get 1)))
    (tstruct.get_u 0 0 (tref.cast_read (tglobal.get 1)))
  )

  (tfunc (texport "get_packed_g0_1") (result i32 i32)
    (tstruct.get_s 0 1 (tref.cast_read (tglobal.get 0)))
    (tstruct.get_u 0 1 (tref.cast_read (tglobal.get 0)))
  )

  (tfunc (texport "get_packed_g1_1") (result i32 i32)
    (tstruct.get_s 0 1 (tref.cast_read (tglobal.get 1)))
    (tstruct.get_u 0 1 (tref.cast_read (tglobal.get 1)))
  )

  (tfunc (texport "get_packed_g0_2") (result i32 i32)
    (tstruct.get_s 0 2 (tref.cast_read (tglobal.get 0)))
    (tstruct.get_u 0 2 (tref.cast_read (tglobal.get 0)))
  )

  (tfunc (texport "get_packed_g1_2") (result i32 i32)
    (tstruct.get_s 0 2 (tref.cast_read (tglobal.get 1)))
    (tstruct.get_u 0 2 (tref.cast_read (tglobal.get 1)))
  )

  (tfunc (texport "get_packed_g0_3") (result i32 i32)
    (tstruct.get_s 0 3 (tref.cast_read (tglobal.get 0)))
    (tstruct.get_u 0 3 (tref.cast_read (tglobal.get 0)))
  )

  (tfunc (texport "get_packed_g1_3") (result i32 i32)
    (tstruct.get_s 0 3 (tref.cast_read (tglobal.get 1)))
    (tstruct.get_u 0 3 (tref.cast_read (tglobal.get 1)))
  )

  (tfunc (texport "set_get_packed_g0_1") (param i32) (result i32 i32)
    (tstruct.set 0 1 (tref.cast_write (tglobal.get 0)) (local.get 0))
    (tstruct.get_s 0 1 (tref.cast_read (tglobal.get 0)))
    (tstruct.get_u 0 1 (tref.cast_read (tglobal.get 0)))
  )

  (tfunc (texport "set_get_packed_g0_3") (param i32) (result i32 i32)
    (tstruct.set 0 3 (tref.cast_write (tglobal.get 0)) (local.get 0))
    (tstruct.get_s 0 3 (tref.cast_read (tglobal.get 0)))
    (tstruct.get_u 0 3 (tref.cast_read (tglobal.get 0)))
  )
)

(assert_return (tinvoke "get_packed_g0_0") (i32.const 0) (i32.const 0))
(assert_return (tinvoke "get_packed_g1_0") (i32.const -2) (i32.const 254))
(assert_return (tinvoke "get_packed_g0_1") (i32.const 1) (i32.const 1))
(assert_return (tinvoke "get_packed_g1_1") (i32.const -1) (i32.const 255))
(assert_return (tinvoke "get_packed_g0_2") (i32.const 2) (i32.const 2))
(assert_return (tinvoke "get_packed_g1_2") (i32.const -2) (i32.const 65534))
(assert_return (tinvoke "get_packed_g0_3") (i32.const 3) (i32.const 3))
(assert_return (tinvoke "get_packed_g1_3") (i32.const -1) (i32.const 65535))

(assert_return (tinvoke "set_get_packed_g0_1" (i32.const 257)) (i32.const 1) (i32.const 1))
(assert_return (tinvoke "set_get_packed_g0_3" (i32.const 257)) (i32.const 257) (i32.const 257))
