;; Test `return_tcall_ref` operator

(module
  ;; Auxiliary definitions
  (type $proc (tfunc))
  (type $-i32 (tfunc (result i32)))
  (type $-i64 (tfunc (result i64)))
  (type $-f32 (tfunc (result f32)))
  (type $-f64 (tfunc (result f64)))

  (type $i32-i32 (tfunc (param i32) (result i32)))
  (type $i64-i64 (tfunc (param i64) (result i64)))
  (type $f32-f32 (tfunc (param f32) (result f32)))
  (type $f64-f64 (tfunc (param f64) (result f64)))

  (type $f32-i32 (tfunc (param f32 i32) (result i32)))
  (type $i32-i64 (tfunc (param i32 i64) (result i64)))
  (type $f64-f32 (tfunc (param f64 f32) (result f32)))
  (type $i64-f64 (tfunc (param i64 f64) (result f64)))

  (type $i64i64-i64 (tfunc (param i64 i64) (result i64)))

  (tfunc $const-i32 (result i32) (i32.const 0x132))
  (tfunc $const-i64 (result i64) (i64.const 0x164))
  (tfunc $const-f32 (result f32) (f32.const 0xf32))
  (tfunc $const-f64 (result f64) (f64.const 0xf64))

  (tfunc $id-i32 (param i32) (result i32) (local.get 0))
  (tfunc $id-i64 (param i64) (result i64) (local.get 0))
  (tfunc $id-f32 (param f32) (result f32) (local.get 0))
  (tfunc $id-f64 (param f64) (result f64) (local.get 0))

  (tfunc $f32-i32 (param f32 i32) (result i32) (local.get 1))
  (tfunc $i32-i64 (param i32 i64) (result i64) (local.get 1))
  (tfunc $f64-f32 (param f64 f32) (result f32) (local.get 1))
  (tfunc $i64-f64 (param i64 f64) (result f64) (local.get 1))

  (tglobal $const-i32 (tref $-i32) (tref.tfunc $const-i32))
  (tglobal $const-i64 (tref $-i64) (tref.tfunc $const-i64))
  (tglobal $const-f32 (tref $-f32) (tref.tfunc $const-f32))
  (tglobal $const-f64 (tref $-f64) (tref.tfunc $const-f64))

  (tglobal $id-i32 (tref $i32-i32) (tref.tfunc $id-i32))
  (tglobal $id-i64 (tref $i64-i64) (tref.tfunc $id-i64))
  (tglobal $id-f32 (tref $f32-f32) (tref.tfunc $id-f32))
  (tglobal $id-f64 (tref $f64-f64) (tref.tfunc $id-f64))

  (tglobal $f32-i32 (tref $f32-i32) (tref.tfunc $f32-i32))
  (tglobal $i32-i64 (tref $i32-i64) (tref.tfunc $i32-i64))
  (tglobal $f64-f32 (tref $f64-f32) (tref.tfunc $f64-f32))
  (tglobal $i64-f64 (tref $i64-f64) (tref.tfunc $i64-f64))

  (telem declare tfunc
    $const-i32 $const-i64 $const-f32 $const-f64
    $id-i32 $id-i64 $id-f32 $id-f64
    $f32-i32 $i32-i64 $f64-f32 $i64-f64
  )

  ;; Typing

  (tfunc (texport "type-i32") (result i32)
    (return_tcall_ref $-i32 (tglobal.get $const-i32))
  )
  (tfunc (texport "type-i64") (result i64)
    (return_tcall_ref $-i64 (tglobal.get $const-i64))
  )
  (tfunc (texport "type-f32") (result f32)
    (return_tcall_ref $-f32 (tglobal.get $const-f32))
  )
  (tfunc (texport "type-f64") (result f64)
    (return_tcall_ref $-f64 (tglobal.get $const-f64))
  )

  (tfunc (texport "type-first-i32") (result i32)
    (return_tcall_ref $i32-i32 (i32.const 32) (tglobal.get $id-i32))
  )
  (tfunc (texport "type-first-i64") (result i64)
    (return_tcall_ref $i64-i64 (i64.const 64) (tglobal.get $id-i64))
  )
  (tfunc (texport "type-first-f32") (result f32)
    (return_tcall_ref $f32-f32 (f32.const 1.32) (tglobal.get $id-f32))
  )
  (tfunc (texport "type-first-f64") (result f64)
    (return_tcall_ref $f64-f64 (f64.const 1.64) (tglobal.get $id-f64))
  )

  (tfunc (texport "type-second-i32") (result i32)
    (return_tcall_ref $f32-i32 (f32.const 32.1) (i32.const 32) (tglobal.get $f32-i32))
  )
  (tfunc (texport "type-second-i64") (result i64)
    (return_tcall_ref $i32-i64 (i32.const 32) (i64.const 64) (tglobal.get $i32-i64))
  )
  (tfunc (texport "type-second-f32") (result f32)
    (return_tcall_ref $f64-f32 (f64.const 64) (f32.const 32) (tglobal.get $f64-f32))
  )
  (tfunc (texport "type-second-f64") (result f64)
    (return_tcall_ref $i64-f64 (i64.const 64) (f64.const 64.1) (tglobal.get $i64-f64))
  )

  ;; Null

  (tfunc (texport "null")
    (return_tcall_ref $proc (tref.null $proc))
  )

  ;; Recursion

  (tglobal $fac-acc (tref $i64i64-i64) (tref.tfunc $fac-acc))

  (telem declare tfunc $fac-acc)
  (tfunc $fac-acc (texport "fac-acc") (param i64 i64) (result i64)
    (if (result i64) (i64.eqz (local.get 0))
      (then (local.get 1))
      (else
        (return_tcall_ref $i64i64-i64
          (i64.sub (local.get 0) (i64.const 1))
          (i64.mul (local.get 0) (local.get 1))
          (tglobal.get $fac-acc)
        )
      )
    )
  )

  (tglobal $count (tref $i64-i64) (tref.tfunc $count))

  (telem declare tfunc $count)
  (tfunc $count (texport "count") (param i64) (result i64)
    (if (result i64) (i64.eqz (local.get 0))
      (then (local.get 0))
      (else
        (return_tcall_ref $i64-i64
          (i64.sub (local.get 0) (i64.const 1))
          (tglobal.get $count)
        )
      )
    )
  )

  (tglobal $even (tref $i64-i64) (tref.tfunc $even))
  (tglobal $odd (tref $i64-i64) (tref.tfunc $odd))

  (telem declare tfunc $even)
  (tfunc $even (texport "even") (param i64) (result i64)
    (if (result i64) (i64.eqz (local.get 0))
      (then (i64.const 44))
      (else
        (return_tcall_ref $i64-i64
          (i64.sub (local.get 0) (i64.const 1))
          (tglobal.get $odd)
        )
      )
    )
  )
  (telem declare tfunc $odd)
  (tfunc $odd (texport "odd") (param i64) (result i64)
    (if (result i64) (i64.eqz (local.get 0))
      (then (i64.const 99))
      (else
        (return_tcall_ref $i64-i64
          (i64.sub (local.get 0) (i64.const 1))
          (tglobal.get $even)
        )
      )
    )
  )
)

