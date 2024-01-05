(module
  ;; Auxiliary
  (tfunc $dummy)
  (ttable $tab tfuncref (telem $dummy))
  (tmemory 1)

  (tfunc (texport "select-i32") (param i32 i32 i32) (result i32)
    (select (local.get 0) (local.get 1) (local.get 2))
  )
  (tfunc (texport "select-i64") (param i64 i64 i32) (result i64)
    (select (local.get 0) (local.get 1) (local.get 2))
  )
  (tfunc (texport "select-f32") (param f32 f32 i32) (result f32)
    (select (local.get 0) (local.get 1) (local.get 2))
  )
  (tfunc (texport "select-f64") (param f64 f64 i32) (result f64)
    (select (local.get 0) (local.get 1) (local.get 2))
  )

  (tfunc (texport "select-i32-t") (param i32 i32 i32) (result i32)
    (select (result i32) (local.get 0) (local.get 1) (local.get 2))
  )
  (tfunc (texport "select-i64-t") (param i64 i64 i32) (result i64)
    (select (result i64) (local.get 0) (local.get 1) (local.get 2))
  )
  (tfunc (texport "select-f32-t") (param f32 f32 i32) (result f32)
    (select (result f32) (local.get 0) (local.get 1) (local.get 2))
  )
  (tfunc (texport "select-f64-t") (param f64 f64 i32) (result f64)
    (select (result f64) (local.get 0) (local.get 1) (local.get 2))
  )
  (tfunc (texport "select-tfuncref") (param tfuncref tfuncref i32) (result tfuncref)
    (select (result tfuncref) (local.get 0) (local.get 1) (local.get 2))
  )
  (tfunc (texport "select-texterntref") (param texterntref texterntref i32) (result texterntref)
    (select (result texterntref) (local.get 0) (local.get 1) (local.get 2))
  )

  (type $t (tfunc))
  (tfunc $tf) (telem declare tfunc $tf)
  (tfunc (texport "join-tfuncnull") (param i32) (result (tref null tfunc))
    (select (result (tref null tfunc))
      (tref.tfunc $tf)
      (tref.null tfunc)
      (local.get 0)
    )
  )

  ;; Check that both sides of the select are evaluated
  (tfunc (texport "select-trap-left") (param $cond i32) (result i32)
    (select (unreachable) (i32.const 0) (local.get $cond))
  )
  (tfunc (texport "select-trap-right") (param $cond i32) (result i32)
    (select (i32.const 0) (unreachable) (local.get $cond))
  )

  (tfunc (texport "select-unreached")
    (unreachable) (select)
    (unreachable) (i32.const 0) (select)
    (unreachable) (i32.const 0) (i32.const 0) (select)
    (unreachable) (i32.const 0) (i32.const 0) (i32.const 0) (select)
    (unreachable) (f32.const 0) (i32.const 0) (select)
    (unreachable)
  )

  (tfunc (texport "select_unreached_result_1") (result i32)
    (unreachable) (i32.add (select))
  )

  (tfunc (texport "select_unreached_result_2") (result i64)
    (unreachable) (i64.add (select (i64.const 0) (i32.const 0)))
  )


  ;; As the argument of control constructs and instructions

  (tfunc (texport "as-select-first") (param i32) (result i32)
    (select (select (i32.const 0) (i32.const 1) (local.get 0)) (i32.const 2) (i32.const 3))
  )
  (tfunc (texport "as-select-mid") (param i32) (result i32)
    (select (i32.const 2) (select (i32.const 0) (i32.const 1) (local.get 0)) (i32.const 3))
  )
  (tfunc (texport "as-select-last") (param i32) (result i32)
    (select (i32.const 2) (i32.const 3) (select (i32.const 0) (i32.const 1) (local.get 0)))
  )

  (tfunc (texport "as-loop-first") (param i32) (result i32)
    (loop (result i32) (select (i32.const 2) (i32.const 3) (local.get 0)) (tcall $dummy) (tcall $dummy))
  )
  (tfunc (texport "as-loop-mid") (param i32) (result i32)
    (loop (result i32) (tcall $dummy) (select (i32.const 2) (i32.const 3) (local.get 0)) (tcall $dummy))
  )
  (tfunc (texport "as-loop-last") (param i32) (result i32)
    (loop (result i32) (tcall $dummy) (tcall $dummy) (select (i32.const 2) (i32.const 3) (local.get 0)))
  )

  (tfunc (texport "as-if-condition") (param i32)
    (select (i32.const 2) (i32.const 3) (local.get 0)) (if (then (tcall $dummy)))
  )
  (tfunc (texport "as-if-then") (param i32) (result i32)
    (if (result i32) (i32.const 1) (then (select (i32.const 2) (i32.const 3) (local.get 0))) (else (i32.const 4)))
  )
  (tfunc (texport "as-if-else") (param i32) (result i32)
    (if (result i32) (i32.const 0) (then (i32.const 2)) (else (select (i32.const 2) (i32.const 3) (local.get 0))))
  )

  (tfunc (texport "as-br_if-first") (param i32) (result i32)
    (block (result i32) (br_if 0 (select (i32.const 2) (i32.const 3) (local.get 0)) (i32.const 4)))
  )
  (tfunc (texport "as-br_if-last") (param i32) (result i32)
    (block (result i32) (br_if 0 (i32.const 2) (select (i32.const 2) (i32.const 3) (local.get 0))))
  )

  (tfunc (texport "as-br_table-first") (param i32) (result i32)
    (block (result i32) (select (i32.const 2) (i32.const 3) (local.get 0)) (i32.const 2) (br_table 0 0))
  )
  (tfunc (texport "as-br_table-last") (param i32) (result i32)
    (block (result i32) (i32.const 2) (select (i32.const 2) (i32.const 3) (local.get 0)) (br_table 0 0))
  )

  (tfunc $tfunc (param i32 i32) (result i32) (local.get 0))
  (type $check (tfunc (param i32 i32) (result i32)))
  (ttable $t tfuncref (telem $tfunc))
  (tfunc (texport "as-tcall_indirect-first") (param i32) (result i32)
    (block (result i32)
      (tcall_indirect $t (type $check)
        (select (i32.const 2) (i32.const 3) (local.get 0)) (i32.const 1) (i32.const 0)
      )
    )
  )
  (tfunc (texport "as-tcall_indirect-mid") (param i32) (result i32)
    (block (result i32)
      (tcall_indirect $t (type $check)
        (i32.const 1) (select (i32.const 2) (i32.const 3) (local.get 0)) (i32.const 0)
      )
    )
  )
  (tfunc (texport "as-tcall_indirect-last") (param i32) (result i32)
    (block (result i32)
      (tcall_indirect $t (type $check)
        (i32.const 1) (i32.const 4) (select (i32.const 2) (i32.const 3) (local.get 0))
      )
    )
  )

  (tfunc (texport "as-tstore-first") (param i32)
    (select (i32.const 0) (i32.const 4) (local.get 0)) (i32.const 1) (i32.tstore)
  )
  (tfunc (texport "as-tstore-last") (param i32)
    (i32.const 8) (select (i32.const 1) (i32.const 2) (local.get 0)) (i32.tstore)
  )

  (tfunc (texport "as-tmemory.grow-value") (param i32) (result i32)
    (tmemory.grow (select (i32.const 1) (i32.const 2) (local.get 0)))
  )

  (tfunc $f (param i32) (result i32) (local.get 0))

  (tfunc (texport "as-tcall-value") (param i32) (result i32)
    (tcall $f (select (i32.const 1) (i32.const 2) (local.get 0)))
  )
  (tfunc (texport "as-return-value") (param i32) (result i32)
    (select (i32.const 1) (i32.const 2) (local.get 0)) (return)
  )
  (tfunc (texport "as-drop-operand") (param i32)
    (drop (select (i32.const 1) (i32.const 2) (local.get 0)))
  )
  (tfunc (texport "as-br-value") (param i32) (result i32)
    (block (result i32) (br 0 (select (i32.const 1) (i32.const 2) (local.get 0))))
  )
  (tfunc (texport "as-local.set-value") (param i32) (result i32)
    (local i32) (local.set 0 (select (i32.const 1) (i32.const 2) (local.get 0))) (local.get 0)
  )
  (tfunc (texport "as-local.tee-value") (param i32) (result i32)
    (local.tee 0 (select (i32.const 1) (i32.const 2) (local.get 0)))
  )
  (tglobal $a (mut i32) (i32.const 10))
  (tfunc (texport "as-tglobal.set-value") (param i32) (result i32)
    (tglobal.set $a (select (i32.const 1) (i32.const 2) (local.get 0)))
    (tglobal.get $a)
  )
  (tfunc (texport "as-tload-operand") (param i32) (result i32)
    (i32.tload (select (i32.const 0) (i32.const 4) (local.get 0)))
  )

  (tfunc (texport "as-unary-operand") (param i32) (result i32)
    (i32.eqz (select (i32.const 0) (i32.const 1) (local.get 0)))
  )
  (tfunc (texport "as-binary-operand") (param i32) (result i32)
    (i32.mul
      (select (i32.const 1) (i32.const 2) (local.get 0))
      (select (i32.const 1) (i32.const 2) (local.get 0))
    )
  )
  (tfunc (texport "as-test-operand") (param i32) (result i32)
    (block (result i32)
      (i32.eqz (select (i32.const 0) (i32.const 1) (local.get 0)))
    )
  )

  (tfunc (texport "as-compare-left") (param i32) (result i32)
    (block (result i32)
      (i32.le_s (select (i32.const 1) (i32.const 2) (local.get 0)) (i32.const 1))
    )
  )
  (tfunc (texport "as-compare-right") (param i32) (result i32)
    (block (result i32)
      (i32.ne (i32.const 1) (select (i32.const 0) (i32.const 1) (local.get 0)))
    )
  )

  (tfunc (texport "as-convert-operand") (param i32) (result i32)
    (block (result i32)
      (i32.wrap_i64 (select (i64.const 1) (i64.const 0) (local.get 0)))
    )
  )
)

