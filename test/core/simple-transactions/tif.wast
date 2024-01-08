;; Test `if` operator

(module
  ;; Auxiliary definition
  (tmemory 1)

  (tfunc $dummy)

  (tfunc (texport "empty") (param i32)
    (if (local.get 0) (then))
    (if (local.get 0) (then) (else))
    (if $l (local.get 0) (then))
    (if $l (local.get 0) (then) (else))
  )

  (tfunc (texport "singular") (param i32) (result i32)
    (if (local.get 0) (then (nop)))
    (if (local.get 0) (then (nop)) (else (nop)))
    (if (result i32) (local.get 0) (then (i32.const 7)) (else (i32.const 8)))
  )

  (tfunc (texport "multi") (param i32) (result i32 i32)
    (if (local.get 0) (then (tcall $dummy) (tcall $dummy) (tcall $dummy)))
    (if (local.get 0) (then) (else (tcall $dummy) (tcall $dummy) (tcall $dummy)))
    (if (result i32) (local.get 0)
      (then (tcall $dummy) (tcall $dummy) (i32.const 8) (tcall $dummy))
      (else (tcall $dummy) (tcall $dummy) (i32.const 9) (tcall $dummy))
    )
    (if (result i32 i64 i32) (local.get 0)
      (then
        (tcall $dummy) (tcall $dummy) (i32.const 1) (tcall $dummy)
        (tcall $dummy) (tcall $dummy) (i64.const 2) (tcall $dummy)
        (tcall $dummy) (tcall $dummy) (i32.const 3) (tcall $dummy)
      )
      (else
        (tcall $dummy) (tcall $dummy) (i32.const -1) (tcall $dummy)
        (tcall $dummy) (tcall $dummy) (i64.const -2) (tcall $dummy)
        (tcall $dummy) (tcall $dummy) (i32.const -3) (tcall $dummy)
      )
    )
    (drop) (drop)
  )

  (tfunc (texport "nested") (param i32 i32) (result i32)
    (if (result i32) (local.get 0)
      (then
        (if (local.get 1) (then (tcall $dummy) (block) (nop)))
        (if (local.get 1) (then) (else (tcall $dummy) (block) (nop)))
        (if (result i32) (local.get 1)
          (then (tcall $dummy) (i32.const 9))
          (else (tcall $dummy) (i32.const 10))
        )
      )
      (else
        (if (local.get 1) (then (tcall $dummy) (block) (nop)))
        (if (local.get 1) (then) (else (tcall $dummy) (block) (nop)))
        (if (result i32) (local.get 1)
          (then (tcall $dummy) (i32.const 10))
          (else (tcall $dummy) (i32.const 11))
        )
      )
    )
  )

  (tfunc (texport "as-select-first") (param i32) (result i32)
    (select
      (if (result i32) (local.get 0)
        (then (tcall $dummy) (i32.const 1))
        (else (tcall $dummy) (i32.const 0))
      )
      (i32.const 2) (i32.const 3)
    )
  )
  (tfunc (texport "as-select-mid") (param i32) (result i32)
    (select
      (i32.const 2)
      (if (result i32) (local.get 0)
        (then (tcall $dummy) (i32.const 1))
        (else (tcall $dummy) (i32.const 0))
      )
      (i32.const 3)
    )
  )
  (tfunc (texport "as-select-last") (param i32) (result i32)
    (select
      (i32.const 2) (i32.const 3)
      (if (result i32) (local.get 0)
        (then (tcall $dummy) (i32.const 1))
        (else (tcall $dummy) (i32.const 0))
      )
    )
  )

  (tfunc (texport "as-loop-first") (param i32) (result i32)
    (loop (result i32)
      (if (result i32) (local.get 0)
        (then (tcall $dummy) (i32.const 1))
        (else (tcall $dummy) (i32.const 0))
      )
      (tcall $dummy) (tcall $dummy)
    )
  )
  (tfunc (texport "as-loop-mid") (param i32) (result i32)
    (loop (result i32)
      (tcall $dummy)
      (if (result i32) (local.get 0)
        (then (tcall $dummy) (i32.const 1))
        (else (tcall $dummy) (i32.const 0))
      )
      (tcall $dummy)
    )
  )
  (tfunc (texport "as-loop-last") (param i32) (result i32)
    (loop (result i32)
      (tcall $dummy) (tcall $dummy)
      (if (result i32) (local.get 0)
        (then (tcall $dummy) (i32.const 1))
        (else (tcall $dummy) (i32.const 0))
      )
    )
  )

  (tfunc (texport "as-if-condition") (param i32) (result i32)
    (if (result i32)
      (if (result i32) (local.get 0)
        (then (i32.const 1)) (else (i32.const 0))
      )
      (then (tcall $dummy) (i32.const 2))
      (else (tcall $dummy) (i32.const 3))
    )
  )

  (tfunc (texport "as-br_if-first") (param i32) (result i32)
    (block (result i32)
      (br_if 0
        (if (result i32) (local.get 0)
          (then (tcall $dummy) (i32.const 1))
          (else (tcall $dummy) (i32.const 0))
        )
        (i32.const 2)
      )
      (return (i32.const 3))
    )
  )
  (tfunc (texport "as-br_if-last") (param i32) (result i32)
    (block (result i32)
      (br_if 0
        (i32.const 2)
        (if (result i32) (local.get 0)
          (then (tcall $dummy) (i32.const 1))
          (else (tcall $dummy) (i32.const 0))
        )
      )
      (return (i32.const 3))
    )
  )

  (tfunc (texport "as-br_table-first") (param i32) (result i32)
    (block (result i32)
      (if (result i32) (local.get 0)
        (then (tcall $dummy) (i32.const 1))
        (else (tcall $dummy) (i32.const 0))
      )
      (i32.const 2)
      (br_table 0 0)
    )
  )
  (tfunc (texport "as-br_table-last") (param i32) (result i32)
    (block (result i32)
      (i32.const 2)
      (if (result i32) (local.get 0)
        (then (tcall $dummy) (i32.const 1))
        (else (tcall $dummy) (i32.const 0))
      )
      (br_table 0 0)
    )
  )

  (tfunc $tfunc (param i32 i32) (result i32) (local.get 0))
  (type $check (tfunc (param i32 i32) (result i32)))
  (ttable tfuncref (telem $tfunc))
  (tfunc (texport "as-tcall_indirect-first") (param i32) (result i32)
    (block (result i32)
      (tcall_indirect (type $check)
        (if (result i32) (local.get 0)
          (then (tcall $dummy) (i32.const 1))
          (else (tcall $dummy) (i32.const 0))
        )
        (i32.const 2) (i32.const 0)
      )
    )
  )
  (tfunc (texport "as-tcall_indirect-mid") (param i32) (result i32)
    (block (result i32)
      (tcall_indirect (type $check)
        (i32.const 2)
        (if (result i32) (local.get 0)
          (then (tcall $dummy) (i32.const 1))
          (else (tcall $dummy) (i32.const 0))
        )
        (i32.const 0)
      )
    )
  )
  (tfunc (texport "as-tcall_indirect-last") (param i32) (result i32)
    (block (result i32)
      (tcall_indirect (type $check)
        (i32.const 2) (i32.const 0)
        (if (result i32) (local.get 0)
          (then (tcall $dummy) (i32.const 1))
          (else (tcall $dummy) (i32.const 0))
        )
      )
    )
  )

  (tfunc (texport "as-tstore-first") (param i32)
    (if (result i32) (local.get 0)
      (then (tcall $dummy) (i32.const 1))
      (else (tcall $dummy) (i32.const 0))
    )
    (i32.const 2)
    (i32.tstore)
  )
  (tfunc (texport "as-tstore-last") (param i32)
    (i32.const 2)
    (if (result i32) (local.get 0)
      (then (tcall $dummy) (i32.const 1))
      (else (tcall $dummy) (i32.const 0))
    )
    (i32.tstore)
  )

  (tfunc (texport "as-tmemory.grow-value") (param i32) (result i32)
    (tmemory.grow
      (if (result i32) (local.get 0)
        (then (i32.const 1))
        (else (i32.const 0))
      )
    )
  )

  (tfunc $f (param i32) (result i32) (local.get 0))

  (tfunc (texport "as-tcall-value") (param i32) (result i32)
    (tcall $f
      (if (result i32) (local.get 0)
        (then (i32.const 1))
        (else (i32.const 0))
      )
    )
  )
  (tfunc (texport "as-return-value") (param i32) (result i32)
    (if (result i32) (local.get 0)
      (then (i32.const 1))
      (else (i32.const 0)))
    (return)
  )
  (tfunc (texport "as-drop-operand") (param i32)
    (drop
      (if (result i32) (local.get 0)
        (then (i32.const 1))
        (else (i32.const 0))
      )
    )
  )
  (tfunc (texport "as-br-value") (param i32) (result i32)
    (block (result i32)
      (br 0
        (if (result i32) (local.get 0)
          (then (i32.const 1))
          (else (i32.const 0))
        )
      )
    )
  )
  (tfunc (texport "as-local.set-value") (param i32) (result i32)
    (local i32)
    (local.set 0
      (if (result i32) (local.get 0)
        (then (i32.const 1))
        (else (i32.const 0))
      )
    )
    (local.get 0)
  )
  (tfunc (texport "as-local.tee-value") (param i32) (result i32)
    (local.tee 0
      (if (result i32) (local.get 0)
        (then (i32.const 1))
        (else (i32.const 0))
      )
    )
  )
  (tglobal $a (mut i32) (i32.const 10))
  (tfunc (texport "as-tglobal.set-value") (param i32) (result i32)
    (tglobal.set $a
      (if (result i32) (local.get 0)
        (then (i32.const 1))
        (else (i32.const 0))
      )
    ) (tglobal.get $a)
  )
  (tfunc (texport "as-tload-operand") (param i32) (result i32)
    (i32.tload
      (if (result i32) (local.get 0)
        (then (i32.const 11))
        (else (i32.const 10))
      )
    )
  )

  (tfunc (texport "as-unary-operand") (param i32) (result i32)
    (i32.ctz
      (if (result i32) (local.get 0)
        (then (tcall $dummy) (i32.const 13))
        (else (tcall $dummy) (i32.const -13))
      )
    )
  )
  (tfunc (texport "as-binary-operand") (param i32 i32) (result i32)
    (i32.mul
      (if (result i32) (local.get 0)
        (then (tcall $dummy) (i32.const 3))
        (else (tcall $dummy) (i32.const -3))
      )
      (if (result i32) (local.get 1)
        (then (tcall $dummy) (i32.const 4))
        (else (tcall $dummy) (i32.const -5))
      )
    )
  )
  (tfunc (texport "as-test-operand") (param i32) (result i32)
    (i32.eqz
      (if (result i32) (local.get 0)
        (then (tcall $dummy) (i32.const 13))
        (else (tcall $dummy) (i32.const 0))
      )
    )
  )
  (tfunc (texport "as-compare-operand") (param i32 i32) (result i32)
    (f32.gt
      (if (result f32) (local.get 0)
        (then (tcall $dummy) (f32.const 3))
        (else (tcall $dummy) (f32.const -3))
      )
      (if (result f32) (local.get 1)
        (then (tcall $dummy) (f32.const 4))
        (else (tcall $dummy) (f32.const -4))
      )
    )
  )
  (tfunc (texport "as-binary-operands") (param i32) (result i32)
    (i32.mul
      (if (result i32 i32) (local.get 0)
        (then (tcall $dummy) (i32.const 3) (tcall $dummy) (i32.const 4))
        (else (tcall $dummy) (i32.const 3) (tcall $dummy) (i32.const -4))
      )
    )
  )
  (tfunc (texport "as-compare-operands") (param i32) (result i32)
    (f32.gt
      (if (result f32 f32) (local.get 0)
        (then (tcall $dummy) (f32.const 3) (tcall $dummy) (f32.const 3))
        (else (tcall $dummy) (f32.const -2) (tcall $dummy) (f32.const -3))
      )
    )
  )
  (tfunc (texport "as-mixed-operands") (param i32) (result i32)
    (if (result i32 i32) (local.get 0)
      (then (tcall $dummy) (i32.const 3) (tcall $dummy) (i32.const 4))
      (else (tcall $dummy) (i32.const -3) (tcall $dummy) (i32.const -4))
    )
    (i32.const 5)
    (i32.add)
    (i32.mul)
  )

  (tfunc (texport "break-bare") (result i32)
    (if (i32.const 1) (then (br 0) (unreachable)))
    (if (i32.const 1) (then (br 0) (unreachable)) (else (unreachable)))
    (if (i32.const 0) (then (unreachable)) (else (br 0) (unreachable)))
    (if (i32.const 1) (then (br_if 0 (i32.const 1)) (unreachable)))
    (if (i32.const 1) (then (br_if 0 (i32.const 1)) (unreachable)) (else (unreachable)))
    (if (i32.const 0) (then (unreachable)) (else (br_if 0 (i32.const 1)) (unreachable)))
    (if (i32.const 1) (then (br_table 0 (i32.const 0)) (unreachable)))
    (if (i32.const 1) (then (br_table 0 (i32.const 0)) (unreachable)) (else (unreachable)))
    (if (i32.const 0) (then (unreachable)) (else (br_table 0 (i32.const 0)) (unreachable)))
    (i32.const 19)
  )

  (tfunc (texport "break-value") (param i32) (result i32)
    (if (result i32) (local.get 0)
      (then (br 0 (i32.const 18)) (i32.const 19))
      (else (br 0 (i32.const 21)) (i32.const 20))
    )
  )
  (tfunc (texport "break-multi-value") (param i32) (result i32 i32 i64)
    (if (result i32 i32 i64) (local.get 0)
      (then
        (br 0 (i32.const 18) (i32.const -18) (i64.const 18))
        (i32.const 19) (i32.const -19) (i64.const 19)
      )
      (else
        (br 0 (i32.const -18) (i32.const 18) (i64.const -18))
        (i32.const -19) (i32.const 19) (i64.const -19)
      )
    )
  )

  (tfunc (texport "param") (param i32) (result i32)
    (i32.const 1)
    (if (param i32) (result i32) (local.get 0)
      (then (i32.const 2) (i32.add))
      (else (i32.const -2) (i32.add))
    )
  )
  (tfunc (texport "params") (param i32) (result i32)
    (i32.const 1)
    (i32.const 2)
    (if (param i32 i32) (result i32) (local.get 0)
      (then (i32.add))
      (else (i32.sub))
    )
  )
  (tfunc (texport "params-id") (param i32) (result i32)
    (i32.const 1)
    (i32.const 2)
    (if (param i32 i32) (result i32 i32) (local.get 0) (then))
    (i32.add)
  )
  (tfunc (texport "param-break") (param i32) (result i32)
    (i32.const 1)
    (if (param i32) (result i32) (local.get 0)
      (then (i32.const 2) (i32.add) (br 0))
      (else (i32.const -2) (i32.add) (br 0))
    )
  )
  (tfunc (texport "params-break") (param i32) (result i32)
    (i32.const 1)
    (i32.const 2)
    (if (param i32 i32) (result i32) (local.get 0)
      (then (i32.add) (br 0))
      (else (i32.sub) (br 0))
    )
  )
  (tfunc (texport "params-id-break") (param i32) (result i32)
    (i32.const 1)
    (i32.const 2)
    (if (param i32 i32) (result i32 i32) (local.get 0) (then (br 0)))
    (i32.add)
  )

  (tfunc (texport "effects") (param i32) (result i32)
    (local i32)
    (if
      (block (result i32) (local.set 1 (i32.const 1)) (local.get 0))
      (then
        (local.set 1 (i32.mul (local.get 1) (i32.const 3)))
        (local.set 1 (i32.sub (local.get 1) (i32.const 5)))
        (local.set 1 (i32.mul (local.get 1) (i32.const 7)))
        (br 0)
        (local.set 1 (i32.mul (local.get 1) (i32.const 100)))
      )
      (else
        (local.set 1 (i32.mul (local.get 1) (i32.const 5)))
        (local.set 1 (i32.sub (local.get 1) (i32.const 7)))
        (local.set 1 (i32.mul (local.get 1) (i32.const 3)))
        (br 0)
        (local.set 1 (i32.mul (local.get 1) (i32.const 1000)))
      )
    )
    (local.get 1)
  )

  ;; Examples

  (tfunc $add64_u_with_carry (texport "add64_u_with_carry")
    (param $i i64) (param $j i64) (param $c i32) (result i64 i32)
    (local $k i64)
    (local.set $k
      (i64.add
        (i64.add (local.get $i) (local.get $j))
        (i64.extend_i32_u (local.get $c))
      )
    )
    (return (local.get $k) (i64.lt_u (local.get $k) (local.get $i)))
  )

  (tfunc $add64_u_saturated (texport "add64_u_saturated")
    (param i64 i64) (result i64)
    (tcall $add64_u_with_carry (local.get 0) (local.get 1) (i32.const 0))
    (if (param i64) (result i64)
      (then (drop) (i64.const -1))
    )
  )

  ;; Block signature syntax

  (type $block-sig-1 (func))
  (type $block-sig-2 (func (result i32)))
  (type $block-sig-3 (func (param $x i32)))
  (type $block-sig-4 (func (param i32 f64 i32) (result i32 f64 i32)))

  (tfunc (texport "type-use")
    (if (type $block-sig-1) (i32.const 1) (then))
    (if (type $block-sig-2) (i32.const 1)
      (then (i32.const 0)) (else (i32.const 2))
    )
    (if (type $block-sig-3) (i32.const 1) (then (drop)) (else (drop)))
    (i32.const 0) (f64.const 0) (i32.const 0)
    (if (type $block-sig-4) (i32.const 1) (then))
    (drop) (drop) (drop)
    (if (type $block-sig-2) (result i32) (i32.const 1)
      (then (i32.const 0)) (else (i32.const 2))
    )
    (if (type $block-sig-3) (param i32) (i32.const 1)
      (then (drop)) (else (drop))
    )
    (i32.const 0) (f64.const 0) (i32.const 0)
    (if (type $block-sig-4)
      (param i32) (param f64 i32) (result i32 f64) (result i32)
      (i32.const 1) (then)
    )
    (drop) (drop) (drop)
  )

  ;; Atypical folded condition syntax

  (tfunc (texport "atypical-condition")
    i32.const 0
    (if (then) (else))
    (if (i32.const 1) (i32.eqz) (then) (else))
  )
)

