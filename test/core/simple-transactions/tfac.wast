(module
  ;; Recursive factorial
  (tfunc (texport "fac-rec") (param i64) (result i64)
    (if (result i64) (i64.eq (local.get 0) (i64.const 0))
      (then (i64.const 1))
      (else
        (i64.mul (local.get 0) (tcall 0 (i64.sub (local.get 0) (i64.const 1))))
      )
    )
  )

  ;; Recursive factorial named
  (tfunc $fac-rec-named (texport "fac-rec-named") (param $n i64) (result i64)
    (if (result i64) (i64.eq (local.get $n) (i64.const 0))
      (then (i64.const 1))
      (else
        (i64.mul
          (local.get $n)
          (tcall $fac-rec-named (i64.sub (local.get $n) (i64.const 1)))
        )
      )
    )
  )

  ;; Iterative factorial
  (tfunc (texport "fac-iter") (param i64) (result i64)
    (local i64 i64)
    (local.set 1 (local.get 0))
    (local.set 2 (i64.const 1))
    (block
      (loop
        (if
          (i64.eq (local.get 1) (i64.const 0))
          (then (br 2))
          (else
            (local.set 2 (i64.mul (local.get 1) (local.get 2)))
            (local.set 1 (i64.sub (local.get 1) (i64.const 1)))
          )
        )
        (br 0)
      )
    )
    (local.get 2)
  )

  ;; Iterative factorial named
  (tfunc (texport "fac-iter-named") (param $n i64) (result i64)
    (local $i i64)
    (local $res i64)
    (local.set $i (local.get $n))
    (local.set $res (i64.const 1))
    (block $done
      (loop $loop
        (if
          (i64.eq (local.get $i) (i64.const 0))
          (then (br $done))
          (else
            (local.set $res (i64.mul (local.get $i) (local.get $res)))
            (local.set $i (i64.sub (local.get $i) (i64.const 1)))
          )
        )
        (br $loop)
      )
    )
    (local.get $res)
  )

  ;; Optimized factorial.
  (tfunc (texport "fac-opt") (param i64) (result i64)
    (local i64)
    (local.set 1 (i64.const 1))
    (block
      (br_if 0 (i64.lt_s (local.get 0) (i64.const 2)))
      (loop
        (local.set 1 (i64.mul (local.get 1) (local.get 0)))
        (local.set 0 (i64.add (local.get 0) (i64.const -1)))
        (br_if 0 (i64.gt_s (local.get 0) (i64.const 1)))
      )
    )
    (local.get 1)
  )

  ;; Iterative factorial without locals.
  (tfunc $pick0 (param i64) (result i64 i64)
    (local.get 0) (local.get 0)
  )
  (tfunc $pick1 (param i64 i64) (result i64 i64 i64)
    (local.get 0) (local.get 1) (local.get 0)
  )
  (tfunc (texport "fac-ssa") (param i64) (result i64)
    (i64.const 1) (local.get 0)
    (loop $l (param i64 i64) (result i64)
      (tcall $pick1) (tcall $pick1) (i64.mul)
      (tcall $pick1) (i64.const 1) (i64.sub)
      (tcall $pick0) (i64.const 0) (i64.gt_u)
      (br_if $l)
      (drop) (return)
    )
  )
)

(assert_return (tinvoke "fac-rec" (i64.const 25)) (i64.const 7034535277573963776))
(assert_return (tinvoke "fac-iter" (i64.const 25)) (i64.const 7034535277573963776))
(assert_return (tinvoke "fac-rec-named" (i64.const 25)) (i64.const 7034535277573963776))
(assert_return (tinvoke "fac-iter-named" (i64.const 25)) (i64.const 7034535277573963776))
(assert_return (tinvoke "fac-opt" (i64.const 25)) (i64.const 7034535277573963776))
(assert_return (tinvoke "fac-ssa" (i64.const 25)) (i64.const 7034535277573963776))

(assert_exhaustion (tinvoke "fac-rec" (i64.const 1073741824)) "call stack exhausted")
