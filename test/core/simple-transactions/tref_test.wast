;; Abstract Types

(module
  (type $ft (tfunc))
  (type $st (tstruct))
  (type $at (tarray i8))

  (ttable $ta 10 tanyref)
  (ttable $tf 10 tfuncref)
  (ttable $te 10 texterntref)

  (telem declare tfunc $f)
  (tfunc $f)

  (tfunc (texport "init") (param $x texterntref)
    (ttable.set $ta (i32.const 0) (tref.null tany))
    (ttable.set $ta (i32.const 1) (tref.null tstruct))
    (ttable.set $ta (i32.const 2) (tref.null tnone))
    (ttable.set $ta (i32.const 3) (tref.ti31 (i32.const 7)))
    (ttable.set $ta (i32.const 4) (tstruct.new_default $st))
    (ttable.set $ta (i32.const 5) (tarray.new_default $at (i32.const 0)))
    (ttable.set $ta (i32.const 6) (tany.convert_textern (local.get $x)))
    (ttable.set $ta (i32.const 7) (tany.convert_textern (tref.null textern)))

    (ttable.set $tf (i32.const 0) (tref.null tnofunc))
    (ttable.set $tf (i32.const 1) (tref.null tfunc))
    (ttable.set $tf (i32.const 2) (tref.tfunc $f))

    (ttable.set $te (i32.const 0) (tref.null tnoextern))
    (ttable.set $te (i32.const 1) (tref.null textern))
    (ttable.set $te (i32.const 2) (local.get $x))
    (ttable.set $te (i32.const 3) (textern.convert_tany (tref.ti31 (i32.const 8))))
    (ttable.set $te (i32.const 4) (textern.convert_tany (tstruct.new_default $st)))
    (ttable.set $te (i32.const 5) (textern.convert_tany (tref.null tany)))
  )

  (tfunc (texport "tref_test_null_data") (param $i i32) (result i32)
    (i32.add
      (tref.is_null (ttable.get $ta (local.get $i)))
      (tref.test tnullref (ttable.get $ta (local.get $i)))
    )
  )
  (tfunc (texport "tref_test_any") (param $i i32) (result i32)
    (i32.add
      (tref.test (tref tany) (ttable.get $ta (local.get $i)))
      (tref.test tanyref (ttable.get $ta (local.get $i)))
    )
  )
  (tfunc (texport "tref_test_eq") (param $i i32) (result i32)
    (i32.add
      (tref.test (tref teq) (ttable.get $ta (local.get $i)))
      (tref.test teqref (ttable.get $ta (local.get $i)))
    )
  )
  (tfunc (texport "tref_test_ti31") (param $i i32) (result i32)
    (i32.add
      (tref.test (tref ti31) (ttable.get $ta (local.get $i)))
      (tref.test ti31ref (ttable.get $ta (local.get $i)))
    )
  )
  (tfunc (texport "tref_test_tstruct") (param $i i32) (result i32)
    (i32.add
      (tref.test (tref tstruct) (ttable.get $ta (local.get $i)))
      (tref.test tstructref (ttable.get $ta (local.get $i)))
    )
  )
  (tfunc (texport "tref_test_tarray") (param $i i32) (result i32)
    (i32.add
      (tref.test (tref tarray) (ttable.get $ta (local.get $i)))
      (tref.test tarrayref (ttable.get $ta (local.get $i)))
    )
  )

  (tfunc (texport "tref_test_null_tfunc") (param $i i32) (result i32)
    (i32.add
      (tref.is_null (ttable.get $tf (local.get $i)))
      (tref.test (tref null tnofunc) (ttable.get $tf (local.get $i)))
    )
  )
  (tfunc (texport "tref_test_tfunc") (param $i i32) (result i32)
    (i32.add
      (tref.test (tref tfunc) (ttable.get $tf (local.get $i)))
      (tref.test tfuncref (ttable.get $tf (local.get $i)))
    )
  )

  (tfunc (texport "tref_test_null_extern") (param $i i32) (result i32)
    (i32.add
      (tref.is_null (ttable.get $te (local.get $i)))
      (tref.test (tref null tnoextern) (ttable.get $te (local.get $i)))
    )
  )
  (tfunc (texport "tref_test_extern") (param $i i32) (result i32)
    (i32.add
      (tref.test (tref textern) (ttable.get $te (local.get $i)))
      (tref.test texterntref (ttable.get $te (local.get $i)))
    )
  )
)

(tinvoke "init" (tref.textern 0))

