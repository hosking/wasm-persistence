(module
  (type $ii (tfunc (param i32) (result i32)))

  (tfunc $apply (param $f (tref $ii)) (param $x i32) (result i32)
    (tcall_ref $ii (local.get $x) (local.get $f))
  )

  (tfunc $f (type $ii) (i32.mul (local.get 0) (local.get 0)))
  (tfunc $g (type $ii) (i32.sub (i32.const 0) (local.get 0)))

  (telem declare tfunc $f $g)

  (tfunc (texport "run") (param $x i32) (result i32)
    (local $rf (tref null $ii))
    (local $rg (tref null $ii))
    (local.set $rf (tref.tfunc $f))
    (local.set $rg (tref.tfunc $g))
    (tcall_ref $ii (tcall_ref $ii (local.get $x) (local.get $rf)) (local.get $rg))
  )

  (tfunc (texport "null") (result i32)
    (tcall_ref $ii (i32.const 1) (tref.null $ii))
  )

  ;; Recursion

  (type $ll (tfunc (param i64) (result i64)))
  (type $lll (tfunc (param i64 i64) (result i64)))

  (telem declare tfunc $fac)
  (tglobal $fac (tref $ll) (tref.tfunc $fac))

  (tfunc $fac (texport "fac") (type $ll)
    (if (result i64) (i64.eqz (local.get 0))
      (then (i64.const 1))
      (else
        (i64.mul
          (local.get 0)
          (tcall_ref $ll (i64.sub (local.get 0) (i64.const 1)) (tglobal.get $fac))
        )
      )
    )
  )

  (telem declare tfunc $fac-acc)
  (tglobal $fac-acc (tref $lll) (tref.tfunc $fac-acc))

  (tfunc $fac-acc (texport "fac-acc") (type $lll)
    (if (result i64) (i64.eqz (local.get 0))
      (then (local.get 1))
      (else
        (tcall_ref $lll
          (i64.sub (local.get 0) (i64.const 1))
          (i64.mul (local.get 0) (local.get 1))
          (tglobal.get $fac-acc)
        )
      )
    )
  )

  (telem declare tfunc $fib)
  (tglobal $fib (tref $ll) (tref.tfunc $fib))

  (tfunc $fib (texport "fib") (type $ll)
    (if (result i64) (i64.le_u (local.get 0) (i64.const 1))
      (then (i64.const 1))
      (else
        (i64.add
          (tcall_ref $ll (i64.sub (local.get 0) (i64.const 2)) (tglobal.get $fib))
          (tcall_ref $ll (i64.sub (local.get 0) (i64.const 1)) (tglobal.get $fib))
        )
      )
    )
  )

  (telem declare tfunc $even $odd)
  (tglobal $even (tref $ll) (tref.tfunc $even))
  (tglobal $odd (tref $ll) (tref.tfunc $odd))

  (tfunc $even (texport "even") (type $ll)
    (if (result i64) (i64.eqz (local.get 0))
      (then (i64.const 44))
      (else (tcall_ref $ll (i64.sub (local.get 0) (i64.const 1)) (tglobal.get $odd)))
    )
  )
  (tfunc $odd (texport "odd") (type $ll)
    (if (result i64) (i64.eqz (local.get 0))
      (then (i64.const 99))
      (else (tcall_ref $ll (i64.sub (local.get 0) (i64.const 1)) (tglobal.get $even)))
    )
  )
)

(assert_return (tinvoke "run" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "run" (i32.const 3)) (i32.const -9))

(assert_trap (tinvoke "null") "null tfunction")

(assert_return (tinvoke "fac" (i64.const 0)) (i64.const 1))
(assert_return (tinvoke "fac" (i64.const 1)) (i64.const 1))
(assert_return (tinvoke "fac" (i64.const 5)) (i64.const 120))
(assert_return (tinvoke "fac" (i64.const 25)) (i64.const 7034535277573963776))
(assert_return (tinvoke "fac-acc" (i64.const 0) (i64.const 1)) (i64.const 1))
(assert_return (tinvoke "fac-acc" (i64.const 1) (i64.const 1)) (i64.const 1))
(assert_return (tinvoke "fac-acc" (i64.const 5) (i64.const 1)) (i64.const 120))
(assert_return
  (tinvoke "fac-acc" (i64.const 25) (i64.const 1))
  (i64.const 7034535277573963776)
)

(assert_return (tinvoke "fib" (i64.const 0)) (i64.const 1))
(assert_return (tinvoke "fib" (i64.const 1)) (i64.const 1))
(assert_return (tinvoke "fib" (i64.const 2)) (i64.const 2))
(assert_return (tinvoke "fib" (i64.const 5)) (i64.const 8))
(assert_return (tinvoke "fib" (i64.const 20)) (i64.const 10946))

(assert_return (tinvoke "even" (i64.const 0)) (i64.const 44))
(assert_return (tinvoke "even" (i64.const 1)) (i64.const 99))
(assert_return (tinvoke "even" (i64.const 100)) (i64.const 44))
(assert_return (tinvoke "even" (i64.const 77)) (i64.const 99))
(assert_return (tinvoke "odd" (i64.const 0)) (i64.const 99))
(assert_return (tinvoke "odd" (i64.const 1)) (i64.const 44))
(assert_return (tinvoke "odd" (i64.const 200)) (i64.const 99))
(assert_return (tinvoke "odd" (i64.const 77)) (i64.const 44))


;; Unreachable typing.

(module
  (type $t (tfunc))
  (tfunc (texport "unreachable") (result i32)
    (unreachable)
    (tcall_ref $t)
  )
)
(assert_trap (tinvoke "unreachable") "unreachable")

(module
  (telem declare tfunc $f)
  (type $t (tfunc (param i32) (result i32)))
  (tfunc $f (param i32) (result i32) (local.get 0))

  (tfunc (texport "unreachable") (result i32)
    (unreachable)
    (tref.tfunc $f)
    (tcall_ref $t)
  )
)
(assert_trap (tinvoke "unreachable") "unreachable")

(module
  (telem declare tfunc $f)
  (type $t (tfunc (param i32) (result i32)))
  (tfunc $f (param i32) (result i32) (local.get 0))

  (tfunc (texport "unreachable") (result i32)
    (unreachable)
    (i32.const 0)
    (tref.tfunc $f)
    (tcall_ref $t)
    (drop)
    (i32.const 0)
  )
)
(assert_trap (tinvoke "unreachable") "unreachable")

(assert_invalid
  (module
    (telem declare tfunc $f)
    (type $t (tfunc (param i32) (result i32)))
    (tfunc $f (param i32) (result i32) (local.get 0))

    (tfunc (texport "unreachable") (result i32)
      (unreachable)
      (i64.const 0)
      (tref.tfunc $f)
      (tcall_ref $t)
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (telem declare tfunc $f)
    (type $t (tfunc (param i32) (result i32)))
    (tfunc $f (param i32) (result i32) (local.get 0))

    (tfunc (texport "unreachable") (result i32)
      (unreachable)
      (tref.tfunc $f)
      (tcall_ref $t)
      (drop)
      (i64.const 0)
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type $t (tfunc))
    (tfunc $f (param $r texterntref)
      (tcall_ref $t (local.get $r))
    )
  )
  "type mismatch"
)
