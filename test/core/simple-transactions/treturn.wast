;; Test `return` operator

(module
  ;; Auxiliary definition
  (tfunc $dummy)

  (tfunc (texport "type-i32") (drop (i32.ctz (return))))
  (tfunc (texport "type-i64") (drop (i64.ctz (return))))
  (tfunc (texport "type-f32") (drop (f32.neg (return))))
  (tfunc (texport "type-f64") (drop (f64.neg (return))))

  (tfunc (texport "type-i32-value") (result i32)
    (block (result i32) (i32.ctz (return (i32.const 1))))
  )
  (tfunc (texport "type-i64-value") (result i64)
    (block (result i64) (i64.ctz (return (i64.const 2))))
  )
  (tfunc (texport "type-f32-value") (result f32)
    (block (result f32) (f32.neg (return (f32.const 3))))
  )
  (tfunc (texport "type-f64-value") (result f64)
    (block (result f64) (f64.neg (return (f64.const 4))))
  )

  (tfunc (texport "nullary") (return))
  (tfunc (texport "unary") (result f64) (return (f64.const 3)))

  (tfunc (texport "as-tfunc-first") (result i32)
    (return (i32.const 1)) (i32.const 2)
  )
  (tfunc (texport "as-tfunc-mid") (result i32)
    (tcall $dummy) (return (i32.const 2)) (i32.const 3)
  )
  (tfunc (texport "as-tfunc-last")
    (nop) (tcall $dummy) (return)
  )
  (tfunc (texport "as-tfunc-value") (result i32)
    (nop) (tcall $dummy) (return (i32.const 3))
  )

  (tfunc (texport "as-block-first")
    (block (return) (tcall $dummy))
  )
  (tfunc (texport "as-block-mid")
    (block (tcall $dummy) (return) (tcall $dummy))
  )
  (tfunc (texport "as-block-last")
    (block (nop) (tcall $dummy) (return))
  )
  (tfunc (texport "as-block-value") (result i32)
    (block (result i32) (nop) (tcall $dummy) (return (i32.const 2)))
  )

  (tfunc (texport "as-loop-first") (result i32)
    (loop (result i32) (return (i32.const 3)) (i32.const 2))
  )
  (tfunc (texport "as-loop-mid") (result i32)
    (loop (result i32) (tcall $dummy) (return (i32.const 4)) (i32.const 2))
  )
  (tfunc (texport "as-loop-last") (result i32)
    (loop (result i32) (nop) (tcall $dummy) (return (i32.const 5)))
  )

  (tfunc (texport "as-br-value") (result i32)
    (block (result i32) (br 0 (return (i32.const 9))))
  )

  (tfunc (texport "as-br_if-cond")
    (block (br_if 0 (return)))
  )
  (tfunc (texport "as-br_if-value") (result i32)
    (block (result i32)
      (drop (br_if 0 (return (i32.const 8)) (i32.const 1))) (i32.const 7)
    )
  )
  (tfunc (texport "as-br_if-value-cond") (result i32)
    (block (result i32)
      (drop (br_if 0 (i32.const 6) (return (i32.const 9)))) (i32.const 7)
    )
  )

  (tfunc (texport "as-br_table-index") (result i64)
    (block (br_table 0 0 0 (return (i64.const 9)))) (i64.const -1)
  )
  (tfunc (texport "as-br_table-value") (result i32)
    (block (result i32)
      (br_table 0 0 0 (return (i32.const 10)) (i32.const 1)) (i32.const 7)
    )
  )
  (tfunc (texport "as-br_table-value-index") (result i32)
    (block (result i32)
      (br_table 0 0 (i32.const 6) (return (i32.const 11))) (i32.const 7)
    )
  )

  (tfunc (texport "as-return-value") (result i64)
    (return (return (i64.const 7)))
  )

  (tfunc (texport "as-if-cond") (result i32)
    (if (result i32)
      (return (i32.const 2)) (then (i32.const 0)) (else (i32.const 1))
    )
  )
  (tfunc (texport "as-if-then") (param i32 i32) (result i32)
    (if (result i32)
      (local.get 0) (then (return (i32.const 3))) (else (local.get 1))
    )
  )
  (tfunc (texport "as-if-else") (param i32 i32) (result i32)
    (if (result i32)
      (local.get 0) (then (local.get 1)) (else (return (i32.const 4)))
    )
  )

  (tfunc (texport "as-select-first") (param i32 i32) (result i32)
    (select (return (i32.const 5)) (local.get 0) (local.get 1))
  )
  (tfunc (texport "as-select-second") (param i32 i32) (result i32)
    (select (local.get 0) (return (i32.const 6)) (local.get 1))
  )
  (tfunc (texport "as-select-cond") (result i32)
    (select (i32.const 0) (i32.const 1) (return (i32.const 7)))
  )

  (tfunc $f (param i32 i32 i32) (result i32) (i32.const -1))
  (tfunc (texport "as-tcall-first") (result i32)
    (tcall $f (return (i32.const 12)) (i32.const 2) (i32.const 3))
  )
  (tfunc (texport "as-tcall-mid") (result i32)
    (tcall $f (i32.const 1) (return (i32.const 13)) (i32.const 3))
  )
  (tfunc (texport "as-tcall-last") (result i32)
    (tcall $f (i32.const 1) (i32.const 2) (return (i32.const 14)))
  )

  (type $sig (tfunc (param i32 i32 i32) (result i32)))
  (ttable tfuncref (telem $f))
  (tfunc (texport "as-tcall_indirect-tfunc") (result i32)
    (tcall_indirect (type $sig)
      (return (i32.const 20)) (i32.const 1) (i32.const 2) (i32.const 3)
    )
  )
  (tfunc (texport "as-tcall_indirect-first") (result i32)
    (tcall_indirect (type $sig)
      (i32.const 0) (return (i32.const 21)) (i32.const 2) (i32.const 3)
    )
  )
  (tfunc (texport "as-tcall_indirect-mid") (result i32)
    (tcall_indirect (type $sig)
      (i32.const 0) (i32.const 1) (return (i32.const 22)) (i32.const 3)
    )
  )
  (tfunc (texport "as-tcall_indirect-last") (result i32)
    (tcall_indirect (type $sig)
      (i32.const 0) (i32.const 1) (i32.const 2) (return (i32.const 23))
    )
  )

  (tfunc (texport "as-local.set-value") (result i32) (local f32)
    (local.set 0 (return (i32.const 17))) (i32.const -1)
  )
  (tfunc (texport "as-local.tee-value") (result i32) (local i32)
    (local.tee 0 (return (i32.const 1)))
  )
  (tglobal $a (mut i32) (i32.const 0))
  (tfunc (texport "as-tglobal.set-value") (result i32)
    (tglobal.set $a (return (i32.const 1)))
  )

  (tmemory 1)
  (tfunc (texport "as-tload-address") (result f32)
    (f32.tload (return (f32.const 1.7)))
  )
  (tfunc (texport "as-tloadN-address") (result i64)
    (i64.tload8_s (return (i64.const 30)))
  )

  (tfunc (texport "as-tstore-address") (result i32)
    (f64.tstore (return (i32.const 30)) (f64.const 7)) (i32.const -1)
  )
  (tfunc (texport "as-tstore-value") (result i32)
    (i64.tstore (i32.const 2) (return (i32.const 31))) (i32.const -1)
  )

  (tfunc (texport "as-tstoreN-address") (result i32)
    (i32.tstore8 (return (i32.const 32)) (i32.const 7)) (i32.const -1)
  )
  (tfunc (texport "as-tstoreN-value") (result i32)
    (i64.tstore16 (i32.const 2) (return (i32.const 33))) (i32.const -1)
  )

  (tfunc (texport "as-unary-operand") (result f32)
    (f32.neg (return (f32.const 3.4)))
  )

  (tfunc (texport "as-binary-left") (result i32)
    (i32.add (return (i32.const 3)) (i32.const 10))
  )
  (tfunc (texport "as-binary-right") (result i64)
    (i64.sub (i64.const 10) (return (i64.const 45)))
  )

  (tfunc (texport "as-test-operand") (result i32)
    (i32.eqz (return (i32.const 44)))
  )

  (tfunc (texport "as-compare-left") (result i32)
    (f64.le (return (i32.const 43)) (f64.const 10))
  )
  (tfunc (texport "as-compare-right") (result i32)
    (f32.ne (f32.const 10) (return (i32.const 42)))
  )

  (tfunc (texport "as-convert-operand") (result i32)
    (i32.wrap_i64 (return (i32.const 41)))
  )

  (tfunc (texport "as-tmemory.grow-size") (result i32)
    (tmemory.grow (return (i32.const 40)))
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

(assert_return (tinvoke "nullary"))
(assert_return (tinvoke "unary") (f64.const 3))

(assert_return (tinvoke "as-tfunc-first") (i32.const 1))
(assert_return (tinvoke "as-tfunc-mid") (i32.const 2))
(assert_return (tinvoke "as-tfunc-last"))
(assert_return (tinvoke "as-tfunc-value") (i32.const 3))

(assert_return (tinvoke "as-block-first"))
(assert_return (tinvoke "as-block-mid"))
(assert_return (tinvoke "as-block-last"))
(assert_return (tinvoke "as-block-value") (i32.const 2))

(assert_return (tinvoke "as-loop-first") (i32.const 3))
(assert_return (tinvoke "as-loop-mid") (i32.const 4))
(assert_return (tinvoke "as-loop-last") (i32.const 5))

(assert_return (tinvoke "as-br-value") (i32.const 9))

(assert_return (tinvoke "as-br_if-cond"))
(assert_return (tinvoke "as-br_if-value") (i32.const 8))
(assert_return (tinvoke "as-br_if-value-cond") (i32.const 9))

(assert_return (tinvoke "as-br_table-index") (i64.const 9))
(assert_return (tinvoke "as-br_table-value") (i32.const 10))
(assert_return (tinvoke "as-br_table-value-index") (i32.const 11))

(assert_return (tinvoke "as-return-value") (i64.const 7))

(assert_return (tinvoke "as-if-cond") (i32.const 2))
(assert_return (tinvoke "as-if-then" (i32.const 1) (i32.const 6)) (i32.const 3))
(assert_return (tinvoke "as-if-then" (i32.const 0) (i32.const 6)) (i32.const 6))
(assert_return (tinvoke "as-if-else" (i32.const 0) (i32.const 6)) (i32.const 4))
(assert_return (tinvoke "as-if-else" (i32.const 1) (i32.const 6)) (i32.const 6))

(assert_return (tinvoke "as-select-first" (i32.const 0) (i32.const 6)) (i32.const 5))
(assert_return (tinvoke "as-select-first" (i32.const 1) (i32.const 6)) (i32.const 5))
(assert_return (tinvoke "as-select-second" (i32.const 0) (i32.const 6)) (i32.const 6))
(assert_return (tinvoke "as-select-second" (i32.const 1) (i32.const 6)) (i32.const 6))
(assert_return (tinvoke "as-select-cond") (i32.const 7))

(assert_return (tinvoke "as-tcall-first") (i32.const 12))
(assert_return (tinvoke "as-tcall-mid") (i32.const 13))
(assert_return (tinvoke "as-tcall-last") (i32.const 14))

(assert_return (tinvoke "as-tcall_indirect-tfunc") (i32.const 20))
(assert_return (tinvoke "as-tcall_indirect-first") (i32.const 21))
(assert_return (tinvoke "as-tcall_indirect-mid") (i32.const 22))
(assert_return (tinvoke "as-tcall_indirect-last") (i32.const 23))

(assert_return (tinvoke "as-local.set-value") (i32.const 17))
(assert_return (tinvoke "as-local.tee-value") (i32.const 1))
(assert_return (tinvoke "as-tglobal.set-value") (i32.const 1))

(assert_return (tinvoke "as-tload-address") (f32.const 1.7))
(assert_return (tinvoke "as-tloadN-address") (i64.const 30))

(assert_return (tinvoke "as-tstore-address") (i32.const 30))
(assert_return (tinvoke "as-tstore-value") (i32.const 31))
(assert_return (tinvoke "as-tstoreN-address") (i32.const 32))
(assert_return (tinvoke "as-tstoreN-value") (i32.const 33))

(assert_return (tinvoke "as-unary-operand") (f32.const 3.4))

(assert_return (tinvoke "as-binary-left") (i32.const 3))
(assert_return (tinvoke "as-binary-right") (i64.const 45))

(assert_return (tinvoke "as-test-operand") (i32.const 44))

(assert_return (tinvoke "as-compare-left") (i32.const 43))
(assert_return (tinvoke "as-compare-right") (i32.const 42))

(assert_return (tinvoke "as-convert-operand") (i32.const 41))

(assert_return (tinvoke "as-tmemory.grow-size") (i32.const 40))

(assert_invalid
  (module (tfunc $type-value-empty-vs-num (result i32) (return)))
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-value-empty-vs-num-in-block (result i32)
      (i32.const 0)
      (block (return))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-value-empty-vs-num-in-loop (result i32)
      (i32.const 0)
      (loop (return))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-value-empty-vs-num-in-then (result i32)
      (i32.const 0) (i32.const 0)
      (if (then (return)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-value-empty-vs-num-in-else (result i32)
      (i32.const 0) (i32.const 0)
      (if (result i32) (then (i32.const 0)) (else (return))) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-value-empty-vs-num-in-br (result i32)
      (i32.const 0)
      (block (br 0 (return)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-value-empty-vs-num-in-br_if (result i32)
      (i32.const 0)
      (block (br_if 0 (return) (i32.const 1)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-value-empty-vs-num-in-br_table (result i32)
      (i32.const 0)
      (block (br_table 0 (return)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-value-empty-vs-num-in-return (result i32)
      (return (return))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-value-empty-vs-num-in-select (result i32)
      (select (return) (i32.const 1) (i32.const 2))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-value-empty-vs-num-in-tcall (result i32)
      (tcall 1 (return))
    )
    (tfunc (param i32) (result i32) (local.get 0))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $f (param i32) (result i32) (local.get 0))
    (type $sig (tfunc (param i32) (result i32)))
    (ttable tfuncref (telem $f))
    (tfunc $type-value-empty-vs-num-in-tcall_indirect (result i32)
      (block (result i32)
        (tcall_indirect (type $sig)
          (return) (i32.const 0)
        )
      )
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-value-empty-vs-num-in-local.set (result i32)
      (local i32)
      (local.set 0 (return)) (local.get 0)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-value-empty-vs-num-in-local.tee (result i32)
      (local i32)
      (local.tee 0 (return))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tglobal $x (mut i32) (i32.const 0))
    (tfunc $type-value-empty-vs-num-in-tglobal.set (result i32)
      (tglobal.set $x (return)) (tglobal.get $x)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-value-empty-vs-num-in-tmemory.grow (result i32)
      (tmemory.grow (return))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-value-empty-vs-num-in-tload (result i32)
      (i32.tload (return))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-value-empty-vs-num-in-tstore (result i32)
      (i32.tstore (return) (i32.const 1))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-value-void-vs-num (result f64) (return (nop))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-value-num-vs-num (result f64) (return (i64.const 1))))
  "type mismatch"
)

