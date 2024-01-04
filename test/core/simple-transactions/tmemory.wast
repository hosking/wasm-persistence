;; Test tmemory section structure

(module (tmemory 0))
(module (tmemory 1))
(module (tmemory 0 0))
(module (tmemory 0 1))
(module (tmemory 1 256))
(module (tmemory 0 65536))

(assert_invalid (module (tmemory 0) (tmemory 0)) "multiple tmemories")
(assert_invalid (module (tmemory (timport "spectest" "tmemory") 0) (tmemory 0)) "multiple tmemories")

(module (tmemory (tdata)) (tfunc (texport "memsize") (result i32) (tmemory.size)))
(assert_return (tinvoke "memsize") (i32.const 0))
(module (tmemory (tdata "")) (tfunc (texport "memsize") (result i32) (tmemory.size)))
(assert_return (tinvoke "memsize") (i32.const 0))
(module (tmemory (tdata "x")) (tfunc (texport "memsize") (result i32) (tmemory.size)))
(assert_return (tinvoke "memsize") (i32.const 1))

(assert_invalid (module (tdata (i32.const 0))) "unknown tmemory")
(assert_invalid (module (tdata (i32.const 0) "")) "unknown tmemory")
(assert_invalid (module (tdata (i32.const 0) "x")) "unknown tmemory")

(assert_invalid
  (module (tfunc (drop (f32.tload (i32.const 0)))))
  "unknown tmemory"
)
(assert_invalid
  (module (tfunc (f32.tstore (i32.const 0) (f32.const 0))))
  "unknown tmemory"
)
(assert_invalid
  (module (tfunc (drop (i32.tload8_s (i32.const 0)))))
  "unknown tmemory"
)
(assert_invalid
  (module (tfunc (i32.tstore8 (i32.const 0) (i32.const 0))))
  "unknown tmemory"
)
(assert_invalid
  (module (tfunc (drop (tmemory.size))))
  "unknown tmemory"
)
(assert_invalid
  (module (tfunc (drop (tmemory.grow (i32.const 0)))))
  "unknown tmemory"
)


(assert_invalid
  (module (tmemory 1 0))
  "size minimum must not be greater than maximum"
)
(assert_invalid
  (module (tmemory 65537))
  "tmemory size must be at most 65536 pages (4GiB)"
)
(assert_invalid
  (module (tmemory 2147483648))
  "tmemory size must be at most 65536 pages (4GiB)"
)
(assert_invalid
  (module (tmemory 4294967295))
  "tmemory size must be at most 65536 pages (4GiB)"
)
(assert_invalid
  (module (tmemory 0 65537))
  "tmemory size must be at most 65536 pages (4GiB)"
)
(assert_invalid
  (module (tmemory 0 2147483648))
  "tmemory size must be at most 65536 pages (4GiB)"
)
(assert_invalid
  (module (tmemory 0 4294967295))
  "tmemory size must be at most 65536 pages (4GiB)"
)

(assert_malformed
  (module quote "(tmemory 0x1_0000_0000)")
  "i32 constant out of range"
)
(assert_malformed
  (module quote "(tmemory 0x1_0000_0000 0x1_0000_0000)")
  "i32 constant out of range"
)
(assert_malformed
  (module quote "(tmemory 0 0x1_0000_0000)")
  "i32 constant out of range"
)

