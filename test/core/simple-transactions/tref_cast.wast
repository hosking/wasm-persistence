;; Abstract Types

(module
  (type $ft (tfunc))
  (type $st (tstruct))
  (type $at (tarray i8))

  (ttable 10 tanyref)

  (telem declare tfunc $f)
  (tfunc $f)

  (tfunc (texport "init") (param $x texterntref)
    (ttable.set (i32.const 0) (tref.null tany))
    (ttable.set (i32.const 1) (tref.ti31 (i32.const 7)))
    (ttable.set (i32.const 2) (tstruct.new_default $st))
    (ttable.set (i32.const 3) (tarray.new_default $at (i32.const 0)))
    (ttable.set (i32.const 4) (tany.convert_textern (local.get $x)))
    (ttable.set (i32.const 5) (tref.null ti31))
    (ttable.set (i32.const 6) (tref.null tstruct))
    (ttable.set (i32.const 7) (tref.null tnone))
  )

  (tfunc (texport "tref_cast_non_null") (param $i i32)
    (drop (tref.as_non_null (ttable.get (local.get $i))))
    (drop (tref.cast (tref null tany) (ttable.get (local.get $i))))
  )
  (tfunc (texport "tref_cast_null") (param $i i32)
    (drop (tref.cast tanyref (ttable.get (local.get $i))))
    (drop (tref.cast tstructref (ttable.get (local.get $i))))
    (drop (tref.cast tarrayref (ttable.get (local.get $i))))
    (drop (tref.cast ti31ref (ttable.get (local.get $i))))
    (drop (tref.cast tnullref (ttable.get (local.get $i))))
  )
  (tfunc (texport "tref_cast_i31") (param $i i32)
    (drop (tref.cast (tref ti31) (ttable.get (local.get $i))))
    (drop (tref.cast ti31ref (ttable.get (local.get $i))))
  )
  (tfunc (texport "tref_cast_tstruct") (param $i i32)
    (drop (tref.cast (tref tstruct) (ttable.get (local.get $i))))
    (drop (tref.cast tstructref (ttable.get (local.get $i))))
  )
  (tfunc (texport "tref_cast_tarray") (param $i i32)
    (drop (tref.cast (tref tarray) (ttable.get (local.get $i))))
    (drop (tref.cast tarrayref (ttable.get (local.get $i))))
  )
)

(tinvoke "init" (tref.textern 0))

(assert_trap (tinvoke "tref_cast_non_null" (i32.const 0)) "null treference")
(assert_return (tinvoke "tref_cast_non_null" (i32.const 1)))
(assert_return (tinvoke "tref_cast_non_null" (i32.const 2)))
(assert_return (tinvoke "tref_cast_non_null" (i32.const 3)))
(assert_return (tinvoke "tref_cast_non_null" (i32.const 4)))
(assert_trap (tinvoke "tref_cast_non_null" (i32.const 5)) "null treference")
(assert_trap (tinvoke "tref_cast_non_null" (i32.const 6)) "null treference")
(assert_trap (tinvoke "tref_cast_non_null" (i32.const 7)) "null treference")

(assert_return (tinvoke "tref_cast_null" (i32.const 0)))
(assert_trap (tinvoke "tref_cast_null" (i32.const 1)) "cast failure")
(assert_trap (tinvoke "tref_cast_null" (i32.const 2)) "cast failure")
(assert_trap (tinvoke "tref_cast_null" (i32.const 3)) "cast failure")
(assert_trap (tinvoke "tref_cast_null" (i32.const 4)) "cast failure")
(assert_return (tinvoke "tref_cast_null" (i32.const 5)))
(assert_return (tinvoke "tref_cast_null" (i32.const 6)))
(assert_return (tinvoke "tref_cast_null" (i32.const 7)))

(assert_trap (tinvoke "tref_cast_i31" (i32.const 0)) "cast failure")
(assert_return (tinvoke "tref_cast_i31" (i32.const 1)))
(assert_trap (tinvoke "tref_cast_i31" (i32.const 2)) "cast failure")
(assert_trap (tinvoke "tref_cast_i31" (i32.const 3)) "cast failure")
(assert_trap (tinvoke "tref_cast_i31" (i32.const 4)) "cast failure")
(assert_trap (tinvoke "tref_cast_i31" (i32.const 5)) "cast failure")
(assert_trap (tinvoke "tref_cast_i31" (i32.const 6)) "cast failure")
(assert_trap (tinvoke "tref_cast_i31" (i32.const 7)) "cast failure")

