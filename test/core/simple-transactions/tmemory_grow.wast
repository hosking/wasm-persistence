(module
    (tmemory 0)

    (tfunc (texport "tload_at_zero") (result i32) (i32.tload (i32.const 0)))
    (tfunc (texport "tstore_at_zero") (i32.tstore (i32.const 0) (i32.const 2)))

    (tfunc (texport "tload_at_page_size") (result i32) (i32.tload (i32.const 0x10000)))
    (tfunc (texport "tstore_at_page_size") (i32.tstore (i32.const 0x10000) (i32.const 3)))

    (tfunc (texport "grow") (param $sz i32) (result i32) (tmemory.grow (local.get $sz)))
    (tfunc (texport "size") (result i32) (tmemory.size))
)

(assert_return (tinvoke "size") (i32.const 0))
(assert_trap (tinvoke "tstore_at_zero") "out of bounds tmemory access")
(assert_trap (tinvoke "tload_at_zero") "out of bounds tmemory access")
(assert_trap (tinvoke "tstore_at_page_size") "out of bounds tmemory access")
(assert_trap (tinvoke "tload_at_page_size") "out of bounds tmemory access")
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "size") (i32.const 1))
(assert_return (tinvoke "tload_at_zero") (i32.const 0))
(assert_return (tinvoke "tstore_at_zero"))
(assert_return (tinvoke "tload_at_zero") (i32.const 2))
(assert_trap (tinvoke "tstore_at_page_size") "out of bounds tmemory access")
(assert_trap (tinvoke "tload_at_page_size") "out of bounds tmemory access")
(assert_return (tinvoke "grow" (i32.const 4)) (i32.const 1))
(assert_return (tinvoke "size") (i32.const 5))
(assert_return (tinvoke "tload_at_zero") (i32.const 2))
(assert_return (tinvoke "tstore_at_zero"))
(assert_return (tinvoke "tload_at_zero") (i32.const 2))
(assert_return (tinvoke "tload_at_page_size") (i32.const 0))
(assert_return (tinvoke "tstore_at_page_size"))
(assert_return (tinvoke "tload_at_page_size") (i32.const 3))


(module
  (tmemory 0)
  (tfunc (texport "grow") (param i32) (result i32) (tmemory.grow (local.get 0)))
)

(assert_return (tinvoke "grow" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "grow" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "grow" (i32.const 2)) (i32.const 1))
(assert_return (tinvoke "grow" (i32.const 800)) (i32.const 3))
(assert_return (tinvoke "grow" (i32.const 0x10000)) (i32.const -1))
(assert_return (tinvoke "grow" (i32.const 64736)) (i32.const -1))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const 803))

(module
  (tmemory 0 10)
  (tfunc (texport "grow") (param i32) (result i32) (tmemory.grow (local.get 0)))
)

(assert_return (tinvoke "grow" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "grow" (i32.const 2)) (i32.const 2))
(assert_return (tinvoke "grow" (i32.const 6)) (i32.const 4))
(assert_return (tinvoke "grow" (i32.const 0)) (i32.const 10))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const -1))
(assert_return (tinvoke "grow" (i32.const 0x10000)) (i32.const -1))

;; Test that newly allocated tmemory (program start and tmemory.grow) is zeroed

(module
  (tmemory 1)
  (tfunc (texport "grow") (param i32) (result i32)
    (tmemory.grow (local.get 0))
  )
  (tfunc (texport "check-tmemory-zero") (param i32 i32) (result i32)
    (local i32)
    (local.set 2 (i32.const 1))
    (block
      (loop
        (local.set 2 (i32.tload8_u (local.get 0)))
        (br_if 1 (i32.ne (local.get 2) (i32.const 0)))
        (br_if 1 (i32.ge_u (local.get 0) (local.get 1)))
        (local.set 0 (i32.add (local.get 0) (i32.const 1)))
        (br_if 0 (i32.le_u (local.get 0) (local.get 1)))
      )
    )
    (local.get 2)
  )
)

(assert_return (tinvoke "check-tmemory-zero" (i32.const 0) (i32.const 0xffff)) (i32.const 0))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "check-tmemory-zero" (i32.const 0x10000) (i32.const 0x1_ffff)) (i32.const 0))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const 2))
(assert_return (tinvoke "check-tmemory-zero" (i32.const 0x20000) (i32.const 0x2_ffff)) (i32.const 0))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const 3))
(assert_return (tinvoke "check-tmemory-zero" (i32.const 0x30000) (i32.const 0x3_ffff)) (i32.const 0))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const 4))
(assert_return (tinvoke "check-tmemory-zero" (i32.const 0x40000) (i32.const 0x4_ffff)) (i32.const 0))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const 5))
(assert_return (tinvoke "check-tmemory-zero" (i32.const 0x50000) (i32.const 0x5_ffff)) (i32.const 0))

;; As the argument of control constructs and instructions

