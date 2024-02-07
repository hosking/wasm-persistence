;; Valid alignment

(module (tmemory 1) (tfunc (drop (v128.tload align=1 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload align=2 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload align=4 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload align=8 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload align=16 (i32.const 0)))))

(module (tmemory 1) (tfunc (v128.tstore align=1 (i32.const 0) (v128.const i32x4 0 1 2 3))))
(module (tmemory 1) (tfunc (v128.tstore align=2 (i32.const 0) (v128.const i32x4 0 1 2 3))))
(module (tmemory 1) (tfunc (v128.tstore align=4 (i32.const 0) (v128.const i32x4 0 1 2 3))))
(module (tmemory 1) (tfunc (v128.tstore align=8 (i32.const 0) (v128.const i32x4 0 1 2 3))))
(module (tmemory 1) (tfunc (v128.tstore align=16 (i32.const 0) (v128.const i32x4 0 1 2 3))))

(module (tmemory 1) (tfunc (drop (v128.tload8x8_s align=1 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload8x8_s align=2 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload8x8_s align=4 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload8x8_s align=8 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload8x8_u align=1 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload8x8_u align=2 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload8x8_u align=4 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload8x8_u align=8 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload16x4_s align=1 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload16x4_s align=2 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload16x4_s align=4 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload16x4_s align=8 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload16x4_u align=1 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload16x4_u align=2 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload16x4_u align=4 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload16x4_u align=8 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload32x2_s align=1 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload32x2_s align=2 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload32x2_s align=4 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload32x2_s align=8 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload32x2_u align=1 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload32x2_u align=2 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload32x2_u align=4 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload32x2_u align=8 (i32.const 0)))))

(module (tmemory 1) (tfunc (drop (v128.tload8_splat align=1 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload16_splat align=1 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload16_splat align=2 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload32_splat align=1 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload32_splat align=2 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload32_splat align=4 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload64_splat align=1 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload64_splat align=2 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload64_splat align=4 (i32.const 0)))))
(module (tmemory 1) (tfunc (drop (v128.tload64_splat align=8 (i32.const 0)))))

;; Invalid alignment

(assert_invalid
  (module (tmemory 1) (tfunc (drop (v128.tload align=32 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc(v128.tstore align=32 (i32.const 0) (v128.const i32x4 0 0 0 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 1) (tfunc (result v128) (v128.tload8x8_s align=16 (i32.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 1) (tfunc (result v128) (v128.tload8x8_u align=16 (i32.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 1) (tfunc (result v128) (v128.tload16x4_s align=16 (i32.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 1) (tfunc (result v128) (v128.tload16x4_u align=16 (i32.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 1) (tfunc (result v128) (v128.tload32x2_s align=16 (i32.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 1) (tfunc (result v128) (v128.tload32x2_u align=16 (i32.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 1) (tfunc (result v128) (v128.tload8_splat align=2 (i32.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 1) (tfunc (result v128) (v128.tload16_splat align=4 (i32.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 1) (tfunc (result v128) (v128.tload32_splat align=8 (i32.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 1) (tfunc (result v128) (v128.tload64_splat align=16 (i32.const 0))))
  "alignment must not be larger than natural"
)

;; Malformed alignment

(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (drop (v128.tload align=-1 (i32.const 0))))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (drop (v128.tload align=0 (i32.const 0))))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (drop (v128.tload align=7 (i32.const 0))))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (v128.tstore align=-1 (i32.const 0) (v128.const i32x4 0 0 0 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 0) (tfunc (v128.tstore align=0 (i32.const 0) (v128.const i32x4 0 0 0 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 0) (tfunc (v128.tstore align=7 (i32.const 0) (v128.const i32x4 0 0 0 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload8x8_s align=-1 (i32.const 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload8x8_s align=0 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload8x8_s align=7 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload8x8_u align=-1 (i32.const 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload8x8_u align=0 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload8x8_u align=7 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload16x4_s align=-1 (i32.const 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload16x4_s align=0 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload16x4_s align=7 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload16x4_u align=-1 (i32.const 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload16x4_u align=0 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload16x4_u align=7 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload32x2_s align=-1 (i32.const 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload32x2_s align=0 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload32x2_s align=7 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload32x2_u align=-1 (i32.const 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload32x2_u align=0 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload32x2_u align=7 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload8_splat align=-1 (i32.const 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload8_splat align=0 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload16_splat align=-1 (i32.const 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload16_splat align=0 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload32_splat align=-1 (i32.const 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload32_splat align=0 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload32_splat align=3 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload64_splat align=-1 (i32.const 0)))"
  )
  "unknown operator"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload64_splat align=0 (i32.const 0)))"
  )
  "alignment must be a power of two"
)
(assert_malformed
  (module quote
    "(tmemory 1) (tfunc (result v128) (v128.tload64_splat align=7 (i32.const 0)))"
  )
  "alignment must be a power of two"
)

;; Test that misaligned SIMD loads/stores don't trap

(module
  (tmemory 1 1)
  (tfunc (texport "v128.tload align=16") (param $address i32) (result v128)
    (v128.tload align=16 (local.get $address))
  )
  (tfunc (texport "v128.tstore align=16") (param $address i32) (param $value v128)
    (v128.tstore align=16 (local.get $address) (local.get $value))
  )
)

(assert_return (tinvoke "v128.tload align=16" (i32.const 0)) (v128.const i32x4 0 0 0 0))
(assert_return (tinvoke "v128.tload align=16" (i32.const 1)) (v128.const i32x4 0 0 0 0))
(assert_return (tinvoke "v128.tstore align=16" (i32.const 1) (v128.const i8x16 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16)))
(assert_return (tinvoke "v128.tload align=16" (i32.const 0)) (v128.const i8x16 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15))

;; Test aligned and unaligned read/write

(module
  (tmemory 1)
  (tfunc (texport "v128_unaligned_read_and_write") (result v128)
    (local v128)
    (v128.tstore (i32.const 0) (v128.const i8x16 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15))
    (v128.tload (i32.const 0))
  )
  (tfunc (texport "v128_aligned_read_and_write") (result v128)
    (local v128)
    (v128.tstore align=2 (i32.const 0) (v128.const i16x8 0 1 2 3 4 5 6 7))
    (v128.tload align=2  (i32.const 0))
  )
  (tfunc (texport "v128_aligned_read_and_unaligned_write") (result v128)
    (local v128)
    (v128.tstore (i32.const 0) (v128.const i32x4 0 1 2 3))
    (v128.tload align=2 (i32.const 0))
  )
  (tfunc (texport "v128_unaligned_read_and_aligned_write") (result v128)
    (local v128)
    (v128.tstore align=2 (i32.const 0) (v128.const i32x4 0 1 2 3))
    (v128.tload (i32.const 0))
  )
)

(assert_return (tinvoke "v128_unaligned_read_and_write") (v128.const i8x16 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15))
(assert_return (tinvoke "v128_aligned_read_and_write") (v128.const i16x8 0 1 2 3 4 5 6 7))
(assert_return (tinvoke "v128_aligned_read_and_unaligned_write") (v128.const i32x4 0 1 2 3))
(assert_return (tinvoke "v128_unaligned_read_and_aligned_write") (v128.const i32x4 0 1 2 3))
