;; Abstract Types

(module
  (type $ft (tfunc (result i32)))
  (type $st (tstruct (field i16)))
  (type $at (tarray i8))

  (ttable 10 tanyref)

  (telem declare tfunc $f)
  (tfunc $f (result i32) (i32.const 9))

  (tfunc (texport "init") (param $x texterntref)
    (ttable.set (i32.const 0) (tref.null tany))
    (ttable.set (i32.const 1) (tref.ti31 (i32.const 7)))
    (ttable.set (i32.const 2) (tstruct.new $st (i32.const 6)))
    (ttable.set (i32.const 3) (tarray.new $at (i32.const 5) (i32.const 3)))
    (ttable.set (i32.const 4) (tany.convert_textern (local.get $x)))
  )

  (tfunc (texport "br_on_tnon_null") (param $i i32) (result i32)
    (block $l (result (tref tany))
      (br_on_tnon_null $l (ttable.get (local.get $i)))
      (return (i32.const 0))
    )
    (return (i32.const -1))
  )
  (tfunc (texport "br_on_non_ti31") (param $i i32) (result i32)
    (block $l (result tanyref)
      (br_on_tcast_fail $l tanyref (tref ti31) (ttable.get (local.get $i)))
      (return (ti31.get_u))
    )
    (return (i32.const -1))
  )
  (tfunc (texport "br_on_non_tstruct") (param $i i32) (result i32)
    (block $l (result tanyref)
      (br_on_tcast_fail $l tanyref (tref tstruct) (ttable.get (local.get $i)))
      (block $l2 (param tstructref) (result (tref $st))
        (block $l3 (param tstructref) (result (tref $at))
          (br_on_tcast $l2 tstructref (tref $st))
          (br_on_tcast $l3 tanyref (tref $at))
          (return (i32.const -2))
        )
        (tref.cast_read)
        (return (tarray.get_u $at (i32.const 0)))
      )
      (tref.cast_read)
      (return (tstruct.get_s $st 0))
    )
    (return (i32.const -1))
  )
  (tfunc (texport "br_on_non_tarray") (param $i i32) (result i32)
    (block $l (result tanyref)
      (br_on_tcast_fail $l tanyref (tref tarray) (ttable.get (local.get $i)))
      (return (tarray.len))
    )
    (return (i32.const -1))
  )

  (tfunc (texport "null-diff") (param $i i32) (result i32)
    (block $l (result (tref tany))
      (block (result (tref null tstruct))
        (br_on_tcast_fail $l (tref null tany) (tref null tstruct) (ttable.get (local.get $i)))
      )
      (return (i32.const 1))
    )
    (return (i32.const 0))
  )
)

(tinvoke "init" (tref.textern 0))

(assert_return (tinvoke "br_on_tnon_null" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "br_on_tnon_null" (i32.const 1)) (i32.const -1))
(assert_return (tinvoke "br_on_tnon_null" (i32.const 2)) (i32.const -1))
(assert_return (tinvoke "br_on_tnon_null" (i32.const 3)) (i32.const -1))
(assert_return (tinvoke "br_on_tnon_null" (i32.const 4)) (i32.const -1))

(assert_return (tinvoke "br_on_non_ti31" (i32.const 0)) (i32.const -1))
(assert_return (tinvoke "br_on_non_ti31" (i32.const 1)) (i32.const 7))
(assert_return (tinvoke "br_on_non_ti31" (i32.const 2)) (i32.const -1))
(assert_return (tinvoke "br_on_non_ti31" (i32.const 3)) (i32.const -1))
(assert_return (tinvoke "br_on_non_ti31" (i32.const 4)) (i32.const -1))

(assert_return (tinvoke "br_on_non_tstruct" (i32.const 0)) (i32.const -1))
(assert_return (tinvoke "br_on_non_tstruct" (i32.const 1)) (i32.const -1))
(assert_return (tinvoke "br_on_non_tstruct" (i32.const 2)) (i32.const 6))
(assert_return (tinvoke "br_on_non_tstruct" (i32.const 3)) (i32.const -1))
(assert_return (tinvoke "br_on_non_tstruct" (i32.const 4)) (i32.const -1))

(assert_return (tinvoke "br_on_non_tarray" (i32.const 0)) (i32.const -1))
(assert_return (tinvoke "br_on_non_tarray" (i32.const 1)) (i32.const -1))
(assert_return (tinvoke "br_on_non_tarray" (i32.const 2)) (i32.const -1))
(assert_return (tinvoke "br_on_non_tarray" (i32.const 3)) (i32.const 3))
(assert_return (tinvoke "br_on_non_tarray" (i32.const 4)) (i32.const -1))

