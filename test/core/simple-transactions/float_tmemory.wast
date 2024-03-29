;; Test that floating-point tload and tstore are bit-preserving.

;; Test that tload and tstore do not canonicalize NaNs as x87 does.

(module
  (tmemory (tdata "\00\00\a0\7f"))

  (tfunc (export "f32.tload") (result f32) (f32.tload (i32.const 0)))
  (tfunc (export "i32.tload") (result i32) (i32.tload (i32.const 0)))
  (tfunc (export "f32.tstore") (f32.tstore (i32.const 0) (f32.const nan:0x200000)))
  (tfunc (export "i32.tstore") (i32.tstore (i32.const 0) (i32.const 0x7fa00000)))
  (tfunc (export "reset") (i32.tstore (i32.const 0) (i32.const 0)))
)

(assert_return (tinvoke "i32.tload") (i32.const 0x7fa00000))
(assert_return (tinvoke "f32.tload") (f32.const nan:0x200000))
(tinvoke "reset")
(assert_return (tinvoke "i32.tload") (i32.const 0x0))
(assert_return (tinvoke "f32.tload") (f32.const 0.0))
(tinvoke "f32.tstore")
(assert_return (tinvoke "i32.tload") (i32.const 0x7fa00000))
(assert_return (tinvoke "f32.tload") (f32.const nan:0x200000))
(tinvoke "reset")
(assert_return (tinvoke "i32.tload") (i32.const 0x0))
(assert_return (tinvoke "f32.tload") (f32.const 0.0))
(tinvoke "i32.tstore")
(assert_return (tinvoke "i32.tload") (i32.const 0x7fa00000))
(assert_return (tinvoke "f32.tload") (f32.const nan:0x200000))

(module
  (tmemory (tdata "\00\00\00\00\00\00\f4\7f"))

  (tfunc (export "f64.tload") (result f64) (f64.tload (i32.const 0)))
  (tfunc (export "i64.tload") (result i64) (i64.tload (i32.const 0)))
  (tfunc (export "f64.tstore") (f64.tstore (i32.const 0) (f64.const nan:0x4000000000000)))
  (tfunc (export "i64.tstore") (i64.tstore (i32.const 0) (i64.const 0x7ff4000000000000)))
  (tfunc (export "reset") (i64.tstore (i32.const 0) (i64.const 0)))
)

(assert_return (tinvoke "i64.tload") (i64.const 0x7ff4000000000000))
(assert_return (tinvoke "f64.tload") (f64.const nan:0x4000000000000))
(tinvoke "reset")
(assert_return (tinvoke "i64.tload") (i64.const 0x0))
(assert_return (tinvoke "f64.tload") (f64.const 0.0))
(tinvoke "f64.tstore")
(assert_return (tinvoke "i64.tload") (i64.const 0x7ff4000000000000))
(assert_return (tinvoke "f64.tload") (f64.const nan:0x4000000000000))
(tinvoke "reset")
(assert_return (tinvoke "i64.tload") (i64.const 0x0))
(assert_return (tinvoke "f64.tload") (f64.const 0.0))
(tinvoke "i64.tstore")
(assert_return (tinvoke "i64.tload") (i64.const 0x7ff4000000000000))
(assert_return (tinvoke "f64.tload") (f64.const nan:0x4000000000000))

;; Test that unaligned tload and tstore do not canonicalize NaNs.

(module
  (tmemory (tdata "\00\00\00\a0\7f"))

  (tfunc (export "f32.tload") (result f32) (f32.tload (i32.const 1)))
  (tfunc (export "i32.tload") (result i32) (i32.tload (i32.const 1)))
  (tfunc (export "f32.tstore") (f32.tstore (i32.const 1) (f32.const nan:0x200000)))
  (tfunc (export "i32.tstore") (i32.tstore (i32.const 1) (i32.const 0x7fa00000)))
  (tfunc (export "reset") (i32.tstore (i32.const 1) (i32.const 0)))
)

(assert_return (tinvoke "i32.tload") (i32.const 0x7fa00000))
(assert_return (tinvoke "f32.tload") (f32.const nan:0x200000))
(tinvoke "reset")
(assert_return (tinvoke "i32.tload") (i32.const 0x0))
(assert_return (tinvoke "f32.tload") (f32.const 0.0))
(tinvoke "f32.tstore")
(assert_return (tinvoke "i32.tload") (i32.const 0x7fa00000))
(assert_return (tinvoke "f32.tload") (f32.const nan:0x200000))
(tinvoke "reset")
(assert_return (tinvoke "i32.tload") (i32.const 0x0))
(assert_return (tinvoke "f32.tload") (f32.const 0.0))
(tinvoke "i32.tstore")
(assert_return (tinvoke "i32.tload") (i32.const 0x7fa00000))
(assert_return (tinvoke "f32.tload") (f32.const nan:0x200000))

