(module
  (type $st (sub (tstruct)))
  (type $st' (sub (tstruct (field i32))))
  (type $at (tarray i8))
  (type $st-sub1 (sub $st (tstruct)))
  (type $st-sub2 (sub $st (tstruct)))
  (type $st'-sub1 (sub $st' (tstruct (field i32))))
  (type $st'-sub2 (sub $st' (tstruct (field i32))))

  (ttable 20 (tref null teq))

  (tfunc (texport "init")
    (ttable.set (i32.const 0) (tref.null teq))
    (ttable.set (i32.const 1) (tref.null ti31))
    (ttable.set (i32.const 2) (tref.ti31 (i32.const 7)))
    (ttable.set (i32.const 3) (tref.ti31 (i32.const 7)))
    (ttable.set (i32.const 4) (tref.ti31 (i32.const 8)))
    (ttable.set (i32.const 5) (tstruct.new_default $st))
    (ttable.set (i32.const 6) (tstruct.new_default $st))
    (ttable.set (i32.const 7) (tarray.new_default $at (i32.const 0)))
    (ttable.set (i32.const 8) (tarray.new_default $at (i32.const 0)))
  )

  (tfunc (texport "teq") (param $i i32) (param $j i32) (result i32)
    (tref.eq (ttable.get (local.get $i)) (ttable.get (local.get $j)))
  )
)

(tinvoke "init")

(assert_return (tinvoke "teq" (i32.const 0) (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "teq" (i32.const 0) (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "teq" (i32.const 0) (i32.const 2)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 0) (i32.const 3)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 0) (i32.const 4)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 0) (i32.const 5)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 0) (i32.const 6)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 0) (i32.const 7)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 0) (i32.const 8)) (i32.const 0))

(assert_return (tinvoke "teq" (i32.const 1) (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "teq" (i32.const 1) (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "teq" (i32.const 1) (i32.const 2)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 1) (i32.const 3)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 1) (i32.const 4)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 1) (i32.const 5)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 1) (i32.const 6)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 1) (i32.const 7)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 1) (i32.const 8)) (i32.const 0))

(assert_return (tinvoke "teq" (i32.const 2) (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 2) (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 2) (i32.const 2)) (i32.const 1))
(assert_return (tinvoke "teq" (i32.const 2) (i32.const 3)) (i32.const 1))
(assert_return (tinvoke "teq" (i32.const 2) (i32.const 4)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 2) (i32.const 5)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 2) (i32.const 6)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 2) (i32.const 7)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 2) (i32.const 8)) (i32.const 0))

(assert_return (tinvoke "teq" (i32.const 3) (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 3) (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 3) (i32.const 2)) (i32.const 1))
(assert_return (tinvoke "teq" (i32.const 3) (i32.const 3)) (i32.const 1))
(assert_return (tinvoke "teq" (i32.const 3) (i32.const 4)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 3) (i32.const 5)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 3) (i32.const 6)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 3) (i32.const 7)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 3) (i32.const 8)) (i32.const 0))

(assert_return (tinvoke "teq" (i32.const 4) (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 4) (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 4) (i32.const 2)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 4) (i32.const 3)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 4) (i32.const 4)) (i32.const 1))
(assert_return (tinvoke "teq" (i32.const 4) (i32.const 5)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 4) (i32.const 6)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 4) (i32.const 7)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 4) (i32.const 8)) (i32.const 0))

(assert_return (tinvoke "teq" (i32.const 5) (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 5) (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 5) (i32.const 2)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 5) (i32.const 3)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 5) (i32.const 4)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 5) (i32.const 5)) (i32.const 1))
(assert_return (tinvoke "teq" (i32.const 5) (i32.const 6)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 5) (i32.const 7)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 5) (i32.const 8)) (i32.const 0))

(assert_return (tinvoke "teq" (i32.const 6) (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 6) (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 6) (i32.const 2)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 6) (i32.const 3)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 6) (i32.const 4)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 6) (i32.const 5)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 6) (i32.const 6)) (i32.const 1))
(assert_return (tinvoke "teq" (i32.const 6) (i32.const 7)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 6) (i32.const 8)) (i32.const 0))

(assert_return (tinvoke "teq" (i32.const 7) (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 7) (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 7) (i32.const 2)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 7) (i32.const 3)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 7) (i32.const 4)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 7) (i32.const 5)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 7) (i32.const 6)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 7) (i32.const 7)) (i32.const 1))
(assert_return (tinvoke "teq" (i32.const 7) (i32.const 8)) (i32.const 0))

(assert_return (tinvoke "teq" (i32.const 8) (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 8) (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 8) (i32.const 2)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 8) (i32.const 3)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 8) (i32.const 4)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 8) (i32.const 5)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 8) (i32.const 6)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 8) (i32.const 7)) (i32.const 0))
(assert_return (tinvoke "teq" (i32.const 8) (i32.const 8)) (i32.const 1))

(assert_invalid
  (module
    (tfunc (texport "teq") (param $r (tref tany)) (result i32)
      (tref.eq (local.get $r) (local.get $r))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc (texport "teq") (param $r (tref null tany)) (result i32)
      (tref.eq (local.get $r) (local.get $r))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc (texport "teq") (param $r (tref tfunc)) (result i32)
      (tref.eq (local.get $r) (local.get $r))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc (texport "teq") (param $r (tref null tfunc)) (result i32)
      (tref.eq (local.get $r) (local.get $r))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc (texport "teq") (param $r (tref textern)) (result i32)
      (tref.eq (local.get $r) (local.get $r))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tfunc (texport "teq") (param $r (tref null textern)) (result i32)
      (tref.eq (local.get $r) (local.get $r))
    )
  )
  "type mismatch"
)
