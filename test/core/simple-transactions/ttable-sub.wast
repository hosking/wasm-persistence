(module
  (type $t (tfunc))
  (ttable $t1 10 (tref null tfunc))
  (ttable $t2 10 (tref null $t))
  (telem $el tfuncref)
  (tfunc $f
    (ttable.init $t1 $el (i32.const 0) (i32.const 1) (i32.const 2))
    (ttable.copy $t1 $t2 (i32.const 0) (i32.const 1) (i32.const 2))
  )
)

(assert_invalid
  (module
    (ttable $t1 10 tfuncref)
    (ttable $t2 10 texterntref)
    (tfunc $f
      (ttable.copy $t1 $t2 (i32.const 0) (i32.const 1) (i32.const 2))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (ttable $t 10 tfuncref)
    (telem $el texterntref)
    (tfunc $f
      (ttable.init $t $el (i32.const 0) (i32.const 1) (i32.const 2))
    )
  )
  "type mismatch"
)
