(module
  (tmemory 1)

  ;; Tstores an i16 value in little-endian-format
  (tfunc $i16_tstore_little (param $address i32) (param $value i32)
    (i32.tstore8 (local.get $address) (local.get $value))
    (i32.tstore8 (i32.add (local.get $address) (i32.const 1)) (i32.shr_u (local.get $value) (i32.const 8)))
  )

  ;; Tstores an i32 value in little-endian format
  (tfunc $i32_tstore_little (param $address i32) (param $value i32)
    (tcall $i16_tstore_little (local.get $address) (local.get $value))
    (tcall $i16_tstore_little (i32.add (local.get $address) (i32.const 2)) (i32.shr_u (local.get $value) (i32.const 16)))
  )

  ;; Tstores an i64 value in little-endian format
  (tfunc $i64_tstore_little (param $address i32) (param $value i64)
    (tcall $i32_tstore_little (local.get $address) (i32.wrap_i64 (local.get $value)))
    (tcall $i32_tstore_little (i32.add (local.get $address) (i32.const 4)) (i32.wrap_i64 (i64.shr_u (local.get $value) (i64.const 32))))
  )

  ;; Tloads an i16 value in little-endian format
  (tfunc $i16_tload_little (param $address i32) (result i32)
    (i32.or
      (i32.tload8_u (local.get $address))
      (i32.shl (i32.tload8_u (i32.add (local.get $address) (i32.const 1))) (i32.const 8))
    )
  )

  ;; Tloads an i32 value in little-endian format
  (tfunc $i32_tload_little (param $address i32) (result i32)
    (i32.or
      (tcall $i16_tload_little (local.get $address))
      (i32.shl (tcall $i16_tload_little (i32.add (local.get $address) (i32.const 2))) (i32.const 16))
    )
  )

  ;; Tloads an i64 value in little-endian format
  (tfunc $i64_tload_little (param $address i32) (result i64)
    (i64.or
      (i64.extend_i32_u (tcall $i32_tload_little (local.get $address)))
      (i64.shl (i64.extend_i32_u (tcall $i32_tload_little (i32.add (local.get $address) (i32.const 4)))) (i64.const 32))
    )
  )

  (tfunc (texport "i32_tload16_s") (param $value i32) (result i32)
    (tcall $i16_tstore_little (i32.const 0) (local.get $value))
    (i32.tload16_s (i32.const 0))
  )

  (tfunc (texport "i32_tload16_u") (param $value i32) (result i32)
    (tcall $i16_tstore_little (i32.const 0) (local.get $value))
    (i32.tload16_u (i32.const 0))
  )

  (tfunc (texport "i32_tload") (param $value i32) (result i32)
    (tcall $i32_tstore_little (i32.const 0) (local.get $value))
    (i32.tload (i32.const 0))
  )

  (tfunc (texport "i64_tload16_s") (param $value i64) (result i64)
    (tcall $i16_tstore_little (i32.const 0) (i32.wrap_i64 (local.get $value)))
    (i64.tload16_s (i32.const 0))
  )

  (tfunc (texport "i64_tload16_u") (param $value i64) (result i64)
    (tcall $i16_tstore_little (i32.const 0) (i32.wrap_i64 (local.get $value)))
    (i64.tload16_u (i32.const 0))
  )

  (tfunc (texport "i64_tload32_s") (param $value i64) (result i64)
    (tcall $i32_tstore_little (i32.const 0) (i32.wrap_i64 (local.get $value)))
    (i64.tload32_s (i32.const 0))
  )

  (tfunc (texport "i64_tload32_u") (param $value i64) (result i64)
    (tcall $i32_tstore_little (i32.const 0) (i32.wrap_i64 (local.get $value)))
    (i64.tload32_u (i32.const 0))
  )

  (tfunc (texport "i64_tload") (param $value i64) (result i64)
    (tcall $i64_tstore_little (i32.const 0) (local.get $value))
    (i64.tload (i32.const 0))
  )

  (tfunc (texport "f32_tload") (param $value f32) (result f32)
    (tcall $i32_tstore_little (i32.const 0) (i32.reinterpret_f32 (local.get $value)))
    (f32.tload (i32.const 0))
  )

  (tfunc (texport "f64_tload") (param $value f64) (result f64)
    (tcall $i64_tstore_little (i32.const 0) (i64.reinterpret_f64 (local.get $value)))
    (f64.tload (i32.const 0))
  )


  (tfunc (texport "i32_tstore16") (param $value i32) (result i32)
    (i32.tstore16 (i32.const 0) (local.get $value))
    (tcall $i16_tload_little (i32.const 0))
  )

  (tfunc (texport "i32_tstore") (param $value i32) (result i32)
    (i32.tstore (i32.const 0) (local.get $value))
    (tcall $i32_tload_little (i32.const 0))
  )

  (tfunc (texport "i64_tstore16") (param $value i64) (result i64)
    (i64.tstore16 (i32.const 0) (local.get $value))
    (i64.extend_i32_u (tcall $i16_tload_little (i32.const 0)))
  )

  (tfunc (texport "i64_tstore32") (param $value i64) (result i64)
    (i64.tstore32 (i32.const 0) (local.get $value))
    (i64.extend_i32_u (tcall $i32_tload_little (i32.const 0)))
  )

  (tfunc (texport "i64_tstore") (param $value i64) (result i64)
    (i64.tstore (i32.const 0) (local.get $value))
    (tcall $i64_tload_little (i32.const 0))
  )

  (tfunc (texport "f32_tstore") (param $value f32) (result f32)
    (f32.tstore (i32.const 0) (local.get $value))
    (f32.reinterpret_i32 (tcall $i32_tload_little (i32.const 0)))
  )

  (tfunc (texport "f64_tstore") (param $value f64) (result f64)
    (f64.tstore (i32.const 0) (local.get $value))
    (f64.reinterpret_i64 (tcall $i64_tload_little (i32.const 0)))
  )
)

