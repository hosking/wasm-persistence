;; Test `return_tcall_indirect` operator

(module
  ;; Auxiliary definitions
  (type $proc (tfunc))
  (type $out-i32 (tfunc (result i32)))
  (type $out-i64 (tfunc (result i64)))
  (type $out-f32 (tfunc (result f32)))
  (type $out-f64 (tfunc (result f64)))
  (type $over-i32 (tfunc (param i32) (result i32)))
  (type $over-i64 (tfunc (param i64) (result i64)))
  (type $over-f32 (tfunc (param f32) (result f32)))
  (type $over-f64 (tfunc (param f64) (result f64)))
  (type $f32-i32 (tfunc (param f32 i32) (result i32)))
  (type $i32-i64 (tfunc (param i32 i64) (result i64)))
  (type $f64-f32 (tfunc (param f64 f32) (result f32)))
  (type $i64-f64 (tfunc (param i64 f64) (result f64)))
  (type $over-i32-duplicate (tfunc (param i32) (result i32)))
  (type $over-i64-duplicate (tfunc (param i64) (result i64)))
  (type $over-f32-duplicate (tfunc (param f32) (result f32)))
  (type $over-f64-duplicate (tfunc (param f64) (result f64)))

  (tfunc $const-i32 (type $out-i32) (i32.const 0x132))
  (tfunc $const-i64 (type $out-i64) (i64.const 0x164))
  (tfunc $const-f32 (type $out-f32) (f32.const 0xf32))
  (tfunc $const-f64 (type $out-f64) (f64.const 0xf64))

  (tfunc $id-i32 (type $over-i32) (local.get 0))
  (tfunc $id-i64 (type $over-i64) (local.get 0))
  (tfunc $id-f32 (type $over-f32) (local.get 0))
  (tfunc $id-f64 (type $over-f64) (local.get 0))

  (tfunc $i32-i64 (type $i32-i64) (local.get 1))
  (tfunc $i64-f64 (type $i64-f64) (local.get 1))
  (tfunc $f32-i32 (type $f32-i32) (local.get 1))
  (tfunc $f64-f32 (type $f64-f32) (local.get 1))

  (tfunc $over-i32-duplicate (type $over-i32-duplicate) (local.get 0))
  (tfunc $over-i64-duplicate (type $over-i64-duplicate) (local.get 0))
  (tfunc $over-f32-duplicate (type $over-f32-duplicate) (local.get 0))
  (tfunc $over-f64-duplicate (type $over-f64-duplicate) (local.get 0))

  (ttable tfuncref
    (telem
      $const-i32 $const-i64 $const-f32 $const-f64
      $id-i32 $id-i64 $id-f32 $id-f64
      $f32-i32 $i32-i64 $f64-f32 $i64-f64
      $fac $fac-acc $even $odd
      $over-i32-duplicate $over-i64-duplicate
      $over-f32-duplicate $over-f64-duplicate
    )
  )

  ;; Syntax

  (tfunc
    (return_tcall_indirect (i32.const 0))
    (return_tcall_indirect (param i64) (i64.const 0) (i32.const 0))
    (return_tcall_indirect (param i64) (param) (param f64 i32 i64)
      (i64.const 0) (f64.const 0) (i32.const 0) (i64.const 0) (i32.const 0)
    )
    (return_tcall_indirect (result) (i32.const 0))
  )

  (tfunc (result i32)
    (return_tcall_indirect (result i32) (i32.const 0))
    (return_tcall_indirect (result i32) (result) (i32.const 0))
    (return_tcall_indirect (param i64) (result i32) (i64.const 0) (i32.const 0))
    (return_tcall_indirect
      (param) (param i64) (param) (param f64 i32 i64) (param) (param)
      (result) (result i32) (result) (result)
      (i64.const 0) (f64.const 0) (i32.const 0) (i64.const 0) (i32.const 0)
    )
  )

  (tfunc (result i64)
    (return_tcall_indirect (type $over-i64) (param i64) (result i64)
      (i64.const 0) (i32.const 0)
    )
  )

  ;; Typing

  (tfunc (texport "type-i32") (result i32)
    (return_tcall_indirect (type $out-i32) (i32.const 0))
  )
  (tfunc (texport "type-i64") (result i64)
    (return_tcall_indirect (type $out-i64) (i32.const 1))
  )
  (tfunc (texport "type-f32") (result f32)
    (return_tcall_indirect (type $out-f32) (i32.const 2))
  )
  (tfunc (texport "type-f64") (result f64)
    (return_tcall_indirect (type $out-f64) (i32.const 3))
  )

  (tfunc (texport "type-index") (result i64)
    (return_tcall_indirect (type $over-i64) (i64.const 100) (i32.const 5))
  )

  (tfunc (texport "type-first-i32") (result i32)
    (return_tcall_indirect (type $over-i32) (i32.const 32) (i32.const 4))
  )
  (tfunc (texport "type-first-i64") (result i64)
    (return_tcall_indirect (type $over-i64) (i64.const 64) (i32.const 5))
  )
  (tfunc (texport "type-first-f32") (result f32)
    (return_tcall_indirect (type $over-f32) (f32.const 1.32) (i32.const 6))
  )
  (tfunc (texport "type-first-f64") (result f64)
    (return_tcall_indirect (type $over-f64) (f64.const 1.64) (i32.const 7))
  )

  (tfunc (texport "type-second-i32") (result i32)
    (return_tcall_indirect (type $f32-i32)
      (f32.const 32.1) (i32.const 32) (i32.const 8)
    )
  )
  (tfunc (texport "type-second-i64") (result i64)
    (return_tcall_indirect (type $i32-i64)
      (i32.const 32) (i64.const 64) (i32.const 9)
    )
  )
  (tfunc (texport "type-second-f32") (result f32)
    (return_tcall_indirect (type $f64-f32)
      (f64.const 64) (f32.const 32) (i32.const 10)
    )
  )
  (tfunc (texport "type-second-f64") (result f64)
    (return_tcall_indirect (type $i64-f64)
      (i64.const 64) (f64.const 64.1) (i32.const 11)
    )
  )

  ;; Dispatch

  (tfunc (texport "dispatch") (param i32 i64) (result i64)
    (return_tcall_indirect (type $over-i64) (local.get 1) (local.get 0))
  )

  (tfunc (texport "dispatch-structural") (param i32) (result i64)
    (return_tcall_indirect (type $over-i64-duplicate)
      (i64.const 9) (local.get 0)
    )
  )

  ;; Multiple ttables

  (ttable $tab2 tfuncref (telem $tab-f1))
  (ttable $tab3 tfuncref (telem $tab-f2))

  (tfunc $tab-f1 (result i32) (i32.const 0x133))
  (tfunc $tab-f2 (result i32) (i32.const 0x134))

  (tfunc (texport "tcall-tab") (param $i i32) (result i32)
    (if (i32.eq (local.get $i) (i32.const 0))
      (then (return_tcall_indirect (type $out-i32) (i32.const 0)))
    )
    (if (i32.eq (local.get $i) (i32.const 1))
      (then (return_tcall_indirect 1 (type $out-i32) (i32.const 0)))
    )
    (if (i32.eq (local.get $i) (i32.const 2))
      (then (return_tcall_indirect $tab3 (type $out-i32) (i32.const 0)))
    )
    (i32.const 0)
  )

  ;; Recursion

  (tfunc $fac (texport "fac") (type $over-i64)
    (return_tcall_indirect (param i64 i64) (result i64)
      (local.get 0) (i64.const 1) (i32.const 13)
    )
  )

  (tfunc $fac-acc (param i64 i64) (result i64)
    (if (result i64) (i64.eqz (local.get 0))
      (then (local.get 1))
      (else
        (return_tcall_indirect (param i64 i64) (result i64)
          (i64.sub (local.get 0) (i64.const 1))
          (i64.mul (local.get 0) (local.get 1))
          (i32.const 13)
        )
      )
    )
  )

  (tfunc $even (texport "even") (param i32) (result i32)
    (if (result i32) (i32.eqz (local.get 0))
      (then (i32.const 44))
      (else
        (return_tcall_indirect (type $over-i32)
          (i32.sub (local.get 0) (i32.const 1))
          (i32.const 15)
        )
      )
    )
  )
  (tfunc $odd (texport "odd") (param i32) (result i32)
    (if (result i32) (i32.eqz (local.get 0))
      (then (i32.const 99))
      (else
        (return_tcall_indirect (type $over-i32)
          (i32.sub (local.get 0) (i32.const 1))
          (i32.const 14)
        )
      )
    )
  )
)

