;; Test `br_if` operator

(module
  (tfunc $dummy)

  (tfunc (texport "type-i32")
    (block (drop (i32.ctz (br_if 0 (i32.const 0) (i32.const 1)))))
  )
  (tfunc (texport "type-i64")
    (block (drop (i64.ctz (br_if 0 (i64.const 0) (i32.const 1)))))
  )
  (tfunc (texport "type-f32")
    (block (drop (f32.neg (br_if 0 (f32.const 0) (i32.const 1)))))
  )
  (tfunc (texport "type-f64")
    (block (drop (f64.neg (br_if 0 (f64.const 0) (i32.const 1)))))
  )

  (tfunc (texport "type-i32-value") (result i32)
    (block (result i32) (i32.ctz (br_if 0 (i32.const 1) (i32.const 1))))
  )
  (tfunc (texport "type-i64-value") (result i64)
    (block (result i64) (i64.ctz (br_if 0 (i64.const 2) (i32.const 1))))
  )
  (tfunc (texport "type-f32-value") (result f32)
    (block (result f32) (f32.neg (br_if 0 (f32.const 3) (i32.const 1))))
  )
  (tfunc (texport "type-f64-value") (result f64)
    (block (result f64) (f64.neg (br_if 0 (f64.const 4) (i32.const 1))))
  )

  (tfunc (texport "as-block-first") (param i32) (result i32)
    (block (br_if 0 (local.get 0)) (return (i32.const 2))) (i32.const 3)
  )
  (tfunc (texport "as-block-mid") (param i32) (result i32)
    (block (tcall $dummy) (br_if 0 (local.get 0)) (return (i32.const 2)))
    (i32.const 3)
  )
  (tfunc (texport "as-block-last") (param i32)
    (block (tcall $dummy) (tcall $dummy) (br_if 0 (local.get 0)))
  )
  (tfunc (texport "as-block-first-value") (param i32) (result i32)
    (block (result i32)
      (drop (br_if 0 (i32.const 10) (local.get 0))) (return (i32.const 11))
    )
  )
  (tfunc (texport "as-block-mid-value") (param i32) (result i32)
    (block (result i32)
      (tcall $dummy)
      (drop (br_if 0 (i32.const 20) (local.get 0)))
      (return (i32.const 21))
    )
  )
  (tfunc (texport "as-block-last-value") (param i32) (result i32)
    (block (result i32)
      (tcall $dummy) (tcall $dummy) (br_if 0 (i32.const 11) (local.get 0))
    )
  )

  (tfunc (texport "as-loop-first") (param i32) (result i32)
    (block (loop (br_if 1 (local.get 0)) (return (i32.const 2)))) (i32.const 3)
  )
  (tfunc (texport "as-loop-mid") (param i32) (result i32)
    (block (loop (tcall $dummy) (br_if 1 (local.get 0)) (return (i32.const 2))))
    (i32.const 4)
  )
  (tfunc (texport "as-loop-last") (param i32)
    (loop (tcall $dummy) (br_if 1 (local.get 0)))
  )

  (tfunc (texport "as-br-value") (result i32)
    (block (result i32) (br 0 (br_if 0 (i32.const 1) (i32.const 2))))
  )

  (tfunc (texport "as-br_if-cond")
    (block (br_if 0 (br_if 0 (i32.const 1) (i32.const 1))))
  )
  (tfunc (texport "as-br_if-value") (result i32)
    (block (result i32)
      (drop (br_if 0 (br_if 0 (i32.const 1) (i32.const 2)) (i32.const 3)))
      (i32.const 4)
    )
  )
  (tfunc (texport "as-br_if-value-cond") (param i32) (result i32)
    (block (result i32)
      (drop (br_if 0 (i32.const 2) (br_if 0 (i32.const 1) (local.get 0))))
      (i32.const 4)
    )
  )

  (tfunc (texport "as-br_table-index")
    (block (br_table 0 0 0 (br_if 0 (i32.const 1) (i32.const 2))))
  )
  (tfunc (texport "as-br_table-value") (result i32)
    (block (result i32)
      (br_table 0 0 0 (br_if 0 (i32.const 1) (i32.const 2)) (i32.const 3)) (i32.const 4)
    )
  )
  (tfunc (texport "as-br_table-value-index") (result i32)
    (block (result i32)
      (br_table 0 0 (i32.const 2) (br_if 0 (i32.const 1) (i32.const 3))) (i32.const 4)
    )
  )
  (tfunc (texport "as-return-value") (result i64)
    (block (result i64) (return (br_if 0 (i64.const 1) (i32.const 2))))
  )

  (tfunc (texport "as-if-cond") (param i32) (result i32)
    (block (result i32)
      (if (result i32)
        (br_if 0 (i32.const 1) (local.get 0))
        (then (i32.const 2))
        (else (i32.const 3))
      )
    )
  )
  (tfunc (texport "as-if-then") (param i32 i32)
    (block
      (if (local.get 0) (then (br_if 1 (local.get 1))) (else (tcall $dummy)))
    )
  )
  (tfunc (texport "as-if-else") (param i32 i32)
    (block
      (if (local.get 0) (then (tcall $dummy)) (else (br_if 1 (local.get 1))))
    )
  )

  (tfunc (texport "as-select-first") (param i32) (result i32)
    (block (result i32)
      (select (br_if 0 (i32.const 3) (i32.const 10)) (i32.const 2) (local.get 0))
    )
  )
  (tfunc (texport "as-select-second") (param i32) (result i32)
    (block (result i32)
      (select (i32.const 1) (br_if 0 (i32.const 3) (i32.const 10)) (local.get 0))
    )
  )
  (tfunc (texport "as-select-cond") (result i32)
    (block (result i32)
      (select (i32.const 1) (i32.const 2) (br_if 0 (i32.const 3) (i32.const 10)))
    )
  )

 (tfunc $f (param i32 i32 i32) (result i32) (i32.const -1))
  (tfunc (texport "as-tcall-first") (result i32)
    (block (result i32)
      (tcall $f
        (br_if 0 (i32.const 12) (i32.const 1)) (i32.const 2) (i32.const 3)
      )
    )
  )
  (tfunc (texport "as-tcall-mid") (result i32)
    (block (result i32)
      (tcall $f
        (i32.const 1) (br_if 0 (i32.const 13) (i32.const 1)) (i32.const 3)
      )
    )
  )
  (tfunc (texport "as-tcall-last") (result i32)
    (block (result i32)
      (tcall $f
        (i32.const 1) (i32.const 2) (br_if 0 (i32.const 14) (i32.const 1))
      )
    )
  )

  (tfunc $tfunc (param i32 i32 i32) (result i32) (local.get 0))
  (type $check (tfunc (param i32 i32 i32) (result i32)))
  (ttable tfuncref (telem $tfunc))
  (tfunc (texport "as-tcall_indirect-tfunc") (result i32)
    (block (result i32)
      (tcall_indirect (type $check)
        (br_if 0 (i32.const 4) (i32.const 10))
        (i32.const 1) (i32.const 2) (i32.const 0)
      )
    )
  )

  (tfunc (texport "as-tcall_indirect-first") (result i32)
    (block (result i32)
      (tcall_indirect (type $check)
        (i32.const 1) (br_if 0 (i32.const 4) (i32.const 10)) (i32.const 2) (i32.const 0)
      )
    )
  )
  (tfunc (texport "as-tcall_indirect-mid") (result i32)
    (block (result i32)
      (tcall_indirect (type $check)
        (i32.const 1) (i32.const 2) (br_if 0 (i32.const 4) (i32.const 10)) (i32.const 0)
      )
    )
  )
  (tfunc (texport "as-tcall_indirect-last") (result i32)
    (block (result i32)
      (tcall_indirect (type $check)
        (i32.const 1) (i32.const 2) (i32.const 3) (br_if 0 (i32.const 4) (i32.const 10))
      )
    )
  )

  (tfunc (texport "as-local.set-value") (param i32) (result i32)
    (local i32)
    (block (result i32)
      (local.set 0 (br_if 0 (i32.const 17) (local.get 0)))
      (i32.const -1)
    )
  )
  (tfunc (texport "as-local.tee-value") (param i32) (result i32)
    (block (result i32)
      (local.tee 0 (br_if 0 (i32.const 1) (local.get 0)))
      (return (i32.const -1))
    )
  )
  (tglobal $a (mut i32) (i32.const 10))
  (tfunc (texport "as-tglobal.set-value") (param i32) (result i32)
    (block (result i32)
      (tglobal.set $a (br_if 0 (i32.const 1) (local.get 0)))
      (return (i32.const -1))
    )
  )

  (tmemory 1)
  (tfunc (texport "as-tload-address") (result i32)
    (block (result i32) (i32.tload (br_if 0 (i32.const 1) (i32.const 1))))
  )
  (tfunc (texport "as-tloadN-address") (result i32)
    (block (result i32) (i32.tload8_s (br_if 0 (i32.const 30) (i32.const 1))))
  )

  (tfunc (texport "as-tstore-address") (result i32)
    (block (result i32)
      (i32.tstore (br_if 0 (i32.const 30) (i32.const 1)) (i32.const 7)) (i32.const -1)
    )
  )
  (tfunc (texport "as-tstore-value") (result i32)
    (block (result i32)
      (i32.tstore (i32.const 2) (br_if 0 (i32.const 31) (i32.const 1))) (i32.const -1)
    )
  )

  (tfunc (texport "as-tstoreN-address") (result i32)
    (block (result i32)
      (i32.tstore8 (br_if 0 (i32.const 32) (i32.const 1)) (i32.const 7)) (i32.const -1)
    )
  )
  (tfunc (texport "as-tstoreN-value") (result i32)
    (block (result i32)
      (i32.tstore16 (i32.const 2) (br_if 0 (i32.const 33) (i32.const 1))) (i32.const -1)
    )
  )

  (tfunc (texport "as-unary-operand") (result f64)
    (block (result f64) (f64.neg (br_if 0 (f64.const 1.0) (i32.const 1))))
  )
  (tfunc (texport "as-binary-left") (result i32)
    (block (result i32) (i32.add (br_if 0 (i32.const 1) (i32.const 1)) (i32.const 10)))
  )
  (tfunc (texport "as-binary-right") (result i32)
    (block (result i32) (i32.sub (i32.const 10) (br_if 0 (i32.const 1) (i32.const 1))))
  )
  (tfunc (texport "as-test-operand") (result i32)
    (block (result i32) (i32.eqz (br_if 0 (i32.const 0) (i32.const 1))))
  )
  (tfunc (texport "as-compare-left") (result i32)
    (block (result i32) (i32.le_u (br_if 0 (i32.const 1) (i32.const 1)) (i32.const 10)))
  )
  (tfunc (texport "as-compare-right") (result i32)
    (block (result i32) (i32.ne (i32.const 10) (br_if 0 (i32.const 1) (i32.const 42))))
  )

  (tfunc (texport "as-tmemory.grow-size") (result i32)
    (block (result i32) (tmemory.grow (br_if 0 (i32.const 1) (i32.const 1))))
  )

  (tfunc (texport "nested-block-value") (param i32) (result i32)
    (i32.add
      (i32.const 1)
      (block (result i32)
        (drop (i32.const 2))
        (i32.add
          (i32.const 4)
          (block (result i32)
            (drop (br_if 1 (i32.const 8) (local.get 0)))
            (i32.const 16)
          )
        )
      )
    )
  )

  (tfunc (texport "nested-br-value") (param i32) (result i32)
    (i32.add
      (i32.const 1)
      (block (result i32)
        (drop (i32.const 2))
        (br 0
          (block (result i32)
            (drop (br_if 1 (i32.const 8) (local.get 0))) (i32.const 4)
          )
        )
        (i32.const 16)
      )
    )
  )

  (tfunc (texport "nested-br_if-value") (param i32) (result i32)
    (i32.add
      (i32.const 1)
      (block (result i32)
        (drop (i32.const 2))
        (drop (br_if 0
          (block (result i32)
            (drop (br_if 1 (i32.const 8) (local.get 0))) (i32.const 4)
          )
          (i32.const 1)
        ))
        (i32.const 16)
      )
    )
  )

  (tfunc (texport "nested-br_if-value-cond") (param i32) (result i32)
    (i32.add
      (i32.const 1)
      (block (result i32)
        (drop (i32.const 2))
        (drop (br_if 0
          (i32.const 4)
          (block (result i32)
            (drop (br_if 1 (i32.const 8) (local.get 0))) (i32.const 1)
          )
        ))
        (i32.const 16)
      )
    )
  )

  (tfunc (texport "nested-br_table-value") (param i32) (result i32)
    (i32.add
      (i32.const 1)
      (block (result i32)
        (drop (i32.const 2))
        (br_table 0
          (block (result i32)
            (drop (br_if 1 (i32.const 8) (local.get 0))) (i32.const 4)
          )
          (i32.const 1)
        )
        (i32.const 16)
      )
    )
  )

  (tfunc (texport "nested-br_table-value-index") (param i32) (result i32)
    (i32.add
      (i32.const 1)
      (block (result i32)
        (drop (i32.const 2))
        (br_table 0
          (i32.const 4)
          (block (result i32)
            (drop (br_if 1 (i32.const 8) (local.get 0))) (i32.const 1)
          )
        )
        (i32.const 16)
      )
    )
  )

)

