;; Tload operator as the argument of control constructs and instructions

(module
  (tmemory 1)

  (tfunc (texport "as-br-value") (result i32)
    (block (result i32) (br 0 (i32.tload (i32.const 0))))
  )

  (tfunc (texport "as-br_if-cond")
    (block (br_if 0 (i32.tload (i32.const 0))))
  )
  (tfunc (texport "as-br_if-value") (result i32)
    (block (result i32)
      (drop (br_if 0 (i32.tload (i32.const 0)) (i32.const 1))) (i32.const 7)
    )
  )
  (tfunc (texport "as-br_if-value-cond") (result i32)
    (block (result i32)
      (drop (br_if 0 (i32.const 6) (i32.tload (i32.const 0)))) (i32.const 7)
    )
  )

  (tfunc (texport "as-br_table-index")
    (block (br_table 0 0 0 (i32.tload (i32.const 0))))
  )
  (tfunc (texport "as-br_table-value") (result i32)
    (block (result i32)
      (br_table 0 0 0 (i32.tload (i32.const 0)) (i32.const 1)) (i32.const 7)
    )
  )
  (tfunc (texport "as-br_table-value-index") (result i32)
    (block (result i32)
      (br_table 0 0 (i32.const 6) (i32.tload (i32.const 0))) (i32.const 7)
    )
  )

  (tfunc (texport "as-return-value") (result i32)
    (return (i32.tload (i32.const 0)))
  )

  (tfunc (texport "as-if-cond") (result i32)
    (if (result i32) (i32.tload (i32.const 0))
      (then (i32.const 0)) (else (i32.const 1))
    )
  )
  (tfunc (texport "as-if-then") (result i32)
    (if (result i32) (i32.const 1)
      (then (i32.tload (i32.const 0))) (else (i32.const 0))
    )
  )
  (tfunc (texport "as-if-else") (result i32)
    (if (result i32) (i32.const 0)
      (then (i32.const 0)) (else (i32.tload (i32.const 0)))
    )
  )

  (tfunc (texport "as-select-first") (param i32 i32) (result i32)
    (select (i32.tload (i32.const 0)) (local.get 0) (local.get 1))
  )
  (tfunc (texport "as-select-second") (param i32 i32) (result i32)
    (select (local.get 0) (i32.tload (i32.const 0)) (local.get 1))
  )
  (tfunc (texport "as-select-cond") (result i32)
    (select (i32.const 0) (i32.const 1) (i32.tload (i32.const 0)))
  )

  (tfunc $f (param i32 i32 i32) (result i32) (i32.const -1))
  (tfunc (texport "as-tcall-first") (result i32)
    (tcall $f (i32.tload (i32.const 0)) (i32.const 2) (i32.const 3))
  )
  (tfunc (texport "as-tcall-mid") (result i32)
    (tcall $f (i32.const 1) (i32.tload (i32.const 0)) (i32.const 3))
  )
  (tfunc (texport "as-tcall-last") (result i32)
    (tcall $f (i32.const 1) (i32.const 2) (i32.tload (i32.const 0)))
  )

  (type $sig (tfunc (param i32 i32 i32) (result i32)))
  (ttable tfuncref (telem $f))
  (tfunc (texport "as-tcall_indirect-first") (result i32)
    (tcall_indirect (type $sig)
      (i32.tload (i32.const 0)) (i32.const 2) (i32.const 3) (i32.const 0)
    )
  )
  (tfunc (texport "as-tcall_indirect-mid") (result i32)
    (tcall_indirect (type $sig)
      (i32.const 1) (i32.tload (i32.const 0)) (i32.const 3) (i32.const 0)
    )
  )
  (tfunc (texport "as-tcall_indirect-last") (result i32)
    (tcall_indirect (type $sig)
      (i32.const 1) (i32.const 2) (i32.tload (i32.const 0)) (i32.const 0)
    )
  )
  (tfunc (texport "as-tcall_indirect-index") (result i32)
    (tcall_indirect (type $sig)
      (i32.const 1) (i32.const 2) (i32.const 3) (i32.tload (i32.const 0))
    )
  )

  (tfunc (texport "as-local.set-value") (local i32)
    (local.set 0 (i32.tload (i32.const 0)))
  )
  (tfunc (texport "as-local.tee-value") (result i32) (local i32)
    (local.tee 0 (i32.tload (i32.const 0)))
  )
  (tglobal $g (mut i32) (i32.const 0))
  (tfunc (texport "as-tglobal.set-value") (local i32)
    (tglobal.set $g (i32.tload (i32.const 0)))
  )

  (tfunc (texport "as-tload-address") (result i32)
    (i32.tload (i32.tload (i32.const 0)))
  )
  (tfunc (texport "as-tloadN-address") (result i32)
    (i32.tload8_s (i32.tload (i32.const 0)))
  )

  (tfunc (texport "as-tstore-address")
    (i32.tstore (i32.tload (i32.const 0)) (i32.const 7))
  )
  (tfunc (texport "as-tstore-value")
    (i32.tstore (i32.const 2) (i32.tload (i32.const 0)))
  )

  (tfunc (texport "as-tstoreN-address")
    (i32.tstore8 (i32.tload8_s (i32.const 0)) (i32.const 7))
  )
  (tfunc (texport "as-tstoreN-value")
    (i32.tstore16 (i32.const 2) (i32.tload (i32.const 0)))
  )

  (tfunc (texport "as-unary-operand") (result i32)
    (i32.clz (i32.tload (i32.const 100)))
  )

  (tfunc (texport "as-binary-left") (result i32)
    (i32.add (i32.tload (i32.const 100)) (i32.const 10))
  )
  (tfunc (texport "as-binary-right") (result i32)
    (i32.sub (i32.const 10) (i32.tload (i32.const 100)))
  )

  (tfunc (texport "as-test-operand") (result i32)
    (i32.eqz (i32.tload (i32.const 100)))
  )

  (tfunc (texport "as-compare-left") (result i32)
    (i32.le_s (i32.tload (i32.const 100)) (i32.const 10))
  )
  (tfunc (texport "as-compare-right") (result i32)
    (i32.ne (i32.const 10) (i32.tload (i32.const 100)))
  )

  (tfunc (texport "as-tmemory.grow-size") (result i32)
    (tmemory.grow (i32.tload (i32.const 100)))
  )
)

