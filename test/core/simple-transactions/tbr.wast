;; Test `br` operator

(module
  ;; Auxiliary definition
  (tfunc $dummy)

  (tfunc (texport "type-i32") (block (drop (i32.ctz (br 0)))))
  (tfunc (texport "type-i64") (block (drop (i64.ctz (br 0)))))
  (tfunc (texport "type-f32") (block (drop (f32.neg (br 0)))))
  (tfunc (texport "type-f64") (block (drop (f64.neg (br 0)))))
  (tfunc (texport "type-i32-i32") (block (drop (i32.add (br 0)))))
  (tfunc (texport "type-i64-i64") (block (drop (i64.add (br 0)))))
  (tfunc (texport "type-f32-f32") (block (drop (f32.add (br 0)))))
  (tfunc (texport "type-f64-f64") (block (drop (f64.add (br 0)))))

  (tfunc (texport "type-i32-value") (result i32)
    (block (result i32) (i32.ctz (br 0 (i32.const 1))))
  )
  (tfunc (texport "type-i64-value") (result i64)
    (block (result i64) (i64.ctz (br 0 (i64.const 2))))
  )
  (tfunc (texport "type-f32-value") (result f32)
    (block (result f32) (f32.neg (br 0 (f32.const 3))))
  )
  (tfunc (texport "type-f64-value") (result f64)
    (block (result f64) (f64.neg (br 0 (f64.const 4))))
  )
  (tfunc (texport "type-f64-f64-value") (result f64 f64)
    (block (result f64 f64)
      (f64.add (br 0 (f64.const 4) (f64.const 5))) (f64.const 6)
    )
  )

  (tfunc (texport "as-block-first")
    (block (br 0) (tcall $dummy))
  )
  (tfunc (texport "as-block-mid")
    (block (tcall $dummy) (br 0) (tcall $dummy))
  )
  (tfunc (texport "as-block-last")
    (block (nop) (tcall $dummy) (br 0))
  )
  (tfunc (texport "as-block-value") (result i32)
    (block (result i32) (nop) (tcall $dummy) (br 0 (i32.const 2)))
  )

  (tfunc (texport "as-loop-first") (result i32)
    (block (result i32) (loop (result i32) (br 1 (i32.const 3)) (i32.const 2)))
  )
  (tfunc (texport "as-loop-mid") (result i32)
    (block (result i32)
      (loop (result i32) (tcall $dummy) (br 1 (i32.const 4)) (i32.const 2))
    )
  )
  (tfunc (texport "as-loop-last") (result i32)
    (block (result i32)
      (loop (result i32) (nop) (tcall $dummy) (br 1 (i32.const 5)))
    )
  )

  (tfunc (texport "as-br-value") (result i32)
    (block (result i32) (br 0 (br 0 (i32.const 9))))
  )

  (tfunc (texport "as-br_if-cond")
    (block (br_if 0 (br 0)))
  )
  (tfunc (texport "as-br_if-value") (result i32)
    (block (result i32)
      (drop (br_if 0 (br 0 (i32.const 8)) (i32.const 1))) (i32.const 7)
    )
  )
  (tfunc (texport "as-br_if-value-cond") (result i32)
    (block (result i32)
      (drop (br_if 0 (i32.const 6) (br 0 (i32.const 9)))) (i32.const 7)
    )
  )

  (tfunc (texport "as-br_table-index")
    (block (br_table 0 0 0 (br 0)))
  )
  (tfunc (texport "as-br_table-value") (result i32)
    (block (result i32)
      (br_table 0 0 0 (br 0 (i32.const 10)) (i32.const 1)) (i32.const 7)
    )
  )
  (tfunc (texport "as-br_table-value-index") (result i32)
    (block (result i32)
      (br_table 0 0 (i32.const 6) (br 0 (i32.const 11))) (i32.const 7)
    )
  )

  (tfunc (texport "as-return-value") (result i64)
    (block (result i64) (return (br 0 (i64.const 7))))
  )
  (tfunc (texport "as-return-values") (result i32 i64)
    (i32.const 2)
    (block (result i64) (return (br 0 (i32.const 1) (i64.const 7))))
  )

  (tfunc (texport "as-if-cond") (result i32)
    (block (result i32)
      (if (result i32) (br 0 (i32.const 2))
        (then (i32.const 0))
        (else (i32.const 1))
      )
    )
  )
  (tfunc (texport "as-if-then") (param i32 i32) (result i32)
    (block (result i32)
      (if (result i32) (local.get 0)
        (then (br 1 (i32.const 3)))
        (else (local.get 1))
      )
    )
  )
  (tfunc (texport "as-if-else") (param i32 i32) (result i32)
    (block (result i32)
      (if (result i32) (local.get 0)
        (then (local.get 1))
        (else (br 1 (i32.const 4)))
      )
    )
  )

  (tfunc (texport "as-select-first") (param i32 i32) (result i32)
    (block (result i32)
      (select (br 0 (i32.const 5)) (local.get 0) (local.get 1))
    )
  )
  (tfunc (texport "as-select-second") (param i32 i32) (result i32)
    (block (result i32)
      (select (local.get 0) (br 0 (i32.const 6)) (local.get 1))
    )
  )
  (tfunc (texport "as-select-cond") (result i32)
    (block (result i32)
      (select (i32.const 0) (i32.const 1) (br 0 (i32.const 7)))
    )
  )
  (tfunc (texport "as-select-all") (result i32)
    (block (result i32) (select (br 0 (i32.const 8))))
  )

  (tfunc $f (param i32 i32 i32) (result i32) (i32.const -1))
  (tfunc (texport "as-tcall-first") (result i32)
    (block (result i32)
      (tcall $f (br 0 (i32.const 12)) (i32.const 2) (i32.const 3))
    )
  )
  (tfunc (texport "as-tcall-mid") (result i32)
    (block (result i32)
      (tcall $f (i32.const 1) (br 0 (i32.const 13)) (i32.const 3))
    )
  )
  (tfunc (texport "as-tcall-last") (result i32)
    (block (result i32)
      (tcall $f (i32.const 1) (i32.const 2) (br 0 (i32.const 14)))
    )
  )
  (tfunc (texport "as-tcall-all") (result i32)
    (block (result i32) (tcall $f (br 0 (i32.const 15))))
  )

  (type $sig (tfunc (param i32 i32 i32) (result i32)))
  (ttable tfuncref (telem $f))
  (tfunc (texport "as-tcall_indirect-tfunc") (result i32)
    (block (result i32)
      (tcall_indirect (type $sig)
        (br 0 (i32.const 20))
        (i32.const 1) (i32.const 2) (i32.const 3)
      )
    )
  )
  (tfunc (texport "as-tcall_indirect-first") (result i32)
    (block (result i32)
      (tcall_indirect (type $sig)
        (i32.const 0)
        (br 0 (i32.const 21)) (i32.const 2) (i32.const 3)
      )
    )
  )
  (tfunc (texport "as-tcall_indirect-mid") (result i32)
    (block (result i32)
      (tcall_indirect (type $sig)
        (i32.const 0)
        (i32.const 1) (br 0 (i32.const 22)) (i32.const 3)
      )
    )
  )
  (tfunc (texport "as-tcall_indirect-last") (result i32)
    (block (result i32)
      (tcall_indirect (type $sig)
        (i32.const 0)
        (i32.const 1) (i32.const 2) (br 0 (i32.const 23))
      )
    )
  )
  (tfunc (texport "as-tcall_indirect-all") (result i32)
    (block (result i32) (tcall_indirect (type $sig) (br 0 (i32.const 24))))
  )

  (tfunc (texport "as-local.set-value") (result i32) (local f32)
    (block (result i32) (local.set 0 (br 0 (i32.const 17))) (i32.const -1))
  )
  (tfunc (texport "as-local.tee-value") (result i32) (local i32)
    (block (result i32) (local.tee 0 (br 0 (i32.const 1))))
  )
  (tglobal $a (mut i32) (i32.const 10))
  (tfunc (texport "as-tglobal.set-value") (result i32)
    (block (result i32) (tglobal.set $a (br 0 (i32.const 1))))
  )

  (tmemory 1)
  (tfunc (texport "as-tload-address") (result f32)
    (block (result f32) (f32.tload (br 0 (f32.const 1.7))))
  )
  (tfunc (texport "as-tloadN-address") (result i64)
    (block (result i64) (i64.tload8_s (br 0 (i64.const 30))))
  )

  (tfunc (texport "as-tstore-address") (result i32)
    (block (result i32)
      (f64.tstore (br 0 (i32.const 30)) (f64.const 7)) (i32.const -1)
    )
  )
  (tfunc (texport "as-tstore-value") (result i32)
    (block (result i32)
      (i64.tstore (i32.const 2) (br 0 (i32.const 31))) (i32.const -1)
    )
  )
  (tfunc (texport "as-tstore-both") (result i32)
    (block (result i32)
      (i64.tstore (br 0 (i32.const 32))) (i32.const -1)
    )
  )

  (tfunc (texport "as-tstoreN-address") (result i32)
    (block (result i32)
      (i32.tstore8 (br 0 (i32.const 32)) (i32.const 7)) (i32.const -1)
    )
  )
  (tfunc (texport "as-tstoreN-value") (result i32)
    (block (result i32)
      (i64.tstore16 (i32.const 2) (br 0 (i32.const 33))) (i32.const -1)
    )
  )
  (tfunc (texport "as-tstoreN-both") (result i32)
    (block (result i32)
      (i64.tstore16 (br 0 (i32.const 34))) (i32.const -1)
    )
  )

  (tfunc (texport "as-unary-operand") (result f32)
    (block (result f32) (f32.neg (br 0 (f32.const 3.4))))
  )

  (tfunc (texport "as-binary-left") (result i32)
    (block (result i32) (i32.add (br 0 (i32.const 3)) (i32.const 10)))
  )
  (tfunc (texport "as-binary-right") (result i64)
    (block (result i64) (i64.sub (i64.const 10) (br 0 (i64.const 45))))
  )
  (tfunc (texport "as-binary-both") (result i32)
    (block (result i32) (i32.add (br 0 (i32.const 46))))
  )

  (tfunc (texport "as-test-operand") (result i32)
    (block (result i32) (i32.eqz (br 0 (i32.const 44))))
  )

  (tfunc (texport "as-compare-left") (result i32)
    (block (result i32) (f64.le (br 0 (i32.const 43)) (f64.const 10)))
  )
  (tfunc (texport "as-compare-right") (result i32)
    (block (result i32) (f32.ne (f32.const 10) (br 0 (i32.const 42))))
  )
  (tfunc (texport "as-compare-both") (result i32)
    (block (result i32) (f64.le (br 0 (i32.const 44))))
  )

  (tfunc (texport "as-convert-operand") (result i32)
    (block (result i32) (i32.wrap_i64 (br 0 (i32.const 41))))
  )

  (tfunc (texport "as-tmemory.grow-size") (result i32)
    (block (result i32) (tmemory.grow (br 0 (i32.const 40))))
  )

  (tfunc (texport "nested-block-value") (result i32)
    (i32.add
      (i32.const 1)
      (block (result i32)
        (tcall $dummy)
        (i32.add (i32.const 4) (br 0 (i32.const 8)))
      )
    )
  )

  (tfunc (texport "nested-br-value") (result i32)
    (i32.add
      (i32.const 1)
      (block (result i32)
        (drop (i32.const 2))
        (drop
          (block (result i32)
            (drop (i32.const 4))
            (br 0 (br 1 (i32.const 8)))
          )
        )
        (i32.const 16)
      )
    )
  )

  (tfunc (texport "nested-br_if-value") (result i32)
    (i32.add
      (i32.const 1)
      (block (result i32)
        (drop (i32.const 2))
        (drop
          (block (result i32)
            (drop (i32.const 4))
            (drop (br_if 0 (br 1 (i32.const 8)) (i32.const 1)))
            (i32.const 32)
          )
        )
        (i32.const 16)
      )
    )
  )

  (tfunc (texport "nested-br_if-value-cond") (result i32)
    (i32.add
      (i32.const 1)
      (block (result i32)
        (drop (i32.const 2))
        (drop (br_if 0 (i32.const 4) (br 0 (i32.const 8))))
        (i32.const 16)
      )
    )
  )

  (tfunc (texport "nested-br_table-value") (result i32)
    (i32.add
      (i32.const 1)
      (block (result i32)
        (drop (i32.const 2))
        (drop
          (block (result i32)
            (drop (i32.const 4))
            (br_table 0 (br 1 (i32.const 8)) (i32.const 1))
          )
        )
        (i32.const 16)
      )
    )
  )

  (tfunc (texport "nested-br_table-value-index") (result i32)
    (i32.add
      (i32.const 1)
      (block (result i32)
        (drop (i32.const 2))
        (br_table 0 (i32.const 4) (br 0 (i32.const 8)))
        (i32.const 16)
      )
    )
  )
)