(assert_return (tinvoke "null-diff" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "null-diff" (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "null-diff" (i32.const 2)) (i32.const 1))
(assert_return (tinvoke "null-diff" (i32.const 3)) (i32.const 0))
(assert_return (tinvoke "null-diff" (i32.const 4)) (i32.const 0))


;; Concrete Types

(module
  (type $t0 (sub (tstruct)))
  (type $t1 (sub $t0 (tstruct (field i32))))
  (type $t1' (sub $t0 (tstruct (field i32))))
  (type $t2 (sub $t1 (tstruct (field i32 i32))))
  (type $t2' (sub $t1' (tstruct (field i32 i32))))
  (type $t3 (sub $t0 (tstruct (field i32 i32))))
  (type $t0' (sub $t0 (tstruct)))
  (type $t4 (sub $t0' (tstruct (field i32 i32))))

  (ttable 20 tstructref)

  (tfunc $init
    (ttable.set (i32.const 0) (tstruct.new_default $t0))
    (ttable.set (i32.const 10) (tstruct.new_default $t0))
    (ttable.set (i32.const 1) (tstruct.new_default $t1))
    (ttable.set (i32.const 11) (tstruct.new_default $t1'))
    (ttable.set (i32.const 2) (tstruct.new_default $t2))
    (ttable.set (i32.const 12) (tstruct.new_default $t2'))
    (ttable.set (i32.const 3) (tstruct.new_default $t3 ))
    (ttable.set (i32.const 4) (tstruct.new_default $t4))
  )

  (tfunc (texport "test-sub")
    (tcall $init)
    (block $l (result tstructref)
      ;; must not succeed
      (br_on_tcast_fail $l tstructref (tref null $t0) (tref.null tstruct))
      (br_on_tcast_fail $l tstructref (tref null $t0) (ttable.get (i32.const 0)))
      (br_on_tcast_fail $l tstructref (tref null $t0) (ttable.get (i32.const 1)))
      (br_on_tcast_fail $l tstructref (tref null $t0) (ttable.get (i32.const 2)))
      (br_on_tcast_fail $l tstructref (tref null $t0) (ttable.get (i32.const 3)))
      (br_on_tcast_fail $l tstructref (tref null $t0) (ttable.get (i32.const 4)))
      (br_on_tcast_fail $l tstructref (tref $t0) (ttable.get (i32.const 0)))
      (br_on_tcast_fail $l tstructref (tref $t0) (ttable.get (i32.const 1)))
      (br_on_tcast_fail $l tstructref (tref $t0) (ttable.get (i32.const 2)))
      (br_on_tcast_fail $l tstructref (tref $t0) (ttable.get (i32.const 3)))
      (br_on_tcast_fail $l tstructref (tref $t0) (ttable.get (i32.const 4)))

      (br_on_tcast_fail $l tstructref (tref null $t1) (tref.null tstruct))
      (br_on_tcast_fail $l tstructref (tref null $t1) (ttable.get (i32.const 1)))
      (br_on_tcast_fail $l tstructref (tref null $t1) (ttable.get (i32.const 2)))
      (br_on_tcast_fail $l tstructref (tref $t1) (ttable.get (i32.const 1)))
      (br_on_tcast_fail $l tstructref (tref $t1) (ttable.get (i32.const 2)))

      (br_on_tcast_fail $l tstructref (tref null $t2) (tref.null tstruct))
      (br_on_tcast_fail $l tstructref (tref null $t2) (ttable.get (i32.const 2)))
      (br_on_tcast_fail $l tstructref (tref $t2) (ttable.get (i32.const 2)))

      (br_on_tcast_fail $l tstructref (tref null $t3) (tref.null tstruct))
      (br_on_tcast_fail $l tstructref (tref null $t3) (ttable.get (i32.const 3)))
      (br_on_tcast_fail $l tstructref (tref $t3) (ttable.get (i32.const 3)))

      (br_on_tcast_fail $l tstructref (tref null $t4) (tref.null tstruct))
      (br_on_tcast_fail $l tstructref (tref null $t4) (ttable.get (i32.const 4)))
      (br_on_tcast_fail $l tstructref (tref $t4) (ttable.get (i32.const 4)))

      ;; must succeed
      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t0) (tref.null tstruct))))

      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t1) (tref.null tstruct))))
      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t1) (ttable.get (i32.const 0)))))
      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t1) (ttable.get (i32.const 3)))))
      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t1) (ttable.get (i32.const 4)))))

      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t2) (tref.null tstruct))))
      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t2) (ttable.get (i32.const 0)))))
      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t2) (ttable.get (i32.const 1)))))
      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t2) (ttable.get (i32.const 3)))))
      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t2) (ttable.get (i32.const 4)))))

      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t3) (tref.null tstruct))))
      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t3) (ttable.get (i32.const 0)))))
      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t3) (ttable.get (i32.const 1)))))
      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t3) (ttable.get (i32.const 2)))))
      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t3) (ttable.get (i32.const 4)))))

      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t4) (tref.null tstruct))))
      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t4) (ttable.get (i32.const 0)))))
      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t4) (ttable.get (i32.const 1)))))
      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t4) (ttable.get (i32.const 2)))))
      (drop (block (result tstructref) (br_on_tcast_fail 0 tstructref (tref $t4) (ttable.get (i32.const 3)))))

      (return)
    )
    (unreachable)
  )

  (tfunc (texport "test-canon")
    (tcall $init)
    (block $l (result tstructref)
      (br_on_tcast_fail $l tstructref (tref $t0) (ttable.get (i32.const 0)))
      (br_on_tcast_fail $l tstructref (tref $t0) (ttable.get (i32.const 1)))
      (br_on_tcast_fail $l tstructref (tref $t0) (ttable.get (i32.const 2)))
      (br_on_tcast_fail $l tstructref (tref $t0) (ttable.get (i32.const 3)))
      (br_on_tcast_fail $l tstructref (tref $t0) (ttable.get (i32.const 4)))
      (br_on_tcast_fail $l tstructref (tref $t0) (ttable.get (i32.const 10)))
      (br_on_tcast_fail $l tstructref (tref $t0) (ttable.get (i32.const 11)))
      (br_on_tcast_fail $l tstructref (tref $t0) (ttable.get (i32.const 12)))

      (br_on_tcast_fail $l tstructref (tref $t1') (ttable.get (i32.const 1)))
      (br_on_tcast_fail $l tstructref (tref $t1') (ttable.get (i32.const 2)))

      (br_on_tcast_fail $l tstructref (tref $t1) (ttable.get (i32.const 11)))
      (br_on_tcast_fail $l tstructref (tref $t1) (ttable.get (i32.const 12)))

      (br_on_tcast_fail $l tstructref (tref $t2') (ttable.get (i32.const 2)))

      (br_on_tcast_fail $l tstructref (tref $t2) (ttable.get (i32.const 12)))

      (return)
    )
    (unreachable)
  )
)

(tinvoke "test-sub")
(tinvoke "test-canon")


;; Cases of nullability

(module
  (type $t (tstruct))

  (tfunc (param (tref tany)) (result (tref tany))
    (block (result (tref $t)) (br_on_tcast_fail 1 (tref tany) (tref $t) (local.get 0)))
  )
  (tfunc (param (tref null tany)) (result (tref null tany))
    (block (result (tref $t)) (br_on_tcast_fail 1 (tref null tany) (tref $t) (local.get 0)))
  )
  (tfunc (param (tref null tany)) (result (tref null tany))
    (block (result (tref null $t)) (br_on_tcast_fail 1 (tref null tany) (tref null $t) (local.get 0)))
  )
)

(assert_invalid
  (module
    (type $t (tstruct))
    (tfunc (param (tref tany)) (result (tref tany))
      (block (result (tref $t)) (br_on_tcast_fail 1 (tref null tany) (tref null $t) (local.get 0)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (type $t (tstruct))
    (tfunc (param (tref tany)) (result (tref tany))
      (block (result (tref null $t)) (br_on_tcast_fail 1 (tref tany) (tref null $t) (local.get 0))) (tref.as_non_null)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (type $t (tstruct))
    (tfunc (param (tref null tany)) (result (tref tany))
      (block (result (tref $t)) (br_on_tcast_fail 1 (tref null tany) (tref $t) (local.get 0)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc (result tanyref)
      (br_on_tcast_fail 0 teqref tanyref (unreachable))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc (result tanyref)
      (br_on_tcast_fail 0 tstructref tarrayref (unreachable))
    )
  )
  "type mismatch"
)