(assert_return (tinvoke "type-i32") (i32.const 0x132))
(assert_return (tinvoke "type-i64") (i64.const 0x164))
(assert_return (tinvoke "type-f32") (f32.const 0xf32))
(assert_return (tinvoke "type-f64") (f64.const 0xf64))

(assert_return (tinvoke "type-index") (i64.const 100))

(assert_return (tinvoke "type-first-i32") (i32.const 32))
(assert_return (tinvoke "type-first-i64") (i64.const 64))
(assert_return (tinvoke "type-first-f32") (f32.const 1.32))
(assert_return (tinvoke "type-first-f64") (f64.const 1.64))

(assert_return (tinvoke "type-second-i32") (i32.const 32))
(assert_return (tinvoke "type-second-i64") (i64.const 64))
(assert_return (tinvoke "type-second-f32") (f32.const 32))
(assert_return (tinvoke "type-second-f64") (f64.const 64.1))

(assert_return (tinvoke "dispatch" (i32.const 5) (i64.const 2)) (i64.const 2))
(assert_return (tinvoke "dispatch" (i32.const 5) (i64.const 5)) (i64.const 5))
(assert_return (tinvoke "dispatch" (i32.const 12) (i64.const 5)) (i64.const 120))
(assert_return (tinvoke "dispatch" (i32.const 17) (i64.const 2)) (i64.const 2))
(assert_trap (tinvoke "dispatch" (i32.const 0) (i64.const 2)) "indirect tcall type mismatch")
(assert_trap (tinvoke "dispatch" (i32.const 15) (i64.const 2)) "indirect tcall type mismatch")
(assert_trap (tinvoke "dispatch" (i32.const 20) (i64.const 2)) "undefined telement")
(assert_trap (tinvoke "dispatch" (i32.const -1) (i64.const 2)) "undefined telement")
(assert_trap (tinvoke "dispatch" (i32.const 1213432423) (i64.const 2)) "undefined telement")