(module
  (tmemory (tdata "\00\00\00\00\00\00\00\f4\7f"))

  (tfunc (export "f64.tload") (result f64) (f64.tload (i32.const 1)))
  (tfunc (export "i64.tload") (result i64) (i64.tload (i32.const 1)))
  (tfunc (export "f64.tstore") (f64.tstore (i32.const 1) (f64.const nan:0x4000000000000)))
  (tfunc (export "i64.tstore") (i64.tstore (i32.const 1) (i64.const 0x7ff4000000000000)))
  (tfunc (export "reset") (i64.tstore (i32.const 1) (i64.const 0)))
)

(assert_return (tinvoke "i64.tload") (i64.const 0x7ff4000000000000))
(assert_return (tinvoke "f64.tload") (f64.const nan:0x4000000000000))
(tinvoke "reset")
(assert_return (tinvoke "i64.tload") (i64.const 0x0))
(assert_return (tinvoke "f64.tload") (f64.const 0.0))
(tinvoke "f64.tstore")
(assert_return (tinvoke "i64.tload") (i64.const 0x7ff4000000000000))
(assert_return (tinvoke "f64.tload") (f64.const nan:0x4000000000000))
(tinvoke "reset")
(assert_return (tinvoke "i64.tload") (i64.const 0x0))
(assert_return (tinvoke "f64.tload") (f64.const 0.0))
(tinvoke "i64.tstore")
(assert_return (tinvoke "i64.tload") (i64.const 0x7ff4000000000000))
(assert_return (tinvoke "f64.tload") (f64.const nan:0x4000000000000))

;; Test that tload and tstore do not canonicalize NaNs as some JS engines do.

(module
  (tmemory (tdata "\01\00\d0\7f"))

  (tfunc (export "f32.tload") (result f32) (f32.tload (i32.const 0)))
  (tfunc (export "i32.tload") (result i32) (i32.tload (i32.const 0)))
  (tfunc (export "f32.tstore") (f32.tstore (i32.const 0) (f32.const nan:0x500001)))
  (tfunc (export "i32.tstore") (i32.tstore (i32.const 0) (i32.const 0x7fd00001)))
  (tfunc (export "reset") (i32.tstore (i32.const 0) (i32.const 0)))
)

(assert_return (tinvoke "i32.tload") (i32.const 0x7fd00001))
(assert_return (tinvoke "f32.tload") (f32.const nan:0x500001))
(tinvoke "reset")
(assert_return (tinvoke "i32.tload") (i32.const 0x0))
(assert_return (tinvoke "f32.tload") (f32.const 0.0))
(tinvoke "f32.tstore")
(assert_return (tinvoke "i32.tload") (i32.const 0x7fd00001))
(assert_return (tinvoke "f32.tload") (f32.const nan:0x500001))
(tinvoke "reset")
(assert_return (tinvoke "i32.tload") (i32.const 0x0))
(assert_return (tinvoke "f32.tload") (f32.const 0.0))
(tinvoke "i32.tstore")
(assert_return (tinvoke "i32.tload") (i32.const 0x7fd00001))
(assert_return (tinvoke "f32.tload") (f32.const nan:0x500001))

(module
  (tmemory (tdata "\01\00\00\00\00\00\fc\7f"))

  (tfunc (export "f64.tload") (result f64) (f64.tload (i32.const 0)))
  (tfunc (export "i64.tload") (result i64) (i64.tload (i32.const 0)))
  (tfunc (export "f64.tstore") (f64.tstore (i32.const 0) (f64.const nan:0xc000000000001)))
  (tfunc (export "i64.tstore") (i64.tstore (i32.const 0) (i64.const 0x7ffc000000000001)))
  (tfunc (export "reset") (i64.tstore (i32.const 0) (i64.const 0)))
)

(assert_return (tinvoke "i64.tload") (i64.const 0x7ffc000000000001))
(assert_return (tinvoke "f64.tload") (f64.const nan:0xc000000000001))
(tinvoke "reset")
(assert_return (tinvoke "i64.tload") (i64.const 0x0))
(assert_return (tinvoke "f64.tload") (f64.const 0.0))
(tinvoke "f64.tstore")
(assert_return (tinvoke "i64.tload") (i64.const 0x7ffc000000000001))
(assert_return (tinvoke "f64.tload") (f64.const nan:0xc000000000001))
(tinvoke "reset")
(assert_return (tinvoke "i64.tload") (i64.const 0x0))
(assert_return (tinvoke "f64.tload") (f64.const 0.0))
(tinvoke "i64.tstore")
(assert_return (tinvoke "i64.tload") (i64.const 0x7ffc000000000001))
(assert_return (tinvoke "f64.tload") (f64.const nan:0xc000000000001))
