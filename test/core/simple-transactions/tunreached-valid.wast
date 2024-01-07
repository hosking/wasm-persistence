(module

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

  (tfunc (texport "select-unreached-result1") (result i32)
    (unreachable) (i32.add (select))
  )

  (tfunc (texport "select-unreached-result2") (result i64)
    (unreachable) (i64.add (select (i64.const 0) (i32.const 0)))
  )

  (tfunc (texport "select-unreached-num")
    (unreachable)
    (select)
    (i32.eqz)
    (drop)
  )
  (tfunc (texport "select-unreached-ref")
    (unreachable)
    (select)
    (tref.is_null)
    (drop)
  )

  (type $t (tfunc (param i32) (result i32)))
  (tfunc (texport "tcall_ref-unreached") (result i32)
    (unreachable)
    (tcall_ref $t)
  )
)

(assert_trap (tinvoke "select-trap-left" (i32.const 1)) "unreachable")
(assert_trap (tinvoke "select-trap-left" (i32.const 0)) "unreachable")
(assert_trap (tinvoke "select-trap-right" (i32.const 1)) "unreachable")
(assert_trap (tinvoke "select-trap-right" (i32.const 0)) "unreachable")

(assert_trap (tinvoke "select-unreached-result1") "unreachable")
(assert_trap (tinvoke "select-unreached-result2") "unreachable")
(assert_trap (tinvoke "select-unreached-num") "unreachable")
(assert_trap (tinvoke "select-unreached-ref") "unreachable")

(assert_trap (tinvoke "tcall_ref-unreached") "unreachable")


;; Validation after unreachable

(module
  (tfunc (texport "meet-bottom")
    (block (result f64)
      (block (result f32)
        (unreachable)
        (br_table 0 1 1 (i32.const 1))
      )
      (drop)
      (f64.const 0)
    )
    (drop)
  )
)

(assert_trap (tinvoke "meet-bottom") "unreachable")


;; Bottom heap type

(module
  (tfunc (result (tref tfunc))
    (unreachable)
    (tref.as_non_null)
  )
  (tfunc (result (tref textern))
    (unreachable)
    (tref.as_non_null)
  )

  (tfunc (result (tref tfunc))
    (block (result tfuncref)
      (unreachable)
      (br_on_tnull 0)
      (return)
    )
    (unreachable)
  )
  (tfunc (result (tref textern))
    (block (result texterntref)
      (unreachable)
      (br_on_tnull 0)
      (return)
    )
    (unreachable)
  )
)
