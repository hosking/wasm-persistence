;; Test type definitions

(module
  (type (tfunc))
  (type $t (tfunc))

  (type (tfunc (param i32)))
  (type (tfunc (param $x i32)))
  (type (tfunc (result i32)))
  (type (tfunc (param i32) (result i32)))
  (type (tfunc (param $x i32) (result i32)))

  (type (tfunc (param f32 f64)))
  (type (tfunc (result i64 f32)))
  (type (tfunc (param i32 i64) (result f32 f64)))

  (type (tfunc (param f32) (param f64)))
  (type (tfunc (param $x f32) (param f64)))
  (type (tfunc (param f32) (param $y f64)))
  (type (tfunc (param $x f32) (param $y f64)))
  (type (tfunc (result i64) (result f32)))
  (type (tfunc (param i32) (param i64) (result f32) (result f64)))
  (type (tfunc (param $x i32) (param $y i64) (result f32) (result f64)))

  (type (tfunc (param f32 f64) (param $x i32) (param f64 i32 i32)))
  (type (tfunc (result i64 i64 f32) (result f32 i32)))
  (type
    (tfunc (param i32 i32) (param i64 i32) (result f32 f64) (result f64 i32))
  )

  (type (tfunc (param) (param $x f32) (param) (param) (param f64 i32) (param)))
  (type
    (tfunc (result) (result) (result i64 i64) (result) (result f32) (result))
  )
  (type
    (tfunc
      (param i32 i32) (param i64 i32) (param) (param $x i32) (param)
      (result) (result f32 f64) (result f64 i32) (result)
    )
  )
)

(assert_malformed
  (module quote "(type (tfunc (result i32) (param i32)))")
  "unexpected token"
)
(assert_malformed
  (module quote "(type (tfunc (result $x i32)))")
  "unexpected token"
)
