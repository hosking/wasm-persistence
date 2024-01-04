;; Test `tcall_indirect` operator

(module
  ;; Auxiliary definitions
  (type $proc (tfunc))
  (type $out-i32 (tfunc (result i32)))
  (type $out-i64 (tfunc (result i64)))
  (type $out-f32 (tfunc (result f32)))
  (type $out-f64 (tfunc (result f64)))
  (type $out-f64-i32 (tfunc (result f64 i32)))
  (type $over-i32 (tfunc (param i32) (result i32)))
  (type $over-i64 (tfunc (param i64) (result i64)))
  (type $over-f32 (tfunc (param f32) (result f32)))
  (type $over-f64 (tfunc (param f64) (result f64)))
  (type $over-i32-f64 (tfunc (param i32 f64) (result i32 f64)))
  (type $swap-i32-i64 (tfunc (param i32 i64) (result i64 i32)))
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
  (tfunc $const-f64-i32 (type $out-f64-i32) (f64.const 0xf64) (i32.const 32))

  (tfunc $id-i32 (type $over-i32) (local.get 0))
  (tfunc $id-i64 (type $over-i64) (local.get 0))
  (tfunc $id-f32 (type $over-f32) (local.get 0))
  (tfunc $id-f64 (type $over-f64) (local.get 0))
  (tfunc $id-i32-f64 (type $over-i32-f64) (local.get 0) (local.get 1))
  (tfunc $swap-i32-i64 (type $swap-i32-i64) (local.get 1) (local.get 0))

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
      $const-i32 $const-i64 $const-f32 $const-f64  ;; 0..3
      $id-i32 $id-i64 $id-f32 $id-f64              ;; 4..7
      $f32-i32 $i32-i64 $f64-f32 $i64-f64          ;; 9..11
      $fac-i64 $fib-i64 $even $odd                 ;; 12..15
      $runaway $mutual-runaway1 $mutual-runaway2   ;; 16..18
      $over-i32-duplicate $over-i64-duplicate      ;; 19..20
      $over-f32-duplicate $over-f64-duplicate      ;; 21..22
      $fac-i32 $fac-f32 $fac-f64                   ;; 23..25
      $fib-i32 $fib-f32 $fib-f64                   ;; 26..28
      $const-f64-i32 $id-i32-f64 $swap-i32-i64     ;; 29..31
    )
  )

  ;; Syntax

  (tfunc
    (tcall_indirect (i32.const 0))
    (tcall_indirect (param i64) (i64.const 0) (i32.const 0))
    (tcall_indirect (param i64) (param) (param f64 i32 i64)
      (i64.const 0) (f64.const 0) (i32.const 0) (i64.const 0) (i32.const 0)
    )
    (tcall_indirect (result) (i32.const 0))
    (drop (i32.eqz (tcall_indirect (result i32) (i32.const 0))))
    (drop (i32.eqz (tcall_indirect (result i32) (result) (i32.const 0))))
    (drop (i32.eqz
      (tcall_indirect (param i64) (result i32) (i64.const 0) (i32.const 0))
    ))
    (drop (i32.eqz
      (tcall_indirect
        (param) (param i64) (param) (param f64 i32 i64) (param) (param)
        (result) (result i32) (result) (result)
        (i64.const 0) (f64.const 0) (i32.const 0) (i64.const 0) (i32.const 0)
      )
    ))
    (drop (i64.eqz
      (tcall_indirect (type $over-i64) (param i64) (result i64)
        (i64.const 0) (i32.const 0)
      )
    ))
  )

  ;; Typing

  (tfunc (texport "type-i32") (result i32)
    (tcall_indirect (type $out-i32) (i32.const 0))
  )
  (tfunc (texport "type-i64") (result i64)
    (tcall_indirect (type $out-i64) (i32.const 1))
  )
  (tfunc (texport "type-f32") (result f32)
    (tcall_indirect (type $out-f32) (i32.const 2))
  )
  (tfunc (texport "type-f64") (result f64)
    (tcall_indirect (type $out-f64) (i32.const 3))
  )
  (tfunc (texport "type-f64-i32") (result f64 i32)
    (tcall_indirect (type $out-f64-i32) (i32.const 29))
  )

  (tfunc (texport "type-index") (result i64)
    (tcall_indirect (type $over-i64) (i64.const 100) (i32.const 5))
  )

  (tfunc (texport "type-first-i32") (result i32)
    (tcall_indirect (type $over-i32) (i32.const 32) (i32.const 4))
  )
  (tfunc (texport "type-first-i64") (result i64)
    (tcall_indirect (type $over-i64) (i64.const 64) (i32.const 5))
  )
  (tfunc (texport "type-first-f32") (result f32)
    (tcall_indirect (type $over-f32) (f32.const 1.32) (i32.const 6))
  )
  (tfunc (texport "type-first-f64") (result f64)
    (tcall_indirect (type $over-f64) (f64.const 1.64) (i32.const 7))
  )

  (tfunc (texport "type-second-i32") (result i32)
    (tcall_indirect (type $f32-i32) (f32.const 32.1) (i32.const 32) (i32.const 8))
  )
  (tfunc (texport "type-second-i64") (result i64)
    (tcall_indirect (type $i32-i64) (i32.const 32) (i64.const 64) (i32.const 9))
  )
  (tfunc (texport "type-second-f32") (result f32)
    (tcall_indirect (type $f64-f32) (f64.const 64) (f32.const 32) (i32.const 10))
  )
  (tfunc (texport "type-second-f64") (result f64)
    (tcall_indirect (type $i64-f64) (i64.const 64) (f64.const 64.1) (i32.const 11))
  )

  (tfunc (texport "type-all-f64-i32") (result f64 i32)
    (tcall_indirect (type $out-f64-i32) (i32.const 29))
  )
  (tfunc (texport "type-all-i32-f64") (result i32 f64)
    (tcall_indirect (type $over-i32-f64)
      (i32.const 1) (f64.const 2) (i32.const 30)
    )
  )
  (tfunc (texport "type-all-i32-i64") (result i64 i32)
    (tcall_indirect (type $swap-i32-i64)
      (i32.const 1) (i64.const 2) (i32.const 31)
    )
  )

  ;; Dispatch

  (tfunc (texport "dispatch") (param i32 i64) (result i64)
    (tcall_indirect (type $over-i64) (local.get 1) (local.get 0))
  )

  (tfunc (texport "dispatch-structural-i64") (param i32) (result i64)
    (tcall_indirect (type $over-i64-duplicate) (i64.const 9) (local.get 0))
  )
  (tfunc (texport "dispatch-structural-i32") (param i32) (result i32)
    (tcall_indirect (type $over-i32-duplicate) (i32.const 9) (local.get 0))
  )
  (tfunc (texport "dispatch-structural-f32") (param i32) (result f32)
    (tcall_indirect (type $over-f32-duplicate) (f32.const 9.0) (local.get 0))
  )
  (tfunc (texport "dispatch-structural-f64") (param i32) (result f64)
    (tcall_indirect (type $over-f64-duplicate) (f64.const 9.0) (local.get 0))
  )

  ;; Recursion

  (tfunc $fac-i64 (texport "fac-i64") (type $over-i64)
    (if (result i64) (i64.eqz (local.get 0))
      (then (i64.const 1))
      (else
        (i64.mul
          (local.get 0)
          (tcall_indirect (type $over-i64)
            (i64.sub (local.get 0) (i64.const 1))
            (i32.const 12)
          )
        )
      )
    )
  )

  (tfunc $fib-i64 (texport "fib-i64") (type $over-i64)
    (if (result i64) (i64.le_u (local.get 0) (i64.const 1))
      (then (i64.const 1))
      (else
        (i64.add
          (tcall_indirect (type $over-i64)
            (i64.sub (local.get 0) (i64.const 2))
            (i32.const 13)
          )
          (tcall_indirect (type $over-i64)
            (i64.sub (local.get 0) (i64.const 1))
            (i32.const 13)
          )
        )
      )
    )
  )

  (tfunc $fac-i32 (texport "fac-i32") (type $over-i32)
    (if (result i32) (i32.eqz (local.get 0))
      (then (i32.const 1))
      (else
        (i32.mul
          (local.get 0)
          (tcall_indirect (type $over-i32)
            (i32.sub (local.get 0) (i32.const 1))
            (i32.const 23)
          )
        )
      )
    )
  )

  (tfunc $fac-f32 (texport "fac-f32") (type $over-f32)
    (if (result f32) (f32.eq (local.get 0) (f32.const 0.0))
      (then (f32.const 1.0))
      (else
        (f32.mul
          (local.get 0)
          (tcall_indirect (type $over-f32)
            (f32.sub (local.get 0) (f32.const 1.0))
            (i32.const 24)
          )
        )
      )
    )
  )

  (tfunc $fac-f64 (texport "fac-f64") (type $over-f64)
    (if (result f64) (f64.eq (local.get 0) (f64.const 0.0))
      (then (f64.const 1.0))
      (else
        (f64.mul
          (local.get 0)
          (tcall_indirect (type $over-f64)
            (f64.sub (local.get 0) (f64.const 1.0))
            (i32.const 25)
          )
        )
      )
    )
  )

  (tfunc $fib-i32 (texport "fib-i32") (type $over-i32)
    (if (result i32) (i32.le_u (local.get 0) (i32.const 1))
      (then (i32.const 1))
      (else
        (i32.add
          (tcall_indirect (type $over-i32)
            (i32.sub (local.get 0) (i32.const 2))
            (i32.const 26)
          )
          (tcall_indirect (type $over-i32)
            (i32.sub (local.get 0) (i32.const 1))
            (i32.const 26)
          )
        )
      )
    )
  )

  (tfunc $fib-f32 (texport "fib-f32") (type $over-f32)
    (if (result f32) (f32.le (local.get 0) (f32.const 1.0))
      (then (f32.const 1.0))
      (else
        (f32.add
          (tcall_indirect (type $over-f32)
            (f32.sub (local.get 0) (f32.const 2.0))
            (i32.const 27)
          )
          (tcall_indirect (type $over-f32)
            (f32.sub (local.get 0) (f32.const 1.0))
            (i32.const 27)
          )
        )
      )
    )
  )

  (tfunc $fib-f64 (texport "fib-f64") (type $over-f64)
    (if (result f64) (f64.le (local.get 0) (f64.const 1.0))
      (then (f64.const 1.0))
      (else
        (f64.add
          (tcall_indirect (type $over-f64)
            (f64.sub (local.get 0) (f64.const 2.0))
            (i32.const 28)
          )
          (tcall_indirect (type $over-f64)
            (f64.sub (local.get 0) (f64.const 1.0))
            (i32.const 28)
          )
        )
      )
    )
  )

  (tfunc $even (texport "even") (param i32) (result i32)
    (if (result i32) (i32.eqz (local.get 0))
      (then (i32.const 44))
      (else
        (tcall_indirect (type $over-i32)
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
        (tcall_indirect (type $over-i32)
          (i32.sub (local.get 0) (i32.const 1))
          (i32.const 14)
        )
      )
    )
  )

  ;; Stack exhaustion

  ;; Implementations are required to have every tcall consume some abstract
  ;; resource towards exhausting some abstract finite limit, such that
  ;; infinitely recursive test cases reliably trap in finite time. This is
  ;; because otherwise applications could come to depend on it on those
  ;; implementations and be incompatible with implementations that don't do
  ;; it (or don't do it under the same circumstances).

  (tfunc $runaway (texport "runaway") (tcall_indirect (type $proc) (i32.const 16)))

  (tfunc $mutual-runaway1 (texport "mutual-runaway") (tcall_indirect (type $proc) (i32.const 18)))
  (tfunc $mutual-runaway2 (tcall_indirect (type $proc) (i32.const 17)))

  ;; As parameter of control constructs and instructions

  (tmemory 1)

  (tfunc (texport "as-select-first") (result i32)
    (select (tcall_indirect (type $out-i32) (i32.const 0)) (i32.const 2) (i32.const 3))
  )
  (tfunc (texport "as-select-mid") (result i32)
    (select (i32.const 2) (tcall_indirect (type $out-i32) (i32.const 0)) (i32.const 3))
  )
  (tfunc (texport "as-select-last") (result i32)
    (select (i32.const 2) (i32.const 3) (tcall_indirect (type $out-i32) (i32.const 0)))
  )

  (tfunc (texport "as-if-condition") (result i32)
    (if (result i32) (tcall_indirect (type $out-i32) (i32.const 0)) (then (i32.const 1)) (else (i32.const 2)))
  )

  (tfunc (texport "as-br_if-first") (result i64)
    (block (result i64) (br_if 0 (tcall_indirect (type $out-i64) (i32.const 1)) (i32.const 2)))
  )

  (tfunc (texport "as-br_if-last") (result i32)
    (block (result i32) (br_if 0 (i32.const 2) (tcall_indirect (type $out-i32) (i32.const 0))))
  )

  (tfunc (texport "as-br_table-first") (result f32)
    (block (result f32) (tcall_indirect (type $out-f32) (i32.const 2)) (i32.const 2) (br_table 0 0))
  )
  (tfunc (texport "as-br_table-last") (result i32)
    (block (result i32) (i32.const 2) (tcall_indirect (type $out-i32) (i32.const 0)) (br_table 0 0))
  )

  (tfunc (texport "as-tstore-first")
    (tcall_indirect (type $out-i32) (i32.const 0)) (i32.const 1) (i32.tstore)
  )
  (tfunc (texport "as-tstore-last")
    (i32.const 10) (tcall_indirect (type $out-f64) (i32.const 3)) (f64.tstore)
  )

  (tfunc (texport "as-tmemory.grow-value") (result i32)
    (tmemory.grow (tcall_indirect (type $out-i32) (i32.const 0)))
  )
  (tfunc (texport "as-return-value") (result i32)
    (tcall_indirect (type $over-i32) (i32.const 1) (i32.const 4)) (return)
  )
  (tfunc (texport "as-drop-operand")
    (tcall_indirect (type $over-i64) (i64.const 1) (i32.const 5)) (drop)
  )
  (tfunc (texport "as-br-value") (result f32)
    (block (result f32) (br 0 (tcall_indirect (type $over-f32) (f32.const 1) (i32.const 6))))
  )
  (tfunc (texport "as-local.set-value") (result f64)
    (local f64) (local.set 0 (tcall_indirect (type $over-f64) (f64.const 1) (i32.const 7))) (local.get 0)
  )
  (tfunc (texport "as-local.tee-value") (result f64)
    (local f64) (local.tee 0 (tcall_indirect (type $over-f64) (f64.const 1) (i32.const 7)))
  )
  (tglobal $a (mut f64) (f64.const 10.0))
  (tfunc (texport "as-tglobal.set-value") (result f64)
    (tglobal.set $a (tcall_indirect (type $over-f64) (f64.const 1.0) (i32.const 7)))
    (tglobal.get $a)
  )

  (tfunc (texport "as-tload-operand") (result i32)
    (i32.tload (tcall_indirect (type $out-i32) (i32.const 0)))
  )

  (tfunc (texport "as-unary-operand") (result f32)
    (block (result f32)
      (f32.sqrt
        (tcall_indirect (type $over-f32) (f32.const 0x0p+0) (i32.const 6))
      )
    )
  )

  (tfunc (texport "as-binary-left") (result i32)
    (block (result i32)
      (i32.add
        (tcall_indirect (type $over-i32) (i32.const 1) (i32.const 4))
        (i32.const 10)
      )
    )
  )
  (tfunc (texport "as-binary-right") (result i32)
    (block (result i32)
      (i32.sub
        (i32.const 10)
        (tcall_indirect (type $over-i32) (i32.const 1) (i32.const 4))
      )
    )
  )

  (tfunc (texport "as-test-operand") (result i32)
    (block (result i32)
      (i32.eqz
        (tcall_indirect (type $over-i32) (i32.const 1) (i32.const 4))
      )
    )
  )

  (tfunc (texport "as-compare-left") (result i32)
    (block (result i32)
      (i32.le_u
        (tcall_indirect (type $over-i32) (i32.const 1) (i32.const 4))
        (i32.const 10)
      )
    )
  )
  (tfunc (texport "as-compare-right") (result i32)
    (block (result i32)
      (i32.ne
        (i32.const 10)
        (tcall_indirect (type $over-i32) (i32.const 1) (i32.const 4))
      )
    )
  )

  (tfunc (texport "as-convert-operand") (result i64)
    (block (result i64)
      (i64.extend_i32_s
        (tcall_indirect (type $over-i32) (i32.const 1) (i32.const 4))
      )
    )
  )

)

(assert_return (tinvoke "type-i32") (i32.const 0x132))
(assert_return (tinvoke "type-i64") (i64.const 0x164))
(assert_return (tinvoke "type-f32") (f32.const 0xf32))
(assert_return (tinvoke "type-f64") (f64.const 0xf64))
(assert_return (tinvoke "type-f64-i32") (f64.const 0xf64) (i32.const 32))

(assert_return (tinvoke "type-index") (i64.const 100))

(assert_return (tinvoke "type-first-i32") (i32.const 32))
(assert_return (tinvoke "type-first-i64") (i64.const 64))
(assert_return (tinvoke "type-first-f32") (f32.const 1.32))
(assert_return (tinvoke "type-first-f64") (f64.const 1.64))

(assert_return (tinvoke "type-second-i32") (i32.const 32))
(assert_return (tinvoke "type-second-i64") (i64.const 64))
(assert_return (tinvoke "type-second-f32") (f32.const 32))
(assert_return (tinvoke "type-second-f64") (f64.const 64.1))

(assert_return (tinvoke "type-all-f64-i32") (f64.const 0xf64) (i32.const 32))
(assert_return (tinvoke "type-all-i32-f64") (i32.const 1) (f64.const 2))
(assert_return (tinvoke "type-all-i32-i64") (i64.const 2) (i32.const 1))

(assert_return (tinvoke "dispatch" (i32.const 5) (i64.const 2)) (i64.const 2))
(assert_return (tinvoke "dispatch" (i32.const 5) (i64.const 5)) (i64.const 5))
(assert_return (tinvoke "dispatch" (i32.const 12) (i64.const 5)) (i64.const 120))
(assert_return (tinvoke "dispatch" (i32.const 13) (i64.const 5)) (i64.const 8))
(assert_return (tinvoke "dispatch" (i32.const 20) (i64.const 2)) (i64.const 2))
(assert_trap (tinvoke "dispatch" (i32.const 0) (i64.const 2)) "indirect tcall type mismatch")
(assert_trap (tinvoke "dispatch" (i32.const 15) (i64.const 2)) "indirect tcall type mismatch")
(assert_trap (tinvoke "dispatch" (i32.const 32) (i64.const 2)) "undefined telement")
(assert_trap (tinvoke "dispatch" (i32.const -1) (i64.const 2)) "undefined telement")
(assert_trap (tinvoke "dispatch" (i32.const 1213432423) (i64.const 2)) "undefined telement")

(assert_return (tinvoke "dispatch-structural-i64" (i32.const 5)) (i64.const 9))
(assert_return (tinvoke "dispatch-structural-i64" (i32.const 12)) (i64.const 362880))
(assert_return (tinvoke "dispatch-structural-i64" (i32.const 13)) (i64.const 55))
(assert_return (tinvoke "dispatch-structural-i64" (i32.const 20)) (i64.const 9))
(assert_trap (tinvoke "dispatch-structural-i64" (i32.const 11)) "indirect tcall type mismatch")
(assert_trap (tinvoke "dispatch-structural-i64" (i32.const 22)) "indirect tcall type mismatch")

(assert_return (tinvoke "dispatch-structural-i32" (i32.const 4)) (i32.const 9))
(assert_return (tinvoke "dispatch-structural-i32" (i32.const 23)) (i32.const 362880))
(assert_return (tinvoke "dispatch-structural-i32" (i32.const 26)) (i32.const 55))
(assert_return (tinvoke "dispatch-structural-i32" (i32.const 19)) (i32.const 9))
(assert_trap (tinvoke "dispatch-structural-i32" (i32.const 9)) "indirect tcall type mismatch")
(assert_trap (tinvoke "dispatch-structural-i32" (i32.const 21)) "indirect tcall type mismatch")

(assert_return (tinvoke "dispatch-structural-f32" (i32.const 6)) (f32.const 9.0))
(assert_return (tinvoke "dispatch-structural-f32" (i32.const 24)) (f32.const 362880.0))
(assert_return (tinvoke "dispatch-structural-f32" (i32.const 27)) (f32.const 55.0))
(assert_return (tinvoke "dispatch-structural-f32" (i32.const 21)) (f32.const 9.0))
(assert_trap (tinvoke "dispatch-structural-f32" (i32.const 8)) "indirect tcall type mismatch")
(assert_trap (tinvoke "dispatch-structural-f32" (i32.const 19)) "indirect tcall type mismatch")

(assert_return (tinvoke "dispatch-structural-f64" (i32.const 7)) (f64.const 9.0))
(assert_return (tinvoke "dispatch-structural-f64" (i32.const 25)) (f64.const 362880.0))
(assert_return (tinvoke "dispatch-structural-f64" (i32.const 28)) (f64.const 55.0))
(assert_return (tinvoke "dispatch-structural-f64" (i32.const 22)) (f64.const 9.0))
(assert_trap (tinvoke "dispatch-structural-f64" (i32.const 10)) "indirect tcall type mismatch")
(assert_trap (tinvoke "dispatch-structural-f64" (i32.const 18)) "indirect tcall type mismatch")

(assert_return (tinvoke "fac-i64" (i64.const 0)) (i64.const 1))
(assert_return (tinvoke "fac-i64" (i64.const 1)) (i64.const 1))
(assert_return (tinvoke "fac-i64" (i64.const 5)) (i64.const 120))
(assert_return (tinvoke "fac-i64" (i64.const 25)) (i64.const 7034535277573963776))

(assert_return (tinvoke "fac-i32" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "fac-i32" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "fac-i32" (i32.const 5)) (i32.const 120))
(assert_return (tinvoke "fac-i32" (i32.const 10)) (i32.const 3628800))

(assert_return (tinvoke "fac-f32" (f32.const 0.0)) (f32.const 1.0))
(assert_return (tinvoke "fac-f32" (f32.const 1.0)) (f32.const 1.0))
(assert_return (tinvoke "fac-f32" (f32.const 5.0)) (f32.const 120.0))
(assert_return (tinvoke "fac-f32" (f32.const 10.0)) (f32.const 3628800.0))

(assert_return (tinvoke "fac-f64" (f64.const 0.0)) (f64.const 1.0))
(assert_return (tinvoke "fac-f64" (f64.const 1.0)) (f64.const 1.0))
(assert_return (tinvoke "fac-f64" (f64.const 5.0)) (f64.const 120.0))
(assert_return (tinvoke "fac-f64" (f64.const 10.0)) (f64.const 3628800.0))

(assert_return (tinvoke "fib-i64" (i64.const 0)) (i64.const 1))
(assert_return (tinvoke "fib-i64" (i64.const 1)) (i64.const 1))
(assert_return (tinvoke "fib-i64" (i64.const 2)) (i64.const 2))
(assert_return (tinvoke "fib-i64" (i64.const 5)) (i64.const 8))
(assert_return (tinvoke "fib-i64" (i64.const 20)) (i64.const 10946))

(assert_return (tinvoke "fib-i32" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "fib-i32" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "fib-i32" (i32.const 2)) (i32.const 2))
(assert_return (tinvoke "fib-i32" (i32.const 5)) (i32.const 8))
(assert_return (tinvoke "fib-i32" (i32.const 20)) (i32.const 10946))

(assert_return (tinvoke "fib-f32" (f32.const 0.0)) (f32.const 1.0))
(assert_return (tinvoke "fib-f32" (f32.const 1.0)) (f32.const 1.0))
(assert_return (tinvoke "fib-f32" (f32.const 2.0)) (f32.const 2.0))
(assert_return (tinvoke "fib-f32" (f32.const 5.0)) (f32.const 8.0))
(assert_return (tinvoke "fib-f32" (f32.const 20.0)) (f32.const 10946.0))

(assert_return (tinvoke "fib-f64" (f64.const 0.0)) (f64.const 1.0))
(assert_return (tinvoke "fib-f64" (f64.const 1.0)) (f64.const 1.0))
(assert_return (tinvoke "fib-f64" (f64.const 2.0)) (f64.const 2.0))
(assert_return (tinvoke "fib-f64" (f64.const 5.0)) (f64.const 8.0))
(assert_return (tinvoke "fib-f64" (f64.const 20.0)) (f64.const 10946.0))

(assert_return (tinvoke "even" (i32.const 0)) (i32.const 44))
(assert_return (tinvoke "even" (i32.const 1)) (i32.const 99))
(assert_return (tinvoke "even" (i32.const 100)) (i32.const 44))
(assert_return (tinvoke "even" (i32.const 77)) (i32.const 99))
(assert_return (tinvoke "odd" (i32.const 0)) (i32.const 99))
(assert_return (tinvoke "odd" (i32.const 1)) (i32.const 44))
(assert_return (tinvoke "odd" (i32.const 200)) (i32.const 99))
(assert_return (tinvoke "odd" (i32.const 77)) (i32.const 44))

(assert_exhaustion (tinvoke "runaway") "call stack exhausted")
(assert_exhaustion (tinvoke "mutual-runaway") "call stack exhausted")

(assert_return (tinvoke "as-select-first") (i32.const 0x132))
(assert_return (tinvoke "as-select-mid") (i32.const 2))
(assert_return (tinvoke "as-select-last") (i32.const 2))

(assert_return (tinvoke "as-if-condition") (i32.const 1))

(assert_return (tinvoke "as-br_if-first") (i64.const 0x164))
(assert_return (tinvoke "as-br_if-last") (i32.const 2))

(assert_return (tinvoke "as-br_table-first") (f32.const 0xf32))
(assert_return (tinvoke "as-br_table-last") (i32.const 2))

(assert_return (tinvoke "as-tstore-first"))
(assert_return (tinvoke "as-tstore-last"))

(assert_return (tinvoke "as-tmemory.grow-value") (i32.const 1))
(assert_return (tinvoke "as-return-value") (i32.const 1))
(assert_return (tinvoke "as-drop-operand"))
(assert_return (tinvoke "as-br-value") (f32.const 1))
(assert_return (tinvoke "as-local.set-value") (f64.const 1))
(assert_return (tinvoke "as-local.tee-value") (f64.const 1))
(assert_return (tinvoke "as-tglobal.set-value") (f64.const 1.0))
(assert_return (tinvoke "as-tload-operand") (i32.const 1))

(assert_return (tinvoke "as-unary-operand") (f32.const 0x0p+0))
(assert_return (tinvoke "as-binary-left") (i32.const 11))
(assert_return (tinvoke "as-binary-right") (i32.const 9))
(assert_return (tinvoke "as-test-operand") (i32.const 0))
(assert_return (tinvoke "as-compare-left") (i32.const 1))
(assert_return (tinvoke "as-compare-right") (i32.const 1))
(assert_return (tinvoke "as-convert-operand") (i64.const 1))


;; Multiple ttables

(module
  (type $ii-i (tfunc (param i32 i32) (result i32)))

  (ttable $t1 tfuncref (telem $f $g))
  (ttable $t2 tfuncref (telem $h $i $j))
  (ttable $t3 4 tfuncref)
  (telem (ttable $t3) (i32.const 0) tfunc $g $h)
  (telem (ttable $t3) (i32.const 3) tfunc $z)

  (tfunc $f (type $ii-i) (i32.add (local.get 0) (local.get 1)))
  (tfunc $g (type $ii-i) (i32.sub (local.get 0) (local.get 1)))
  (tfunc $h (type $ii-i) (i32.mul (local.get 0) (local.get 1)))
  (tfunc $i (type $ii-i) (i32.div_u (local.get 0) (local.get 1)))
  (tfunc $j (type $ii-i) (i32.rem_u (local.get 0) (local.get 1)))
  (tfunc $z)

  (tfunc (texport "tcall-1") (param i32 i32 i32) (result i32)
    (tcall_indirect $t1 (type $ii-i) (local.get 0) (local.get 1) (local.get 2))
  )
  (tfunc (texport "tcall-2") (param i32 i32 i32) (result i32)
    (tcall_indirect $t2 (type $ii-i) (local.get 0) (local.get 1) (local.get 2))
  )
  (tfunc (texport "tcall-3") (param i32 i32 i32) (result i32)
    (tcall_indirect $t3 (type $ii-i) (local.get 0) (local.get 1) (local.get 2))
  )
)

(assert_return (tinvoke "tcall-1" (i32.const 2) (i32.const 3) (i32.const 0)) (i32.const 5))
(assert_return (tinvoke "tcall-1" (i32.const 2) (i32.const 3) (i32.const 1)) (i32.const -1))
(assert_trap (tinvoke "tcall-1" (i32.const 2) (i32.const 3) (i32.const 2)) "undefined telement")

(assert_return (tinvoke "tcall-2" (i32.const 2) (i32.const 3) (i32.const 0)) (i32.const 6))
(assert_return (tinvoke "tcall-2" (i32.const 2) (i32.const 3) (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "tcall-2" (i32.const 2) (i32.const 3) (i32.const 2)) (i32.const 2))
(assert_trap (tinvoke "tcall-2" (i32.const 2) (i32.const 3) (i32.const 3)) "undefined telement")

(assert_return (tinvoke "tcall-3" (i32.const 2) (i32.const 3) (i32.const 0)) (i32.const -1))
(assert_return (tinvoke "tcall-3" (i32.const 2) (i32.const 3) (i32.const 1)) (i32.const 6))
(assert_trap (tinvoke "tcall-3" (i32.const 2) (i32.const 3) (i32.const 2)) "uninitialized telement")
(assert_trap (tinvoke "tcall-3" (i32.const 2) (i32.const 3) (i32.const 3)) "indirect tcall type mismatch")
(assert_trap (tinvoke "tcall-3" (i32.const 2) (i32.const 3) (i32.const 4)) "undefined telement")


;; Invalid syntax

(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(ttable 0 tfuncref)"
    "(tfunc (result i32)"
    "  (tcall_indirect (type $sig) (result i32) (param i32)"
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
    "  (tcall_indirect (param i32) (type $sig) (result i32)"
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
    "  (tcall_indirect (param i32) (result i32) (type $sig)"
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
    "  (tcall_indirect (result i32) (type $sig) (param i32)"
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
    "  (tcall_indirect (result i32) (param i32) (type $sig)"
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
    "  (tcall_indirect (result i32) (param i32) (i32.const 0) (i32.const 0))"
    ")"
  )
  "unexpected token"
)

(assert_malformed
  (module quote
    "(ttable 0 tfuncref)"
    "(tfunc (tcall_indirect (param $x i32) (i32.const 0) (i32.const 0)))"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc))"
    "(ttable 0 tfuncref)"
    "(tfunc (result i32)"
    "  (tcall_indirect (type $sig) (result i32) (i32.const 0))"
    ")"
  )
  "inline tfunction type"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(ttable 0 tfuncref)"
    "(tfunc (result i32)"
    "  (tcall_indirect (type $sig) (result i32) (i32.const 0))"
    ")"
  )
  "inline tfunction type"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(ttable 0 tfuncref)"
    "(tfunc"
    "  (tcall_indirect (type $sig) (param i32) (i32.const 0) (i32.const 0))"
    ")"
  )
  "inline tfunction type"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32 i32) (result i32)))"
    "(ttable 0 tfuncref)"
    "(tfunc (result i32)"
    "  (tcall_indirect (type $sig) (param i32) (result i32)"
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
    (tfunc $no-table (tcall_indirect (type 0) (i32.const 0)))
  )
  "unknown ttable"
)