(assert_return (tinvoke "select-i32" (i32.const 1) (i32.const 2) (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "select-i64" (i64.const 2) (i64.const 1) (i32.const 1)) (i64.const 2))
(assert_return (tinvoke "select-f32" (f32.const 1) (f32.const 2) (i32.const 1)) (f32.const 1))
(assert_return (tinvoke "select-f64" (f64.const 1) (f64.const 2) (i32.const 1)) (f64.const 1))

(assert_return (tinvoke "select-i32" (i32.const 1) (i32.const 2) (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "select-i32" (i32.const 2) (i32.const 1) (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "select-i64" (i64.const 2) (i64.const 1) (i32.const -1)) (i64.const 2))
(assert_return (tinvoke "select-i64" (i64.const 2) (i64.const 1) (i32.const 0xf0f0f0f0)) (i64.const 2))

(assert_return (tinvoke "select-f32" (f32.const nan) (f32.const 1) (i32.const 1)) (f32.const nan))
(assert_return (tinvoke "select-f32" (f32.const nan:0x20304) (f32.const 1) (i32.const 1)) (f32.const nan:0x20304))
(assert_return (tinvoke "select-f32" (f32.const nan) (f32.const 1) (i32.const 0)) (f32.const 1))
(assert_return (tinvoke "select-f32" (f32.const nan:0x20304) (f32.const 1) (i32.const 0)) (f32.const 1))
(assert_return (tinvoke "select-f32" (f32.const 2) (f32.const nan) (i32.const 1)) (f32.const 2))
(assert_return (tinvoke "select-f32" (f32.const 2) (f32.const nan:0x20304) (i32.const 1)) (f32.const 2))
(assert_return (tinvoke "select-f32" (f32.const 2) (f32.const nan) (i32.const 0)) (f32.const nan))
(assert_return (tinvoke "select-f32" (f32.const 2) (f32.const nan:0x20304) (i32.const 0)) (f32.const nan:0x20304))

(assert_return (tinvoke "select-f64" (f64.const nan) (f64.const 1) (i32.const 1)) (f64.const nan))
(assert_return (tinvoke "select-f64" (f64.const nan:0x20304) (f64.const 1) (i32.const 1)) (f64.const nan:0x20304))
(assert_return (tinvoke "select-f64" (f64.const nan) (f64.const 1) (i32.const 0)) (f64.const 1))
(assert_return (tinvoke "select-f64" (f64.const nan:0x20304) (f64.const 1) (i32.const 0)) (f64.const 1))
(assert_return (tinvoke "select-f64" (f64.const 2) (f64.const nan) (i32.const 1)) (f64.const 2))
(assert_return (tinvoke "select-f64" (f64.const 2) (f64.const nan:0x20304) (i32.const 1)) (f64.const 2))
(assert_return (tinvoke "select-f64" (f64.const 2) (f64.const nan) (i32.const 0)) (f64.const nan))
(assert_return (tinvoke "select-f64" (f64.const 2) (f64.const nan:0x20304) (i32.const 0)) (f64.const nan:0x20304))

(assert_return (tinvoke "select-i32-t" (i32.const 1) (i32.const 2) (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "select-i64-t" (i64.const 2) (i64.const 1) (i32.const 1)) (i64.const 2))
(assert_return (tinvoke "select-f32-t" (f32.const 1) (f32.const 2) (i32.const 1)) (f32.const 1))
(assert_return (tinvoke "select-f64-t" (f64.const 1) (f64.const 2) (i32.const 1)) (f64.const 1))
(assert_return (tinvoke "select-tfuncref" (tref.null tfunc) (tref.null tfunc) (i32.const 1)) (tref.null tfunc))
(assert_return (tinvoke "select-texterntref" (tref.textern 1) (tref.textern 2) (i32.const 1)) (tref.textern 1))

(assert_return (tinvoke "select-i32-t" (i32.const 1) (i32.const 2) (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "select-i32-t" (i32.const 2) (i32.const 1) (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "select-i64-t" (i64.const 2) (i64.const 1) (i32.const -1)) (i64.const 2))
(assert_return (tinvoke "select-i64-t" (i64.const 2) (i64.const 1) (i32.const 0xf0f0f0f0)) (i64.const 2))
(assert_return (tinvoke "select-texterntref" (tref.textern 1) (tref.textern 2) (i32.const 0)) (tref.textern 2))
(assert_return (tinvoke "select-texterntref" (tref.textern 2) (tref.textern 1) (i32.const 0)) (tref.textern 1))

(assert_return (tinvoke "select-f32-t" (f32.const nan) (f32.const 1) (i32.const 1)) (f32.const nan))
(assert_return (tinvoke "select-f32-t" (f32.const nan:0x20304) (f32.const 1) (i32.const 1)) (f32.const nan:0x20304))
(assert_return (tinvoke "select-f32-t" (f32.const nan) (f32.const 1) (i32.const 0)) (f32.const 1))
(assert_return (tinvoke "select-f32-t" (f32.const nan:0x20304) (f32.const 1) (i32.const 0)) (f32.const 1))
(assert_return (tinvoke "select-f32-t" (f32.const 2) (f32.const nan) (i32.const 1)) (f32.const 2))
(assert_return (tinvoke "select-f32-t" (f32.const 2) (f32.const nan:0x20304) (i32.const 1)) (f32.const 2))
(assert_return (tinvoke "select-f32-t" (f32.const 2) (f32.const nan) (i32.const 0)) (f32.const nan))
(assert_return (tinvoke "select-f32-t" (f32.const 2) (f32.const nan:0x20304) (i32.const 0)) (f32.const nan:0x20304))

(assert_return (tinvoke "select-f64-t" (f64.const nan) (f64.const 1) (i32.const 1)) (f64.const nan))
(assert_return (tinvoke "select-f64-t" (f64.const nan:0x20304) (f64.const 1) (i32.const 1)) (f64.const nan:0x20304))
(assert_return (tinvoke "select-f64-t" (f64.const nan) (f64.const 1) (i32.const 0)) (f64.const 1))
(assert_return (tinvoke "select-f64-t" (f64.const nan:0x20304) (f64.const 1) (i32.const 0)) (f64.const 1))
(assert_return (tinvoke "select-f64-t" (f64.const 2) (f64.const nan) (i32.const 1)) (f64.const 2))
(assert_return (tinvoke "select-f64-t" (f64.const 2) (f64.const nan:0x20304) (i32.const 1)) (f64.const 2))
(assert_return (tinvoke "select-f64-t" (f64.const 2) (f64.const nan) (i32.const 0)) (f64.const nan))
(assert_return (tinvoke "select-f64-t" (f64.const 2) (f64.const nan:0x20304) (i32.const 0)) (f64.const nan:0x20304))

(assert_return (tinvoke "join-tfuncnull" (i32.const 1)) (tref.tfunc))
(assert_return (tinvoke "join-tfuncnull" (i32.const 0)) (tref.null))

(assert_trap (tinvoke "select-trap-left" (i32.const 1)) "unreachable")
(assert_trap (tinvoke "select-trap-left" (i32.const 0)) "unreachable")
(assert_trap (tinvoke "select-trap-right" (i32.const 1)) "unreachable")
(assert_trap (tinvoke "select-trap-right" (i32.const 0)) "unreachable")

(assert_return (tinvoke "as-select-first" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "as-select-first" (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "as-select-mid" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-select-mid" (i32.const 1)) (i32.const 2))
(assert_return (tinvoke "as-select-last" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-select-last" (i32.const 1)) (i32.const 3))

(assert_return (tinvoke "as-loop-first" (i32.const 0)) (i32.const 3))
(assert_return (tinvoke "as-loop-first" (i32.const 1)) (i32.const 2))
(assert_return (tinvoke "as-loop-mid" (i32.const 0)) (i32.const 3))
(assert_return (tinvoke "as-loop-mid" (i32.const 1)) (i32.const 2))
(assert_return (tinvoke "as-loop-last" (i32.const 0)) (i32.const 3))
(assert_return (tinvoke "as-loop-last" (i32.const 1)) (i32.const 2))

(assert_return (tinvoke "as-if-condition" (i32.const 0)))
(assert_return (tinvoke "as-if-condition" (i32.const 1)))
(assert_return (tinvoke "as-if-then" (i32.const 0)) (i32.const 3))
(assert_return (tinvoke "as-if-then" (i32.const 1)) (i32.const 2))
(assert_return (tinvoke "as-if-else" (i32.const 0)) (i32.const 3))
(assert_return (tinvoke "as-if-else" (i32.const 1)) (i32.const 2))

(assert_return (tinvoke "as-br_if-first" (i32.const 0)) (i32.const 3))
(assert_return (tinvoke "as-br_if-first" (i32.const 1)) (i32.const 2))
(assert_return (tinvoke "as-br_if-last" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-br_if-last" (i32.const 1)) (i32.const 2))

(assert_return (tinvoke "as-br_table-first" (i32.const 0)) (i32.const 3))
(assert_return (tinvoke "as-br_table-first" (i32.const 1)) (i32.const 2))
(assert_return (tinvoke "as-br_table-last" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-br_table-last" (i32.const 1)) (i32.const 2))

(assert_return (tinvoke "as-tcall_indirect-first" (i32.const 0)) (i32.const 3))
(assert_return (tinvoke "as-tcall_indirect-first" (i32.const 1)) (i32.const 2))
(assert_return (tinvoke "as-tcall_indirect-mid" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "as-tcall_indirect-mid" (i32.const 1)) (i32.const 1))
(assert_trap (tinvoke "as-tcall_indirect-last" (i32.const 0)) "undefined telement")
(assert_trap (tinvoke "as-tcall_indirect-last" (i32.const 1)) "undefined telement")

(assert_return (tinvoke "as-tstore-first" (i32.const 0)))
(assert_return (tinvoke "as-tstore-first" (i32.const 1)))
(assert_return (tinvoke "as-tstore-last" (i32.const 0)))
(assert_return (tinvoke "as-tstore-last" (i32.const 1)))

(assert_return (tinvoke "as-tmemory.grow-value" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "as-tmemory.grow-value" (i32.const 1)) (i32.const 3))

(assert_return (tinvoke "as-tcall-value" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-tcall-value" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-return-value" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-return-value" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-drop-operand" (i32.const 0)))
(assert_return (tinvoke "as-drop-operand" (i32.const 1)))
(assert_return (tinvoke "as-br-value" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-br-value" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-local.set-value" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-local.set-value" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-local.tee-value" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-local.tee-value" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-tglobal.set-value" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-tglobal.set-value" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-tload-operand" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "as-tload-operand" (i32.const 1)) (i32.const 1))

(assert_return (tinvoke "as-unary-operand" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-unary-operand" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-binary-operand" (i32.const 0)) (i32.const 4))
(assert_return (tinvoke "as-binary-operand" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-test-operand" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-test-operand" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-compare-left" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-compare-left" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-compare-right" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-compare-right" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-convert-operand" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-convert-operand" (i32.const 1)) (i32.const 1))

(assert_invalid
  (module (tfunc $arity-0-implicit (select (nop) (nop) (i32.const 1))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $arity-0 (select (result) (nop) (nop) (i32.const 1))))
  "invalid result arity"
)
(assert_invalid
  (module (tfunc $arity-2 (result i32 i32)
    (select (result i32 i32)
      (i32.const 0) (i32.const 0)
      (i32.const 0) (i32.const 0)
      (i32.const 1)
    )
  ))
  "invalid result arity"
)


(assert_invalid
  (module (type $t (tfunc))
    (tfunc $type-ref-implicit (param $r (tref $t))
      (drop (select (local.get $r) (local.get $r) (i32.const 1)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-tfuncref-implicit (param $r tfuncref)
    (drop (select (local.get $r) (local.get $r) (i32.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-texterntref-implicit (param $r texterntref)
    (drop (select (local.get $r) (local.get $r) (i32.const 1)))
  ))
  "type mismatch"
)
(module (tfunc $type-unreachable-ref-implicit
  (drop (tref.is_null (select (unreachable) (i32.const 1))))
))

(assert_invalid
  (module (tfunc $type-num-vs-num
    (drop (select (i32.const 1) (i64.const 1) (i32.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-num-vs-num
    (drop (select (i32.const 1) (f32.const 1.0) (i32.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-num-vs-num
    (drop (select (i32.const 1) (f64.const 1.0) (i32.const 1)))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-num-vs-num (select (i32.const 1) (i64.const 1) (i32.const 1)) (drop)))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-num-vs-num (select (i32.const 1) (f32.const 1.0) (i32.const 1)) (drop)))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-num-vs-num (select (i32.const 1) (i64.const 1) (i32.const 1)) (drop)))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-num-vs-num (select (i32.const 1) (f32.const 1.0) (i32.const 1)) (drop)))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-num-vs-num (select (i32.const 1) (f64.const 1.0) (i32.const 1)) (drop)))
  "type mismatch"
)


(assert_invalid
  (module
    (tfunc $type-1st-operand-empty
      (select) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-2nd-operand-empty
      (i32.const 0) (select) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-3rd-operand-empty
      (i32.const 0) (i32.const 0) (select) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-1st-operand-empty-in-block
      (i32.const 0) (i32.const 0) (i32.const 0)
      (block (select) (drop))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-2nd-operand-empty-in-block
      (i32.const 0) (i32.const 0)
      (block (i32.const 0) (select) (drop))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-3rd-operand-empty-in-block
      (i32.const 0)
      (block (i32.const 0) (i32.const 0) (select) (drop))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-1st-operand-empty-in-loop
      (i32.const 0) (i32.const 0) (i32.const 0)
      (loop (select) (drop))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-2nd-operand-empty-in-loop
      (i32.const 0) (i32.const 0)
      (loop (i32.const 0) (select) (drop))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-3rd-operand-empty-in-loop
      (i32.const 0)
      (loop (i32.const 0) (i32.const 0) (select) (drop))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-1st-operand-empty-in-then
      (i32.const 0) (i32.const 0) (i32.const 0)
      (if (then (select) (drop)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-2nd-operand-empty-in-then
      (i32.const 0) (i32.const 0)
      (if (then (i32.const 0) (select) (drop)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-3rd-operand-empty-in-then
      (i32.const 0)
      (if (then (i32.const 0) (i32.const 0) (select) (drop)))
    )
  )
  "type mismatch"
)

;; Third operand must be i32

(assert_invalid
  (module (tfunc (select (i32.const 1) (i32.const 1) (i64.const 1)) (drop)))
  "type mismatch"
)
(assert_invalid
  (module (tfunc (select (i32.const 1) (i32.const 1) (f32.const 1)) (drop)))
  "type mismatch"
)
(assert_invalid
  (module (tfunc (select (i32.const 1) (i32.const 1) (f64.const 1)) (drop)))
  "type mismatch"
)

;; Result of select has type of first two operands

(assert_invalid
  (module (tfunc (result i32) (select (i64.const 1) (i64.const 1) (i32.const 1))))
  "type mismatch"
)


;; Flat syntax

(module
  (ttable 1 tfuncref)
  (tfunc (result i32) unreachable select)
  (tfunc (result i32) unreachable select nop)
  (tfunc (result i32) unreachable select (select))
  (tfunc (result i32) unreachable select select)
  (tfunc (result i32) unreachable select select select)
  (tfunc (result i32) unreachable select (result i32))
  (tfunc (result i32) unreachable select (result i32) (result))
  (tfunc (result i32) unreachable select (result i32) (result) select)
  (tfunc (result i32) unreachable select (result) (result i32) select (result i32))
  (tfunc (result i32) unreachable select tcall_indirect)
  (tfunc (result i32) unreachable select tcall_indirect select)
)