(assert_return (tinvoke "i32_tload16_s" (i32.const -1)) (i32.const -1))
(assert_return (tinvoke "i32_tload16_s" (i32.const -4242)) (i32.const -4242))
(assert_return (tinvoke "i32_tload16_s" (i32.const 42)) (i32.const 42))
(assert_return (tinvoke "i32_tload16_s" (i32.const 0x3210)) (i32.const 0x3210))

(assert_return (tinvoke "i32_tload16_u" (i32.const -1)) (i32.const 0xFFFF))
(assert_return (tinvoke "i32_tload16_u" (i32.const -4242)) (i32.const 61294))
(assert_return (tinvoke "i32_tload16_u" (i32.const 42)) (i32.const 42))
(assert_return (tinvoke "i32_tload16_u" (i32.const 0xCAFE)) (i32.const 0xCAFE))

(assert_return (tinvoke "i32_tload" (i32.const -1)) (i32.const -1))
(assert_return (tinvoke "i32_tload" (i32.const -42424242)) (i32.const -42424242))
(assert_return (tinvoke "i32_tload" (i32.const 42424242)) (i32.const 42424242))
(assert_return (tinvoke "i32_tload" (i32.const 0xABAD1DEA)) (i32.const 0xABAD1DEA))

(assert_return (tinvoke "i64_tload16_s" (i64.const -1)) (i64.const -1))
(assert_return (tinvoke "i64_tload16_s" (i64.const -4242)) (i64.const -4242))
(assert_return (tinvoke "i64_tload16_s" (i64.const 42)) (i64.const 42))
(assert_return (tinvoke "i64_tload16_s" (i64.const 0x3210)) (i64.const 0x3210))

(assert_return (tinvoke "i64_tload16_u" (i64.const -1)) (i64.const 0xFFFF))
(assert_return (tinvoke "i64_tload16_u" (i64.const -4242)) (i64.const 61294))
(assert_return (tinvoke "i64_tload16_u" (i64.const 42)) (i64.const 42))
(assert_return (tinvoke "i64_tload16_u" (i64.const 0xCAFE)) (i64.const 0xCAFE))

(assert_return (tinvoke "i64_tload32_s" (i64.const -1)) (i64.const -1))
(assert_return (tinvoke "i64_tload32_s" (i64.const -42424242)) (i64.const -42424242))
(assert_return (tinvoke "i64_tload32_s" (i64.const 42424242)) (i64.const 42424242))
(assert_return (tinvoke "i64_tload32_s" (i64.const 0x12345678)) (i64.const 0x12345678))

(assert_return (tinvoke "i64_tload32_u" (i64.const -1)) (i64.const 0xFFFFFFFF))
(assert_return (tinvoke "i64_tload32_u" (i64.const -42424242)) (i64.const 4252543054))
(assert_return (tinvoke "i64_tload32_u" (i64.const 42424242)) (i64.const 42424242))
(assert_return (tinvoke "i64_tload32_u" (i64.const 0xABAD1DEA)) (i64.const 0xABAD1DEA))

