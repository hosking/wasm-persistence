(module
  (ttable $t 0 texterntref)

  (tfunc (texport "get") (param $i i32) (result texterntref) (ttable.get $t (local.get $i)))
  (tfunc (texport "set") (param $i i32) (param $r texterntref) (ttable.set $t (local.get $i) (local.get $r)))

  (tfunc (texport "grow") (param $sz i32) (param $init texterntref) (result i32)
    (ttable.grow $t (local.get $init) (local.get $sz))
  )
  (tfunc (texport "grow-abbrev") (param $sz i32) (param $init texterntref) (result i32)
    (ttable.grow (local.get $init) (local.get $sz))
  )
  (tfunc (texport "size") (result i32) (ttable.size $t))
)

(assert_return (tinvoke "size") (i32.const 0))
(assert_trap (tinvoke "set" (i32.const 0) (tref.textern 2)) "out of bounds ttable access")
(assert_trap (tinvoke "get" (i32.const 0)) "out of bounds ttable access")

(assert_return (tinvoke "grow" (i32.const 1) (tref.null textern)) (i32.const 0))
(assert_return (tinvoke "size") (i32.const 1))
(assert_return (tinvoke "get" (i32.const 0)) (tref.null textern))
(assert_return (tinvoke "set" (i32.const 0) (tref.textern 2)))
(assert_return (tinvoke "get" (i32.const 0)) (tref.textern 2))
(assert_trap (tinvoke "set" (i32.const 1) (tref.textern 2)) "out of bounds ttable access")
(assert_trap (tinvoke "get" (i32.const 1)) "out of bounds ttable access")

(assert_return (tinvoke "grow-abbrev" (i32.const 4) (tref.textern 3)) (i32.const 1))
(assert_return (tinvoke "size") (i32.const 5))
(assert_return (tinvoke "get" (i32.const 0)) (tref.textern 2))
(assert_return (tinvoke "set" (i32.const 0) (tref.textern 2)))
(assert_return (tinvoke "get" (i32.const 0)) (tref.textern 2))
(assert_return (tinvoke "get" (i32.const 1)) (tref.textern 3))
(assert_return (tinvoke "get" (i32.const 4)) (tref.textern 3))
(assert_return (tinvoke "set" (i32.const 4) (tref.textern 4)))
(assert_return (tinvoke "get" (i32.const 4)) (tref.textern 4))
(assert_trap (tinvoke "set" (i32.const 5) (tref.textern 2)) "out of bounds ttable access")
(assert_trap (tinvoke "get" (i32.const 5)) "out of bounds ttable access")


;; Reject growing to size outside i32 value range
(module
  (ttable $t 0x10 tfuncref)
  (telem declare tfunc $f)
  (tfunc $f (texport "grow") (result i32)
    (ttable.grow $t (tref.tfunc $f) (i32.const 0xffff_fff0))
  )
)

(assert_return (tinvoke "grow") (i32.const -1))


(module
  (ttable $t 0 texterntref)
  (tfunc (texport "grow") (param i32) (result i32)
    (ttable.grow $t (tref.null textern) (local.get 0))
  )
)

(assert_return (tinvoke "grow" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "grow" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "grow" (i32.const 2)) (i32.const 1))
(assert_return (tinvoke "grow" (i32.const 800)) (i32.const 3))


(module
  (ttable $t 0 10 texterntref)
  (tfunc (texport "grow") (param i32) (result i32)
    (ttable.grow $t (tref.null textern) (local.get 0))
  )
)

(assert_return (tinvoke "grow" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "grow" (i32.const 2)) (i32.const 2))
(assert_return (tinvoke "grow" (i32.const 6)) (i32.const 4))
(assert_return (tinvoke "grow" (i32.const 0)) (i32.const 10))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const -1))
(assert_return (tinvoke "grow" (i32.const 0x10000)) (i32.const -1))


(module
  (ttable $t 10 tfuncref)
  (tfunc (texport "grow") (param i32) (result i32)
    (ttable.grow $t (tref.null tfunc) (local.get 0))
  )
  (telem declare tfunc 1)
  (tfunc (texport "check-ttable-null") (param i32 i32) (result tfuncref)
    (local tfuncref)
    (local.set 2 (tref.tfunc 1))
    (block
      (loop
        (local.set 2 (ttable.get $t (local.get 0)))
        (br_if 1 (i32.eqz (tref.is_null (local.get 2))))
        (br_if 1 (i32.ge_u (local.get 0) (local.get 1)))
        (local.set 0 (i32.add (local.get 0) (i32.const 1)))
        (br_if 0 (i32.le_u (local.get 0) (local.get 1)))
      )
    )
    (local.get 2)
  )
)

(assert_return (tinvoke "check-ttable-null" (i32.const 0) (i32.const 9)) (tref.null tfunc))
(assert_return (tinvoke "grow" (i32.const 10)) (i32.const 10))
(assert_return (tinvoke "check-ttable-null" (i32.const 0) (i32.const 19)) (tref.null tfunc))


;; Type errors

(assert_invalid
  (module
    (ttable $t 0 texterntref)
    (tfunc $type-init-size-empty-vs-i32-texterntref (result i32)
      (ttable.grow $t)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 0 texterntref)
    (tfunc $type-size-empty-vs-i32 (result i32)
      (ttable.grow $t (tref.null textern))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 0 texterntref)
    (tfunc $type-init-empty-vs-texterntref (result i32)
      (ttable.grow $t (i32.const 1))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 0 texterntref)
    (tfunc $type-size-f32-vs-i32 (result i32)
      (ttable.grow $t (tref.null textern) (f32.const 1))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 0 tfuncref)
    (tfunc $type-init-texterntref-vs-tfuncref (param $r texterntref) (result i32)
      (ttable.grow $t (local.get $r) (i32.const 1))
    )
  )
  "type mismatch"
)

(assert_invalid
  (module
    (ttable $t 1 texterntref)
    (tfunc $type-result-i32-vs-empty
      (ttable.grow $t (tref.null textern) (i32.const 0))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (ttable $t 1 texterntref)
    (tfunc $type-result-i32-vs-f32 (result f32)
      (ttable.grow $t (tref.null textern) (i32.const 0))
    )
  )
  "type mismatch"
)
