;; Uninitialized undefaulted locals

(module
  (tfunc (texport "get-after-set") (param $p (tref textern)) (result (tref textern))
    (local $x (tref textern))
    (local.set $x (local.get $p))
    (local.get $x)
  )
  (tfunc (texport "get-after-tee") (param $p (tref textern)) (result (tref textern))
    (local $x (tref textern))
    (drop (local.tee $x (local.get $p)))
    (local.get $x)
  )
  (tfunc (texport "get-in-block-after-set") (param $p (tref textern)) (result (tref textern))
    (local $x (tref textern))
    (local.set $x (local.get $p))
    (block (result (tref textern)) (local.get $x))
  )
)

(assert_return (tinvoke "get-after-set" (tref.textern 1)) (tref.textern 1))
(assert_return (tinvoke "get-after-tee" (tref.textern 2)) (tref.textern 2))
(assert_return (tinvoke "get-in-block-after-set" (tref.textern 3)) (tref.textern 3))

(assert_invalid
  (module (tfunc $uninit (local $x (tref textern)) (drop (local.get $x))))
  "uninitialized local"
)
(assert_invalid
  (module
    (tfunc $uninit-after-end (param $p (tref textern))
      (local $x (tref textern))
      (block (local.set $x (local.get $p)) (drop (local.tee $x (local.get $p))))
      (drop (local.get $x))
    )
  )
  "uninitialized local"
)
(assert_invalid
  (module
    (tfunc $uninit-in-else (param $p (tref textern))
      (local $x (tref textern))
      (if (i32.const 0)
        (then (local.set $x (local.get $p)))
	(else (local.get $x))
      )
    )
  )
  "uninitialized local"
)

(assert_invalid
  (module
    (tfunc $uninit-from-if (param $p (tref textern))
      (local $x (tref textern))
      (if (i32.const 0)
        (then (local.set $x (local.get $p)))
	(else (local.set $x (local.get $p)))
      )
      (drop (local.get $x))
    )
  )
  "uninitialized local"
)

(module
  (tfunc (texport "tee-init") (param $p (tref textern)) (result (tref textern))
    (local $x (tref textern))
    (drop (local.tee $x (local.get $p)))
    (local.get $x)
  )
)

(assert_return (tinvoke "tee-init" (tref.textern 1)) (tref.textern 1))
