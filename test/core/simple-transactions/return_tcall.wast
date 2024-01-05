;; Test `return_tcall` operator

(module
  ;; Auxiliary definitions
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

  ;; Typing

  (tfunc (texport "type-i32") (result i32) (return_tcall $const-i32))
  (tfunc (texport "type-i64") (result i64) (return_tcall $const-i64))
  (tfunc (texport "type-f32") (result f32) (return_tcall $const-f32))
  (tfunc (texport "type-f64") (result f64) (return_tcall $const-f64))

  (tfunc (texport "type-first-i32") (result i32) (return_tcall $id-i32 (i32.const 32)))
  (tfunc (texport "type-first-i64") (result i64) (return_tcall $id-i64 (i64.const 64)))
  (tfunc (texport "type-first-f32") (result f32) (return_tcall $id-f32 (f32.const 1.32)))
  (tfunc (texport "type-first-f64") (result f64) (return_tcall $id-f64 (f64.const 1.64)))

  (tfunc (texport "type-second-i32") (result i32)
    (return_tcall $f32-i32 (f32.const 32.1) (i32.const 32))
  )
  (tfunc (texport "type-second-i64") (result i64)
    (return_tcall $i32-i64 (i32.const 32) (i64.const 64))
  )
  (tfunc (texport "type-second-f32") (result f32)
    (return_tcall $f64-f32 (f64.const 64) (f32.const 32))
  )
  (tfunc (texport "type-second-f64") (result f64)
    (return_tcall $i64-f64 (i64.const 64) (f64.const 64.1))
  )

  ;; Recursion

  (tfunc $fac-acc (texport "fac-acc") (param i64 i64) (result i64)
    (if (result i64) (i64.eqz (local.get 0))
      (then (local.get 1))
      (else
        (return_tcall $fac-acc
          (i64.sub (local.get 0) (i64.const 1))
          (i64.mul (local.get 0) (local.get 1))
        )
      )
    )
  )

  (tfunc $count (texport "count") (param i64) (result i64)
    (if (result i64) (i64.eqz (local.get 0))
      (then (local.get 0))
      (else (return_tcall $count (i64.sub (local.get 0) (i64.const 1))))
    )
  )

  (tfunc $even (texport "even") (param i64) (result i32)
    (if (result i32) (i64.eqz (local.get 0))
      (then (i32.const 44))
      (else (return_tcall $odd (i64.sub (local.get 0) (i64.const 1))))
    )
  )
  (tfunc $odd (texport "odd") (param i64) (result i32)
    (if (result i32) (i64.eqz (local.get 0))
      (then (i32.const 99))
      (else (return_tcall $even (i64.sub (local.get 0) (i64.const 1))))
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

(assert_return (tinvoke "even" (i64.const 0)) (i32.const 44))
(assert_return (tinvoke "even" (i64.const 1)) (i32.const 99))
(assert_return (tinvoke "even" (i64.const 100)) (i32.const 44))
(assert_return (tinvoke "even" (i64.const 77)) (i32.const 99))
(assert_return (tinvoke "even" (i64.const 1_000_000)) (i32.const 44))
(assert_return (tinvoke "even" (i64.const 1_000_001)) (i32.const 99))
(assert_return (tinvoke "odd" (i64.const 0)) (i32.const 99))
(assert_return (tinvoke "odd" (i64.const 1)) (i32.const 44))
(assert_return (tinvoke "odd" (i64.const 200)) (i32.const 99))
(assert_return (tinvoke "odd" (i64.const 77)) (i32.const 44))
(assert_return (tinvoke "odd" (i64.const 1_000_000)) (i32.const 99))
(assert_return (tinvoke "odd" (i64.const 999_999)) (i32.const 44))


;; Invalid typing

(assert_invalid
  (module
    (tfunc $type-void-vs-num (result i32) (return_tcall 1) (i32.const 0))
    (tfunc)
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-num-vs-num (result i32) (return_tcall 1) (i32.const 0))
    (tfunc (result i64) (i64.const 1))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (tfunc $arity-0-vs-1 (return_tcall 1))
    (tfunc (param i32))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $arity-0-vs-2 (return_tcall 1))
    (tfunc (param f64 i32))
  )
  "type mismatch"
)

(module
  (tfunc $arity-1-vs-0 (i32.const 1) (return_tcall 1))
  (tfunc)
)

(module
  (tfunc $arity-2-vs-0 (f64.const 2) (i32.const 1) (return_tcall 1))
  (tfunc)
)

(assert_invalid
  (module
    (tfunc $type-first-void-vs-num (return_tcall 1 (nop) (i32.const 1)))
    (tfunc (param i32 i32))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-second-void-vs-num (return_tcall 1 (i32.const 1) (nop)))
    (tfunc (param i32 i32))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-first-num-vs-num (return_tcall 1 (f64.const 1) (i32.const 1)))
    (tfunc (param i32 f64))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-second-num-vs-num (return_tcall 1 (i32.const 1) (f64.const 1)))
    (tfunc (param f64 i32))
  )
  "type mismatch"
)


;; Unbound tfunction

(assert_invalid
  (module (tfunc $unbound-tfunc (return_tcall 1)))
  "unknown tfunction"
)
(assert_invalid
  (module (tfunc $large-tfunc (return_tcall 1012321300)))
  "unknown tfunction"
)