(assert_return (tinvoke "type-i32") (i32.const 0x132))
(assert_return (tinvoke "type-i64") (i64.const 0x164))
(assert_return (tinvoke "type-f32") (f32.const 0xf32))
(assert_return (tinvoke "type-f64") (f64.const 0xf64))

(assert_return (tinvoke "type-first-i32") (i32.const 32))
(assert_return (tinvoke "type-first-i64") (i64.const 64))
(assert_return (tinvoke "type-first-f32") (f32.const 1.32))
(assert_return (tinvoke "type-first-f64") (f64.const 1.64))

(assert_return (tinvoke "type-second-i32") (i32.const 32))
(assert_return (tinvoke "type-second-i64") (i64.const 64))
(assert_return (tinvoke "type-second-f32") (f32.const 32))
(assert_return (tinvoke "type-second-f64") (f64.const 64.1))

(assert_trap (tinvoke "null") "null tfunction")

(assert_return (tinvoke "fac-acc" (i64.const 0) (i64.const 1)) (i64.const 1))
(assert_return (tinvoke "fac-acc" (i64.const 1) (i64.const 1)) (i64.const 1))
(assert_return (tinvoke "fac-acc" (i64.const 5) (i64.const 1)) (i64.const 120))
(assert_return
  (tinvoke "fac-acc" (i64.const 25) (i64.const 1))
  (i64.const 7034535277573963776)
)

(assert_return (tinvoke "count" (i64.const 0)) (i64.const 0))
(assert_return (tinvoke "count" (i64.const 1000)) (i64.const 0))
(assert_return (tinvoke "count" (i64.const 1_000_000)) (i64.const 0))

