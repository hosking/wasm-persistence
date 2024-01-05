;; Tstore operator as the argument of control constructs and instructions

(module
  (tmemory 1)

  (tfunc (texport "as-block-value")
    (block (i32.tstore (i32.const 0) (i32.const 1)))
  )
  (tfunc (texport "as-loop-value")
    (loop (i32.tstore (i32.const 0) (i32.const 1)))
  )

  (tfunc (texport "as-br-value")
    (block (br 0 (i32.tstore (i32.const 0) (i32.const 1))))
  )
  (tfunc (texport "as-br_if-value")
    (block
      (br_if 0 (i32.tstore (i32.const 0) (i32.const 1)) (i32.const 1))
    )
  )
  (tfunc (texport "as-br_if-value-cond")
    (block
      (br_if 0 (i32.const 6) (i32.tstore (i32.const 0) (i32.const 1)))
    )
  )
  (tfunc (texport "as-br_table-value")
    (block
      (br_table 0 (i32.tstore (i32.const 0) (i32.const 1)) (i32.const 1))
    )
  )

  (tfunc (texport "as-return-value")
    (return (i32.tstore (i32.const 0) (i32.const 1)))
  )

  (tfunc (texport "as-if-then")
    (if (i32.const 1) (then (i32.tstore (i32.const 0) (i32.const 1))))
  )
  (tfunc (texport "as-if-else")
    (if (i32.const 0) (then) (else (i32.tstore (i32.const 0) (i32.const 1))))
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

(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (i32.tstore32 (local.get 0) (i32.const 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (i32.tstore64 (local.get 0) (i64.const 0)))"
  )
  "unknown operator"
)

(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (i64.tstore64 (local.get 0) (i64.const 0)))"
  )
  "unknown operator"
)

(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (f32.tstore32 (local.get 0) (f32.const 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (f32.tstore64 (local.get 0) (f64.const 0)))"
  )
  "unknown operator"
)

(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (f64.tstore32 (local.get 0) (f32.const 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1)"
    "(tfunc (param i32) (f64.tstore64 (local.get 0) (f64.const 0)))"
  )
  "unknown operator"
)
;; tstore should have no retval

(assert_invalid
  (module (tmemory 1) (tfunc (param i32) (result i32) (i32.tstore (i32.const 0) (i32.const 1))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc (param i64) (result i64) (i64.tstore (i32.const 0) (i64.const 1))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc (param f32) (result f32) (f32.tstore (i32.const 0) (f32.const 1))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc (param f64) (result f64) (f64.tstore (i32.const 0) (f64.const 1))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc (param i32) (result i32) (i32.tstore8 (i32.const 0) (i32.const 1))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc (param i32) (result i32) (i32.tstore16 (i32.const 0) (i32.const 1))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc (param i64) (result i64) (i64.tstore8 (i32.const 0) (i64.const 1))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc (param i64) (result i64) (i64.tstore16 (i32.const 0) (i64.const 1))))
  "type mismatch"
)
(assert_invalid
  (module (tmemory 1) (tfunc (param i64) (result i64) (i64.tstore32 (i32.const 0) (i64.const 1))))
  "type mismatch"
)


(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-address-empty
      (i32.tstore)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-value-empty
     (i32.const 0) (i32.tstore)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-address-empty-in-block
      (i32.const 0) (i32.const 0)
      (block (i32.tstore))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-value-empty-in-block
      (i32.const 0)
      (block (i32.const 0) (i32.tstore))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-address-empty-in-loop
      (i32.const 0) (i32.const 0)
      (loop (i32.tstore))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-value-empty-in-loop
      (i32.const 0)
      (loop (i32.const 0) (i32.tstore))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-address-empty-in-then
      (i32.const 0) (i32.const 0)
      (if (then (i32.tstore)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-value-empty-in-then
      (i32.const 0)
      (if (then (i32.const 0) (i32.tstore)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-address-empty-in-else
      (i32.const 0) (i32.const 0)
      (if (result i32) (then (i32.const 0)) (else (i32.tstore)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-value-empty-in-else
      (i32.const 0)
      (if (result i32) (then (i32.const 0)) (else (i32.const 0) (i32.tstore)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-address-empty-in-br
      (i32.const 0) (i32.const 0)
      (block (br 0 (i32.tstore)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-value-empty-in-br
      (i32.const 0)
      (block (br 0 (i32.const 0) (i32.tstore)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-address-empty-in-br_if
      (i32.const 0) (i32.const 0)
      (block (br_if 0 (i32.tstore) (i32.const 1)) )
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-value-empty-in-br_if
      (i32.const 0)
      (block (br_if 0 (i32.const 0) (i32.tstore) (i32.const 1)) )
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-address-empty-in-br_table
      (i32.const 0) (i32.const 0)
      (block (br_table 0 (i32.tstore)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-value-empty-in-br_table
      (i32.const 0)
      (block (br_table 0 (i32.const 0) (i32.tstore)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-address-empty-in-return
      (return (i32.tstore))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-value-empty-in-return
      (return (i32.const 0) (i32.tstore))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-address-empty-in-select
      (select (i32.tstore) (i32.const 1) (i32.const 2))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-value-empty-in-select
      (select (i32.const 0) (i32.tstore) (i32.const 1) (i32.const 2))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-address-empty-in-tcall
      (tcall 1 (i32.tstore))
    )
    (tfunc (param i32) (result i32) (local.get 0))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-value-empty-in-tcall
      (tcall 1 (i32.const 0) (i32.tstore))
    )
    (tfunc (param i32) (result i32) (local.get 0))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $f (param i32) (result i32) (local.get 0))
    (type $sig (tfunc (param i32) (result i32)))
    (ttable tfuncref (telem $f))
    (tfunc $type-address-empty-in-tcall_indirect
      (block (result i32)
        (tcall_indirect (type $sig)
          (i32.tstore) (i32.const 0)
        )
      )
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $f (param i32) (result i32) (local.get 0))
    (type $sig (tfunc (param i32) (result i32)))
    (ttable tfuncref (telem $f))
    (tfunc $type-value-empty-in-tcall_indirect
      (block (result i32)
        (tcall_indirect (type $sig)
          (i32.const 0) (i32.tstore) (i32.const 0)
        )
      )
    )
  )
  "type mismatch"
)


;; Type check

(assert_invalid (module (tmemory 1) (tfunc (i32.tstore (f32.const 0) (i32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (i32.tstore8 (f32.const 0) (i32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (i32.tstore16 (f32.const 0) (i32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (i64.tstore (f32.const 0) (i32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (i64.tstore8 (f32.const 0) (i64.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (i64.tstore16 (f32.const 0) (i64.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (i64.tstore32 (f32.const 0) (i64.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (f32.tstore (f32.const 0) (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (f64.tstore (f32.const 0) (f64.const 0)))) "type mismatch")

(assert_invalid (module (tmemory 1) (tfunc (i32.tstore (i32.const 0) (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (i32.tstore8 (i32.const 0) (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (i32.tstore16 (i32.const 0) (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (i64.tstore (i32.const 0) (f32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (i64.tstore8 (i32.const 0) (f64.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (i64.tstore16 (i32.const 0) (f64.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (i64.tstore32 (i32.const 0) (f64.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (f32.tstore (i32.const 0) (i32.const 0)))) "type mismatch")
(assert_invalid (module (tmemory 1) (tfunc (f64.tstore (i32.const 0) (i64.const 0)))) "type mismatch")