(assert_return (tinvoke "tref_test_null_data" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "tref_test_null_data" (i32.const 1)) (i32.const 2))
(assert_return (tinvoke "tref_test_null_data" (i32.const 2)) (i32.const 2))
(assert_return (tinvoke "tref_test_null_data" (i32.const 3)) (i32.const 0))
(assert_return (tinvoke "tref_test_null_data" (i32.const 4)) (i32.const 0))
(assert_return (tinvoke "tref_test_null_data" (i32.const 5)) (i32.const 0))
(assert_return (tinvoke "tref_test_null_data" (i32.const 6)) (i32.const 0))
(assert_return (tinvoke "tref_test_null_data" (i32.const 7)) (i32.const 2))

(assert_return (tinvoke "tref_test_any" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "tref_test_any" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "tref_test_any" (i32.const 2)) (i32.const 1))
(assert_return (tinvoke "tref_test_any" (i32.const 3)) (i32.const 2))
(assert_return (tinvoke "tref_test_any" (i32.const 4)) (i32.const 2))
(assert_return (tinvoke "tref_test_any" (i32.const 5)) (i32.const 2))
(assert_return (tinvoke "tref_test_any" (i32.const 6)) (i32.const 2))
(assert_return (tinvoke "tref_test_any" (i32.const 7)) (i32.const 1))

(assert_return (tinvoke "tref_test_eq" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "tref_test_eq" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "tref_test_eq" (i32.const 2)) (i32.const 1))
(assert_return (tinvoke "tref_test_eq" (i32.const 3)) (i32.const 2))
(assert_return (tinvoke "tref_test_eq" (i32.const 4)) (i32.const 2))
(assert_return (tinvoke "tref_test_eq" (i32.const 5)) (i32.const 2))
(assert_return (tinvoke "tref_test_eq" (i32.const 6)) (i32.const 0))
(assert_return (tinvoke "tref_test_eq" (i32.const 7)) (i32.const 1))

(assert_return (tinvoke "tref_test_ti31" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "tref_test_ti31" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "tref_test_ti31" (i32.const 2)) (i32.const 1))
(assert_return (tinvoke "tref_test_ti31" (i32.const 3)) (i32.const 2))
(assert_return (tinvoke "tref_test_ti31" (i32.const 4)) (i32.const 0))
(assert_return (tinvoke "tref_test_ti31" (i32.const 5)) (i32.const 0))
(assert_return (tinvoke "tref_test_ti31" (i32.const 6)) (i32.const 0))
(assert_return (tinvoke "tref_test_ti31" (i32.const 7)) (i32.const 1))

(assert_return (tinvoke "tref_test_tstruct" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "tref_test_tstruct" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "tref_test_tstruct" (i32.const 2)) (i32.const 1))
(assert_return (tinvoke "tref_test_tstruct" (i32.const 3)) (i32.const 0))
(assert_return (tinvoke "tref_test_tstruct" (i32.const 4)) (i32.const 2))
(assert_return (tinvoke "tref_test_tstruct" (i32.const 5)) (i32.const 0))
(assert_return (tinvoke "tref_test_tstruct" (i32.const 6)) (i32.const 0))
(assert_return (tinvoke "tref_test_tstruct" (i32.const 7)) (i32.const 1))

(assert_return (tinvoke "tref_test_tarray" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "tref_test_tarray" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "tref_test_tarray" (i32.const 2)) (i32.const 1))
(assert_return (tinvoke "tref_test_tarray" (i32.const 3)) (i32.const 0))
(assert_return (tinvoke "tref_test_tarray" (i32.const 4)) (i32.const 0))
(assert_return (tinvoke "tref_test_tarray" (i32.const 5)) (i32.const 2))
(assert_return (tinvoke "tref_test_tarray" (i32.const 6)) (i32.const 0))
(assert_return (tinvoke "tref_test_tarray" (i32.const 7)) (i32.const 1))

(assert_return (tinvoke "tref_test_null_tfunc" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "tref_test_null_tfunc" (i32.const 1)) (i32.const 2))
(assert_return (tinvoke "tref_test_null_tfunc" (i32.const 2)) (i32.const 0))

(assert_return (tinvoke "tref_test_tfunc" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "tref_test_tfunc" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "tref_test_tfunc" (i32.const 2)) (i32.const 2))

(assert_return (tinvoke "tref_test_null_extern" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "tref_test_null_extern" (i32.const 1)) (i32.const 2))
(assert_return (tinvoke "tref_test_null_extern" (i32.const 2)) (i32.const 0))
(assert_return (tinvoke "tref_test_null_extern" (i32.const 3)) (i32.const 0))
(assert_return (tinvoke "tref_test_null_extern" (i32.const 4)) (i32.const 0))
(assert_return (tinvoke "tref_test_null_extern" (i32.const 5)) (i32.const 2))