(assert_return (tinvoke "empty" (i32.const 0)))
(assert_return (tinvoke "empty" (i32.const 1)))
(assert_return (tinvoke "empty" (i32.const 100)))
(assert_return (tinvoke "empty" (i32.const -2)))

(assert_return (tinvoke "singular" (i32.const 0)) (i32.const 8))
(assert_return (tinvoke "singular" (i32.const 1)) (i32.const 7))
(assert_return (tinvoke "singular" (i32.const 10)) (i32.const 7))
(assert_return (tinvoke "singular" (i32.const -10)) (i32.const 7))

(assert_return (tinvoke "multi" (i32.const 0)) (i32.const 9) (i32.const -1))
(assert_return (tinvoke "multi" (i32.const 1)) (i32.const 8) (i32.const 1))
(assert_return (tinvoke "multi" (i32.const 13)) (i32.const 8) (i32.const 1))
(assert_return (tinvoke "multi" (i32.const -5)) (i32.const 8) (i32.const 1))

(assert_return (tinvoke "nested" (i32.const 0) (i32.const 0)) (i32.const 11))
(assert_return (tinvoke "nested" (i32.const 1) (i32.const 0)) (i32.const 10))
(assert_return (tinvoke "nested" (i32.const 0) (i32.const 1)) (i32.const 10))
(assert_return (tinvoke "nested" (i32.const 3) (i32.const 2)) (i32.const 9))
(assert_return (tinvoke "nested" (i32.const 0) (i32.const -100)) (i32.const 10))
(assert_return (tinvoke "nested" (i32.const 10) (i32.const 10)) (i32.const 9))
(assert_return (tinvoke "nested" (i32.const 0) (i32.const -1)) (i32.const 10))
(assert_return (tinvoke "nested" (i32.const -111) (i32.const -2)) (i32.const 9))