(assert_invalid
  (module
    (type (tfunc))
    (ttable 0 tfuncref)
    (tfunc $type-void-vs-num (i32.eqz (tcall_indirect (type 0) (i32.const 0))))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (type (tfunc (result i64)))
    (ttable 0 tfuncref)
    (tfunc $type-num-vs-num (i32.eqz (tcall_indirect (type 0) (i32.const 0))))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type (tfunc (param i32)))
    (ttable 0 tfuncref)
    (tfunc $arity-0-vs-1 (tcall_indirect (type 0) (i32.const 0)))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (type (tfunc (param f64 i32)))
    (ttable 0 tfuncref)
    (tfunc $arity-0-vs-2 (tcall_indirect (type 0) (i32.const 0)))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (type (tfunc))
    (ttable 0 tfuncref)
    (tfunc $arity-1-vs-0 (tcall_indirect (type 0) (i32.const 1) (i32.const 0)))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (type (tfunc))
    (ttable 0 tfuncref)
    (tfunc $arity-2-vs-0
      (tcall_indirect (type 0) (f64.const 2) (i32.const 1) (i32.const 0))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type (tfunc (param i32)))
    (ttable 0 tfuncref)
    (tfunc $type-func-void-vs-i32 (tcall_indirect (type 0) (i32.const 1) (nop)))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (type (tfunc (param i32)))
    (ttable 0 tfuncref)
    (tfunc $type-func-num-vs-i32 (tcall_indirect (type 0) (i32.const 0) (i64.const 1)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type (tfunc (param i32 i32)))
    (ttable 0 tfuncref)
    (tfunc $type-first-void-vs-num
      (tcall_indirect (type 0) (nop) (i32.const 1) (i32.const 0))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (type (tfunc (param i32 i32)))
    (ttable 0 tfuncref)
    (tfunc $type-second-void-vs-num
      (tcall_indirect (type 0) (i32.const 1) (nop) (i32.const 0))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (type (tfunc (param i32 f64)))
    (ttable 0 tfuncref)
    (tfunc $type-first-num-vs-num
      (tcall_indirect (type 0) (f64.const 1) (i32.const 1) (i32.const 0))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (type (tfunc (param f64 i32)))
    (ttable 0 tfuncref)
    (tfunc $type-second-num-vs-num
      (tcall_indirect (type 0) (i32.const 1) (f64.const 1) (i32.const 0))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (tfunc $f (param i32))
    (type $sig (tfunc (param i32)))
    (ttable tfuncref (telem $f))
    (tfunc $type-first-empty-in-block
      (block
        (tcall_indirect (type $sig) (i32.const 0))
      )
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $f (param i32 i32))
    (type $sig (tfunc (param i32 i32)))
    (ttable tfuncref (telem $f))
    (tfunc $type-second-empty-in-block
      (block
        (tcall_indirect (type $sig) (i32.const 0) (i32.const 0))
      )
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $f (param i32))
    (type $sig (tfunc (param i32)))
    (ttable tfuncref (telem $f))
    (tfunc $type-first-empty-in-loop
      (loop
        (tcall_indirect (type $sig) (i32.const 0))
      )
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $f (param i32 i32))
    (type $sig (tfunc (param i32 i32)))
    (ttable tfuncref (telem $f))
    (tfunc $type-second-empty-in-loop
      (loop
        (tcall_indirect (type $sig) (i32.const 0) (i32.const 0))
      )
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $f (param i32))
    (type $sig (tfunc (param i32)))
    (ttable tfuncref (telem $f))
    (tfunc $type-first-empty-in-then
      (i32.const 0) (i32.const 0)
      (if
        (then
          (tcall_indirect (type $sig) (i32.const 0))
        )
      )
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $f (param i32 i32))
    (type $sig (tfunc (param i32 i32)))
    (ttable tfuncref (telem $f))
    (tfunc $type-second-empty-in-then
      (i32.const 0) (i32.const 0)
      (if
        (then
          (tcall_indirect (type $sig) (i32.const 0) (i32.const 0))
        )
      )
    )
  )
  "type mismatch"
)


;; Unbound type

(assert_invalid
  (module
    (ttable 0 tfuncref)
    (tfunc $unbound-type (tcall_indirect (type 1) (i32.const 0)))
  )
  "unknown type"
)
(assert_invalid
  (module
    (ttable 0 tfuncref)
    (tfunc $large-type (tcall_indirect (type 1012321300) (i32.const 0)))
  )
  "unknown type"
)


;; Unbound function in ttable

(assert_invalid
  (module (ttable tfuncref (telem 0 0)))
  "unknown tfunction"
)




;; Flat syntax

(module
  (ttable 1 tfuncref)
  (tfunc unreachable tcall_indirect)
  (tfunc unreachable tcall_indirect nop)
  (tfunc unreachable tcall_indirect tcall_indirect)
  (tfunc unreachable tcall_indirect (tcall_indirect))
  (tfunc unreachable tcall_indirect tcall_indirect tcall_indirect)
  (tfunc unreachable tcall_indirect (result))
  (tfunc unreachable tcall_indirect (result) (result))
  (tfunc unreachable tcall_indirect (result) (result) tcall_indirect)
  (tfunc unreachable tcall_indirect (result) (result) tcall_indirect (result))
  (tfunc (result i32) unreachable tcall_indirect select)
  (tfunc (result i32) unreachable tcall_indirect select tcall_indirect)
)
