(assert_invalid
  (module (tfunc) (tstart 1))
  "unknown tfunction"
)

(assert_invalid
  (module
    (tfunc $main (result i32) (return (i32.const 0)))
    (tstart $main)
  )
  "tstart tfunction"
)
(assert_invalid
  (module
    (tfunc $main (param $a i32))
    (tstart $main)
  )
  "tstart tfunction"
)

(module
  (tmemory (tdata "A"))
  (tfunc $inc
    (i32.tstore8
      (i32.const 0)
      (i32.add
        (i32.tload8_u (i32.const 0))
        (i32.const 1)
      )
    )
  )
  (tfunc $get (result i32)
    (return (i32.tload8_u (i32.const 0)))
  )
  (tfunc $main
    (tcall $inc)
    (tcall $inc)
    (tcall $inc)
  )

  (tstart $main)
  (texport "inc" (tfunc $inc))
  (texport "get" (tfunc $get))
)
(assert_return (tinvoke "get") (i32.const 68))
(tinvoke "inc")
(assert_return (tinvoke "get") (i32.const 69))
(tinvoke "inc")
(assert_return (tinvoke "get") (i32.const 70))

(module
  (tmemory (tdata "A"))
  (tfunc $inc
    (i32.tstore8
      (i32.const 0)
      (i32.add
        (i32.tload8_u (i32.const 0))
        (i32.const 1)
      )
    )
  )
  (tfunc $get (result i32)
    (return (i32.tload8_u (i32.const 0)))
  )
  (tfunc $main
    (tcall $inc)
    (tcall $inc)
    (tcall $inc)
  )
  (tstart 2)
  (texport "inc" (tfunc $inc))
  (texport "get" (tfunc $get))
)
(assert_return (tinvoke "get") (i32.const 68))
(tinvoke "inc")
(assert_return (tinvoke "get") (i32.const 69))
(tinvoke "inc")
(assert_return (tinvoke "get") (i32.const 70))

(module
  (tfunc $print_i32 (timport "spectest" "tprint_i32") (param i32))
  (tfunc $main (tcall $print_i32 (i32.const 1)))
  (tstart 1)
)

(module
  (tfunc $print_i32 (timport "spectest" "tprint_i32") (param i32))
  (tfunc $main (tcall $print_i32 (i32.const 2)))
  (tstart $main)
)

(module
  (tfunc $print (timport "spectest" "tprint"))
  (tstart $print)
)

(assert_trap
  (module (tfunc $main (unreachable)) (tstart $main))
  "unreachable"
)

(assert_malformed
  (module quote "(module (tfunc $a (unreachable)) (tfunc $b (unreachable)) (tstart $a) (tstart $b))")
  "multiple start/tstart sections"
)
