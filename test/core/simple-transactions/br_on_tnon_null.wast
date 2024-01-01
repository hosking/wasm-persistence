(module
  (type $t (tfunc (result i32)))

  (tfunc $nn (param $r (tref $t)) (result i32)
    (tcall_ref $t
      (block $l (result (tref $t))
        (br_on_tnon_null $l (local.get $r))
        (return (i32.const -1))
      )
    )
  )
  (tfunc $n (param $r (tref null $t)) (result i32)
    (tcall_ref $t
      (block $l (result (tref $t))
        (br_on_tnon_null $l (local.get $r))
        (return (i32.const -1))
      )
    )
  )

  (telem tfunc $f)
  (tfunc $f (result i32) (i32.const 7))

  (tfunc (texport "nullable-null") (result i32) (tcall $n (tref.null $t)))
  (tfunc (texport "nonnullable-f") (result i32) (tcall $nn (tref.tfunc $f)))
  (tfunc (texport "nullable-f") (result i32) (tcall $n (tref.tfunc $f)))

  (tfunc (texport "unreachable") (result i32)
    (block $l (result (tref $t))
      (br_on_tnon_null $l (unreachable))
      (return (i32.const -1))
    )
    (tcall_ref $t)
  )
)

(assert_trap (tinvoke "unreachable") "unreachable")

(assert_return (tinvoke "nullable-null") (i32.const -1))
(assert_return (tinvoke "nonnullable-f") (i32.const 7))
(assert_return (tinvoke "nullable-f") (i32.const 7))

(module
  (type $t (tfunc))
  (tfunc (param $r (tref null $t)) (drop (block (result (tref $t)) (br_on_tnon_null 0 (local.get $r)) (unreachable))))
  (tfunc (param $r (tref null tfunc)) (drop (block (result (tref tfunc)) (br_on_tnon_null 0 (local.get $r)) (unreachable))))
  (tfunc (param $r (tref null textern)) (drop (block (result (tref textern)) (br_on_tnon_null 0 (local.get $r)) (unreachable))))
)


(module
  (type $t (tfunc (param i32) (result i32)))
  (telem tfunc $f)
  (tfunc $f (param i32) (result i32) (i32.mul (local.get 0) (local.get 0)))

  (tfunc $a (param $n i32) (param $r (tref null $t)) (result i32)
    (tcall_ref $t
      (block $l (result i32 (tref $t))
        (return (br_on_tnon_null $l (local.get $n) (local.get $r)))
      )
    )
  )

  (tfunc (texport "args-null") (param $n i32) (result i32)
    (tcall $a (local.get $n) (tref.null $t))
  )
  (tfunc (texport "args-f") (param $n i32) (result i32)
    (tcall $a (local.get $n) (tref.tfunc $f))
  )
)

(assert_return (tinvoke "args-null" (i32.const 3)) (i32.const 3))
(assert_return (tinvoke "args-f" (i32.const 3)) (i32.const 9))