(assert_return (tinvoke "type-i32"))
(assert_return (tinvoke "type-i64"))
(assert_return (tinvoke "type-f32"))
(assert_return (tinvoke "type-f64"))

(assert_return (tinvoke "type-i32-value") (i32.const 1))
(assert_return (tinvoke "type-i64-value") (i64.const 2))
(assert_return (tinvoke "type-f32-value") (f32.const 3))
(assert_return (tinvoke "type-f64-value") (f64.const 4))

(assert_return (tinvoke "as-block-first" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-block-first" (i32.const 1)) (i32.const 3))
(assert_return (tinvoke "as-block-mid" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-block-mid" (i32.const 1)) (i32.const 3))
(assert_return (tinvoke "as-block-last" (i32.const 0)))
(assert_return (tinvoke "as-block-last" (i32.const 1)))

(assert_return (tinvoke "as-block-first-value" (i32.const 0)) (i32.const 11))
(assert_return (tinvoke "as-block-first-value" (i32.const 1)) (i32.const 10))
(assert_return (tinvoke "as-block-mid-value" (i32.const 0)) (i32.const 21))
(assert_return (tinvoke "as-block-mid-value" (i32.const 1)) (i32.const 20))
(assert_return (tinvoke "as-block-last-value" (i32.const 0)) (i32.const 11))
(assert_return (tinvoke "as-block-last-value" (i32.const 1)) (i32.const 11))

(assert_return (tinvoke "as-loop-first" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-loop-first" (i32.const 1)) (i32.const 3))
(assert_return (tinvoke "as-loop-mid" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-loop-mid" (i32.const 1)) (i32.const 4))
(assert_return (tinvoke "as-loop-last" (i32.const 0)))
(assert_return (tinvoke "as-loop-last" (i32.const 1)))

(assert_return (tinvoke "as-br-value") (i32.const 1))

(assert_return (tinvoke "as-br_if-cond"))
(assert_return (tinvoke "as-br_if-value") (i32.const 1))
(assert_return (tinvoke "as-br_if-value-cond" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-br_if-value-cond" (i32.const 1)) (i32.const 1))

(assert_return (tinvoke "as-br_table-index"))
(assert_return (tinvoke "as-br_table-value") (i32.const 1))
(assert_return (tinvoke "as-br_table-value-index") (i32.const 1))

(assert_return (tinvoke "as-return-value") (i64.const 1))

(assert_return (tinvoke "as-if-cond" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-if-cond" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-if-then" (i32.const 0) (i32.const 0)))
(assert_return (tinvoke "as-if-then" (i32.const 4) (i32.const 0)))
(assert_return (tinvoke "as-if-then" (i32.const 0) (i32.const 1)))
(assert_return (tinvoke "as-if-then" (i32.const 4) (i32.const 1)))
(assert_return (tinvoke "as-if-else" (i32.const 0) (i32.const 0)))
(assert_return (tinvoke "as-if-else" (i32.const 3) (i32.const 0)))
(assert_return (tinvoke "as-if-else" (i32.const 0) (i32.const 1)))
(assert_return (tinvoke "as-if-else" (i32.const 3) (i32.const 1)))

(assert_return (tinvoke "as-select-first" (i32.const 0)) (i32.const 3))
(assert_return (tinvoke "as-select-first" (i32.const 1)) (i32.const 3))
(assert_return (tinvoke "as-select-second" (i32.const 0)) (i32.const 3))
(assert_return (tinvoke "as-select-second" (i32.const 1)) (i32.const 3))
(assert_return (tinvoke "as-select-cond") (i32.const 3))

(assert_return (tinvoke "as-tcall-first") (i32.const 12))
(assert_return (tinvoke "as-tcall-mid") (i32.const 13))
(assert_return (tinvoke "as-tcall-last") (i32.const 14))

(assert_return (tinvoke "as-tcall_indirect-tfunc") (i32.const 4))
(assert_return (tinvoke "as-tcall_indirect-first") (i32.const 4))
(assert_return (tinvoke "as-tcall_indirect-mid") (i32.const 4))
(assert_return (tinvoke "as-tcall_indirect-last") (i32.const 4))

(assert_return (tinvoke "as-local.set-value" (i32.const 0)) (i32.const -1))
(assert_return (tinvoke "as-local.set-value" (i32.const 1)) (i32.const 17))

(assert_return (tinvoke "as-local.tee-value" (i32.const 0)) (i32.const -1))
(assert_return (tinvoke "as-local.tee-value" (i32.const 1)) (i32.const 1))

(assert_return (tinvoke "as-tglobal.set-value" (i32.const 0)) (i32.const -1))
(assert_return (tinvoke "as-tglobal.set-value" (i32.const 1)) (i32.const 1))

(assert_return (tinvoke "as-tload-address") (i32.const 1))
(assert_return (tinvoke "as-tloadN-address") (i32.const 30))

(assert_return (tinvoke "as-tstore-address") (i32.const 30))
(assert_return (tinvoke "as-tstore-value") (i32.const 31))
(assert_return (tinvoke "as-tstoreN-address") (i32.const 32))
(assert_return (tinvoke "as-tstoreN-value") (i32.const 33))

(assert_return (tinvoke "as-unary-operand") (f64.const 1.0))
(assert_return (tinvoke "as-binary-left") (i32.const 1))
(assert_return (tinvoke "as-binary-right") (i32.const 1))
(assert_return (tinvoke "as-test-operand") (i32.const 0))
(assert_return (tinvoke "as-compare-left") (i32.const 1))
(assert_return (tinvoke "as-compare-right") (i32.const 1))
(assert_return (tinvoke "as-tmemory.grow-size") (i32.const 1))

(assert_return (tinvoke "nested-block-value" (i32.const 0)) (i32.const 21))
(assert_return (tinvoke "nested-block-value" (i32.const 1)) (i32.const 9))
(assert_return (tinvoke "nested-br-value" (i32.const 0)) (i32.const 5))
(assert_return (tinvoke "nested-br-value" (i32.const 1)) (i32.const 9))
(assert_return (tinvoke "nested-br_if-value" (i32.const 0)) (i32.const 5))
(assert_return (tinvoke "nested-br_if-value" (i32.const 1)) (i32.const 9))
(assert_return (tinvoke "nested-br_if-value-cond" (i32.const 0)) (i32.const 5))
(assert_return (tinvoke "nested-br_if-value-cond" (i32.const 1)) (i32.const 9))
(assert_return (tinvoke "nested-br_table-value" (i32.const 0)) (i32.const 5))
(assert_return (tinvoke "nested-br_table-value" (i32.const 1)) (i32.const 9))
(assert_return (tinvoke "nested-br_table-value-index" (i32.const 0)) (i32.const 5))
(assert_return (tinvoke "nested-br_table-value-index" (i32.const 1)) (i32.const 9))

(assert_invalid
  (module (tfunc $type-false-i32 (block (i32.ctz (br_if 0 (i32.const 0))))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-false-i64 (block (i64.ctz (br_if 0 (i32.const 0))))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-false-f32 (block (f32.neg (br_if 0 (i32.const 0))))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-false-f64 (block (f64.neg (br_if 0 (i32.const 0))))))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-true-i32 (block (i32.ctz (br_if 0 (i32.const 1))))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-true-i64 (block (i64.ctz (br_if 0 (i64.const 1))))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-true-f32 (block (f32.neg (br_if 0 (f32.const 1))))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-true-f64 (block (f64.neg (br_if 0 (i64.const 1))))))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-false-arg-void-vs-num (result i32)
    (block (result i32) (br_if 0 (i32.const 0)) (i32.const 1))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-true-arg-void-vs-num (result i32)
    (block (result i32) (br_if 0 (i32.const 1)) (i32.const 1))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-false-arg-num-vs-void
    (block (br_if 0 (i32.const 0) (i32.const 0)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-true-arg-num-vs-void
    (block (br_if 0 (i32.const 0) (i32.const 1)))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-false-arg-void-vs-num (result i32)
    (block (result i32) (br_if 0 (nop) (i32.const 0)) (i32.const 1))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-true-arg-void-vs-num (result i32)
    (block (result i32) (br_if 0 (nop) (i32.const 1)) (i32.const 1))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-false-arg-num-vs-num (result i32)
    (block (result i32)
      (drop (br_if 0 (i64.const 1) (i32.const 0))) (i32.const 1)
    )
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-true-arg-num-vs-num (result i32)
    (block (result i32)
      (drop (br_if 0 (i64.const 1) (i32.const 0))) (i32.const 1)
    )
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-cond-empty-vs-i32
    (block (br_if 0))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-cond-void-vs-i32
    (block (br_if 0 (nop)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-cond-num-vs-i32
    (block (br_if 0 (i64.const 0)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-arg-cond-void-vs-i32 (result i32)
    (block (result i32) (br_if 0 (i32.const 0) (nop)) (i32.const 1))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-arg-void-vs-num-nested (result i32)
    (block (result i32) (i32.const 0) (block (br_if 1 (i32.const 1))))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-arg-cond-num-vs-i32 (result i32)
    (block (result i32) (br_if 0 (i32.const 0) (i64.const 0)) (i32.const 1))
  ))
  "type mismatch"
)

(assert_invalid
  (module
    (tfunc $type-1st-cond-empty-in-then
      (block
        (i32.const 0) (i32.const 0)
        (if (result i32) (then (br_if 0)))
      )
      (i32.eqz) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-2nd-cond-empty-in-then
      (block
        (i32.const 0) (i32.const 0)
        (if (result i32) (then (br_if 0 (i32.const 1))))
      )
      (i32.eqz) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-1st-cond-empty-in-return
      (block (result i32)
        (return (br_if 0))
      )
      (i32.eqz) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-2nd-cond-empty-in-return
      (block (result i32)
        (return (br_if 0 (i32.const 1)))
      )
      (i32.eqz) (drop)
    )
  )
  "type mismatch"
)


(assert_invalid
  (module (tfunc $unbound-label (br_if 1 (i32.const 1))))
  "unknown label"
)
(assert_invalid
  (module (tfunc $unbound-nested-label (block (block (br_if 5 (i32.const 1))))))
  "unknown label"
)
(assert_invalid
  (module (tfunc $large-label (br_if 0x10000001 (i32.const 1))))
  "unknown label"
)

