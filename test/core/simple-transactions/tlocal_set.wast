;; Test `local.set` operator

(module
  ;; Typing

  (tfunc (texport "type-local-i32") (local i32) (local.set 0 (i32.const 0)))
  (tfunc (texport "type-local-i64") (local i64) (local.set 0 (i64.const 0)))
  (tfunc (texport "type-local-f32") (local f32) (local.set 0 (f32.const 0)))
  (tfunc (texport "type-local-f64") (local f64) (local.set 0 (f64.const 0)))

  (tfunc (texport "type-param-i32") (param i32) (local.set 0 (i32.const 10)))
  (tfunc (texport "type-param-i64") (param i64) (local.set 0 (i64.const 11)))
  (tfunc (texport "type-param-f32") (param f32) (local.set 0 (f32.const 11.1)))
  (tfunc (texport "type-param-f64") (param f64) (local.set 0 (f64.const 12.2)))

  (tfunc (texport "type-mixed") (param i64 f32 f64 i32 i32) (local f32 i64 i64 f64)
    (local.set 0 (i64.const 0))
    (local.set 1 (f32.const 0))
    (local.set 2 (f64.const 0))
    (local.set 3 (i32.const 0))
    (local.set 4 (i32.const 0))
    (local.set 5 (f32.const 0))
    (local.set 6 (i64.const 0))
    (local.set 7 (i64.const 0))
    (local.set 8 (f64.const 0))
  )

  ;; Writing

  (tfunc (texport "write") (param i64 f32 f64 i32 i32) (result i64)
    (local f32 i64 i64 f64)
    (local.set 1 (f32.const -0.3))
    (local.set 3 (i32.const 40))
    (local.set 4 (i32.const -7))
    (local.set 5 (f32.const 5.5))
    (local.set 6 (i64.const 6))
    (local.set 8 (f64.const 8))
    (i64.trunc_f64_s
      (f64.add
        (f64.convert_i64_u (local.get 0))
        (f64.add
          (f64.promote_f32 (local.get 1))
          (f64.add
            (local.get 2)
            (f64.add
              (f64.convert_i32_u (local.get 3))
              (f64.add
                (f64.convert_i32_s (local.get 4))
                (f64.add
                  (f64.promote_f32 (local.get 5))
                  (f64.add
                    (f64.convert_i64_u (local.get 6))
                    (f64.add
                      (f64.convert_i64_u (local.get 7))
                      (local.get 8)
                    )
                  )
                )
              )
            )
          )
        )
      )
    )
  )

  ;; As parameter of control constructs and instructions

  (tfunc (texport "as-block-value") (param i32)
    (block (local.set 0 (i32.const 1)))
  )
  (tfunc (texport "as-loop-value") (param i32)
    (loop (local.set 0 (i32.const 3)))
  )

  (tfunc (texport "as-br-value") (param i32)
    (block (br 0 (local.set 0 (i32.const 9))))
  )
  (tfunc (texport "as-br_if-value") (param i32)
    (block
      (br_if 0 (local.set 0 (i32.const 8)) (i32.const 1))
    )
  )
  (tfunc (texport "as-br_if-value-cond") (param i32)
    (block
      (br_if 0 (i32.const 6) (local.set 0 (i32.const 9)))
    )
  )
  (tfunc (texport "as-br_table-value") (param i32)
    (block
      (br_table 0 (local.set 0 (i32.const 10)) (i32.const 1))
    )
  )

  (tfunc (texport "as-return-value") (param i32)
    (return (local.set 0 (i32.const 7)))
  )

  (tfunc (texport "as-if-then") (param i32)
    (if (local.get 0) (then (local.set 0 (i32.const 3))))
  )
  (tfunc (texport "as-if-else") (param i32)
    (if (local.get 0) (then) (else (local.set 0 (i32.const 1))))
  )
)

(assert_return (tinvoke "type-local-i32"))
(assert_return (tinvoke "type-local-i64"))
(assert_return (tinvoke "type-local-f32"))
(assert_return (tinvoke "type-local-f64"))

(assert_return (tinvoke "type-param-i32" (i32.const 2)))
(assert_return (tinvoke "type-param-i64" (i64.const 3)))
(assert_return (tinvoke "type-param-f32" (f32.const 4.4)))
(assert_return (tinvoke "type-param-f64" (f64.const 5.5)))

(assert_return (tinvoke "as-block-value" (i32.const 0)))
(assert_return (tinvoke "as-loop-value" (i32.const 0)))

(assert_return (tinvoke "as-br-value" (i32.const 0)))
(assert_return (tinvoke "as-br_if-value" (i32.const 0)))
(assert_return (tinvoke "as-br_if-value-cond" (i32.const 0)))
(assert_return (tinvoke "as-br_table-value" (i32.const 0)))