(module
  (tmemory 1)

  (tfunc (texport "as-br-value") (result i32)
    (block (result i32) (br 0 (tmemory.grow (i32.const 0))))
  )

  (tfunc (texport "as-br_if-cond")
    (block (br_if 0 (tmemory.grow (i32.const 0))))
  )
  (tfunc (texport "as-br_if-value") (result i32)
    (block (result i32)
      (drop (br_if 0 (tmemory.grow (i32.const 0)) (i32.const 1))) (i32.const 7)
    )
  )
  (tfunc (texport "as-br_if-value-cond") (result i32)
    (block (result i32)
      (drop (br_if 0 (i32.const 6) (tmemory.grow (i32.const 0)))) (i32.const 7)
    )
  )

  (tfunc (texport "as-br_table-index")
    (block (br_table 0 0 0 (tmemory.grow (i32.const 0))))
  )
  (tfunc (texport "as-br_table-value") (result i32)
    (block (result i32)
      (br_table 0 0 0 (tmemory.grow (i32.const 0)) (i32.const 1)) (i32.const 7)
    )
  )
  (tfunc (texport "as-br_table-value-index") (result i32)
    (block (result i32)
      (br_table 0 0 (i32.const 6) (tmemory.grow (i32.const 0))) (i32.const 7)
    )
  )

  (tfunc (texport "as-return-value") (result i32)
    (return (tmemory.grow (i32.const 0)))
  )

  (tfunc (texport "as-if-cond") (result i32)
    (if (result i32) (tmemory.grow (i32.const 0))
      (then (i32.const 0)) (else (i32.const 1))
    )
  )
  (tfunc (texport "as-if-then") (result i32)
    (if (result i32) (i32.const 1)
      (then (tmemory.grow (i32.const 0))) (else (i32.const 0))
    )
  )
  (tfunc (texport "as-if-else") (result i32)
    (if (result i32) (i32.const 0)
      (then (i32.const 0)) (else (tmemory.grow (i32.const 0)))
    )
  )

  (tfunc (texport "as-select-first") (param i32 i32) (result i32)
    (select (tmemory.grow (i32.const 0)) (local.get 0) (local.get 1))
  )
  (tfunc (texport "as-select-second") (param i32 i32) (result i32)
    (select (local.get 0) (tmemory.grow (i32.const 0)) (local.get 1))
  )
  (tfunc (texport "as-select-cond") (result i32)
    (select (i32.const 0) (i32.const 1) (tmemory.grow (i32.const 0)))
  )

  (tfunc $f (param i32 i32 i32) (result i32) (i32.const -1))
  (tfunc (texport "as-tcall-first") (result i32)
    (tcall $f (tmemory.grow (i32.const 0)) (i32.const 2) (i32.const 3))
  )
  (tfunc (texport "as-tcall-mid") (result i32)
    (tcall $f (i32.const 1) (tmemory.grow (i32.const 0)) (i32.const 3))
  )
  (tfunc (texport "as-tcall-last") (result i32)
    (tcall $f (i32.const 1) (i32.const 2) (tmemory.grow (i32.const 0)))
  )

  (type $sig (tfunc (param i32 i32 i32) (result i32)))
  (ttable tfuncref (telem $f))
  (tfunc (texport "as-tcall_indirect-first") (result i32)
    (tcall_indirect (type $sig)
      (tmemory.grow (i32.const 0)) (i32.const 2) (i32.const 3) (i32.const 0)
    )
  )
  (tfunc (texport "as-tcall_indirect-mid") (result i32)
    (tcall_indirect (type $sig)
      (i32.const 1) (tmemory.grow (i32.const 0)) (i32.const 3) (i32.const 0)
    )
  )
  (tfunc (texport "as-tcall_indirect-last") (result i32)
    (tcall_indirect (type $sig)
      (i32.const 1) (i32.const 2) (tmemory.grow (i32.const 0)) (i32.const 0)
    )
  )
  (tfunc (texport "as-tcall_indirect-index") (result i32)
    (tcall_indirect (type $sig)
      (i32.const 1) (i32.const 2) (i32.const 3) (tmemory.grow (i32.const 0))
    )
  )

  (tfunc (texport "as-local.set-value") (local i32)
    (local.set 0 (tmemory.grow (i32.const 0)))
  )
  (tfunc (texport "as-local.tee-value") (result i32) (local i32)
    (local.tee 0 (tmemory.grow (i32.const 0)))
  )
  (tglobal $g (mut i32) (i32.const 0))
  (tfunc (texport "as-tglobal.set-value") (local i32)
    (tglobal.set $g (tmemory.grow (i32.const 0)))
  )

  (tfunc (texport "as-tload-address") (result i32)
    (i32.tload (tmemory.grow (i32.const 0)))
  )
  (tfunc (texport "as-tloadN-address") (result i32)
    (i32.tload8_s (tmemory.grow (i32.const 0)))
  )

  (tfunc (texport "as-tstore-address")
    (i32.tstore (tmemory.grow (i32.const 0)) (i32.const 7))
  )
  (tfunc (texport "as-tstore-value")
    (i32.tstore (i32.const 2) (tmemory.grow (i32.const 0)))
  )

  (tfunc (texport "as-tstoreN-address")
    (i32.tstore8 (tmemory.grow (i32.const 0)) (i32.const 7))
  )
  (tfunc (texport "as-tstoreN-value")
    (i32.tstore16 (i32.const 2) (tmemory.grow (i32.const 0)))
  )

  (tfunc (texport "as-unary-operand") (result i32)
    (i32.clz (tmemory.grow (i32.const 0)))
  )

  (tfunc (texport "as-binary-left") (result i32)
    (i32.add (tmemory.grow (i32.const 0)) (i32.const 10))
  )
  (tfunc (texport "as-binary-right") (result i32)
    (i32.sub (i32.const 10) (tmemory.grow (i32.const 0)))
  )

  (tfunc (texport "as-test-operand") (result i32)
    (i32.eqz (tmemory.grow (i32.const 0)))
  )

  (tfunc (texport "as-compare-left") (result i32)
    (i32.le_s (tmemory.grow (i32.const 0)) (i32.const 10))
  )
  (tfunc (texport "as-compare-right") (result i32)
    (i32.ne (i32.const 10) (tmemory.grow (i32.const 0)))
  )

  (tfunc (texport "as-tmemory.grow-size") (result i32)
    (tmemory.grow (tmemory.grow (i32.const 0)))
  )
)

