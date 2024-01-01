;; Test alignment annotation rules

(module (tmemory 0) (tfunc (drop (i32.tload8_s align=1 (i32.const 0)))))
(module (tmemory 0) (tfunc (drop (i32.tload8_u align=1 (i32.const 0)))))
(module (tmemory 0) (tfunc (drop (i32.tload16_s align=2 (i32.const 0)))))
(module (tmemory 0) (tfunc (drop (i32.tload16_u align=2 (i32.const 0)))))
(module (tmemory 0) (tfunc (drop (i32.tload align=4 (i32.const 0)))))
(module (tmemory 0) (tfunc (drop (i64.tload8_s align=1 (i32.const 0)))))
(module (tmemory 0) (tfunc (drop (i64.tload8_u align=1 (i32.const 0)))))
(module (tmemory 0) (tfunc (drop (i64.tload16_s align=2 (i32.const 0)))))
(module (tmemory 0) (tfunc (drop (i64.tload16_u align=2 (i32.const 0)))))
(module (tmemory 0) (tfunc (drop (i64.tload32_s align=4 (i32.const 0)))))
(module (tmemory 0) (tfunc (drop (i64.tload32_u align=4 (i32.const 0)))))
(module (tmemory 0) (tfunc (drop (i64.tload align=8 (i32.const 0)))))
(module (tmemory 0) (tfunc (drop (f32.tload align=4 (i32.const 0)))))
(module (tmemory 0) (tfunc (drop (f64.tload align=8 (i32.const 0)))))
(module (tmemory 0) (tfunc (i32.tstore8 align=1 (i32.const 0) (i32.const 1))))
(module (tmemory 0) (tfunc (i32.tstore16 align=2 (i32.const 0) (i32.const 1))))
(module (tmemory 0) (tfunc (i32.tstore align=4 (i32.const 0) (i32.const 1))))
(module (tmemory 0) (tfunc (i64.tstore8 align=1 (i32.const 0) (i64.const 1))))
(module (tmemory 0) (tfunc (i64.tstore16 align=2 (i32.const 0) (i64.const 1))))
(module (tmemory 0) (tfunc (i64.tstore32 align=4 (i32.const 0) (i64.const 1))))
(module (tmemory 0) (tfunc (i64.tstore align=8 (i32.const 0) (i64.const 1))))
(module (tmemory 0) (tfunc (f32.tstore align=4 (i32.const 0) (f32.const 1.0))))
(module (tmemory 0) (tfunc (f64.tstore align=8 (i32.const 0) (f64.const 1.0))))

(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i32.tload8_s align=0 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i32.tload8_s align=7 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i32.tload8_u align=0 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i32.tload8_u align=7 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i32.tload16_s align=0 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i32.tload16_s align=7 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i32.tload16_u align=0 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i32.tload16_u align=7 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i32.tload align=0 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i32.tload align=7 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i64.tload8_s align=0 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i64.tload8_s align=7 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i64.tload8_u align=0 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i64.tload8_u align=7 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i64.tload16_s align=0 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i64.tload16_s align=7 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i64.tload16_u align=0 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i64.tload16_u align=7 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i64.tload32_s align=0 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i64.tload32_s align=7 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i64.tload32_u align=0 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i64.tload32_u align=7 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i64.tload align=0 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (i64.tload align=7 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (f32.tload align=0 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (f32.tload align=7 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (f64.tload align=0 (i32.const 0)))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (drop (f64.tload align=7 (i32.const 0)))))"
  )
  "alignment"
)

