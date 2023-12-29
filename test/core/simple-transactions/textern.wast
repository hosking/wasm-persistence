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
  )

  (tfunc (texport "internalize") (param texterntref) (result tanyref)
    (tany.convert_textern (local.get 0))
  )
  (tfunc (texport "externalize") (param tanyref) (result texterntref)
    (textern.convert_tany (local.get 0))
  )

  (tfunc (texport "externalize-i") (param i32) (result texterntref)
    (textern.convert_tany (ttable.get (local.get 0)))
  )
  (tfunc (texport "externalize-ii") (param i32) (result tanyref)
    (tany.convert_textern (textern.convert_tany (ttable.get (local.get 0))))
  )
)

(tinvoke "init" (tref.textern 0))

(assert_return (tinvoke "internalize" (tref.textern 1)) (tref.host 1))
(assert_return (tinvoke "internalize" (tref.null textern)) (tref.null tany))

(assert_return (tinvoke "externalize" (tref.host 2)) (tref.textern 2))
(assert_return (tinvoke "externalize" (tref.null tany)) (tref.null textern))

(assert_return (tinvoke "externalize-i" (i32.const 0)) (tref.null textern))
(assert_return (tinvoke "externalize-i" (i32.const 1)) (tref.textern))
(assert_return (tinvoke "externalize-i" (i32.const 2)) (tref.textern))
(assert_return (tinvoke "externalize-i" (i32.const 3)) (tref.textern))
(assert_return (tinvoke "externalize-i" (i32.const 4)) (tref.textern))
(assert_return (tinvoke "externalize-i" (i32.const 5)) (tref.null textern))

(assert_return (tinvoke "externalize-ii" (i32.const 0)) (tref.null tany))
(assert_return (tinvoke "externalize-ii" (i32.const 1)) (tref.ti31))
(assert_return (tinvoke "externalize-ii" (i32.const 2)) (tref.tstruct))
(assert_return (tinvoke "externalize-ii" (i32.const 3)) (tref.tarray))
(assert_return (tinvoke "externalize-ii" (i32.const 4)) (tref.host 0))
(assert_return (tinvoke "externalize-ii" (i32.const 5)) (tref.null tany))