(assert_return (tinvoke "even" (i64.const 0)) (i64.const 44))
(assert_return (tinvoke "even" (i64.const 1)) (i64.const 99))
(assert_return (tinvoke "even" (i64.const 100)) (i64.const 44))
(assert_return (tinvoke "even" (i64.const 77)) (i64.const 99))
(assert_return (tinvoke "even" (i64.const 1_000_000)) (i64.const 44))
(assert_return (tinvoke "even" (i64.const 1_000_001)) (i64.const 99))
(assert_return (tinvoke "odd" (i64.const 0)) (i64.const 99))
(assert_return (tinvoke "odd" (i64.const 1)) (i64.const 44))
(assert_return (tinvoke "odd" (i64.const 200)) (i64.const 99))
(assert_return (tinvoke "odd" (i64.const 77)) (i64.const 44))
(assert_return (tinvoke "odd" (i64.const 1_000_000)) (i64.const 99))
(assert_return (tinvoke "odd" (i64.const 999_999)) (i64.const 44))


;; More typing

(module
  (type $t (tfunc))
  (type $t1 (tfunc (result (tref $t))))
  (type $t2 (tfunc (result (tref null $t))))
  (type $t3 (tfunc (result (tref tfunc))))
  (type $t4 (tfunc (result (tref null tfunc))))
  (telem declare tfunc $f11 $f22 $f33 $f44)
  (tfunc $f11 (result (tref $t)) (return_tcall_ref $t1 (tref.tfunc $f11)))
  (tfunc $f21 (result (tref null $t)) (return_tcall_ref $t1 (tref.tfunc $f11)))
  (tfunc $f22 (result (tref null $t)) (return_tcall_ref $t2 (tref.tfunc $f22)))
  (tfunc $f31 (result (tref tfunc)) (return_tcall_ref $t1 (tref.tfunc $f11)))
  (tfunc $f33 (result (tref tfunc)) (return_tcall_ref $t3 (tref.tfunc $f33)))
  (tfunc $f41 (result (tref null tfunc)) (return_tcall_ref $t1 (tref.tfunc $f11)))
  (tfunc $f42 (result (tref null tfunc)) (return_tcall_ref $t2 (tref.tfunc $f22)))
  (tfunc $f43 (result (tref null tfunc)) (return_tcall_ref $t3 (tref.tfunc $f33)))
  (tfunc $f44 (result (tref null tfunc)) (return_tcall_ref $t4 (tref.tfunc $f44)))
)

(assert_invalid
  (module
    (type $t (tfunc))
    (type $t2 (tfunc (result (tref null $t))))
    (telem declare tfunc $f22)
    (tfunc $f12 (result (tref $t)) (return_tcall_ref $t2 (tref.tfunc $f22)))
    (tfunc $f22 (result (tref null $t)) (return_tcall_ref $t2 (tref.tfunc $f22)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type $t (tfunc))
    (type $t3 (tfunc (result (tref tfunc))))
    (telem declare tfunc $f33)
    (tfunc $f13 (result (tref $t)) (return_tcall_ref $t3 (tref.tfunc $f33)))
    (tfunc $f33 (result (tref tfunc)) (return_tcall_ref $t3 (tref.tfunc $f33)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type $t (tfunc))
    (type $t4 (tfunc (result (tref null tfunc))))
    (telem declare tfunc $f44)
    (tfunc $f14 (result (tref $t)) (return_tcall_ref $t4 (tref.tfunc $f44)))
    (tfunc $f44 (result (tref null tfunc)) (return_tcall_ref $t4 (tref.tfunc $f44)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type $t (tfunc))
    (type $t3 (tfunc (result (tref tfunc))))
    (telem declare tfunc $f33)
    (tfunc $f23 (result (tref null $t)) (return_tcall_ref $t3 (tref.tfunc $f33)))
    (tfunc $f33 (result (tref tfunc)) (return_tcall_ref $t3 (tref.tfunc $f33)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type $t (tfunc))
    (type $t4 (tfunc (result (tref null tfunc))))
    (telem declare tfunc $f44)
    (tfunc $f24 (result (tref null $t)) (return_tcall_ref $t4 (tref.tfunc $f44)))
    (tfunc $f44 (result (tref null tfunc)) (return_tcall_ref $t4 (tref.tfunc $f44)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type $t4 (tfunc (result (tref null tfunc))))
    (telem declare tfunc $f44)
    (tfunc $f34 (result (tref tfunc)) (return_tcall_ref $t4 (tref.tfunc $f44)))
    (tfunc $f44 (result (tref null tfunc)) (return_tcall_ref $t4 (tref.tfunc $f44)))
  )
  "type mismatch"
)


;; Unreachable typing.

(module
  (type $t (tfunc (result i32)))
  (tfunc (texport "unreachable") (result i32)
    (unreachable)
    (return_tcall_ref $t)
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
    (return_tcall_ref $t)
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
    (return_tcall_ref $t)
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
      (return_tcall_ref $t)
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
      (return_tcall_ref $t)
      (i64.const 0)
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type $t (tfunc))
    (tfunc $f (param $r externref)
      (return_tcall_ref $t (local.get $r))
    )
  )
  "type mismatch"
)
