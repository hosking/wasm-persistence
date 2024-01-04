(module
  (type $t (tfunc (result i32)))

  (tfunc $nn (param $r (tref $t)) (result i32)
    (tcall_ref $t (tref.as_non_null (local.get $r)))
  )
  (tfunc $n (param $r (tref null $t)) (result i32)
    (tcall_ref $t (tref.as_non_null (local.get $r)))
  )

  (telem tfunc $f)
  (tfunc $f (result i32) (i32.const 7))

  (tfunc (texport "nullable-null") (result i32) (tcall $n (tref.null $t)))
  (tfunc (texport "nonnullable-f") (result i32) (tcall $nn (tref.tfunc $f)))
  (tfunc (texport "nullable-f") (result i32) (tcall $n (tref.tfunc $f)))

  (tfunc (texport "unreachable") (result i32)
    (unreachable)
    (tref.as_non_null)
    (tcall $nn)
  )
)

(assert_trap (tinvoke "unreachable") "unreachable")

(assert_trap (tinvoke "nullable-null") "null treference")
(assert_return (tinvoke "nonnullable-f") (i32.const 7))
(assert_return (tinvoke "nullable-f") (i32.const 7))

(assert_invalid
  (module
    (type $t (tfunc (result i32)))
    (tfunc $g (param $r (tref $t)) (drop (tref.as_non_null (local.get $r))))
    (tfunc (tcall $g (tref.null $t)))
  )
  "type mismatch"
)


(module
  (type $t (tfunc))
  (tfunc (param $r (tref $t)) (drop (tref.as_non_null (local.get $r))))
  (tfunc (param $r (tref tfunc)) (drop (tref.as_non_null (local.get $r))))
  (tfunc (param $r (tref textern)) (drop (tref.as_non_null (local.get $r))))
)