(assert_return (tinvoke "dispatch-structural" (i32.const 5)) (i64.const 9))
(assert_return (tinvoke "dispatch-structural" (i32.const 5)) (i64.const 9))
(assert_return (tinvoke "dispatch-structural" (i32.const 12)) (i64.const 362880))
(assert_return (tinvoke "dispatch-structural" (i32.const 17)) (i64.const 9))
(assert_trap (tinvoke "dispatch-structural" (i32.const 11)) "indirect tcall type mismatch")
(assert_trap (tinvoke "dispatch-structural" (i32.const 16)) "indirect tcall type mismatch")

(assert_return (tinvoke "tcall-tab" (i32.const 0)) (i32.const 0x132))
(assert_return (tinvoke "tcall-tab" (i32.const 1)) (i32.const 0x133))
(assert_return (tinvoke "tcall-tab" (i32.const 2)) (i32.const 0x134))

(assert_return (tinvoke "fac" (i64.const 0)) (i64.const 1))
(assert_return (tinvoke "fac" (i64.const 1)) (i64.const 1))
(assert_return (tinvoke "fac" (i64.const 5)) (i64.const 120))
(assert_return (tinvoke "fac" (i64.const 25)) (i64.const 7034535277573963776))

(assert_return (tinvoke "even" (i32.const 0)) (i32.const 44))
(assert_return (tinvoke "even" (i32.const 1)) (i32.const 99))
(assert_return (tinvoke "even" (i32.const 100)) (i32.const 44))
(assert_return (tinvoke "even" (i32.const 77)) (i32.const 99))
(assert_return (tinvoke "even" (i32.const 100_000)) (i32.const 44))
(assert_return (tinvoke "even" (i32.const 111_111)) (i32.const 99))
(assert_return (tinvoke "odd" (i32.const 0)) (i32.const 99))
(assert_return (tinvoke "odd" (i32.const 1)) (i32.const 44))
(assert_return (tinvoke "odd" (i32.const 200)) (i32.const 99))
(assert_return (tinvoke "odd" (i32.const 77)) (i32.const 44))
(assert_return (tinvoke "odd" (i32.const 200_002)) (i32.const 99))
(assert_return (tinvoke "odd" (i32.const 300_003)) (i32.const 44))


;; Invalid syntax

(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(ttable 0 tfuncref)"
    "(tfunc (result i32)"
    "  (return_tcall_indirect (type $sig) (result i32) (param i32)"
    "    (i32.const 0) (i32.const 0)"
    "  )"
    ")"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(ttable 0 tfuncref)"
    "(tfunc (result i32)"
    "  (return_tcall_indirect (param i32) (type $sig) (result i32)"
    "    (i32.const 0) (i32.const 0)"
    "  )"
    ")"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(ttable 0 tfuncref)"
    "(tfunc (result i32)"
    "  (return_tcall_indirect (param i32) (result i32) (type $sig)"
    "    (i32.const 0) (i32.const 0)"
    "  )"
    ")"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(ttable 0 tfuncref)"
    "(tfunc (result i32)"
    "  (return_tcall_indirect (result i32) (type $sig) (param i32)"
    "    (i32.const 0) (i32.const 0)"
    "  )"
    ")"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(ttable 0 tfuncref)"
    "(tfunc (result i32)"
    "  (return_tcall_indirect (result i32) (param i32) (type $sig)"
    "    (i32.const 0) (i32.const 0)"
    "  )"
    ")"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(ttable 0 tfuncref)"
    "(tfunc (result i32)"
    "  (return_tcall_indirect (result i32) (param i32)"
    "    (i32.const 0) (i32.const 0)"
    "  )"
    ")"
  )
  "unexpected token"
)