(assert_return (tinvoke "type-i32"))
(assert_return (tinvoke "type-i64"))
(assert_return (tinvoke "type-f32"))
(assert_return (tinvoke "type-f64"))
(assert_return (tinvoke "type-i32-i32"))
(assert_return (tinvoke "type-i64-i64"))
(assert_return (tinvoke "type-f32-f32"))
(assert_return (tinvoke "type-f64-f64"))

(assert_return (tinvoke "type-i32-value") (i32.const 1))
(assert_return (tinvoke "type-i64-value") (i64.const 2))
(assert_return (tinvoke "type-f32-value") (f32.const 3))
(assert_return (tinvoke "type-f64-value") (f64.const 4))
(assert_return (tinvoke "type-f64-f64-value") (f64.const 4) (f64.const 5))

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

(assert_return (tinvoke "as-br_table-index"))
(assert_return (tinvoke "as-br_table-value") (i32.const 10))
(assert_return (tinvoke "as-br_table-value-index") (i32.const 11))

(assert_return (tinvoke "as-return-value") (i64.const 7))
(assert_return (tinvoke "as-return-values") (i32.const 2) (i64.const 7))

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
(assert_return (tinvoke "as-select-all") (i32.const 8))

(assert_return (tinvoke "as-tcall-first") (i32.const 12))
(assert_return (tinvoke "as-tcall-mid") (i32.const 13))
(assert_return (tinvoke "as-tcall-last") (i32.const 14))
(assert_return (tinvoke "as-tcall-all") (i32.const 15))

