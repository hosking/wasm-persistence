;; Test that optimizers don't do redundant-load, store-to-load, or dead-store
;; optimizations when there are interfering stores, even of different types
;; and to non-identical addresses.

(module
  (tmemory 1 1)

  (tfunc (texport "zero_everything")
    (i32.tstore (i32.const 0) (i32.const 0))
    (i32.tstore (i32.const 4) (i32.const 0))
    (i32.tstore (i32.const 8) (i32.const 0))
    (i32.tstore (i32.const 12) (i32.const 0))
  )

  (tfunc (texport "test_tstore_to_tload") (result i32)
    (i32.tstore (i32.const 8) (i32.const 0))
    (f32.tstore (i32.const 5) (f32.const -0.0))
    (i32.tload (i32.const 8))
  )

  (tfunc (texport "test_redundant_tload") (result i32)
    (local $t i32)
    (local $s i32)
    (local.set $t (i32.tload (i32.const 8)))
    (i32.tstore (i32.const 5) (i32.const 0x80000000))
    (local.set $s (i32.tload (i32.const 8)))
    (i32.add (local.get $t) (local.get $s))
  )

  (tfunc (texport "test_dead_tstore") (result f32)
    (local $t f32)
    (i32.tstore (i32.const 8) (i32.const 0x23232323))
    (local.set $t (f32.tload (i32.const 11)))
    (i32.tstore (i32.const 8) (i32.const 0))
    (local.get $t)
  )

  ;; A function named "malloc" which implementations nonetheless shouldn't
  ;; assume behaves like C malloc.
  (tfunc $malloc (texport "malloc")
     (param $size i32)
     (result i32)
     (i32.const 16)
  )

  ;; Tcall malloc twice, but unlike C malloc, we don't get non-aliasing pointers.
  (tfunc (texport "malloc_aliasing")
     (result i32)
     (local $x i32)
     (local $y i32)
     (local.set $x (tcall $malloc (i32.const 4)))
     (local.set $y (tcall $malloc (i32.const 4)))
     (i32.tstore (local.get $x) (i32.const 42))
     (i32.tstore (local.get $y) (i32.const 43))
     (i32.tload (local.get $x))
  )
)

(assert_return (tinvoke "test_tstore_to_tload") (i32.const 0x00000080))
(tinvoke "zero_everything")
(assert_return (tinvoke "test_redundant_tload") (i32.const 0x00000080))
(tinvoke "zero_everything")
(assert_return (tinvoke "test_dead_tstore") (f32.const 0x1.18p-144))
(tinvoke "zero_everything")
(assert_return (tinvoke "malloc_aliasing") (i32.const 43))
