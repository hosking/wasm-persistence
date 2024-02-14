;; v128.tstore operater with normal argument (e.g. (i8x16, i16x8, i32x4, f32x4))

(module
  (tmemory 1)
  (tfunc (texport "v128.tstore_i8x16") (result v128)
    (v128.tstore (i32.const 0) (v128.const i8x16 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15))
    (v128.tload (i32.const 0))
  )
  (tfunc (texport "v128.tstore_i16x8") (result v128)
    (v128.tstore (i32.const 0) (v128.const i16x8 0 1 2 3 4 5 6 7))
    (v128.tload (i32.const 0))
  )
  (tfunc (texport "v128.tstore_i16x8_2") (result v128)
    (v128.tstore (i32.const 0) (v128.const i16x8 012_345 012_345 012_345 012_345 012_345 012_345 012_345 012_345))
    (v128.tload (i32.const 0))
  )
  (tfunc (texport "v128.tstore_i16x8_3") (result v128)
    (v128.tstore (i32.const 0) (v128.const i16x8 0x0_1234 0x0_1234 0x0_1234 0x0_1234 0x0_1234 0x0_1234 0x0_1234 0x0_1234))
    (v128.tload (i32.const 0))
  )
  (tfunc (texport "v128.tstore_i32x4") (result v128)
    (v128.tstore (i32.const 0) (v128.const i32x4 0 1 2 3))
    (v128.tload (i32.const 0))
  )
  (tfunc (texport "v128.tstore_i32x4_2") (result v128)
    (v128.tstore (i32.const 0) (v128.const i32x4 0_123_456_789 0_123_456_789 0_123_456_789 0_123_456_789))
    (v128.tload (i32.const 0))
  )
  (tfunc (texport "v128.tstore_i32x4_3") (result v128)
    (v128.tstore (i32.const 0) (v128.const i32x4 0x0_1234_5678 0x0_1234_5678 0x0_1234_5678 0x0_1234_5678))
    (v128.tload (i32.const 0))
  )

  (tfunc (texport "v128.tstore_f32x4") (result v128)
    (v128.tstore (i32.const 0) (v128.const f32x4 0 1 2 3))
    (v128.tload (i32.const 0))
  )
)

(assert_return (tinvoke "v128.tstore_i8x16") (v128.const i8x16 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15))
(assert_return (tinvoke "v128.tstore_i16x8") (v128.const i16x8 0 1 2 3 4 5 6 7))
(assert_return (tinvoke "v128.tstore_i16x8_2") (v128.const i16x8 12345 12345 12345 12345 12345 12345 12345 12345))
(assert_return (tinvoke "v128.tstore_i16x8_3") (v128.const i16x8 0x1234 0x1234 0x1234 0x1234 0x1234 0x1234 0x1234 0x1234))
(assert_return (tinvoke "v128.tstore_i32x4") (v128.const i32x4 0 1 2 3))
(assert_return (tinvoke "v128.tstore_i32x4_2") (v128.const i32x4 123456789 123456789 123456789 123456789))
(assert_return (tinvoke "v128.tstore_i32x4_3") (v128.const i32x4 0x12345678 0x12345678 0x12345678 0x12345678))
(assert_return (tinvoke "v128.tstore_f32x4") (v128.const f32x4 0 1 2 3))


;; v128.tstore operator as the argument of control constructs and instructions

(module
  (tmemory 1)
  (tfunc (texport "as-block-value")
    (block (v128.tstore (i32.const 0) (v128.const i32x4 0 0 0 0)))
  )
  (tfunc (texport "as-loop-value")
    (loop (v128.tstore (i32.const 0) (v128.const i32x4 0 0 0 0)))
  )
  (tfunc (texport "as-br-value")
    (block (br 0 (v128.tstore (i32.const 0) (v128.const i32x4 0 0 0 0))))
  )
  (tfunc (texport "as-br_if-value")
    (block
      (br_if 0 (v128.tstore (i32.const 0) (v128.const i32x4 0 0 0 0)) (i32.const 1))
    )
  )
  (tfunc (texport "as-br_if-value-cond")
    (block
      (br_if 0 (i32.const 6) (v128.tstore (i32.const 0) (v128.const i32x4 0 0 0 0)))
    )
  )
  (tfunc (texport "as-br_table-value")
    (block
      (br_table 0 (v128.tstore (i32.const 0) (v128.const i32x4 0 0 0 0)) (i32.const 1))
    )
  )
  (tfunc (texport "as-return-value")
    (return (v128.tstore (i32.const 0) (v128.const i32x4 0 0 0 0)))
  )
  (tfunc (texport "as-if-then")
    (if (i32.const 1) (then (v128.tstore (i32.const 0) (v128.const i32x4 0 0 0 0))))
  )
  (tfunc (texport "as-if-else")
    (if (i32.const 0) (then) (else (v128.tstore (i32.const 0) (v128.const i32x4 0 0 0 0))))
  )
)

(assert_return (tinvoke "as-block-value"))
(assert_return (tinvoke "as-loop-value"))
(assert_return (tinvoke "as-br-value"))
(assert_return (tinvoke "as-br_if-value"))
(assert_return (tinvoke "as-br_if-value-cond"))
(assert_return (tinvoke "as-br_table-value"))
(assert_return (tinvoke "as-return-value"))
(assert_return (tinvoke "as-if-then"))
(assert_return (tinvoke "as-if-else"))


;; Unknown operator(e.g. v128.tstore8, v128.tstore16, v128.tstore32)

(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (v128.tstore8 (i32.const 0) (v128.const i32x4 0 0 0 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (v128.tstore16 (i32.const 0) (v128.const i32x4 0 0 0 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (v128.tstore32 (i32.const 0) (v128.const i32x4 0 0 0 0)))"
  )
  "unknown operator"
)


;; Type mismatched (e.g. v128.tload(f32.const 0), type address empty)

(assert_invalid
  (module (tmemory 1) (tfunc (v128.tstore (f32.const 0) (v128.const i32x4 0 0 0 0))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc (local v128) (block (br_if 0 (v128.tstore)))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc (result v128) (v128.tstore (i32.const 0) (v128.const i32x4 0 0 0 0))))
  "type mismatch"
)


;; Test operation with empty argument

(assert_invalid
  (module (tmemory 0)
    (tfunc $v128.tstore-1st-arg-empty
      (v128.tstore (v128.const i32x4 0 0 0 0))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module (tmemory 0)
    (tfunc $v128.tstore-2nd-arg-empty
      (v128.tstore (i32.const 0))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module (tmemory 0)
    (tfunc $v128.tstore-arg-empty
      (v128.tstore)
    )
  )
  "type mismatch"
)