(assert_trap (tinvoke "tref_cast_tstruct" (i32.const 0)) "cast failure")
(assert_trap (tinvoke "tref_cast_tstruct" (i32.const 1)) "cast failure")
(assert_return (tinvoke "tref_cast_tstruct" (i32.const 2)))
(assert_trap (tinvoke "tref_cast_tstruct" (i32.const 3)) "cast failure")
(assert_trap (tinvoke "tref_cast_tstruct" (i32.const 4)) "cast failure")
(assert_trap (tinvoke "tref_cast_tstruct" (i32.const 5)) "cast failure")
(assert_trap (tinvoke "tref_cast_tstruct" (i32.const 6)) "cast failure")
(assert_trap (tinvoke "tref_cast_tstruct" (i32.const 7)) "cast failure")

(assert_trap (tinvoke "tref_cast_tarray" (i32.const 0)) "cast failure")
(assert_trap (tinvoke "tref_cast_tarray" (i32.const 1)) "cast failure")
(assert_trap (tinvoke "tref_cast_tarray" (i32.const 2)) "cast failure")
(assert_return (tinvoke "tref_cast_tarray" (i32.const 3)))
(assert_trap (tinvoke "tref_cast_tarray" (i32.const 4)) "cast failure")
(assert_trap (tinvoke "tref_cast_tarray" (i32.const 5)) "cast failure")
(assert_trap (tinvoke "tref_cast_tarray" (i32.const 6)) "cast failure")
(assert_trap (tinvoke "tref_cast_tarray" (i32.const 7)) "cast failure")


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

    (drop (tref.cast (tref null $t0) (tref.null tstruct)))
    (drop (tref.cast (tref null $t0) (ttable.get (i32.const 0))))
    (drop (tref.cast (tref null $t0) (ttable.get (i32.const 1))))
    (drop (tref.cast (tref null $t0) (ttable.get (i32.const 2))))
    (drop (tref.cast (tref null $t0) (ttable.get (i32.const 3))))
    (drop (tref.cast (tref null $t0) (ttable.get (i32.const 4))))

    (drop (tref.cast (tref null $t0) (tref.null tstruct)))
    (drop (tref.cast (tref null $t1) (ttable.get (i32.const 1))))
    (drop (tref.cast (tref null $t1) (ttable.get (i32.const 2))))

    (drop (tref.cast (tref null $t0) (tref.null tstruct)))
    (drop (tref.cast (tref null $t2) (ttable.get (i32.const 2))))

    (drop (tref.cast (tref null $t0) (tref.null tstruct)))
    (drop (tref.cast (tref null $t3) (ttable.get (i32.const 3))))

    (drop (tref.cast (tref null $t4) (ttable.get (i32.const 4))))

    (drop (tref.cast (tref $t0) (ttable.get (i32.const 0))))
    (drop (tref.cast (tref $t0) (ttable.get (i32.const 1))))
    (drop (tref.cast (tref $t0) (ttable.get (i32.const 2))))
    (drop (tref.cast (tref $t0) (ttable.get (i32.const 3))))
    (drop (tref.cast (tref $t0) (ttable.get (i32.const 4))))

    (drop (tref.cast (tref $t1) (ttable.get (i32.const 1))))
    (drop (tref.cast (tref $t1) (ttable.get (i32.const 2))))

    (drop (tref.cast (tref $t2) (ttable.get (i32.const 2))))

    (drop (tref.cast (tref $t3) (ttable.get (i32.const 3))))

    (drop (tref.cast (tref $t4) (ttable.get (i32.const 4))))
  )

  (tfunc (texport "test-canon")
    (tcall $init)

    (drop (tref.cast (tref $t0) (ttable.get (i32.const 0))))
    (drop (tref.cast (tref $t0) (ttable.get (i32.const 1))))
    (drop (tref.cast (tref $t0) (ttable.get (i32.const 2))))
    (drop (tref.cast (tref $t0) (ttable.get (i32.const 3))))
    (drop (tref.cast (tref $t0) (ttable.get (i32.const 4))))

    (drop (tref.cast (tref $t0) (ttable.get (i32.const 10))))
    (drop (tref.cast (tref $t0) (ttable.get (i32.const 11))))
    (drop (tref.cast (tref $t0) (ttable.get (i32.const 12))))

    (drop (tref.cast (tref $t1') (ttable.get (i32.const 1))))
    (drop (tref.cast (tref $t1') (ttable.get (i32.const 2))))

    (drop (tref.cast (tref $t1) (ttable.get (i32.const 11))))
    (drop (tref.cast (tref $t1) (ttable.get (i32.const 12))))

    (drop (tref.cast (tref $t2') (ttable.get (i32.const 2))))

    (drop (tref.cast (tref $t2) (ttable.get (i32.const 12))))
  )
)

(tinvoke "test-sub")
(tinvoke "test-canon")
