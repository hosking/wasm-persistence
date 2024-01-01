;; Test `tcall` operator

(module
  ;; Auxiliary definitions
  (tfunc $const-i32 (result i32) (i32.const 0x132))
  (tfunc $const-i64 (result i64) (i64.const 0x164))
  (tfunc $const-f32 (result f32) (f32.const 0xf32))
  (tfunc $const-f64 (result f64) (f64.const 0xf64))
  (tfunc $const-i32-i64 (result i32 i64) (i32.const 0x132) (i64.const 0x164))

  (tfunc $id-i32 (param i32) (result i32) (local.get 0))
  (tfunc $id-i64 (param i64) (result i64) (local.get 0))
  (tfunc $id-f32 (param f32) (result f32) (local.get 0))
  (tfunc $id-f64 (param f64) (result f64) (local.get 0))
  (tfunc $id-i32-f64 (param i32 f64) (result i32 f64)
    (local.get 0) (local.get 1)
  )

  (tfunc $swap-i32-i32 (param i32 i32) (result i32 i32)
    (local.get 1) (local.get 0)
  )
  (tfunc $swap-f32-f64 (param f32 f64) (result f64 f32)
    (local.get 1) (local.get 0)
  )
  (tfunc $swap-f64-i32 (param f64 i32) (result i32 f64)
    (local.get 1) (local.get 0)
  )

  (tfunc $f32-i32 (param f32 i32) (result i32) (local.get 1))
  (tfunc $i32-i64 (param i32 i64) (result i64) (local.get 1))
  (tfunc $f64-f32 (param f64 f32) (result f32) (local.get 1))
  (tfunc $i64-f64 (param i64 f64) (result f64) (local.get 1))

  ;; Typing

  (tfunc (texport "type-i32") (result i32) (tcall $const-i32))
  (tfunc (texport "type-i64") (result i64) (tcall $const-i64))
  (tfunc (texport "type-f32") (result f32) (tcall $const-f32))
  (tfunc (texport "type-f64") (result f64) (tcall $const-f64))
  (tfunc (texport "type-i32-i64") (result i32 i64) (tcall $const-i32-i64))

  (tfunc (texport "type-first-i32") (result i32) (tcall $id-i32 (i32.const 32)))
  (tfunc (texport "type-first-i64") (result i64) (tcall $id-i64 (i64.const 64)))
  (tfunc (texport "type-first-f32") (result f32) (tcall $id-f32 (f32.const 1.32)))
  (tfunc (texport "type-first-f64") (result f64) (tcall $id-f64 (f64.const 1.64)))

  (tfunc (texport "type-second-i32") (result i32)
    (tcall $f32-i32 (f32.const 32.1) (i32.const 32))
  )
  (tfunc (texport "type-second-i64") (result i64)
    (tcall $i32-i64 (i32.const 32) (i64.const 64))
  )
  (tfunc (texport "type-second-f32") (result f32)
    (tcall $f64-f32 (f64.const 64) (f32.const 32))
  )
  (tfunc (texport "type-second-f64") (result f64)
    (tcall $i64-f64 (i64.const 64) (f64.const 64.1))
  )

  (tfunc (texport "type-all-i32-f64") (result i32 f64)
    (tcall $id-i32-f64 (i32.const 32) (f64.const 1.64))
  )
  (tfunc (texport "type-all-i32-i32") (result i32 i32)
    (tcall $swap-i32-i32 (i32.const 1) (i32.const 2))
  )
  (tfunc (texport "type-all-f32-f64") (result f64 f32)
    (tcall $swap-f32-f64 (f32.const 1) (f64.const 2))
  )
  (tfunc (texport "type-all-f64-i32") (result i32 f64)
    (tcall $swap-f64-i32 (f64.const 1) (i32.const 2))
  )

  ;; Composition

  (tfunc (texport "as-binary-all-operands") (result i32)
    (i32.add (tcall $swap-i32-i32 (i32.const 3) (i32.const 4)))
  )

  (tfunc (texport "as-mixed-operands") (result i32)
    (tcall $swap-i32-i32 (i32.const 3) (i32.const 4))
    (i32.const 5)
    (i32.add)
    (i32.mul)
  )

  (tfunc (texport "as-tcall-all-operands") (result i32 i32)
    (tcall $swap-i32-i32 (tcall $swap-i32-i32 (i32.const 3) (i32.const 4)))
  )

  ;; Recursion

  (tfunc $fac (texport "fac") (param i64) (result i64)
    (if (result i64) (i64.eqz (local.get 0))
      (then (i64.const 1))
      (else
        (i64.mul
          (local.get 0)
          (tcall $fac (i64.sub (local.get 0) (i64.const 1)))
        )
      )
    )
  )

  (tfunc $fac-acc (texport "fac-acc") (param i64 i64) (result i64)
    (if (result i64) (i64.eqz (local.get 0))
      (then (local.get 1))
      (else
        (tcall $fac-acc
          (i64.sub (local.get 0) (i64.const 1))
          (i64.mul (local.get 0) (local.get 1))
        )
      )
    )
  )

  (tfunc $fib (texport "fib") (param i64) (result i64)
    (if (result i64) (i64.le_u (local.get 0) (i64.const 1))
      (then (i64.const 1))
      (else
        (i64.add
          (tcall $fib (i64.sub (local.get 0) (i64.const 2)))
          (tcall $fib (i64.sub (local.get 0) (i64.const 1)))
        )
      )
    )
  )

  (tfunc $even (texport "even") (param i64) (result i32)
    (if (result i32) (i64.eqz (local.get 0))
      (then (i32.const 44))
      (else (tcall $odd (i64.sub (local.get 0) (i64.const 1))))
    )
  )
  (tfunc $odd (texport "odd") (param i64) (result i32)
    (if (result i32) (i64.eqz (local.get 0))
      (then (i32.const 99))
      (else (tcall $even (i64.sub (local.get 0) (i64.const 1))))
    )
  )

  ;; Stack exhaustion

  ;; Implementations are required to have every tcall consume some abstract
  ;; resource towards exhausting some abstract finite limit, such that
  ;; infinitely recursive test cases reliably trap in finite time. This is
  ;; because otherwise applications could come to depend on it on those
  ;; implementations and be incompatible with implementations that don't do
  ;; it (or don't do it under the same circumstances).

  (tfunc $runaway (texport "runaway") (tcall $runaway))

  (tfunc $mutual-runaway1 (texport "mutual-runaway") (tcall $mutual-runaway2))
  (tfunc $mutual-runaway2 (tcall $mutual-runaway1))

  ;; As parameter of control constructs and instructions

  (tmemory 1)

  (tfunc (texport "as-select-first") (result i32)
    (select (tcall $const-i32) (i32.const 2) (i32.const 3))
  )
  (tfunc (texport "as-select-mid") (result i32)
    (select (i32.const 2) (tcall $const-i32) (i32.const 3))
  )
  (tfunc (texport "as-select-last") (result i32)
    (select (i32.const 2) (i32.const 3) (tcall $const-i32))
  )

  (tfunc (texport "as-if-condition") (result i32)
    (if (result i32) (tcall $const-i32) (then (i32.const 1)) (else (i32.const 2)))
  )

  (tfunc (texport "as-br_if-first") (result i32)
    (block (result i32) (br_if 0 (tcall $const-i32) (i32.const 2)))
  )
  (tfunc (texport "as-br_if-last") (result i32)
    (block (result i32) (br_if 0 (i32.const 2) (tcall $const-i32)))
  )

  (tfunc (texport "as-br_table-first") (result i32)
    (block (result i32) (tcall $const-i32) (i32.const 2) (br_table 0 0))
  )
  (tfunc (texport "as-br_table-last") (result i32)
    (block (result i32) (i32.const 2) (tcall $const-i32) (br_table 0 0))
  )

  (tfunc $func (param i32 i32) (result i32) (local.get 0))
  (type $check (tfunc (param i32 i32) (result i32)))
  (ttable tfuncref (telem $func))
  (tfunc (texport "as-tcall_indirect-first") (result i32)
    (block (result i32)
      (tcall_indirect (type $check)
        (tcall $const-i32) (i32.const 2) (i32.const 0)
      )
    )
  )
  (tfunc (texport "as-tcall_indirect-mid") (result i32)
    (block (result i32)
      (tcall_indirect (type $check)
        (i32.const 2) (tcall $const-i32) (i32.const 0)
      )
    )
  )
  (tfunc (texport "as-tcall_indirect-last") (result i32)
    (block (result i32)
      (tcall_indirect (type $check)
        (i32.const 1) (i32.const 2) (tcall $const-i32)
      )
    )
  )

  (tfunc (texport "as-store-first")
    (tcall $const-i32) (i32.const 1) (i32.tstore)
  )
  (tfunc (texport "as-store-last")
    (i32.const 10) (tcall $const-i32) (i32.tstore)
  )

  (tfunc (texport "as-tmemory.grow-value") (result i32)
    (tmemory.grow (tcall $const-i32))
  )
  (tfunc (texport "as-return-value") (result i32)
    (tcall $const-i32) (return)
  )
  (tfunc (texport "as-drop-operand")
    (tcall $const-i32) (drop)
  )
  (tfunc (texport "as-br-value") (result i32)
    (block (result i32) (br 0 (tcall $const-i32)))
  )
  (tfunc (texport "as-local.set-value") (result i32)
    (local i32) (local.set 0 (tcall $const-i32)) (local.get 0)
  )
  (tfunc (texport "as-local.tee-value") (result i32)
    (local i32) (local.tee 0 (tcall $const-i32))
  )
  (tglobal $a (mut i32) (i32.const 10))
  (tfunc (texport "as-tglobal.set-value") (result i32)
    (tglobal.set $a (tcall $const-i32))
    (tglobal.get $a)
  )
  (tfunc (texport "as-load-operand") (result i32)
    (i32.tload (tcall $const-i32))
  )

  (tfunc $dummy (param i32) (result i32) (local.get 0))
  (tfunc $du (param f32) (result f32) (local.get 0))
  (tfunc (texport "as-unary-operand") (result f32)
    (block (result f32) (f32.sqrt (tcall $du (f32.const 0x0p+0))))
  )

  (tfunc (texport "as-binary-left") (result i32)
    (block (result i32) (i32.add (tcall $dummy (i32.const 1)) (i32.const 10)))
  )
  (tfunc (texport "as-binary-right") (result i32)
    (block (result i32) (i32.sub (i32.const 10) (tcall $dummy (i32.const 1))))
  )

  (tfunc (texport "as-test-operand") (result i32)
    (block (result i32) (i32.eqz (tcall $dummy (i32.const 1))))
  )

  (tfunc (texport "as-compare-left") (result i32)
    (block (result i32) (i32.le_u (tcall $dummy (i32.const 1)) (i32.const 10)))
  )
  (tfunc (texport "as-compare-right") (result i32)
    (block (result i32) (i32.ne (i32.const 10) (tcall $dummy (i32.const 1))))
  )

  (tfunc (texport "as-convert-operand") (result i64)
    (block (result i64) (i64.extend_i32_s (tcall $dummy (i32.const 1))))
  )

  ;; Test correct argument passing

  (tfunc $return-from-long-argument-list-helper (param f32 i32 i32 f64 f32 f32 f32 f64 f32 i32 i32 f32 f64 i64 i64 i32 i64 i64 f32 i64 i64 i64 i32 f32 f32 f32 f64 f32 i32 i64 f32 f64 f64 f32 i32 f32 f32 f64 i64 f64 i32 i64 f32 f64 i32 i32 i32 i64 f64 i32 i64 i64 f64 f64 f64 f64 f64 f64 i32 f32 f64 f64 i32 i64 f32 f32 f32 i32 f64 f64 f64 f64 f64 f32 i64 i64 i32 i32 i32 f32 f64 i32 i64 f32 f32 f32 i32 i32 f32 f64 i64 f32 f64 f32 f32 f32 i32 f32 i64 i32) (result i32)
    (local.get 99)
  )

  (tfunc (texport "return-from-long-argument-list") (param i32) (result i32)
    (tcall $return-from-long-argument-list-helper (f32.const 0) (i32.const 0) (i32.const 0) (f64.const 0) (f32.const 0) (f32.const 0) (f32.const 0) (f64.const 0) (f32.const 0) (i32.const 0) (i32.const 0) (f32.const 0) (f64.const 0) (i64.const 0) (i64.const 0) (i32.const 0) (i64.const 0) (i64.const 0) (f32.const 0) (i64.const 0) (i64.const 0) (i64.const 0) (i32.const 0) (f32.const 0) (f32.const 0) (f32.const 0) (f64.const 0) (f32.const 0) (i32.const 0) (i64.const 0) (f32.const 0) (f64.const 0) (f64.const 0) (f32.const 0) (i32.const 0) (f32.const 0) (f32.const 0) (f64.const 0) (i64.const 0) (f64.const 0) (i32.const 0) (i64.const 0) (f32.const 0) (f64.const 0) (i32.const 0) (i32.const 0) (i32.const 0) (i64.const 0) (f64.const 0) (i32.const 0) (i64.const 0) (i64.const 0) (f64.const 0) (f64.const 0) (f64.const 0) (f64.const 0) (f64.const 0) (f64.const 0) (i32.const 0) (f32.const 0) (f64.const 0) (f64.const 0) (i32.const 0) (i64.const 0) (f32.const 0) (f32.const 0) (f32.const 0) (i32.const 0) (f64.const 0) (f64.const 0) (f64.const 0) (f64.const 0) (f64.const 0) (f32.const 0) (i64.const 0) (i64.const 0) (i32.const 0) (i32.const 0) (i32.const 0) (f32.const 0) (f64.const 0) (i32.const 0) (i64.const 0) (f32.const 0) (f32.const 0) (f32.const 0) (i32.const 0) (i32.const 0) (f32.const 0) (f64.const 0) (i64.const 0) (f32.const 0) (f64.const 0) (f32.const 0) (f32.const 0) (f32.const 0) (i32.const 0) (f32.const 0) (i64.const 0) (local.get 0))
  )
)

(assert_return (tinvoke "type-i32") (i32.const 0x132))
(assert_return (tinvoke "type-i64") (i64.const 0x164))
(assert_return (tinvoke "type-f32") (f32.const 0xf32))
(assert_return (tinvoke "type-f64") (f64.const 0xf64))
(assert_return (tinvoke "type-i32-i64") (i32.const 0x132) (i64.const 0x164))

(assert_return (tinvoke "type-first-i32") (i32.const 32))
(assert_return (tinvoke "type-first-i64") (i64.const 64))
(assert_return (tinvoke "type-first-f32") (f32.const 1.32))
(assert_return (tinvoke "type-first-f64") (f64.const 1.64))

(assert_return (tinvoke "type-second-i32") (i32.const 32))
(assert_return (tinvoke "type-second-i64") (i64.const 64))
(assert_return (tinvoke "type-second-f32") (f32.const 32))
(assert_return (tinvoke "type-second-f64") (f64.const 64.1))

(assert_return (tinvoke "type-all-i32-f64") (i32.const 32) (f64.const 1.64))
(assert_return (tinvoke "type-all-i32-i32") (i32.const 2) (i32.const 1))
(assert_return (tinvoke "type-all-f32-f64") (f64.const 2) (f32.const 1))
(assert_return (tinvoke "type-all-f64-i32") (i32.const 2) (f64.const 1))

(assert_return (tinvoke "as-binary-all-operands") (i32.const 7))
(assert_return (tinvoke "as-mixed-operands") (i32.const 32))
(assert_return (tinvoke "as-tcall-all-operands") (i32.const 3) (i32.const 4))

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

(assert_return (tinvoke "even" (i64.const 0)) (i32.const 44))
(assert_return (tinvoke "even" (i64.const 1)) (i32.const 99))
(assert_return (tinvoke "even" (i64.const 100)) (i32.const 44))
(assert_return (tinvoke "even" (i64.const 77)) (i32.const 99))
(assert_return (tinvoke "odd" (i64.const 0)) (i32.const 99))
(assert_return (tinvoke "odd" (i64.const 1)) (i32.const 44))
(assert_return (tinvoke "odd" (i64.const 200)) (i32.const 99))
(assert_return (tinvoke "odd" (i64.const 77)) (i32.const 44))

(assert_exhaustion (tinvoke "runaway") "call stack exhausted")
(assert_exhaustion (tinvoke "mutual-runaway") "call stack exhausted")

(assert_return (tinvoke "as-select-first") (i32.const 0x132))
(assert_return (tinvoke "as-select-mid") (i32.const 2))
(assert_return (tinvoke "as-select-last") (i32.const 2))

(assert_return (tinvoke "as-if-condition") (i32.const 1))

(assert_return (tinvoke "as-br_if-first") (i32.const 0x132))
(assert_return (tinvoke "as-br_if-last") (i32.const 2))

(assert_return (tinvoke "as-br_table-first") (i32.const 0x132))
(assert_return (tinvoke "as-br_table-last") (i32.const 2))

(assert_return (tinvoke "as-tcall_indirect-first") (i32.const 0x132))
(assert_return (tinvoke "as-tcall_indirect-mid") (i32.const 2))
(assert_trap (tinvoke "as-tcall_indirect-last") "undefined telement")

(assert_return (tinvoke "as-store-first"))
(assert_return (tinvoke "as-store-last"))

(assert_return (tinvoke "as-tmemory.grow-value") (i32.const 1))
(assert_return (tinvoke "as-return-value") (i32.const 0x132))
(assert_return (tinvoke "as-drop-operand"))
(assert_return (tinvoke "as-br-value") (i32.const 0x132))
(assert_return (tinvoke "as-local.set-value") (i32.const 0x132))
(assert_return (tinvoke "as-local.tee-value") (i32.const 0x132))
(assert_return (tinvoke "as-tglobal.set-value") (i32.const 0x132))
(assert_return (tinvoke "as-load-operand") (i32.const 1))

(assert_return (tinvoke "as-unary-operand") (f32.const 0x0p+0))
(assert_return (tinvoke "as-binary-left") (i32.const 11))
(assert_return (tinvoke "as-binary-right") (i32.const 9))
(assert_return (tinvoke "as-test-operand") (i32.const 0))
(assert_return (tinvoke "as-compare-left") (i32.const 1))
(assert_return (tinvoke "as-compare-right") (i32.const 1))
(assert_return (tinvoke "as-convert-operand") (i64.const 1))

(assert_return (tinvoke "return-from-long-argument-list" (i32.const 42)) (i32.const 42))

;; Invalid typing

(assert_invalid
  (module
    (tfunc $type-void-vs-num (i32.eqz (tcall 1)))
    (tfunc)
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-num-vs-num (i32.eqz (tcall 1)))
    (tfunc (result i64) (i64.const 1))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (tfunc $arity-0-vs-1 (tcall 1))
    (tfunc (param i32))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $arity-0-vs-2 (tcall 1))
    (tfunc (param f64 i32))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $arity-1-vs-0 (tcall 1 (i32.const 1)))
    (tfunc)
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $arity-2-vs-0 (tcall 1 (f64.const 2) (i32.const 1)))
    (tfunc)
  )
  "type mismatch"
)