(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (i32.tstore8 align=0 (i32.const 0) (i32.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (i32.tstore8 align=7 (i32.const 0) (i32.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (i32.tstore16 align=0 (i32.const 0) (i32.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (i32.tstore16 align=7 (i32.const 0) (i32.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (i32.tstore align=0 (i32.const 0) (i32.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (i32.tstore align=7 (i32.const 0) (i32.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (i64.tstore8 align=0 (i32.const 0) (i64.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (i64.tstore8 align=7 (i32.const 0) (i64.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (i64.tstore16 align=0 (i32.const 0) (i64.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (i64.tstore16 align=7 (i32.const 0) (i64.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (i64.tstore32 align=0 (i32.const 0) (i64.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (i64.tstore32 align=7 (i32.const 0) (i64.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (i64.tstore align=0 (i32.const 0) (i64.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (i64.tstore align=7 (i32.const 0) (i64.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (f32.tstore align=0 (i32.const 0) (f32.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (f32.tstore align=7 (i32.const 0) (f32.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (f64.tstore align=0 (i32.const 0) (f32.const 0))))"
  )
  "alignment"
)
(assert_malformed
  (module quote
    "(module (tmemory 0) (tfunc (f64.tstore align=7 (i32.const 0) (f32.const 0))))"
  )
  "alignment"
)

(assert_invalid
  (module (tmemory 0) (tfunc (drop (i32.tload8_s align=2 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i32.tload8_u align=2 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i32.tload16_s align=4 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i32.tload16_u align=4 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i32.tload align=8 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i64.tload8_s align=2 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i64.tload8_u align=2 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i64.tload16_s align=4 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i64.tload16_u align=4 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i64.tload32_s align=8 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i64.tload32_u align=8 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i64.tload align=16 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (f32.tload align=8 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (f64.tload align=16 (i32.const 0)))))
  "alignment must not be larger than natural"
)

(assert_invalid
  (module (tmemory 0) (tfunc (drop (i32.tload8_s align=2 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i32.tload8_u align=2 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i32.tload16_s align=4 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i32.tload16_u align=4 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i32.tload align=8 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i64.tload8_s align=2 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i64.tload8_u align=2 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i64.tload16_s align=4 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i64.tload16_u align=4 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i64.tload32_s align=8 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i64.tload32_u align=8 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (i64.tload align=16 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (f32.tload align=8 (i32.const 0)))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (drop (f64.tload align=16 (i32.const 0)))))
  "alignment must not be larger than natural"
)

(assert_invalid
  (module (tmemory 0) (tfunc (i32.tstore8 align=2 (i32.const 0) (i32.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (i32.tstore16 align=4 (i32.const 0) (i32.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (i32.tstore align=8 (i32.const 0) (i32.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (i64.tstore8 align=2 (i32.const 0) (i64.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (i64.tstore16 align=4 (i32.const 0) (i64.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (i64.tstore32 align=8 (i32.const 0) (i64.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (i64.tstore align=16 (i32.const 0) (i64.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (f32.tstore align=8 (i32.const 0) (f32.const 0))))
  "alignment must not be larger than natural"
)
(assert_invalid
  (module (tmemory 0) (tfunc (f64.tstore align=16 (i32.const 0) (f64.const 0))))
  "alignment must not be larger than natural"
)

;; Test aligned and unaligned read/write

(module
  (tmemory 1)

  ;; $default: natural alignment, $1: align=1, $2: align=2, $4: align=4, $8: align=8

  (tfunc (texport "f32_align_switch") (param i32) (result f32)
    (local f32 f32)
    (local.set 1 (f32.const 10.0))
    (block $4
      (block $2
        (block $1
          (block $default
            (block $0
              (br_table $0 $default $1 $2 $4 (local.get 0))
            ) ;; 0
            (f32.tstore (i32.const 0) (local.get 1))
            (local.set 2 (f32.tload (i32.const 0)))
            (br $4)
          ) ;; default
          (f32.tstore align=1 (i32.const 0) (local.get 1))
          (local.set 2 (f32.tload align=1 (i32.const 0)))
          (br $4)
        ) ;; 1
        (f32.tstore align=2 (i32.const 0) (local.get 1))
        (local.set 2 (f32.tload align=2 (i32.const 0)))
        (br $4)
      ) ;; 2
      (f32.tstore align=4 (i32.const 0) (local.get 1))
      (local.set 2 (f32.tload align=4 (i32.const 0)))
    ) ;; 4
    (local.get 2)
  )

  (tfunc (texport "f64_align_switch") (param i32) (result f64)
    (local f64 f64)
    (local.set 1 (f64.const 10.0))
    (block $8
      (block $4
        (block $2
          (block $1
            (block $default
              (block $0
                (br_table $0 $default $1 $2 $4 $8 (local.get 0))
              ) ;; 0
              (f64.tstore (i32.const 0) (local.get 1))
              (local.set 2 (f64.tload (i32.const 0)))
              (br $8)
            ) ;; default
            (f64.tstore align=1 (i32.const 0) (local.get 1))
            (local.set 2 (f64.tload align=1 (i32.const 0)))
            (br $8)
          ) ;; 1
          (f64.tstore align=2 (i32.const 0) (local.get 1))
          (local.set 2 (f64.tload align=2 (i32.const 0)))
          (br $8)
        ) ;; 2
        (f64.tstore align=4 (i32.const 0) (local.get 1))
        (local.set 2 (f64.tload align=4 (i32.const 0)))
        (br $8)
      ) ;; 4
      (f64.tstore align=8 (i32.const 0) (local.get 1))
      (local.set 2 (f64.tload align=8 (i32.const 0)))
    ) ;; 8
    (local.get 2)
  )

  ;; $8s: i32/i64.tload8_s, $8u: i32/i64.tload8_u, $16s: i32/i64.tload16_s, $16u: i32/i64.tload16_u, $32: i32.tload
  ;; $32s: i64.tload32_s, $32u: i64.tload32_u, $64: i64.tload

  (tfunc (texport "i32_align_switch") (param i32 i32) (result i32)
    (local i32 i32)
    (local.set 2 (i32.const 10))
    (block $32
      (block $16u
        (block $16s
          (block $8u
            (block $8s
              (block $0
                (br_table $0 $8s $8u $16s $16u $32 (local.get 0))
              ) ;; 0
              (if (i32.eq (local.get 1) (i32.const 0))
                (then
                  (i32.tstore8 (i32.const 0) (local.get 2))
                  (local.set 3 (i32.tload8_s (i32.const 0)))
                )
              )
              (if (i32.eq (local.get 1) (i32.const 1))
                (then
                  (i32.tstore8 align=1 (i32.const 0) (local.get 2))
                  (local.set 3 (i32.tload8_s align=1 (i32.const 0)))
                )
              )
              (br $32)
            ) ;; 8s
            (if (i32.eq (local.get 1) (i32.const 0))
              (then
                (i32.tstore8 (i32.const 0) (local.get 2))
                (local.set 3 (i32.tload8_u (i32.const 0)))
              )
            )
            (if (i32.eq (local.get 1) (i32.const 1))
              (then
                (i32.tstore8 align=1 (i32.const 0) (local.get 2))
                (local.set 3 (i32.tload8_u align=1 (i32.const 0)))
              )
            )
            (br $32)
          ) ;; 8u
          (if (i32.eq (local.get 1) (i32.const 0))
            (then
              (i32.tstore16 (i32.const 0) (local.get 2))
              (local.set 3 (i32.tload16_s (i32.const 0)))
            )
          )
          (if (i32.eq (local.get 1) (i32.const 1))
            (then
              (i32.tstore16 align=1 (i32.const 0) (local.get 2))
              (local.set 3 (i32.tload16_s align=1 (i32.const 0)))
            )
          )
          (if (i32.eq (local.get 1) (i32.const 2))
            (then
              (i32.tstore16 align=2 (i32.const 0) (local.get 2))
              (local.set 3 (i32.tload16_s align=2 (i32.const 0)))
            )
          )
          (br $32)
        ) ;; 16s
        (if (i32.eq (local.get 1) (i32.const 0))
          (then
            (i32.tstore16 (i32.const 0) (local.get 2))
            (local.set 3 (i32.tload16_u (i32.const 0)))
          )
        )
        (if (i32.eq (local.get 1) (i32.const 1))
          (then
            (i32.tstore16 align=1 (i32.const 0) (local.get 2))
            (local.set 3 (i32.tload16_u align=1 (i32.const 0)))
          )
        )
        (if (i32.eq (local.get 1) (i32.const 2))
          (then
            (i32.tstore16 align=2 (i32.const 0) (local.get 2))
            (local.set 3 (i32.tload16_u align=2 (i32.const 0)))
          )
        )
        (br $32)
      ) ;; 16u
      (if (i32.eq (local.get 1) (i32.const 0))
        (then
          (i32.tstore (i32.const 0) (local.get 2))
          (local.set 3 (i32.tload (i32.const 0)))
        )
      )
      (if (i32.eq (local.get 1) (i32.const 1))
        (then
          (i32.tstore align=1 (i32.const 0) (local.get 2))
          (local.set 3 (i32.tload align=1 (i32.const 0)))
        )
      )
      (if (i32.eq (local.get 1) (i32.const 2))
        (then
          (i32.tstore align=2 (i32.const 0) (local.get 2))
          (local.set 3 (i32.tload align=2 (i32.const 0)))
        )
      )
      (if (i32.eq (local.get 1) (i32.const 4))
        (then
          (i32.tstore align=4 (i32.const 0) (local.get 2))
          (local.set 3 (i32.tload align=4 (i32.const 0)))
        )
      )
    ) ;; 32
    (local.get 3)
  )

  (tfunc (texport "i64_align_switch") (param i32 i32) (result i64)
    (local i64 i64)
    (local.set 2 (i64.const 10))
    (block $64
      (block $32u
        (block $32s
          (block $16u
            (block $16s
              (block $8u
                (block $8s
                  (block $0
                    (br_table $0 $8s $8u $16s $16u $32s $32u $64 (local.get 0))
                  ) ;; 0
                  (if (i32.eq (local.get 1) (i32.const 0))
                    (then
                      (i64.tstore8 (i32.const 0) (local.get 2))
                      (local.set 3 (i64.tload8_s (i32.const 0)))
                    )
                  )
                  (if (i32.eq (local.get 1) (i32.const 1))
                    (then
                      (i64.tstore8 align=1 (i32.const 0) (local.get 2))
                      (local.set 3 (i64.tload8_s align=1 (i32.const 0)))
                    )
                  )
                  (br $64)
                ) ;; 8s
                (if (i32.eq (local.get 1) (i32.const 0))
                  (then
                    (i64.tstore8 (i32.const 0) (local.get 2))
                    (local.set 3 (i64.tload8_u (i32.const 0)))
                  )
                )
                (if (i32.eq (local.get 1) (i32.const 1))
                  (then
                    (i64.tstore8 align=1 (i32.const 0) (local.get 2))
                    (local.set 3 (i64.tload8_u align=1 (i32.const 0)))
                  )
                )
                (br $64)
              ) ;; 8u
              (if (i32.eq (local.get 1) (i32.const 0))
                (then
                  (i64.tstore16 (i32.const 0) (local.get 2))
                  (local.set 3 (i64.tload16_s (i32.const 0)))
                )
              )
              (if (i32.eq (local.get 1) (i32.const 1))
                (then
                  (i64.tstore16 align=1 (i32.const 0) (local.get 2))
                  (local.set 3 (i64.tload16_s align=1 (i32.const 0)))
                )
              )
              (if (i32.eq (local.get 1) (i32.const 2))
                (then
                  (i64.tstore16 align=2 (i32.const 0) (local.get 2))
                  (local.set 3 (i64.tload16_s align=2 (i32.const 0)))
                )
              )
              (br $64)
            ) ;; 16s
            (if (i32.eq (local.get 1) (i32.const 0))
              (then
                (i64.tstore16 (i32.const 0) (local.get 2))
                (local.set 3 (i64.tload16_u (i32.const 0)))
              )
            )
            (if (i32.eq (local.get 1) (i32.const 1))
              (then
                (i64.tstore16 align=1 (i32.const 0) (local.get 2))
                (local.set 3 (i64.tload16_u align=1 (i32.const 0)))
              )
            )
            (if (i32.eq (local.get 1) (i32.const 2))
              (then
                (i64.tstore16 align=2 (i32.const 0) (local.get 2))
                (local.set 3 (i64.tload16_u align=2 (i32.const 0)))
              )
            )
            (br $64)
          ) ;; 16u
          (if (i32.eq (local.get 1) (i32.const 0))
            (then
              (i64.tstore32 (i32.const 0) (local.get 2))
              (local.set 3 (i64.tload32_s (i32.const 0)))
            )
          )
          (if (i32.eq (local.get 1) (i32.const 1))
            (then
              (i64.tstore32 align=1 (i32.const 0) (local.get 2))
              (local.set 3 (i64.tload32_s align=1 (i32.const 0)))
            )
          )
          (if (i32.eq (local.get 1) (i32.const 2))
            (then
              (i64.tstore32 align=2 (i32.const 0) (local.get 2))
              (local.set 3 (i64.tload32_s align=2 (i32.const 0)))
            )
          )
          (if (i32.eq (local.get 1) (i32.const 4))
            (then
              (i64.tstore32 align=4 (i32.const 0) (local.get 2))
              (local.set 3 (i64.tload32_s align=4 (i32.const 0)))
            )
          )
          (br $64)
        ) ;; 32s
        (if (i32.eq (local.get 1) (i32.const 0))
          (then
            (i64.tstore32 (i32.const 0) (local.get 2))
            (local.set 3 (i64.tload32_u (i32.const 0)))
          )
        )
        (if (i32.eq (local.get 1) (i32.const 1))
          (then
            (i64.tstore32 align=1 (i32.const 0) (local.get 2))
            (local.set 3 (i64.tload32_u align=1 (i32.const 0)))
          )
        )
        (if (i32.eq (local.get 1) (i32.const 2))
          (then
            (i64.tstore32 align=2 (i32.const 0) (local.get 2))
            (local.set 3 (i64.tload32_u align=2 (i32.const 0)))
          )
        )
        (if (i32.eq (local.get 1) (i32.const 4))
          (then
            (i64.tstore32 align=4 (i32.const 0) (local.get 2))
            (local.set 3 (i64.tload32_u align=4 (i32.const 0)))
          )
        )
        (br $64)
      ) ;; 32u
      (if (i32.eq (local.get 1) (i32.const 0))
        (then
          (i64.tstore (i32.const 0) (local.get 2))
          (local.set 3 (i64.tload (i32.const 0)))
        )
      )
      (if (i32.eq (local.get 1) (i32.const 1))
        (then
          (i64.tstore align=1 (i32.const 0) (local.get 2))
          (local.set 3 (i64.tload align=1 (i32.const 0)))
        )
      )
      (if (i32.eq (local.get 1) (i32.const 2))
        (then
          (i64.tstore align=2 (i32.const 0) (local.get 2))
          (local.set 3 (i64.tload align=2 (i32.const 0)))
        )
      )
      (if (i32.eq (local.get 1) (i32.const 4))
        (then
          (i64.tstore align=4 (i32.const 0) (local.get 2))
          (local.set 3 (i64.tload align=4 (i32.const 0)))
        )
      )
      (if (i32.eq (local.get 1) (i32.const 8))
        (then
          (i64.tstore align=8 (i32.const 0) (local.get 2))
          (local.set 3 (i64.tload align=8 (i32.const 0)))
        )
      )
    ) ;; 64
    (local.get 3)
  )
)

(assert_return (tinvoke "f32_align_switch" (i32.const 0)) (f32.const 10.0))
(assert_return (tinvoke "f32_align_switch" (i32.const 1)) (f32.const 10.0))
(assert_return (tinvoke "f32_align_switch" (i32.const 2)) (f32.const 10.0))
(assert_return (tinvoke "f32_align_switch" (i32.const 3)) (f32.const 10.0))

(assert_return (tinvoke "f64_align_switch" (i32.const 0)) (f64.const 10.0))
(assert_return (tinvoke "f64_align_switch" (i32.const 1)) (f64.const 10.0))
(assert_return (tinvoke "f64_align_switch" (i32.const 2)) (f64.const 10.0))
(assert_return (tinvoke "f64_align_switch" (i32.const 3)) (f64.const 10.0))
(assert_return (tinvoke "f64_align_switch" (i32.const 4)) (f64.const 10.0))

(assert_return (tinvoke "i32_align_switch" (i32.const 0) (i32.const 0)) (i32.const 10))
(assert_return (tinvoke "i32_align_switch" (i32.const 0) (i32.const 1)) (i32.const 10))
(assert_return (tinvoke "i32_align_switch" (i32.const 1) (i32.const 0)) (i32.const 10))
(assert_return (tinvoke "i32_align_switch" (i32.const 1) (i32.const 1)) (i32.const 10))
(assert_return (tinvoke "i32_align_switch" (i32.const 2) (i32.const 0)) (i32.const 10))
(assert_return (tinvoke "i32_align_switch" (i32.const 2) (i32.const 1)) (i32.const 10))
(assert_return (tinvoke "i32_align_switch" (i32.const 2) (i32.const 2)) (i32.const 10))
(assert_return (tinvoke "i32_align_switch" (i32.const 3) (i32.const 0)) (i32.const 10))
(assert_return (tinvoke "i32_align_switch" (i32.const 3) (i32.const 1)) (i32.const 10))
(assert_return (tinvoke "i32_align_switch" (i32.const 3) (i32.const 2)) (i32.const 10))
(assert_return (tinvoke "i32_align_switch" (i32.const 4) (i32.const 0)) (i32.const 10))
(assert_return (tinvoke "i32_align_switch" (i32.const 4) (i32.const 1)) (i32.const 10))
(assert_return (tinvoke "i32_align_switch" (i32.const 4) (i32.const 2)) (i32.const 10))
(assert_return (tinvoke "i32_align_switch" (i32.const 4) (i32.const 4)) (i32.const 10))

(assert_return (tinvoke "i64_align_switch" (i32.const 0) (i32.const 0)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 0) (i32.const 1)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 1) (i32.const 0)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 1) (i32.const 1)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 2) (i32.const 0)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 2) (i32.const 1)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 2) (i32.const 2)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 3) (i32.const 0)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 3) (i32.const 1)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 3) (i32.const 2)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 4) (i32.const 0)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 4) (i32.const 1)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 4) (i32.const 2)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 4) (i32.const 4)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 5) (i32.const 0)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 5) (i32.const 1)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 5) (i32.const 2)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 5) (i32.const 4)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 6) (i32.const 0)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 6) (i32.const 1)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 6) (i32.const 2)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 6) (i32.const 4)) (i64.const 10))
(assert_return (tinvoke "i64_align_switch" (i32.const 6) (i32.const 8)) (i64.const 10))

;; Test that an i64 store with 4-byte alignment that's 4 bytes out of bounds traps without storing anything

(module
  (tmemory 1)
  (tfunc (texport "store") (param i32 i64)
    (i64.tstore align=4 (local.get 0) (local.get 1))
  )
  (tfunc (texport "load") (param i32) (result i32)
    (i32.tload (local.get 0))
  )
)

(assert_trap (tinvoke "store" (i32.const 65532) (i64.const -1)) "out of bounds tmemory access")
;; No tmemory was changed
(assert_return (tinvoke "load" (i32.const 65532)) (i32.const 0))