(module
  (tmemory 1)
  (tdata (i32.const 0) "ABC\a7D") (tdata (i32.const 20) "WASM")

  ;; Tdata section
  (tfunc (texport "tdata") (result i32)
    (i32.and
      (i32.and
        (i32.and
          (i32.eq (i32.tload8_u (i32.const 0)) (i32.const 65))
          (i32.eq (i32.tload8_u (i32.const 3)) (i32.const 167))
        )
        (i32.and
          (i32.eq (i32.tload8_u (i32.const 6)) (i32.const 0))
          (i32.eq (i32.tload8_u (i32.const 19)) (i32.const 0))
        )
      )
      (i32.and
        (i32.and
          (i32.eq (i32.tload8_u (i32.const 20)) (i32.const 87))
          (i32.eq (i32.tload8_u (i32.const 23)) (i32.const 77))
        )
        (i32.and
          (i32.eq (i32.tload8_u (i32.const 24)) (i32.const 0))
          (i32.eq (i32.tload8_u (i32.const 1023)) (i32.const 0))
        )
      )
    )
  )

  ;; Tmemory cast
  (tfunc (texport "cast") (result f64)
    (i64.tstore (i32.const 8) (i64.const -12345))
    (if
      (f64.eq
        (f64.tload (i32.const 8))
        (f64.reinterpret_i64 (i64.const -12345))
      )
      (then (return (f64.const 0)))
    )
    (i64.tstore align=1 (i32.const 9) (i64.const 0))
    (i32.tstore16 align=1 (i32.const 15) (i32.const 16453))
    (f64.tload align=1 (i32.const 9))
  )

  ;; Sign and zero extending tmemory tloads
  (tfunc (texport "i32_tload8_s") (param $i i32) (result i32)
	(i32.tstore8 (i32.const 8) (local.get $i))
	(i32.tload8_s (i32.const 8))
  )
  (tfunc (texport "i32_tload8_u") (param $i i32) (result i32)
	(i32.tstore8 (i32.const 8) (local.get $i))
	(i32.tload8_u (i32.const 8))
  )
  (tfunc (texport "i32_tload16_s") (param $i i32) (result i32)
	(i32.tstore16 (i32.const 8) (local.get $i))
	(i32.tload16_s (i32.const 8))
  )
  (tfunc (texport "i32_tload16_u") (param $i i32) (result i32)
	(i32.tstore16 (i32.const 8) (local.get $i))
	(i32.tload16_u (i32.const 8))
  )
  (tfunc (texport "i64_tload8_s") (param $i i64) (result i64)
	(i64.tstore8 (i32.const 8) (local.get $i))
	(i64.tload8_s (i32.const 8))
  )
  (tfunc (texport "i64_tload8_u") (param $i i64) (result i64)
	(i64.tstore8 (i32.const 8) (local.get $i))
	(i64.tload8_u (i32.const 8))
  )
  (tfunc (texport "i64_tload16_s") (param $i i64) (result i64)
	(i64.tstore16 (i32.const 8) (local.get $i))
	(i64.tload16_s (i32.const 8))
  )
  (tfunc (texport "i64_tload16_u") (param $i i64) (result i64)
	(i64.tstore16 (i32.const 8) (local.get $i))
	(i64.tload16_u (i32.const 8))
  )
  (tfunc (texport "i64_tload32_s") (param $i i64) (result i64)
	(i64.tstore32 (i32.const 8) (local.get $i))
	(i64.tload32_s (i32.const 8))
  )
  (tfunc (texport "i64_tload32_u") (param $i i64) (result i64)
	(i64.tstore32 (i32.const 8) (local.get $i))
	(i64.tload32_u (i32.const 8))
  )
)

(assert_return (tinvoke "tdata") (i32.const 1))
(assert_return (tinvoke "cast") (f64.const 42.0))

(assert_return (tinvoke "i32_tload8_s" (i32.const -1)) (i32.const -1))
(assert_return (tinvoke "i32_tload8_u" (i32.const -1)) (i32.const 255))
(assert_return (tinvoke "i32_tload16_s" (i32.const -1)) (i32.const -1))
(assert_return (tinvoke "i32_tload16_u" (i32.const -1)) (i32.const 65535))

(assert_return (tinvoke "i32_tload8_s" (i32.const 100)) (i32.const 100))
(assert_return (tinvoke "i32_tload8_u" (i32.const 200)) (i32.const 200))
(assert_return (tinvoke "i32_tload16_s" (i32.const 20000)) (i32.const 20000))
(assert_return (tinvoke "i32_tload16_u" (i32.const 40000)) (i32.const 40000))