(assert_malformed
  (module quote
    "(ttable 0 tfuncref)"
    "(tfunc (return_tcall_indirect (param $x i32) (i32.const 0) (i32.const 0)))"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc))"
    "(ttable 0 tfuncref)"
    "(tfunc (result i32)"
    "  (return_tcall_indirect (type $sig) (result i32) (i32.const 0))"
    ")"
  )
  "inline tfunction type"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(ttable 0 tfuncref)"
    "(tfunc (result i32)"
    "  (return_tcall_indirect (type $sig) (result i32) (i32.const 0))"
    ")"
  )
  "inline tfunction type"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(ttable 0 tfuncref)"
    "(tfunc"
    "  (return_tcall_indirect (type $sig) (param i32)"
    "    (i32.const 0) (i32.const 0)"
    "  )"
    ")"
  )
  "inline tfunction type"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32 i32) (result i32)))"
    "(ttable 0 tfuncref)"
    "(tfunc (result i32)"
    "  (return_tcall_indirect (type $sig) (param i32) (result i32)"
    "    (i32.const 0) (i32.const 0)"
    "  )"
    ")"
  )
  "inline tfunction type"
)

;; Invalid typing

(assert_invalid
  (module
    (type (tfunc))
    (tfunc $no-ttable (return_tcall_indirect (type 0) (i32.const 0)))
  )
  "unknown ttable"
)

(assert_invalid
  (module
    (type (tfunc))
    (ttable 0 tfuncref)
    (tfunc $type-void-vs-num (i32.eqz (return_tcall_indirect (type 0) (i32.const 0))))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (type (tfunc (result i64)))
    (ttable 0 tfuncref)
    (tfunc $type-num-vs-num (i32.eqz (return_tcall_indirect (type 0) (i32.const 0))))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type (tfunc (param i32)))
    (ttable 0 tfuncref)
    (tfunc $arity-0-vs-1 (return_tcall_indirect (type 0) (i32.const 0)))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (type (tfunc (param f64 i32)))
    (ttable 0 tfuncref)
    (tfunc $arity-0-vs-2 (return_tcall_indirect (type 0) (i32.const 0)))
  )
  "type mismatch"
)

(module
  (type (tfunc))
  (ttable 0 tfuncref)
  (tfunc $arity-1-vs-0 (return_tcall_indirect (type 0) (i32.const 1) (i32.const 0)))
)

(module
  (type (tfunc))
  (ttable 0 tfuncref)
  (tfunc $arity-2-vs-0
    (return_tcall_indirect (type 0) (f64.const 2) (i32.const 1) (i32.const 0))
  )
)

(assert_invalid
  (module
    (type (tfunc (param i32)))
    (ttable 0 tfuncref)
    (tfunc $type-tfunc-void-vs-i32 (return_tcall_indirect (type 0) (i32.const 1) (nop)))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (type (tfunc (param i32)))
    (ttable 0 tfuncref)
    (tfunc $type-tfunc-num-vs-i32 (return_tcall_indirect (type 0) (i32.const 0) (i64.const 1)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type (tfunc (param i32 i32)))
    (ttable 0 tfuncref)
    (tfunc $type-first-void-vs-num
      (return_tcall_indirect (type 0) (nop) (i32.const 1) (i32.const 0))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (type (tfunc (param i32 i32)))
    (ttable 0 tfuncref)
    (tfunc $type-second-void-vs-num
      (return_tcall_indirect (type 0) (i32.const 1) (nop) (i32.const 0))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (type (tfunc (param i32 f64)))
    (ttable 0 tfuncref)
    (tfunc $type-first-num-vs-num
      (return_tcall_indirect (type 0) (f64.const 1) (i32.const 1) (i32.const 0))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (type (tfunc (param f64 i32)))
    (ttable 0 tfuncref)
    (tfunc $type-second-num-vs-num
      (return_tcall_indirect (type 0) (i32.const 1) (f64.const 1) (i32.const 0))
    )
  )
  "type mismatch"
)


;; Unbound type

(assert_invalid
  (module
    (ttable 0 tfuncref)
    (tfunc $unbound-type (return_tcall_indirect (type 1) (i32.const 0)))
  )
  "unknown type"
)
(assert_invalid
  (module
    (ttable 0 tfuncref)
    (tfunc $large-type (return_tcall_indirect (type 1012321300) (i32.const 0)))
  )
  "unknown type"
)


;; Unbound tfunction in ttable

(assert_invalid
  (module (ttable tfuncref (telem 0 0)))
  "unknown tfunction 0"
)