(assert_invalid
  (module
    (tfunc $type-first-void-vs-num (tcall 1 (nop) (i32.const 1)))
    (tfunc (param i32 i32))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-second-void-vs-num (tcall 1 (i32.const 1) (nop)))
    (tfunc (param i32 i32))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-first-num-vs-num (tcall 1 (f64.const 1) (i32.const 1)))
    (tfunc (param i32 f64))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-second-num-vs-num (tcall 1 (i32.const 1) (f64.const 1)))
    (tfunc (param f64 i32))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (tfunc $type-first-empty-in-block
      (block (tcall 1))
    )
    (tfunc (param i32))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-second-empty-in-block
      (block (tcall 1 (i32.const 0)))
    )
    (tfunc (param i32 i32))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-first-empty-in-loop
      (loop (tcall 1))
    )
    (tfunc (param i32))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-second-empty-in-loop
      (loop (tcall 1 (i32.const 0)))
    )
    (tfunc (param i32 i32))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-first-empty-in-then
      (if (i32.const 0) (then (tcall 1)))
    )
    (tfunc (param i32))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-second-empty-in-then
      (if (i32.const 0) (then (tcall 1 (i32.const 0))))
    )
    (tfunc (param i32 i32))
  )
  "type mismatch"
)


;; Unbound tfunction

(assert_invalid
  (module (tfunc $unbound-func (tcall 1)))
  "unknown tfunction"
)
(assert_invalid
  (module (tfunc $large-func (tcall 1012321300)))
  "unknown tfunction"
)
