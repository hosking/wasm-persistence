(module
  (type $t (tfunc))
  (table $t1 10 (tref null tfunc))
  (table $t2 10 (tref null $t))
  (elem $el tfuncref)
  (tfunc $f
    (ttable.init $t1 $el (i32.const 0) (i32.const 1) (i32.const 2))
    (ttable.copy $t1 $t2 (i32.const 0) (i32.const 1) (i32.const 2))
  )
)

(assert_invalid
  (module
    (table $t1 10 tfuncref)
    (table $t2 10 texterntref)
    (tfunc $f
      (ttable.copy $t1 $t2 (i32.const 0) (i32.const 1) (i32.const 2))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (table $t 10 tfuncref)
    (elem $el texterntref)
    (tfunc $f
      (ttable.init $t $el (i32.const 0) (i32.const 1) (i32.const 2))
    )
  )
  "type mismatch"
)