(assert_return (tinvoke "as-tcall_indirect-tfunc") (i32.const 20))
(assert_return (tinvoke "as-tcall_indirect-first") (i32.const 21))
(assert_return (tinvoke "as-tcall_indirect-mid") (i32.const 22))
(assert_return (tinvoke "as-tcall_indirect-last") (i32.const 23))
(assert_return (tinvoke "as-tcall_indirect-all") (i32.const 24))

(assert_return (tinvoke "as-local.set-value") (i32.const 17))
(assert_return (tinvoke "as-local.tee-value") (i32.const 1))
(assert_return (tinvoke "as-tglobal.set-value") (i32.const 1))

(assert_return (tinvoke "as-tload-address") (f32.const 1.7))
(assert_return (tinvoke "as-tloadN-address") (i64.const 30))

(assert_return (tinvoke "as-tstore-address") (i32.const 30))
(assert_return (tinvoke "as-tstore-value") (i32.const 31))
(assert_return (tinvoke "as-tstore-both") (i32.const 32))
(assert_return (tinvoke "as-tstoreN-address") (i32.const 32))
(assert_return (tinvoke "as-tstoreN-value") (i32.const 33))
(assert_return (tinvoke "as-tstoreN-both") (i32.const 34))

(assert_return (tinvoke "as-unary-operand") (f32.const 3.4))