(assert_return (tinvoke "as-select-first" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-select-first" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-select-mid" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-select-mid" (i32.const 1)) (i32.const 2))
(assert_return (tinvoke "as-select-last" (i32.const 0)) (i32.const 3))
(assert_return (tinvoke "as-select-last" (i32.const 1)) (i32.const 2))

(assert_return (tinvoke "as-loop-first" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-loop-first" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-loop-mid" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-loop-mid" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-loop-last" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-loop-last" (i32.const 1)) (i32.const 1))

(assert_return (tinvoke "as-if-condition" (i32.const 0)) (i32.const 3))
(assert_return (tinvoke "as-if-condition" (i32.const 1)) (i32.const 2))

(assert_return (tinvoke "as-br_if-first" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-br_if-first" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-br_if-last" (i32.const 0)) (i32.const 3))
(assert_return (tinvoke "as-br_if-last" (i32.const 1)) (i32.const 2))

(assert_return (tinvoke "as-br_table-first" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-br_table-first" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-br_table-last" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-br_table-last" (i32.const 1)) (i32.const 2))

(assert_return (tinvoke "as-tcall_indirect-first" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-tcall_indirect-first" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "as-tcall_indirect-mid" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "as-tcall_indirect-mid" (i32.const 1)) (i32.const 2))
(assert_return (tinvoke "as-tcall_indirect-last" (i32.const 0)) (i32.const 2))
(assert_trap (tinvoke "as-tcall_indirect-last" (i32.const 1)) "undefined telement")

(assert_return (tinvoke "as-tstore-first" (i32.const 0)))
(assert_return (tinvoke "as-tstore-first" (i32.const 1)))
(assert_return (tinvoke "as-tstore-last" (i32.const 0)))
(assert_return (tinvoke "as-tstore-last" (i32.const 1)))

(assert_return (tinvoke "as-tmemory.grow-value" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "as-tmemory.grow-value" (i32.const 1)) (i32.const 1))

(assert_return (tinvoke "as-tcall-value" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-tcall-value" (i32.const 1)) (i32.const 1))

(assert_return (tinvoke "as-return-value" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-return-value" (i32.const 1)) (i32.const 1))

(assert_return (tinvoke "as-drop-operand" (i32.const 0)))
(assert_return (tinvoke "as-drop-operand" (i32.const 1)))

(assert_return (tinvoke "as-br-value" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-br-value" (i32.const 1)) (i32.const 1))

(assert_return (tinvoke "as-local.set-value" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-local.set-value" (i32.const 1)) (i32.const 1))

(assert_return (tinvoke "as-local.tee-value" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-local.tee-value" (i32.const 1)) (i32.const 1))

(assert_return (tinvoke "as-tglobal.set-value" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-tglobal.set-value" (i32.const 1)) (i32.const 1))

(assert_return (tinvoke "as-tload-operand" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-tload-operand" (i32.const 1)) (i32.const 0))

(assert_return (tinvoke "as-unary-operand" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "as-unary-operand" (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "as-unary-operand" (i32.const -1)) (i32.const 0))

(assert_return (tinvoke "as-binary-operand" (i32.const 0) (i32.const 0)) (i32.const 15))
(assert_return (tinvoke "as-binary-operand" (i32.const 0) (i32.const 1)) (i32.const -12))
(assert_return (tinvoke "as-binary-operand" (i32.const 1) (i32.const 0)) (i32.const -15))
(assert_return (tinvoke "as-binary-operand" (i32.const 1) (i32.const 1)) (i32.const 12))

(assert_return (tinvoke "as-test-operand" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "as-test-operand" (i32.const 1)) (i32.const 0))

(assert_return (tinvoke "as-compare-operand" (i32.const 0) (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "as-compare-operand" (i32.const 0) (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "as-compare-operand" (i32.const 1) (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "as-compare-operand" (i32.const 1) (i32.const 1)) (i32.const 0))

(assert_return (tinvoke "as-binary-operands" (i32.const 0)) (i32.const -12))
(assert_return (tinvoke "as-binary-operands" (i32.const 1)) (i32.const 12))

(assert_return (tinvoke "as-compare-operands" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "as-compare-operands" (i32.const 1)) (i32.const 0))

(assert_return (tinvoke "as-mixed-operands" (i32.const 0)) (i32.const -3))
(assert_return (tinvoke "as-mixed-operands" (i32.const 1)) (i32.const 27))

(assert_return (tinvoke "break-bare") (i32.const 19))
(assert_return (tinvoke "break-value" (i32.const 1)) (i32.const 18))
(assert_return (tinvoke "break-value" (i32.const 0)) (i32.const 21))
(assert_return (tinvoke "break-multi-value" (i32.const 0))
  (i32.const -18) (i32.const 18) (i64.const -18)
)
(assert_return (tinvoke "break-multi-value" (i32.const 1))
  (i32.const 18) (i32.const -18) (i64.const 18)
)

(assert_return (tinvoke "param" (i32.const 0)) (i32.const -1))
(assert_return (tinvoke "param" (i32.const 1)) (i32.const 3))
(assert_return (tinvoke "params" (i32.const 0)) (i32.const -1))
(assert_return (tinvoke "params" (i32.const 1)) (i32.const 3))
(assert_return (tinvoke "params-id" (i32.const 0)) (i32.const 3))
(assert_return (tinvoke "params-id" (i32.const 1)) (i32.const 3))
(assert_return (tinvoke "param-break" (i32.const 0)) (i32.const -1))
(assert_return (tinvoke "param-break" (i32.const 1)) (i32.const 3))
(assert_return (tinvoke "params-break" (i32.const 0)) (i32.const -1))
(assert_return (tinvoke "params-break" (i32.const 1)) (i32.const 3))
(assert_return (tinvoke "params-id-break" (i32.const 0)) (i32.const 3))
(assert_return (tinvoke "params-id-break" (i32.const 1)) (i32.const 3))

(assert_return (tinvoke "effects" (i32.const 1)) (i32.const -14))
(assert_return (tinvoke "effects" (i32.const 0)) (i32.const -6))

(assert_return
  (tinvoke "add64_u_with_carry" (i64.const 0) (i64.const 0) (i32.const 0))
  (i64.const 0) (i32.const 0)
)
(assert_return
  (tinvoke "add64_u_with_carry" (i64.const 100) (i64.const 124) (i32.const 0))
  (i64.const 224) (i32.const 0)
)
(assert_return
  (tinvoke "add64_u_with_carry" (i64.const -1) (i64.const 0) (i32.const 0))
  (i64.const -1) (i32.const 0)
)
(assert_return
  (tinvoke "add64_u_with_carry" (i64.const -1) (i64.const 1) (i32.const 0))
  (i64.const 0) (i32.const 1)
)
(assert_return
  (tinvoke "add64_u_with_carry" (i64.const -1) (i64.const -1) (i32.const 0))
  (i64.const -2) (i32.const 1)
)
(assert_return
  (tinvoke "add64_u_with_carry" (i64.const -1) (i64.const 0) (i32.const 1))
  (i64.const 0) (i32.const 1)
)
(assert_return
  (tinvoke "add64_u_with_carry" (i64.const -1) (i64.const 1) (i32.const 1))
  (i64.const 1) (i32.const 1)
)
(assert_return
  (tinvoke "add64_u_with_carry" (i64.const 0x8000000000000000) (i64.const 0x8000000000000000) (i32.const 0))
  (i64.const 0) (i32.const 1)
)

(assert_return
  (tinvoke "add64_u_saturated" (i64.const 0) (i64.const 0)) (i64.const 0)
)
(assert_return
  (tinvoke "add64_u_saturated" (i64.const 1230) (i64.const 23)) (i64.const 1253)
)
(assert_return
  (tinvoke "add64_u_saturated" (i64.const -1) (i64.const 0)) (i64.const -1)
)
(assert_return
  (tinvoke "add64_u_saturated" (i64.const -1) (i64.const 1)) (i64.const -1)
)
(assert_return
  (tinvoke "add64_u_saturated" (i64.const -1) (i64.const -1)) (i64.const -1)
)
(assert_return
  (tinvoke "add64_u_saturated" (i64.const 0x8000000000000000) (i64.const 0x8000000000000000)) (i64.const -1)
)

(assert_return (tinvoke "type-use"))

(assert_return (tinvoke "atypical-condition"))

(assert_malformed
  (module quote
    "(type $sig (func (param i32) (result i32)))"
    "(tfunc (i32.const 0)"
    "  (if (type $sig) (result i32) (param i32) (i32.const 1) (then))"
    ")"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(tfunc (i32.const 0)"
    "  (if (param i32) (type $sig) (result i32) (i32.const 1) (then))"
    ")"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(type $sig (func (param i32) (result i32)))"
    "(tfunc (i32.const 0)"
    "  (if (param i32) (result i32) (type $sig) (i32.const 1) (then))"
    ")"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(type $sig (func (param i32) (result i32)))"
    "(tfunc (i32.const 0)"
    "  (if (result i32) (type $sig) (param i32) (i32.const 1) (then))"
    ")"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(type $sig (func (param i32) (result i32)))"
    "(tfunc (i32.const 0)"
    "  (if (result i32) (param i32) (type $sig) (i32.const 1) (then))"
    ")"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(tfunc (i32.const 0) (if (result i32) (param i32) (i32.const 1) (then)))"
  )
  "unexpected token"
)

(assert_malformed
  (module quote
    "(tfunc (i32.const 0) (i32.const 1)"
    "  (if (param $x i32) (then (drop)) (else (drop)))"
    ")"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(type $sig (func))"
    "(tfunc (i32.const 1)"
    "  (if (type $sig) (result i32) (then (i32.const 0)) (else (i32.const 2)))"
    "  (unreachable)"
    ")"
  )
  "inline function type"
)
(assert_malformed
  (module quote
    "(type $sig (func (param i32) (result i32)))"
    "(tfunc (i32.const 1)"
    "  (if (type $sig) (result i32) (then (i32.const 0)) (else (i32.const 2)))"
    "  (unreachable)"
    ")"
  )
  "inline function type"
)
(assert_malformed
  (module quote
    "(type $sig (func (param i32) (result i32)))"
    "(tfunc (i32.const 0) (i32.const 1)"
    "  (if (type $sig) (param i32) (then (drop)) (else (drop)))"
    "  (unreachable)"
    ")"
  )
  "inline function type"
)
(assert_malformed
  (module quote
    "(type $sig (func (param i32 i32) (result i32)))"
    "(tfunc (i32.const 0) (i32.const 1)"
    "  (if (type $sig) (param i32) (result i32) (then)) (unreachable)"
    ")"
  )
  "inline function type"
)

(assert_invalid
  (module
    (type $sig (func))
    (tfunc (i32.const 1) (if (type $sig) (i32.const 0) (then)))
  )
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-empty-i32 (result i32) (if (i32.const 0) (then))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-empty-i64 (result i64) (if (i32.const 0) (then))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-empty-f32 (result f32) (if (i32.const 0) (then))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-empty-f64 (result f64) (if (i32.const 0) (then))))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-empty-i32 (result i32) (if (i32.const 0) (then) (else))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-empty-i64 (result i64) (if (i32.const 0) (then) (else))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-empty-f32 (result f32) (if (i32.const 0) (then) (else))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-empty-f64 (result f64) (if (i32.const 0) (then) (else))))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-then-value-num-vs-void
    (if (i32.const 1) (then (i32.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-then-value-num-vs-void-else
    (if (i32.const 1) (then (i32.const 1)) (else))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-value-num-vs-void
    (if (i32.const 1) (then) (else (i32.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-both-value-num-vs-void
    (if (i32.const 1) (then (i32.const 1)) (else (i32.const 1)))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-then-value-nums-vs-void
    (if (i32.const 1) (then (i32.const 1) (i32.const 2)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-then-value-nums-vs-void-else
    (if (i32.const 1) (then (i32.const 1) (i32.const 2)) (else))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-value-nums-vs-void
    (if (i32.const 1) (then) (else (i32.const 1) (i32.const 2)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-both-value-nums-vs-void
    (if (i32.const 1) (then (i32.const 1) (i32.const 2)) (else (i32.const 2) (i32.const 1)))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-then-value-empty-vs-num (result i32)
    (if (result i32) (i32.const 1) (then) (else (i32.const 0)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-value-empty-vs-num (result i32)
    (if (result i32) (i32.const 1) (then (i32.const 0)) (else))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-both-value-empty-vs-num (result i32)
    (if (result i32) (i32.const 1) (then) (else))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-then-value-empty-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1) (then) (else (i32.const 0) (i32.const 2)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-value-empty-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1) (then (i32.const 0) (i32.const 1)) (else))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-both-value-empty-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1) (then) (else))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-no-else-vs-num (result i32)
    (if (result i32) (i32.const 1) (then (i32.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-no-else-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1) (then (i32.const 1) (i32.const 1)))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-then-value-void-vs-num (result i32)
    (if (result i32) (i32.const 1) (then (nop)) (else (i32.const 0)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-value-void-vs-num (result i32)
    (if (result i32) (i32.const 1) (then (i32.const 0)) (else (nop)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-both-value-void-vs-num (result i32)
    (if (result i32) (i32.const 1) (then (nop)) (else (nop)))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-then-value-void-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1) (then (nop)) (else (i32.const 0) (i32.const 0)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-value-void-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1) (then (i32.const 0) (i32.const 0)) (else (nop)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-both-value-void-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1) (then (nop)) (else (nop)))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-then-value-num-vs-num (result i32)
    (if (result i32) (i32.const 1) (then (i64.const 1)) (else (i32.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-value-num-vs-num (result i32)
    (if (result i32) (i32.const 1) (then (i32.const 1)) (else (i64.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-both-value-num-vs-num (result i32)
    (if (result i32) (i32.const 1) (then (i64.const 1)) (else (i64.const 1)))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-then-value-num-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1) (then (i32.const 1)) (else (i32.const 1) (i32.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-value-num-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1) (then (i32.const 1) (i32.const 1)) (else (i32.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-both-value-num-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1) (then (i32.const 1)) (else (i32.const 1)))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-then-value-partial-vs-nums (result i32 i32)
    (i32.const 0)
    (if (result i32 i32) (i32.const 1) (then (i32.const 1)) (else (i32.const 1) (i32.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-value-partial-vs-nums (result i32 i32)
    (i32.const 0)
    (if (result i32 i32) (i32.const 1) (then (i32.const 1) (i32.const 1)) (else (i32.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-both-value-partial-vs-nums (result i32 i32)
    (i32.const 0)
    (if (result i32 i32) (i32.const 1) (then (i32.const 1)) (else (i32.const 1)))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-then-value-nums-vs-num (result i32)
    (if (result i32) (i32.const 1) (then (i32.const 1) (i32.const 1)) (else (i32.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-value-nums-vs-num (result i32)
    (if (result i32) (i32.const 1) (then (i32.const 1)) (else (i32.const 1) (i32.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-both-value-nums-vs-num (result i32)
    (if (result i32) (i32.const 1) (then (i32.const 1) (i32.const 1)) (else (i32.const 1) (i32.const 1)))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-both-different-value-num-vs-num (result i32)
    (if (result i32) (i32.const 1) (then (i64.const 1)) (else (f64.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-both-different-value-nums-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1) (then (i32.const 1) (i32.const 1) (i32.const 1)) (else (i32.const 1)))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-then-value-unreached-select (result i32)
    (if (result i64)
      (i32.const 0)
      (then (select (unreachable) (unreachable) (unreachable)))
      (else (i64.const 0))
    )
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-value-unreached-select (result i32)
    (if (result i64)
      (i32.const 1)
      (then (i64.const 0))
      (else (select (unreachable) (unreachable) (unreachable)))
    )
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-value-unreached-select (result i32)
    (if (result i64)
      (i32.const 1)
      (then (select (unreachable) (unreachable) (unreachable)))
      (else (select (unreachable) (unreachable) (unreachable)))
    )
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-then-break-last-void-vs-num (result i32)
    (if (result i32) (i32.const 1) (then (br 0)) (else (i32.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-break-last-void-vs-num (result i32)
    (if (result i32) (i32.const 1) (then (i32.const 1)) (else (br 0)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-then-break-last-void-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1) (then (br 0)) (else (i32.const 1) (i32.const 1)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-break-last-void-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1) (then (i32.const 1) (i32.const 1)) (else (br 0)))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-then-break-empty-vs-num (result i32)
    (if (result i32) (i32.const 1)
      (then (br 0) (i32.const 1))
      (else (i32.const 1))
    )
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-break-empty-vs-num (result i32)
    (if (result i32) (i32.const 1)
      (then (i32.const 1))
      (else (br 0) (i32.const 1))
    )
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-then-break-empty-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1)
      (then (br 0) (i32.const 1) (i32.const 1))
      (else (i32.const 1) (i32.const 1))
    )
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-break-empty-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1)
      (then (i32.const 1) (i32.const 1))
      (else (br 0) (i32.const 1) (i32.const 1))
    )
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-then-break-void-vs-num (result i32)
    (if (result i32) (i32.const 1)
      (then (br 0 (nop)) (i32.const 1))
      (else (i32.const 1))
    )
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-break-void-vs-num (result i32)
    (if (result i32) (i32.const 1)
      (then (i32.const 1))
      (else (br 0 (nop)) (i32.const 1))
    )
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-then-break-void-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1)
      (then (br 0 (nop)) (i32.const 1) (i32.const 1))
      (else (i32.const 1) (i32.const 1))
    )
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-break-void-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1)
      (then (i32.const 1) (i32.const 1))
      (else (br 0 (nop)) (i32.const 1) (i32.const 1))
    )
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-then-break-num-vs-num (result i32)
    (if (result i32) (i32.const 1)
      (then (br 0 (i64.const 1)) (i32.const 1))
      (else (i32.const 1))
    )
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-break-num-vs-num (result i32)
    (if (result i32) (i32.const 1)
      (then (i32.const 1))
      (else (br 0 (i64.const 1)) (i32.const 1))
    )
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-then-break-num-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1)
      (then (br 0 (i64.const 1)) (i32.const 1) (i32.const 1))
      (else (i32.const 1) (i32.const 1))
    )
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-break-num-vs-nums (result i32 i32)
    (if (result i32 i32) (i32.const 1)
      (then (i32.const 1) (i32.const 1))
      (else (br 0 (i64.const 1)) (i32.const 1) (i32.const 1))
    )
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-then-break-partial-vs-nums (result i32 i32)
    (i32.const 1)
    (if (result i32 i32) (i32.const 1)
      (then (br 0 (i64.const 1)) (i32.const 1))
      (else (i32.const 1))
    )
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-else-break-partial-vs-nums (result i32 i32)
    (i32.const 1)
    (if (result i32 i32) (i32.const 1)
      (then (i32.const 1))
      (else (br 0 (i64.const 1)) (i32.const 1))
    )
  ))
  "type mismatch"
)

(assert_invalid
  (module
    (tfunc $type-condition-empty
      (if (then))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-condition-empty-in-block
      (i32.const 0)
      (block (if (then)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-condition-empty-in-loop
      (i32.const 0)
      (loop (if (then)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-condition-empty-in-then
      (i32.const 0) (i32.const 0)
      (if (then (if (then))))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-condition-empty-in-else
      (i32.const 0) (i32.const 0)
      (if (result i32) (then (i32.const 0)) (else (if (then)) (i32.const 0)))
      (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-condition-empty-in-br
      (i32.const 0)
      (block (br 0 (if(then))) (drop))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-condition-empty-in-br_if
      (i32.const 0)
      (block (br_if 0 (if(then)) (i32.const 1)) (drop))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-condition-empty-in-br_table
      (i32.const 0)
      (block (br_table 0 (if(then))) (drop))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-condition-empty-in-return
      (return (if(then))) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-condition-empty-in-select
      (select (if(then)) (i32.const 1) (i32.const 2)) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-condition-empty-in-tcall
      (tcall 1 (if(then))) (drop)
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
    (tfunc $type-condition-empty-in-tcall_indirect
      (block (result i32)
        (tcall_indirect (type $sig)
          (if(then)) (i32.const 0)
        )
        (drop)
      )
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-condition-empty-in-local.set
      (local i32)
      (local.set 0 (if(then))) (local.get 0) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc $type-condition-empty-in-local.tee
      (local i32)
      (local.tee 0 (if(then))) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tglobal $x (mut i32) (i32.const 0))
    (tfunc $type-condition-empty-in-tglobal.set
      (tglobal.set $x (if(then))) (tglobal.get $x) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-condition-empty-in-tmemory.grow
      (tmemory.grow (if(then))) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 0)
    (tfunc $type-condition-empty-in-tload
      (i32.tload (if(then))) (drop)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tmemory 1)
    (tfunc $type-condition-empty-in-tstore
      (i32.tstore (if(then)) (i32.const 1))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-param-void-vs-num
    (if (param i32) (i32.const 1) (then (drop)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-param-void-vs-nums
    (if (param i32 f64) (i32.const 1) (then (drop) (drop)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-param-num-vs-num
    (f32.const 0) (if (param i32) (i32.const 1) (then (drop)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-param-num-vs-nums
    (f32.const 0) (if (param f32 i32) (i32.const 1) (then (drop) (drop)))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-param-nested-void-vs-num
    (block (if (param i32) (i32.const 1) (then (drop))))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-param-void-vs-nums
    (block (if (param i32 f64) (i32.const 1) (then (drop) (drop))))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-param-num-vs-num
    (block (f32.const 0) (if (param i32) (i32.const 1) (then (drop))))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-param-num-vs-nums
    (block (f32.const 0) (if (param f32 i32) (i32.const 1) (then (drop) (drop))))
  ))
  "type mismatch"
)

(assert_malformed
  (module quote "(tfunc (param i32) (result i32) if (param $x i32) end)")
  "unexpected token"
)
(assert_malformed
  (module quote "(tfunc (param i32) (result i32) (if (param $x i32) (then)))")
  "unexpected token"
)

(assert_malformed
  (module quote "(tfunc i32.const 0 if end $l)")
  "mismatching label"
)
(assert_malformed
  (module quote "(tfunc i32.const 0 if $a end $l)")
  "mismatching label"
)
(assert_malformed
  (module quote "(tfunc i32.const 0 if else $l end)")
  "mismatching label"
)
(assert_malformed
  (module quote "(tfunc i32.const 0 if $a else $l end)")
  "mismatching label"
)
(assert_malformed
  (module quote "(tfunc i32.const 0 if else end $l)")
  "mismatching label"
)
(assert_malformed
  (module quote "(tfunc i32.const 0 if else $l end $l)")
  "mismatching label"
)
(assert_malformed
  (module quote "(tfunc i32.const 0 if else $l1 end $l2)")
  "mismatching label"
)
(assert_malformed
  (module quote "(tfunc i32.const 0 if $a else end $l)")
  "mismatching label"
)
(assert_malformed
  (module quote "(tfunc i32.const 0 if $a else $a end $l)")
  "mismatching label"
)
(assert_malformed
  (module quote "(tfunc i32.const 0 if $a else $l end $l)")
  "mismatching label"
)
(assert_malformed
  (module quote "(tfunc (if i32.const 0 (then) (else)))")
  "unexpected token"
)