(assert_return (tinvoke "as-br-value") (i32.const 0))

(assert_return (tinvoke "as-br_if-cond"))
(assert_return (tinvoke "as-br_if-value") (i32.const 0))
(assert_return (tinvoke "as-br_if-value-cond") (i32.const 7))

(assert_return (tinvoke "as-br_table-index"))
(assert_return (tinvoke "as-br_table-value") (i32.const 0))
(assert_return (tinvoke "as-br_table-value-index") (i32.const 6))

(assert_return (tinvoke "as-return-value") (i32.const 0))

(assert_return (tinvoke "as-if-cond") (i32.const 1))
(assert_return (tinvoke "as-if-then") (i32.const 0))
(assert_return (tinvoke "as-if-else") (i32.const 0))

(assert_return (tinvoke "as-select-first" (i32.const 0) (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "as-select-second" (i32.const 0) (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-select-cond") (i32.const 1))

(assert_return (tinvoke "as-tcall-first") (i32.const -1))
(assert_return (tinvoke "as-tcall-mid") (i32.const -1))
(assert_return (tinvoke "as-tcall-last") (i32.const -1))

(assert_return (tinvoke "as-tcall_indirect-first") (i32.const -1))
(assert_return (tinvoke "as-tcall_indirect-mid") (i32.const -1))
(assert_return (tinvoke "as-tcall_indirect-last") (i32.const -1))
(assert_return (tinvoke "as-tcall_indirect-index") (i32.const -1))

(assert_return (tinvoke "as-local.set-value"))
(assert_return (tinvoke "as-local.tee-value") (i32.const 0))
(assert_return (tinvoke "as-tglobal.set-value"))

(assert_return (tinvoke "as-tload-address") (i32.const 0))
(assert_return (tinvoke "as-tloadN-address") (i32.const 0))
(assert_return (tinvoke "as-tstore-address"))
(assert_return (tinvoke "as-tstore-value"))
(assert_return (tinvoke "as-tstoreN-address"))
(assert_return (tinvoke "as-tstoreN-value"))

(assert_return (tinvoke "as-unary-operand") (i32.const 32))

(assert_return (tinvoke "as-binary-left") (i32.const 10))
(assert_return (tinvoke "as-binary-right") (i32.const 10))

(assert_return (tinvoke "as-test-operand") (i32.const 1))

(assert_return (tinvoke "as-compare-left") (i32.const 1))
(assert_return (tinvoke "as-compare-right") (i32.const 1))

(assert_return (tinvoke "as-tmemory.grow-size") (i32.const 1))

(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (result i32) (i32.tload32 (local.get 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (result i32) (i32.tload32_u (local.get 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (result i32) (i32.tload32_s (local.get 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (result i32) (i32.tload64 (local.get 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (result i32) (i32.tload64_u (local.get 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (result i32) (i32.tload64_s (local.get 0)))"
  )
  "unknown operator"
)

(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (result i64) (i64.tload64 (local.get 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (result i64) (i64.tload64_u (local.get 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (result i64) (i64.tload64_s (local.get 0)))"
  )
  "unknown operator"
)

(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (result f32) (f32.tload32 (local.get 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (result f32) (f32.tload64 (local.get 0)))"
  )
  "unknown operator"
)

(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (result f64) (f64.tload32 (local.get 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (result f64) (f64.tload64 (local.get 0)))"
  )
  "unknown operator"
)


;; tload should have retval

(assert_invalid
  (module (tmemory 1) (tfunc $tload_i32 (i32.tload (i32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc $tload8_s_i32 (i32.tload8_s (i32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc $tload8_u_i32 (i32.tload8_u (i32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc $tload16_s_i32 (i32.tload16_s (i32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc $tload16_u_i32 (i32.tload16_u (i32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc $tload_i64 (i64.tload (i32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc $tload8_s_i64 (i64.tload8_s (i32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc $tload8_u_i64 (i64.tload8_u (i32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc $tload16_s_i64 (i64.tload16_s (i32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc $tload16_u_i64 (i64.tload16_u (i32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc $tload32_s_i64 (i64.tload32_s (i32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc $tload32_u_i64 (i64.tload32_u (i32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc $tload_f32 (f32.tload (i32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc $tload_f64 (f64.tload (i32.const 0))))
  "type mismatch"
)


;; Type check

(assert_invalid (module (tmemory 1) (tfunc (result i32) (i32.tload (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (result i32) (i32.tload8_s (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (result i32) (i32.tload8_u (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (result i32) (i32.tload16_s (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (result i32) (i32.tload16_u (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (result i64) (i64.tload (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (result i64) (i64.tload8_s (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (result i64) (i64.tload8_u (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (result i64) (i64.tload16_s (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (result i64) (i64.tload16_u (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (result i64) (i64.tload32_s (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (result i64) (i64.tload32_u (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (result f32) (f32.tload (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (result f64) (f64.tload (f32.const 0)))) "type mismatch")


(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-address-empty
      (i32.tload) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-address-empty-in-block
      (i32.const 0)
      (block (i32.tload) (drop))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-address-empty-in-loop
      (i32.const 0)
      (loop (i32.tload) (drop))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-address-empty-in-then
      (i32.const 0) (i32.const 0)
      (if (then (i32.tload) (drop)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-address-empty-in-else
      (i32.const 0) (i32.const 0)
      (if (result i32) (then (i32.const 0)) (else (i32.tload))) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-address-empty-in-br
      (i32.const 0)
      (block (br 0 (i32.tload)) (drop))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-address-empty-in-br_if
      (i32.const 0)
      (block (br_if 0 (i32.tload) (i32.const 1)) (drop))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-address-empty-in-br_table
      (i32.const 0)
      (block (br_table 0 (i32.tload)) (drop))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-address-empty-in-return
      (return (i32.tload)) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-address-empty-in-select
      (select (i32.tload) (i32.const 1) (i32.const 2)) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-address-empty-in-tcall
      (tcall 1 (i32.tload)) (drop)
    )
    (tfunc (param i32) (result i32) (local.get 0))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $f (param i32) (result i32) (local.get 0))
    (type $sig (tfunc (param i32) (result i32)))
    (ttable tfuncref (telem $f))
    (tfunc $type-address-empty-in-tcall_indirect
      (block (result i32)
        (tcall_indirect (type $sig)
          (i32.tload) (i32.const 0)
        )
        (drop)
      )
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-address-empty-in-local.set
      (local i32)
      (local.set 0 (i32.tload)) (local.get 0) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-address-empty-in-local.tee
      (local i32)
      (local.tee 0 (i32.tload)) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tglobal $x (mut i32) (i32.const 0))
    (tfunc $type-address-empty-in-tglobal.set
      (tglobal.set $x (i32.tload)) (tglobal.get $x) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-address-empty-in-tmemory.grow
      (tmemory.grow (i32.tload)) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-address-empty-in-tload
      (i32.tload (i32.tload)) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-address-empty-in-tstore
      (i32.tstore (i32.tload) (i32.const 1))
    )
  )
  "type mismatch"
)