(assert_return (tinvoke "as-br-value") (i32.const 1))

(assert_return (tinvoke "as-br_if-cond"))
(assert_return (tinvoke "as-br_if-value") (i32.const 1))
(assert_return (tinvoke "as-br_if-value-cond") (i32.const 6))

(assert_return (tinvoke "as-br_table-index"))
(assert_return (tinvoke "as-br_table-value") (i32.const 1))
(assert_return (tinvoke "as-br_table-value-index") (i32.const 6))

(assert_return (tinvoke "as-return-value") (i32.const 1))

(assert_return (tinvoke "as-if-cond") (i32.const 0))
(assert_return (tinvoke "as-if-then") (i32.const 1))
(assert_return (tinvoke "as-if-else") (i32.const 1))

(assert_return (tinvoke "as-select-first" (i32.const 0) (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-select-second" (i32.const 0) (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "as-select-cond") (i32.const 0))

(assert_return (tinvoke "as-tcall-first") (i32.const -1))
(assert_return (tinvoke "as-tcall-mid") (i32.const -1))
(assert_return (tinvoke "as-tcall-last") (i32.const -1))

(assert_return (tinvoke "as-tcall_indirect-first") (i32.const -1))
(assert_return (tinvoke "as-tcall_indirect-mid") (i32.const -1))
(assert_return (tinvoke "as-tcall_indirect-last") (i32.const -1))
(assert_trap (tinvoke "as-tcall_indirect-index") "undefined telement")

(assert_return (tinvoke "as-local.set-value"))
(assert_return (tinvoke "as-local.tee-value") (i32.const 1))
(assert_return (tinvoke "as-tglobal.set-value"))

(assert_return (tinvoke "as-tload-address") (i32.const 0))
(assert_return (tinvoke "as-tloadN-address") (i32.const 0))
(assert_return (tinvoke "as-tstore-address"))
(assert_return (tinvoke "as-tstore-value"))
(assert_return (tinvoke "as-tstoreN-address"))
(assert_return (tinvoke "as-tstoreN-value"))

(assert_return (tinvoke "as-unary-operand") (i32.const 31))

(assert_return (tinvoke "as-binary-left") (i32.const 11))
(assert_return (tinvoke "as-binary-right") (i32.const 9))

(assert_return (tinvoke "as-test-operand") (i32.const 0))

(assert_return (tinvoke "as-compare-left") (i32.const 1))
(assert_return (tinvoke "as-compare-right") (i32.const 1))

(assert_return (tinvoke "as-tmemory.grow-size") (i32.const 1))


(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-size-empty-vs-i32 (result i32)
      (tmemory.grow)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-size-empty-vs-i32-in-block (result i32)
      (i32.const 0)
      (block (result i32) (tmemory.grow))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-size-empty-vs-i32-in-loop (result i32)
      (i32.const 0)
      (loop (result i32) (tmemory.grow))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-size-empty-vs-i32-in-then (result i32)
      (i32.const 0) (i32.const 0)
      (if (result i32) (then (tmemory.grow)))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-size-f32-vs-i32 (result i32)
      (tmemory.grow (f32.const 0))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-result-i32-vs-empty
      (tmemory.grow (i32.const 0))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-result-i32-vs-f32 (result f32)
      (tmemory.grow (i32.const 0))
    )
  )
  "type mismatch"
)
