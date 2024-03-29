(assert_invalid
  (module (tfunc) (start 1))
  "unknown function"
)

(assert_invalid
  (module
    (tfunc $main (result i32) (return (i32.const 0)))
    (start $main)
  )
  "start function"
)
(assert_invalid
  (module
    (tfunc $main (param $a i32))
    (start $main)
  )
  "start function"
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

  (start $main)
  (export "inc" (tfunc $inc))
  (export "get" (tfunc $get))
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
  (start 2)
  (export "inc" (tfunc $inc))
  (export "get" (tfunc $get))
)
(assert_return (tinvoke "get") (i32.const 68))
(tinvoke "inc")
(assert_return (tinvoke "get") (i32.const 69))
(tinvoke "inc")
(assert_return (tinvoke "get") (i32.const 70))

(module
  (tfunc $print_i32 (import "spectest" "tprint_i32") (param i32))
  (tfunc $main (tcall $print_i32 (i32.const 1)))
  (start 1)
)

(module
  (tfunc $print_i32 (import "spectest" "tprint_i32") (param i32))
  (tfunc $main (tcall $print_i32 (i32.const 2)))
  (start $main)
)

(module
  (tfunc $print (import "spectest" "tprint"))
  (start $print)
)

(assert_trap
  (module (tfunc $main (unreachable)) (start $main))
  "unreachable"
)

(assert_malformed
  (module quote "(module (tfunc $a (unreachable)) (tfunc $b (unreachable)) (start $a) (start $b))")
  "multiple start sections"
)