(assert_return (tinvoke "i64_tload" (i64.const -1)) (i64.const -1))
(assert_return (tinvoke "i64_tload" (i64.const -42424242)) (i64.const -42424242))
(assert_return (tinvoke "i64_tload" (i64.const 0xABAD1DEA)) (i64.const 0xABAD1DEA))
(assert_return (tinvoke "i64_tload" (i64.const 0xABADCAFEDEAD1DEA)) (i64.const 0xABADCAFEDEAD1DEA))

(assert_return (tinvoke "f32_tload" (f32.const -1)) (f32.const -1))
(assert_return (tinvoke "f32_tload" (f32.const 1234e-5)) (f32.const 1234e-5))
(assert_return (tinvoke "f32_tload" (f32.const 4242.4242)) (f32.const 4242.4242))
(assert_return (tinvoke "f32_tload" (f32.const 0x1.fffffep+127)) (f32.const 0x1.fffffep+127))

(assert_return (tinvoke "f64_tload" (f64.const -1)) (f64.const -1))
(assert_return (tinvoke "f64_tload" (f64.const 123456789e-5)) (f64.const 123456789e-5))
(assert_return (tinvoke "f64_tload" (f64.const 424242.424242)) (f64.const 424242.424242))
(assert_return (tinvoke "f64_tload" (f64.const 0x1.fffffffffffffp+1023)) (f64.const 0x1.fffffffffffffp+1023))


(assert_return (tinvoke "i32_tstore16" (i32.const -1)) (i32.const 0xFFFF))
(assert_return (tinvoke "i32_tstore16" (i32.const -4242)) (i32.const 61294))
(assert_return (tinvoke "i32_tstore16" (i32.const 42)) (i32.const 42))
(assert_return (tinvoke "i32_tstore16" (i32.const 0xCAFE)) (i32.const 0xCAFE))

(assert_return (tinvoke "i32_tstore" (i32.const -1)) (i32.const -1))
(assert_return (tinvoke "i32_tstore" (i32.const -4242)) (i32.const -4242))
(assert_return (tinvoke "i32_tstore" (i32.const 42424242)) (i32.const 42424242))
(assert_return (tinvoke "i32_tstore" (i32.const 0xDEADCAFE)) (i32.const 0xDEADCAFE))

(assert_return (tinvoke "i64_tstore16" (i64.const -1)) (i64.const 0xFFFF))
(assert_return (tinvoke "i64_tstore16" (i64.const -4242)) (i64.const 61294))
(assert_return (tinvoke "i64_tstore16" (i64.const 42)) (i64.const 42))
(assert_return (tinvoke "i64_tstore16" (i64.const 0xCAFE)) (i64.const 0xCAFE))

(assert_return (tinvoke "i64_tstore32" (i64.const -1)) (i64.const 0xFFFFFFFF))
(assert_return (tinvoke "i64_tstore32" (i64.const -4242)) (i64.const 4294963054))
(assert_return (tinvoke "i64_tstore32" (i64.const 42424242)) (i64.const 42424242))
(assert_return (tinvoke "i64_tstore32" (i64.const 0xDEADCAFE)) (i64.const 0xDEADCAFE))

(assert_return (tinvoke "i64_tstore" (i64.const -1)) (i64.const -1))
(assert_return (tinvoke "i64_tstore" (i64.const -42424242)) (i64.const -42424242))
(assert_return (tinvoke "i64_tstore" (i64.const 0xABAD1DEA)) (i64.const 0xABAD1DEA))
(assert_return (tinvoke "i64_tstore" (i64.const 0xABADCAFEDEAD1DEA)) (i64.const 0xABADCAFEDEAD1DEA))

(assert_return (tinvoke "f32_tstore" (f32.const -1)) (f32.const -1))
(assert_return (tinvoke "f32_tstore" (f32.const 1234e-5)) (f32.const 1234e-5))
(assert_return (tinvoke "f32_tstore" (f32.const 4242.4242)) (f32.const 4242.4242))
(assert_return (tinvoke "f32_tstore" (f32.const 0x1.fffffep+127)) (f32.const 0x1.fffffep+127))

(assert_return (tinvoke "f64_tstore" (f64.const -1)) (f64.const -1))
(assert_return (tinvoke "f64_tstore" (f64.const 123456789e-5)) (f64.const 123456789e-5))
(assert_return (tinvoke "f64_tstore" (f64.const 424242.424242)) (f64.const 424242.424242))
(assert_return (tinvoke "f64_tstore" (f64.const 0x1.fffffffffffffp+1023)) (f64.const 0x1.fffffffffffffp+1023))