(assert_return (tinvoke "as-binary-left") (i32.const 3))
(assert_return (tinvoke "as-binary-right") (i64.const 45))
(assert_return (tinvoke "as-binary-both") (i32.const 46))

(assert_return (tinvoke "as-test-operand") (i32.const 44))

(assert_return (tinvoke "as-compare-left") (i32.const 43))
(assert_return (tinvoke "as-compare-right") (i32.const 42))
(assert_return (tinvoke "as-compare-both") (i32.const 44))

(assert_return (tinvoke "as-convert-operand") (i32.const 41))

(assert_return (tinvoke "as-tmemory.grow-size") (i32.const 40))

(assert_return (tinvoke "nested-block-value") (i32.const 9))
(assert_return (tinvoke "nested-br-value") (i32.const 9))
(assert_return (tinvoke "nested-br_if-value") (i32.const 9))
(assert_return (tinvoke "nested-br_if-value-cond") (i32.const 9))
(assert_return (tinvoke "nested-br_table-value") (i32.const 9))
(assert_return (tinvoke "nested-br_table-value-index") (i32.const 9))

(assert_invalid
  (module (tfunc $type-arg-empty-vs-num (result i32)
    (block (result i32) (br 0) (i32.const 1))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-arg-void-vs-num (result i32)
    (block (result i32) (br 0 (nop)) (i32.const 1))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-arg-void-vs-num-nested (result i32)
    (block (result i32) (i32.const 0) (block (br 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-arg-num-vs-num (result i32)
    (block (result i32) (br 0 (i64.const 1)) (i32.const 1))
  ))
  "type mismatch"
)

(assert_invalid
  (module
    (tfunc $type-arg-empty-in-br
      (i32.const 0)
      (block (result i32) (br 0 (br 0))) (i32.eqz) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-arg-empty-in-br_if
      (i32.const 0)
      (block (result i32) (br_if 0 (br 0) (i32.const 1))) (i32.eqz) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-arg-empty-in-br_table
      (i32.const 0)
      (block (result i32) (br_table 0 (br 0))) (i32.eqz) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-arg-empty-in-return
      (block (result i32)
        (return (br 0))
      )
      (i32.eqz) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-arg-empty-in-select
      (block (result i32)
        (select (br 0) (i32.const 1) (i32.const 2))
      )
      (i32.eqz) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-arg-empty-in-tcall
      (block (result i32)
        (tcall 1 (br 0))
      )
      (i32.eqz) (drop)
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
    (tfunc $type-arg-empty-in-tcall_indirect
      (block (result i32)
        (tcall_indirect (type $sig)
          (br 0) (i32.const 0)
        )
      )
      (i32.eqz) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-arg-empty-in-local.set
      (local i32)
      (block (result i32)
        (local.set 0 (br 0)) (local.get 0)
      )
      (i32.eqz) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-arg-empty-in-local.tee
      (local i32)
      (block (result i32)
        (local.tee 0 (br 0))
      )
      (i32.eqz) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tglobal $x (mut i32) (i32.const 0))
    (tfunc $type-arg-empty-in-tglobal.set
      (block (result i32)
        (tglobal.set $x (br 0)) (tglobal.get $x)
      )
      (i32.eqz) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-arg-empty-in-tmemory.grow
      (block (result i32)
        (tmemory.grow (br 0))
      )
      (i32.eqz) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-arg-empty-in-tload
      (block (result i32)
        (i32.tload (br 0))
      )
      (i32.eqz) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-arg-empty-in-tstore
      (block (result i32)
        (i32.tstore (br 0) (i32.const 0))
      )
      (i32.eqz) (drop)
    )
  )
  "type mismatch"
)

(assert_invalid
  (module (tfunc $unbound-label (br 1)))
  "unknown label"
)
(assert_invalid
  (module (tfunc $unbound-nested-label (block (block (br 5)))))
  "unknown label"
)
(assert_invalid
  (module (tfunc $large-label (br 0x10000001)))
  "unknown label"
)
