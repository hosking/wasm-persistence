(module
  (tfunc (texport "f") (param $x i32) (result i32) (local.get $x))
)
(tregister "M")

(module
  (tfunc $f (timport "M" "f") (param i32) (result i32))
  (tfunc $g (param $x i32) (result i32)
    (i32.add (local.get $x) (i32.const 1))
  )

  (tglobal tfuncref (tref.tfunc $f))
  (tglobal tfuncref (tref.tfunc $g))
  (tglobal $v (mut tfuncref) (tref.tfunc $f))

  (tglobal tfuncref (tref.tfunc $gf1))
  (tglobal tfuncref (tref.tfunc $gf2))
  (tfunc (drop (tref.tfunc $ff1)) (drop (tref.tfunc $ff2)))
  (telem declare tfunc $gf1 $ff1)
  (telem declare tfuncref (tref.tfunc $gf2) (tref.tfunc $ff2))
  (tfunc $gf1)
  (tfunc $gf2)
  (tfunc $ff1)
  (tfunc $ff2)

  (tfunc (texport "is_null-f") (result i32)
    (tref.is_null (tref.tfunc $f))
  )
  (tfunc (texport "is_null-g") (result i32)
    (tref.is_null (tref.tfunc $g))
  )
  (tfunc (texport "is_null-v") (result i32)
    (tref.is_null (tglobal.get $v))
  )

  (tfunc (texport "set-f") (tglobal.set $v (tref.tfunc $f)))
  (tfunc (texport "set-g") (tglobal.set $v (tref.tfunc $g)))

  (ttable $t 1 tfuncref)
  (telem declare tfunc $f $g)

  (tfunc (texport "call-f") (param $x i32) (result i32)
    (ttable.set $t (i32.const 0) (tref.tfunc $f))
    (tcall_indirect $t (param i32) (result i32) (local.get $x) (i32.const 0))
  )
  (tfunc (texport "call-g") (param $x i32) (result i32)
    (ttable.set $t (i32.const 0) (tref.tfunc $g))
    (tcall_indirect $t (param i32) (result i32) (local.get $x) (i32.const 0))
  )
  (tfunc (texport "call-v") (param $x i32) (result i32)
    (ttable.set $t (i32.const 0) (tglobal.get $v))
    (tcall_indirect $t (param i32) (result i32) (local.get $x) (i32.const 0))
  )
)

(assert_return (tinvoke "is_null-f") (i32.const 0))
(assert_return (tinvoke "is_null-g") (i32.const 0))
(assert_return (tinvoke "is_null-v") (i32.const 0))

(assert_return (tinvoke "call-f" (i32.const 4)) (i32.const 4))
(assert_return (tinvoke "call-g" (i32.const 4)) (i32.const 5))
(assert_return (tinvoke "call-v" (i32.const 4)) (i32.const 4))
(tinvoke "set-g")
(assert_return (tinvoke "call-v" (i32.const 4)) (i32.const 5))
(tinvoke "set-f")
(assert_return (tinvoke "call-v" (i32.const 4)) (i32.const 4))

(assert_invalid
  (module
    (tfunc $f (timport "M" "f") (param i32) (result i32))
    (tfunc $g (timport "M" "g") (param i32) (result i32))
    (tglobal tfuncref (tref.tfunc 7))
  )
  "unknown tfunction 7"
)


;; Reference declaration

(module
  (tfunc $f1)
  (tfunc $f2)
  (tfunc $f3)
  (tfunc $f4)
  (tfunc $f5)
  (tfunc $f6)

  (ttable $t 1 tfuncref)

  (tglobal tfuncref (tref.tfunc $f1))
  (texport "f" (tfunc $f2))
  (telem (ttable $t) (i32.const 0) tfunc $f3)
  (telem (ttable $t) (i32.const 0) tfuncref (tref.tfunc $f4))
  (telem tfunc $f5)
  (telem tfuncref (tref.tfunc $f6))

  (tfunc
    (tref.tfunc $f1)
    (tref.tfunc $f2)
    (tref.tfunc $f3)
    (tref.tfunc $f4)
    (tref.tfunc $f5)
    (tref.tfunc $f6)
    (return)
  )
)

(assert_invalid
  (module (tfunc $f (drop (tref.tfunc $f))))
  "undeclared tfunction reference"
)
(assert_invalid
  (module (tstart $f) (tfunc $f (drop (tref.tfunc $f))))
  "undeclared tfunction reference"
)