(assert_return (tinvoke "i32_tload8_s" (i32.const 0xfedc6543)) (i32.const 0x43))
(assert_return (tinvoke "i32_tload8_s" (i32.const 0x3456cdef)) (i32.const 0xffffffef))
(assert_return (tinvoke "i32_tload8_u" (i32.const 0xfedc6543)) (i32.const 0x43))
(assert_return (tinvoke "i32_tload8_u" (i32.const 0x3456cdef)) (i32.const 0xef))
(assert_return (tinvoke "i32_tload16_s" (i32.const 0xfedc6543)) (i32.const 0x6543))
(assert_return (tinvoke "i32_tload16_s" (i32.const 0x3456cdef)) (i32.const 0xffffcdef))
(assert_return (tinvoke "i32_tload16_u" (i32.const 0xfedc6543)) (i32.const 0x6543))
(assert_return (tinvoke "i32_tload16_u" (i32.const 0x3456cdef)) (i32.const 0xcdef))

(assert_return (tinvoke "i64_tload8_s" (i64.const -1)) (i64.const -1))
(assert_return (tinvoke "i64_tload8_u" (i64.const -1)) (i64.const 255))
(assert_return (tinvoke "i64_tload16_s" (i64.const -1)) (i64.const -1))
(assert_return (tinvoke "i64_tload16_u" (i64.const -1)) (i64.const 65535))
(assert_return (tinvoke "i64_tload32_s" (i64.const -1)) (i64.const -1))
(assert_return (tinvoke "i64_tload32_u" (i64.const -1)) (i64.const 4294967295))

(assert_return (tinvoke "i64_tload8_s" (i64.const 100)) (i64.const 100))
(assert_return (tinvoke "i64_tload8_u" (i64.const 200)) (i64.const 200))
(assert_return (tinvoke "i64_tload16_s" (i64.const 20000)) (i64.const 20000))
(assert_return (tinvoke "i64_tload16_u" (i64.const 40000)) (i64.const 40000))
(assert_return (tinvoke "i64_tload32_s" (i64.const 20000)) (i64.const 20000))
(assert_return (tinvoke "i64_tload32_u" (i64.const 40000)) (i64.const 40000))

(assert_return (tinvoke "i64_tload8_s" (i64.const 0xfedcba9856346543)) (i64.const 0x43))
(assert_return (tinvoke "i64_tload8_s" (i64.const 0x3456436598bacdef)) (i64.const 0xffffffffffffffef))
(assert_return (tinvoke "i64_tload8_u" (i64.const 0xfedcba9856346543)) (i64.const 0x43))
(assert_return (tinvoke "i64_tload8_u" (i64.const 0x3456436598bacdef)) (i64.const 0xef))
(assert_return (tinvoke "i64_tload16_s" (i64.const 0xfedcba9856346543)) (i64.const 0x6543))
(assert_return (tinvoke "i64_tload16_s" (i64.const 0x3456436598bacdef)) (i64.const 0xffffffffffffcdef))
(assert_return (tinvoke "i64_tload16_u" (i64.const 0xfedcba9856346543)) (i64.const 0x6543))
(assert_return (tinvoke "i64_tload16_u" (i64.const 0x3456436598bacdef)) (i64.const 0xcdef))
(assert_return (tinvoke "i64_tload32_s" (i64.const 0xfedcba9856346543)) (i64.const 0x56346543))
(assert_return (tinvoke "i64_tload32_s" (i64.const 0x3456436598bacdef)) (i64.const 0xffffffff98bacdef))
(assert_return (tinvoke "i64_tload32_u" (i64.const 0xfedcba9856346543)) (i64.const 0x56346543))
(assert_return (tinvoke "i64_tload32_u" (i64.const 0x3456436598bacdef)) (i64.const 0x98bacdef))

;; Duplicate identifier errors

(assert_malformed (module quote
  "(tmemory $foo 1)"
  "(tmemory $foo 1)")
  "duplicate tmemory")
(assert_malformed (module quote
  "(timport \"\" \"\" (tmemory $foo 1))"
  "(tmemory $foo 1)")
  "duplicate tmemory")
(assert_malformed (module quote
  "(timport \"\" \"\" (tmemory $foo 1))"
  "(timport \"\" \"\" (tmemory $foo 1))")
  "duplicate tmemory")
