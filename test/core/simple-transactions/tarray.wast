;; Type syntax

(module
  (type (tarray i8))
  (type (tarray i16))
  (type (tarray i32))
  (type (tarray i64))
  (type (tarray f32))
  (type (tarray f64))
  (type (tarray anyref ))
  (type (tarray tanyref))
  (type (tarray (ref  struct )))
  (type (tarray (tref tstruct)))
  (type (tarray (ref  0)))
  (type (tarray (tref 0)))
  (type (tarray (ref  null 1)))
  (type (tarray (tref null 1)))
  (type (tarray (mut i8)))
  (type (tarray (mut i16)))
  (type (tarray (mut i32)))
  (type (tarray (mut i64)))
  (type (tarray (mut i32)))
  (type (tarray (mut i64)))
  (type (tarray (mut anyref )))
  (type (tarray (mut tanyref)))
  (type (tarray (mut (ref  struct ))))
  (type (tarray (mut (tref tstruct))))
  (type (tarray (mut (ref  0))))
  (type (tarray (mut (tref 0))))
  (type (tarray (mut (ref  null i31 ))))
  (type (tarray (mut (tref null ti31))))
)


(assert_invalid
  (module
    (type (tarray (mut (ref null 10))))
  )
  "unknown type"
)


;; Binding structure

(module
  (rec
    (type $s0 (tarray (ref $s1)))
    (type $s1 (tarray (ref $s0)))
  )

  (func (param (tref $forward)))

  (type $forward (tarray i32))
)

(assert_invalid
  (module (type (tarray (ref 1))))
  "unknown type"
)
(assert_invalid
  (module (type (tarray (mut (ref 1)))))
  "unknown type"
)


;; Basic instructions

(module
  (type $vec (tarray f32))
  (type $mvec (tarray (mut f32)))

  (tglobal (tref $vec) (tarray.new $vec (f32.const 1) (i32.const 3)))
  (tglobal (tref $vec) (tarray.new_default $vec (i32.const 3)))

  (func $new (export "new") (result (tref $vec))
    (tarray.new_default $vec (i32.const 3))
  )

  (func $get (param $i i32) (param $v (tref $vec)) (result f32)
    (tarray.get $vec (tref.cast_read (local.get $v)) (local.get $i))
  )
  (func (export "get") (param $i i32) (result f32)
    (call $get (local.get $i) (call $new))
  )

  (func $set_get (param $i i32) (param $v (tref $mvec)) (param $y f32) (result f32)
    (tarray.set $mvec (tref.cast_write (local.get $v)) (local.get $i) (local.get $y))
    (tarray.get $mvec (tref.cast_read  (local.get $v)) (local.get $i))
  )
  (func (export "set_get") (param $i i32) (param $y f32) (result f32)
    (call $set_get (local.get $i)
      (tarray.new_default $mvec (i32.const 3))
      (local.get $y)
    )
  )

  (func $len (param $v (tref tarray)) (result i32)
    (tarray.len (local.get $v))
  )
  (func (export "len") (result i32)
    (call $len (call $new))
  )
)

(assert_return (invoke "new") (tref.tarray))
(assert_return (invoke "new") (tref.teq))
(assert_return (invoke "get" (i32.const 0)) (f32.const 0))
(assert_return (invoke "set_get" (i32.const 1) (f32.const 7)) (f32.const 7))
(assert_return (invoke "len") (i32.const 3))

(assert_trap (invoke "get" (i32.const 10)) "out of bounds")
(assert_trap (invoke "set_get" (i32.const 10) (f32.const 7)) "out of bounds")

(module
  (type $vec (tarray f32))
  (type $mvec (tarray (mut f32)))

   (tglobal (tref $vec) (tarray.new_fixed $vec 2 (f32.const 1) (f32.const 2)))

  (func $new (export "new") (result (tref $vec))
    (tarray.new_fixed $vec 2 (f32.const 1) (f32.const 2))
  )

  (func $get (param $i i32) (param $v (tref $vec)) (result f32)
    (tarray.get $vec (tref.cast_read (local.get $v)) (local.get $i))
  )
  (func (export "get") (param $i i32) (result f32)
    (call $get (local.get $i) (call $new))
  )

  (func $set_get (param $i i32) (param $v (tref $mvec)) (param $y f32) (result f32)
    (tarray.set $mvec (tref.cast_write (local.get $v)) (local.get $i) (local.get $y))
    (tarray.get $mvec (tref.cast_read  (local.get $v)) (local.get $i))
  )
  (func (export "set_get") (param $i i32) (param $y f32) (result f32)
    (call $set_get (local.get $i)
      (tarray.new_fixed $mvec 3 (f32.const 1) (f32.const 2) (f32.const 3))
      (local.get $y)
    )
  )

  (func $len (param $v (tref tarray)) (result i32)
    (tarray.len (local.get $v))
  )
  (func (export "len") (result i32)
    (call $len (call $new))
  )
)

(assert_return (invoke "new") (tref.tarray))
(assert_return (invoke "new") (tref.teq))
(assert_return (invoke "get" (i32.const 0)) (f32.const 1))
(assert_return (invoke "set_get" (i32.const 1) (f32.const 7)) (f32.const 7))
(assert_return (invoke "len") (i32.const 2))

(assert_trap (invoke "get" (i32.const 10)) "out of bounds")
(assert_trap (invoke "set_get" (i32.const 10) (f32.const 7)) "out of bounds")