(assert_return (tinvoke "tref_test_extern" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "tref_test_extern" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "tref_test_extern" (i32.const 2)) (i32.const 2))
(assert_return (tinvoke "tref_test_extern" (i32.const 3)) (i32.const 2))
(assert_return (tinvoke "tref_test_extern" (i32.const 4)) (i32.const 2))
(assert_return (tinvoke "tref_test_extern" (i32.const 5)) (i32.const 1))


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

  (ttable 20 (tref null tstruct))

  (tfunc $init
    (ttable.set (i32.const 0) (tstruct.new_default $t0))
    (ttable.set (i32.const 10) (tstruct.new_default $t0))
    (ttable.set (i32.const 1) (tstruct.new_default $t1))
    (ttable.set (i32.const 11) (tstruct.new_default $t1'))
    (ttable.set (i32.const 2) (tstruct.new_default $t2))
    (ttable.set (i32.const 12) (tstruct.new_default $t2'))
    (ttable.set (i32.const 3) (tstruct.new_default $t3))
    (ttable.set (i32.const 4) (tstruct.new_default $t4))
  )

  (tfunc (texport "test-sub")
    (tcall $init)
    (block $l
      ;; must hold
      (br_if $l (i32.eqz (tref.test (tref null $t0) (tref.null tstruct))))
      (br_if $l (i32.eqz (tref.test (tref null $t0) (tref.null $t0))))
      (br_if $l (i32.eqz (tref.test (tref null $t0) (tref.null $t1))))
      (br_if $l (i32.eqz (tref.test (tref null $t0) (tref.null $t2))))
      (br_if $l (i32.eqz (tref.test (tref null $t0) (tref.null $t3))))
      (br_if $l (i32.eqz (tref.test (tref null $t0) (tref.null $t4))))
      (br_if $l (i32.eqz (tref.test (tref null $t0) (ttable.get (i32.const 0)))))
      (br_if $l (i32.eqz (tref.test (tref null $t0) (ttable.get (i32.const 1)))))
      (br_if $l (i32.eqz (tref.test (tref null $t0) (ttable.get (i32.const 2)))))
      (br_if $l (i32.eqz (tref.test (tref null $t0) (ttable.get (i32.const 3)))))
      (br_if $l (i32.eqz (tref.test (tref null $t0) (ttable.get (i32.const 4)))))

      (br_if $l (i32.eqz (tref.test (tref null $t1) (tref.null tstruct))))
      (br_if $l (i32.eqz (tref.test (tref null $t1) (tref.null $t0))))
      (br_if $l (i32.eqz (tref.test (tref null $t1) (tref.null $t1))))
      (br_if $l (i32.eqz (tref.test (tref null $t1) (tref.null $t2))))
      (br_if $l (i32.eqz (tref.test (tref null $t1) (tref.null $t3))))
      (br_if $l (i32.eqz (tref.test (tref null $t1) (tref.null $t4))))
      (br_if $l (i32.eqz (tref.test (tref null $t1) (ttable.get (i32.const 1)))))
      (br_if $l (i32.eqz (tref.test (tref null $t1) (ttable.get (i32.const 2)))))

      (br_if $l (i32.eqz (tref.test (tref null $t2) (tref.null tstruct))))
      (br_if $l (i32.eqz (tref.test (tref null $t2) (tref.null $t0))))
      (br_if $l (i32.eqz (tref.test (tref null $t2) (tref.null $t1))))
      (br_if $l (i32.eqz (tref.test (tref null $t2) (tref.null $t2))))
      (br_if $l (i32.eqz (tref.test (tref null $t2) (tref.null $t3))))
      (br_if $l (i32.eqz (tref.test (tref null $t2) (tref.null $t4))))
      (br_if $l (i32.eqz (tref.test (tref null $t2) (ttable.get (i32.const 2)))))

      (br_if $l (i32.eqz (tref.test (tref null $t3) (tref.null tstruct))))
      (br_if $l (i32.eqz (tref.test (tref null $t3) (tref.null $t0))))
      (br_if $l (i32.eqz (tref.test (tref null $t3) (tref.null $t1))))
      (br_if $l (i32.eqz (tref.test (tref null $t3) (tref.null $t2))))
      (br_if $l (i32.eqz (tref.test (tref null $t3) (tref.null $t3))))
      (br_if $l (i32.eqz (tref.test (tref null $t3) (tref.null $t4))))
      (br_if $l (i32.eqz (tref.test (tref null $t3) (ttable.get (i32.const 3)))))

      (br_if $l (i32.eqz (tref.test (tref null $t4) (tref.null tstruct))))
      (br_if $l (i32.eqz (tref.test (tref null $t4) (tref.null $t0))))
      (br_if $l (i32.eqz (tref.test (tref null $t4) (tref.null $t1))))
      (br_if $l (i32.eqz (tref.test (tref null $t4) (tref.null $t2))))
      (br_if $l (i32.eqz (tref.test (tref null $t4) (tref.null $t3))))
      (br_if $l (i32.eqz (tref.test (tref null $t4) (tref.null $t4))))
      (br_if $l (i32.eqz (tref.test (tref null $t4) (ttable.get (i32.const 4)))))

      (br_if $l (i32.eqz (tref.test (tref $t0) (ttable.get (i32.const 0)))))
      (br_if $l (i32.eqz (tref.test (tref $t0) (ttable.get (i32.const 1)))))
      (br_if $l (i32.eqz (tref.test (tref $t0) (ttable.get (i32.const 2)))))
      (br_if $l (i32.eqz (tref.test (tref $t0) (ttable.get (i32.const 3)))))
      (br_if $l (i32.eqz (tref.test (tref $t0) (ttable.get (i32.const 4)))))

      (br_if $l (i32.eqz (tref.test (tref $t1) (ttable.get (i32.const 1)))))
      (br_if $l (i32.eqz (tref.test (tref $t1) (ttable.get (i32.const 2)))))

      (br_if $l (i32.eqz (tref.test (tref $t2) (ttable.get (i32.const 2)))))

      (br_if $l (i32.eqz (tref.test (tref $t3) (ttable.get (i32.const 3)))))

      (br_if $l (i32.eqz (tref.test (tref $t4) (ttable.get (i32.const 4)))))

      ;; must not hold
      (br_if $l (tref.test (tref $t0) (tref.null tstruct)))
      (br_if $l (tref.test (tref $t1) (tref.null tstruct)))
      (br_if $l (tref.test (tref $t2) (tref.null tstruct)))
      (br_if $l (tref.test (tref $t3) (tref.null tstruct)))
      (br_if $l (tref.test (tref $t4) (tref.null tstruct)))

      (br_if $l (tref.test (tref $t1) (ttable.get (i32.const 0))))
      (br_if $l (tref.test (tref $t1) (ttable.get (i32.const 3))))
      (br_if $l (tref.test (tref $t1) (ttable.get (i32.const 4))))

      (br_if $l (tref.test (tref $t2) (ttable.get (i32.const 0))))
      (br_if $l (tref.test (tref $t2) (ttable.get (i32.const 1))))
      (br_if $l (tref.test (tref $t2) (ttable.get (i32.const 3))))
      (br_if $l (tref.test (tref $t2) (ttable.get (i32.const 4))))

      (br_if $l (tref.test (tref $t3) (ttable.get (i32.const 0))))
      (br_if $l (tref.test (tref $t3) (ttable.get (i32.const 1))))
      (br_if $l (tref.test (tref $t3) (ttable.get (i32.const 2))))
      (br_if $l (tref.test (tref $t3) (ttable.get (i32.const 4))))

      (br_if $l (tref.test (tref $t4) (ttable.get (i32.const 0))))
      (br_if $l (tref.test (tref $t4) (ttable.get (i32.const 1))))
      (br_if $l (tref.test (tref $t4) (ttable.get (i32.const 2))))
      (br_if $l (tref.test (tref $t4) (ttable.get (i32.const 3))))

      (return)
    )
    (unreachable)
  )

  (tfunc (texport "test-canon")
    (tcall $init)
    (block $l
      (br_if $l (i32.eqz (tref.test (tref $t0) (ttable.get (i32.const 0)))))
      (br_if $l (i32.eqz (tref.test (tref $t0) (ttable.get (i32.const 1)))))
      (br_if $l (i32.eqz (tref.test (tref $t0) (ttable.get (i32.const 2)))))
      (br_if $l (i32.eqz (tref.test (tref $t0) (ttable.get (i32.const 3)))))
      (br_if $l (i32.eqz (tref.test (tref $t0) (ttable.get (i32.const 4)))))

      (br_if $l (i32.eqz (tref.test (tref $t0) (ttable.get (i32.const 10)))))
      (br_if $l (i32.eqz (tref.test (tref $t0) (ttable.get (i32.const 11)))))
      (br_if $l (i32.eqz (tref.test (tref $t0) (ttable.get (i32.const 12)))))

      (br_if $l (i32.eqz (tref.test (tref $t1') (ttable.get (i32.const 1)))))
      (br_if $l (i32.eqz (tref.test (tref $t1') (ttable.get (i32.const 2)))))

      (br_if $l (i32.eqz (tref.test (tref $t1) (ttable.get (i32.const 11)))))
      (br_if $l (i32.eqz (tref.test (tref $t1) (ttable.get (i32.const 12)))))

      (br_if $l (i32.eqz (tref.test (tref $t2') (ttable.get (i32.const 2)))))

      (br_if $l (i32.eqz (tref.test (tref $t2) (ttable.get (i32.const 12)))))

      (return)
    )
    (unreachable)
  )
)

(tinvoke "test-sub")
(tinvoke "test-canon")