(assert_return (tinvoke "as-return-value" (i32.const 0)))

(assert_return (tinvoke "as-if-then" (i32.const 1)))
(assert_return (tinvoke "as-if-else" (i32.const 0)))

(assert_return
  (tinvoke "type-mixed"
    (i64.const 1) (f32.const 2.2) (f64.const 3.3) (i32.const 4) (i32.const 5)
  )
)

(assert_return
  (tinvoke "write"
    (i64.const 1) (f32.const 2) (f64.const 3.3) (i32.const 4) (i32.const 5)
  )
  (i64.const 56)
)


;; Invalid typing of access to locals


(assert_invalid
  (module (tfunc $type-local-arg-void-vs-num (local i32) (local.set 0 (nop))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-local-arg-num-vs-num (local i32) (local.set 0 (f32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-local-arg-num-vs-num (local f32) (local.set 0 (f64.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-local-arg-num-vs-num (local f64 i64) (local.set 1 (f64.const 0))))
  "type mismatch"
)


;; Invalid typing of access to parameters


(assert_invalid
  (module (tfunc $type-param-arg-void-vs-num (param i32) (local.set 0 (nop))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-param-arg-num-vs-num (param i32) (local.set 0 (f32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-param-arg-num-vs-num (param f32) (local.set 0 (f64.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-param-arg-num-vs-num (param f64 i64) (local.set 1 (f64.const 0))))
  "type mismatch"
)

(assert_invalid
  (module
    (tfunc $type-param-arg-empty-vs-num (param i32)
      (local.set 0)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-param-arg-empty-vs-num-in-block (param i32)
      (i32.const 0)
      (block (local.set 0))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-param-arg-empty-vs-num-in-loop (param i32)
      (i32.const 0)
      (loop (local.set 0))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-param-arg-empty-vs-num-in-then (param i32)
      (i32.const 0)
      (if (i32.const 1) (then (local.set 0)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-param-arg-empty-vs-num-in-else (param i32)
      (i32.const 0)
      (if (result i32) (i32.const 0) (then (i32.const 0)) (else (local.set 0)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-param-arg-empty-vs-num-in-br (param i32)
      (i32.const 0)
      (block (br 0 (local.set 0)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-param-arg-empty-vs-num-in-br_if (param i32)
      (i32.const 0)
      (block (br_if 0 (local.set 0)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-param-arg-empty-vs-num-in-br_table (param i32)
      (i32.const 0)
      (block (br_table 0 (local.set 0)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-param-arg-empty-vs-num-in-return (param i32)
      (return (local.set 0))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-param-arg-empty-vs-num-in-select (param i32)
      (select (local.set 0) (i32.const 1) (i32.const 2))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-param-arg-empty-vs-num-in-tcall (param i32)
      (tcall 1 (local.set 0))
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
    (tfunc $type-param-arg-empty-vs-num-in-tcall_indirect (param i32)
      (block (result i32)
        (tcall_indirect (type $sig)
          (local.set 0) (i32.const 0)
        )
      )
    )
  )
  "type mismatch"
)


;; Invalid typing of access to mixed args

(assert_invalid
  (module (tfunc $type-mixed-arg-num-vs-num (param f32) (local i32) (local.set 1 (f32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-mixed-arg-num-vs-num (param i64 i32) (local f32) (local.set 1 (f32.const 0))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-mixed-arg-num-vs-num (param i64) (local f64 i64) (local.set 1 (i64.const 0))))
  "type mismatch"
)


;; local.set should have no retval

(assert_invalid
  (module (tfunc $type-empty-vs-i32 (param i32) (result i32) (local.set 0 (i32.const 1))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-empty-vs-i64 (param i64) (result i64) (local.set 0 (i64.const 1))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-empty-vs-f32 (param f32) (result f32) (local.set 0 (f32.const 1))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-empty-vs-f64 (param f64) (result f64) (local.set 0 (f64.const 1))))
  "type mismatch"
)


;; Invalid local index

(assert_invalid
  (module (tfunc $unbound-local (local i32 i64) (local.set 3 (i32.const 0))))
  "unknown local"
)
(assert_invalid
  (module (tfunc $large-local (local i32 i64) (local.set 14324343 (i32.const 0))))
  "unknown local"
)

(assert_invalid
  (module (tfunc $unbound-param (param i32 i64) (local.set 2 (i32.const 0))))
  "unknown local"
)
(assert_invalid
  (module (tfunc $large-param (param i32 i64) (local.set 714324343 (i32.const 0))))
  "unknown local"
)

(assert_invalid
  (module (tfunc $unbound-mixed (param i32) (local i32 i64) (local.set 3 (i32.const 0))))
  "unknown local"
)
(assert_invalid
  (module (tfunc $large-mixed (param i64) (local i32 i64) (local.set 214324343 (i32.const 0))))
  "unknown local"
)