(module
  (type $vec (tarray i8))
  (type $mvec (tarray (mut i8)))

  (tdata $d "\00\01\02\03\04")

  (func $new (export "new") (result (tref $vec))
    (tarray.new_data $vec $d (i32.const 1) (i32.const 3))
  )

  (func $get (param $i i32) (param $v (tref $vec)) (result i32)
    (tarray.get_u $vec (tref.cast_read  (local.get $v)) (local.get $i))
  )
  (func (export "get") (param $i i32) (result i32)
    (call $get (local.get $i) (call $new))
  )

  (func $set_get (param $i i32) (param $v (tref $mvec)) (param $y i32) (result i32)
    (tarray.set $mvec (tref.cast_write (local.get $v)) (local.get $i) (local.get $y))
    (tarray.get_u $mvec (tref.cast_read (local.get $v)) (local.get $i))
  )
  (func (export "set_get") (param $i i32) (param $y i32) (result i32)
    (call $set_get (local.get $i)
      (tarray.new_data $mvec $d (i32.const 1) (i32.const 3))
      (local.get $y)
    )
  )

  (func $len (param $v (tref tarray)) (result i32)
    (tarray.len (local.get $v))
  )
  (func (export "len") (result i32)
    (call $len (call $new))
  )
)

(assert_return (invoke "new") (tref.tarray))
(assert_return (invoke "new") (tref.teq))
(assert_return (invoke "get" (i32.const 0)) (i32.const 1))
(assert_return (invoke "set_get" (i32.const 1) (i32.const 7)) (i32.const 7))
(assert_return (invoke "len") (i32.const 3))

(assert_trap (invoke "get" (i32.const 10)) "out of bounds")
(assert_trap (invoke "set_get" (i32.const 10) (i32.const 7)) "out of bounds")

(module
  (type $bvec (tarray i8))
  (type $vec (tarray (tref $bvec)))
  (type $mvec (tarray (mut (tref $bvec))))
  (type $nvec (tarray (tref null $bvec)))
  (type $avec (tarray (mut tanyref)))

  (telem $e (tref $bvec)
    (tarray.new $bvec (i32.const 7) (i32.const 3))
    (tarray.new_fixed $bvec 2 (i32.const 1) (i32.const 2))
  )

  (func $new (export "new") (result (tref $vec))
    (tarray.new_elem $vec $e (i32.const 0) (i32.const 2))
  )

  (func $sub1 (result (tref $nvec))
    (tarray.new_elem $nvec $e (i32.const 0) (i32.const 2))
  )
  (func $sub2 (result (tref $avec))
    (tarray.new_elem $avec $e (i32.const 0) (i32.const 2))
  )

  (func $get (param $i i32) (param $j i32) (param $v (tref $vec)) (result i32)
    (tarray.get_u $bvec (tref.cast_read (tarray.get $vec (tref.cast_read (local.get $v)) (local.get $i))) (local.get $j))
  )
  (func (export "get") (param $i i32) (param $j i32) (result i32)
    (call $get (local.get $i) (local.get $j) (call $new))
  )

  (func $set_get (param $i i32) (param $j i32) (param $v (tref $mvec)) (param $y i32) (result i32)
    (tarray.set $mvec (tref.cast_write (local.get $v)) (local.get $i) (tarray.get $mvec (tref.cast_read (local.get $v)) (local.get $y)))
    (tarray.get_u $bvec (tref.cast_read (tarray.get $mvec (tref.cast_read (local.get $v)) (local.get $i))) (local.get $j))
  )
  (func (export "set_get") (param $i i32) (param $j i32) (param $y i32) (result i32)
    (call $set_get (local.get $i) (local.get $j)
      (tarray.new_elem $mvec $e (i32.const 0) (i32.const 2))
      (local.get $y)
    )
  )

  (func $len (param $v (tref tarray)) (result i32)
    (tarray.len (local.get $v))
  )
  (func (export "len") (result i32)
    (call $len (call $new))
  )
)

(assert_return (invoke "new") (tref.tarray))
(assert_return (invoke "new") (tref.teq))
(assert_return (invoke "get" (i32.const 0) (i32.const 0)) (i32.const 7))
(assert_return (invoke "get" (i32.const 1) (i32.const 0)) (i32.const 1))
(assert_return (invoke "set_get" (i32.const 0) (i32.const 1) (i32.const 1)) (i32.const 2))
(assert_return (invoke "len") (i32.const 2))

(assert_trap (invoke "get" (i32.const 10) (i32.const 0)) "out of bounds")
(assert_trap (invoke "set_get" (i32.const 10) (i32.const 0) (i32.const 0)) "out of bounds")

(assert_invalid
  (module
    (type $a (tarray i64))
    (func (export "tarray.set-immutable") (param $a (ref $a))
      (tarray.set $a (local.get $a) (i32.const 0) (i64.const 1))
    )
  )
  "tarray is immutable"
)

(assert_invalid
  (module
    (type $bvec (tarray i8))

    (tdata $d "\00\01\02\03\04")

    (tglobal (tref $bvec)
      (tarray.new_data $bvec $d (i32.const 1) (i32.const 3))
    )
  )
  "constant expression required"
)

(assert_invalid
  (module
    (type $bvec (tarray i8))
    (type $vvec (tarray (tref $bvec)))

    (telem $e (tref $bvec) (tref.null $bvec))

    (tglobal (tref $vvec)
      (tarray.new_elem $vvec $e (i32.const 0) (i32.const 1))
    )
  )
  "constant expression required"
)


;; Null dereference

(module
  (type $t (tarray (mut i32)))
  (func (export "tarray.get-null")
    (local (tref null $t)) (drop (tarray.get $t (tref.cast_read (local.get 0)) (i32.const 0)))
  )
  (func (export "tarray.set-null")
    (local (tref null $t)) (tarray.set $t (tref.cast_write (local.get 0)) (i32.const 0) (i32.const 0))
  )
)

(assert_trap (invoke "tarray.get-null") "null tarray")
(assert_trap (invoke "tarray.set-null") "null tarray")
