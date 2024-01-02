;; Test `tfunc` declarations, i.e. tfunctions

(module
  ;; Auxiliary definition
  (type $sig (tfunc))
  (tfunc $dummy)

  ;; Syntax

  (tfunc)
  (tfunc (texport "f"))
  (tfunc $f)
  (tfunc $h (texport "g"))

  (tfunc (local))
  (tfunc (local) (local))
  (tfunc (local i32))
  (tfunc (local $x i32))
  (tfunc (local i32 f64 i64))
  (tfunc (local i32) (local f64))
  (tfunc (local i32 f32) (local $x i64) (local) (local i32 f64))

  (tfunc (param))
  (tfunc (param) (param))
  (tfunc (param i32))
  (tfunc (param $x i32))
  (tfunc (param i32 f64 i64))
  (tfunc (param i32) (param f64))
  (tfunc (param i32 f32) (param $x i64) (param) (param i32 f64))

  (tfunc (result))
  (tfunc (result) (result))
  (tfunc (result i32) (unreachable))
  (tfunc (result i32 f64 f32) (unreachable))
  (tfunc (result i32) (result f64) (unreachable))
  (tfunc (result i32 f32) (result i64) (result) (result i32 f64) (unreachable))

  (type $sig-1 (tfunc))
  (type $sig-2 (tfunc (result i32)))
  (type $sig-3 (tfunc (param $x i32)))
  (type $sig-4 (tfunc (param i32 f64 i32) (result i32)))

  (tfunc (texport "type-use-1") (type $sig-1))
  (tfunc (texport "type-use-2") (type $sig-2) (i32.const 0))
  (tfunc (texport "type-use-3") (type $sig-3))
  (tfunc (texport "type-use-4") (type $sig-4) (i32.const 0))
  (tfunc (texport "type-use-5") (type $sig-2) (result i32) (i32.const 0))
  (tfunc (texport "type-use-6") (type $sig-3) (param i32))
  (tfunc (texport "type-use-7")
    (type $sig-4) (param i32) (param f64 i32) (result i32) (i32.const 0)
  )

  (tfunc (type $sig))
  (tfunc (type $forward))  ;; forward reference

  (tfunc $complex
    (param i32 f32) (param $x i64) (param) (param i32)
    (result) (result i32) (result) (result i64 i32)
    (local f32) (local $y i32) (local i64 i32) (local) (local f64 i32)
    (unreachable) (unreachable)
  )
  (tfunc $complex-sig
    (type $sig)
    (local f32) (local $y i32) (local i64 i32) (local) (local f64 i32)
    (unreachable) (unreachable)
  )

  (type $forward (tfunc))

  ;; Typing of locals

  (tfunc (texport "local-first-i32") (result i32) (local i32 i32) (local.get 0))
  (tfunc (texport "local-first-i64") (result i64) (local i64 i64) (local.get 0))
  (tfunc (texport "local-first-f32") (result f32) (local f32 f32) (local.get 0))
  (tfunc (texport "local-first-f64") (result f64) (local f64 f64) (local.get 0))
  (tfunc (texport "local-second-i32") (result i32) (local i32 i32) (local.get 1))
  (tfunc (texport "local-second-i64") (result i64) (local i64 i64) (local.get 1))
  (tfunc (texport "local-second-f32") (result f32) (local f32 f32) (local.get 1))
  (tfunc (texport "local-second-f64") (result f64) (local f64 f64) (local.get 1))
  (tfunc (texport "local-mixed") (result f64)
    (local f32) (local $x i32) (local i64 i32) (local) (local f64 i32)
    (drop (f32.neg (local.get 0)))
    (drop (i32.eqz (local.get 1)))
    (drop (i64.eqz (local.get 2)))
    (drop (i32.eqz (local.get 3)))
    (drop (f64.neg (local.get 4)))
    (drop (i32.eqz (local.get 5)))
    (local.get 4)
  )

  ;; Typing of parameters

  (tfunc (texport "param-first-i32") (param i32 i32) (result i32) (local.get 0))
  (tfunc (texport "param-first-i64") (param i64 i64) (result i64) (local.get 0))
  (tfunc (texport "param-first-f32") (param f32 f32) (result f32) (local.get 0))
  (tfunc (texport "param-first-f64") (param f64 f64) (result f64) (local.get 0))
  (tfunc (texport "param-second-i32") (param i32 i32) (result i32) (local.get 1))
  (tfunc (texport "param-second-i64") (param i64 i64) (result i64) (local.get 1))
  (tfunc (texport "param-second-f32") (param f32 f32) (result f32) (local.get 1))
  (tfunc (texport "param-second-f64") (param f64 f64) (result f64) (local.get 1))
  (tfunc (texport "param-mixed") (param f32 i32) (param) (param $x i64) (param i32 f64 i32)
    (result f64)
    (drop (f32.neg (local.get 0)))
    (drop (i32.eqz (local.get 1)))
    (drop (i64.eqz (local.get 2)))
    (drop (i32.eqz (local.get 3)))
    (drop (f64.neg (local.get 4)))
    (drop (i32.eqz (local.get 5)))
    (local.get 4)
  )

  ;; Typing of results

  (tfunc (texport "empty"))
  (tfunc (texport "value-void") (tcall $dummy))
  (tfunc (texport "value-i32") (result i32) (i32.const 77))
  (tfunc (texport "value-i64") (result i64) (i64.const 7777))
  (tfunc (texport "value-f32") (result f32) (f32.const 77.7))
  (tfunc (texport "value-f64") (result f64) (f64.const 77.77))
  (tfunc (texport "value-i32-f64") (result i32 f64) (i32.const 77) (f64.const 7))
  (tfunc (texport "value-i32-i32-i32") (result i32 i32 i32)
    (i32.const 1) (i32.const 2) (i32.const 3)
  )
  (tfunc (texport "value-block-void") (block (tcall $dummy) (tcall $dummy)))
  (tfunc (texport "value-block-i32") (result i32)
    (block (result i32) (tcall $dummy) (i32.const 77))
  )
  (tfunc (texport "value-block-i32-i64") (result i32 i64)
    (block (result i32 i64) (tcall $dummy) (i32.const 1) (i64.const 2))
  )

  (tfunc (texport "return-empty") (return))
  (tfunc (texport "return-i32") (result i32) (return (i32.const 78)))
  (tfunc (texport "return-i64") (result i64) (return (i64.const 7878)))
  (tfunc (texport "return-f32") (result f32) (return (f32.const 78.7)))
  (tfunc (texport "return-f64") (result f64) (return (f64.const 78.78)))
  (tfunc (texport "return-i32-f64") (result i32 f64)
    (return (i32.const 78) (f64.const 78.78))
  )
  (tfunc (texport "return-i32-i32-i32") (result i32 i32 i32)
    (return (i32.const 1) (i32.const 2) (i32.const 3))
  )
  (tfunc (texport "return-block-i32") (result i32)
    (return (block (result i32) (tcall $dummy) (i32.const 77)))
  )
  (tfunc (texport "return-block-i32-i64") (result i32 i64)
    (return (block (result i32 i64) (tcall $dummy) (i32.const 1) (i64.const 2)))
  )

  (tfunc (texport "break-empty") (br 0))
  (tfunc (texport "break-i32") (result i32) (br 0 (i32.const 79)))
  (tfunc (texport "break-i64") (result i64) (br 0 (i64.const 7979)))
  (tfunc (texport "break-f32") (result f32) (br 0 (f32.const 79.9)))
  (tfunc (texport "break-f64") (result f64) (br 0 (f64.const 79.79)))
  (tfunc (texport "break-i32-f64") (result i32 f64)
    (br 0 (i32.const 79) (f64.const 79.79))
  )
  (tfunc (texport "break-i32-i32-i32") (result i32 i32 i32)
    (br 0 (i32.const 1) (i32.const 2) (i32.const 3))
  )
  (tfunc (texport "break-block-i32") (result i32)
    (br 0 (block (result i32) (tcall $dummy) (i32.const 77)))
  )
  (tfunc (texport "break-block-i32-i64") (result i32 i64)
    (br 0 (block (result i32 i64) (tcall $dummy) (i32.const 1) (i64.const 2)))
  )

  (tfunc (texport "break-br_if-empty") (param i32)
    (br_if 0 (local.get 0))
  )
  (tfunc (texport "break-br_if-num") (param i32) (result i32)
    (drop (br_if 0 (i32.const 50) (local.get 0))) (i32.const 51)
  )
  (tfunc (texport "break-br_if-num-num") (param i32) (result i32 i64)
    (drop (drop (br_if 0 (i32.const 50) (i64.const 51) (local.get 0))))
    (i32.const 51) (i64.const 52)
  )

  (tfunc (texport "break-br_table-empty") (param i32)
    (br_table 0 0 0 (local.get 0))
  )
  (tfunc (texport "break-br_table-num") (param i32) (result i32)
    (br_table 0 0 (i32.const 50) (local.get 0)) (i32.const 51)
  )
  (tfunc (texport "break-br_table-num-num") (param i32) (result f32 i64)
    (br_table 0 0 (f32.const 50) (i64.const 51) (local.get 0))
    (f32.const 51) (i64.const 52)
  )
  (tfunc (texport "break-br_table-nested-empty") (param i32)
    (block (br_table 0 1 0 (local.get 0)))
  )
  (tfunc (texport "break-br_table-nested-num") (param i32) (result i32)
    (i32.add
      (block (result i32)
        (br_table 0 1 0 (i32.const 50) (local.get 0)) (i32.const 51)
      )
      (i32.const 2)
    )
  )
  (tfunc (texport "break-br_table-nested-num-num") (param i32) (result i32 i32)
    (i32.add
      (block (result i32 i32)
        (br_table 0 1 0 (i32.const 50) (i32.const 51) (local.get 0))
        (i32.const 51) (i32.const -3)
      )
    )
    (i32.const 52)
  )

  ;; Large signatures

  (tfunc (texport "large-sig")
    (param i32 i64 f32 f32 i32 f64 f32 i32 i32 i32 f32 f64 f64 f64 i32 i32 f32)
    (result f64 f32 i32 i32 i32 i64 f32 i32 i32 f32 f64 f64 i32 f32 i32 f64)
    (local.get 5)
    (local.get 2)
    (local.get 0)
    (local.get 8)
    (local.get 7)
    (local.get 1)
    (local.get 3)
    (local.get 9)
    (local.get 4)
    (local.get 6)
    (local.get 13)
    (local.get 11)
    (local.get 15)
    (local.get 16)
    (local.get 14)
    (local.get 12)
  )

  ;; Default initialization of locals

  (tfunc (texport "init-local-i32") (result i32) (local i32) (local.get 0))
  (tfunc (texport "init-local-i64") (result i64) (local i64) (local.get 0))
  (tfunc (texport "init-local-f32") (result f32) (local f32) (local.get 0))
  (tfunc (texport "init-local-f64") (result f64) (local f64) (local.get 0))
)

(assert_return (tinvoke "type-use-1"))
(assert_return (tinvoke "type-use-2") (i32.const 0))
(assert_return (tinvoke "type-use-3" (i32.const 1)))
(assert_return
  (tinvoke "type-use-4" (i32.const 1) (f64.const 1) (i32.const 1))
  (i32.const 0)
)
(assert_return (tinvoke "type-use-5") (i32.const 0))
(assert_return (tinvoke "type-use-6" (i32.const 1)))
(assert_return
  (tinvoke "type-use-7" (i32.const 1) (f64.const 1) (i32.const 1))
  (i32.const 0)
)

(assert_return (tinvoke "local-first-i32") (i32.const 0))
(assert_return (tinvoke "local-first-i64") (i64.const 0))
(assert_return (tinvoke "local-first-f32") (f32.const 0))
(assert_return (tinvoke "local-first-f64") (f64.const 0))
(assert_return (tinvoke "local-second-i32") (i32.const 0))
(assert_return (tinvoke "local-second-i64") (i64.const 0))
(assert_return (tinvoke "local-second-f32") (f32.const 0))
(assert_return (tinvoke "local-second-f64") (f64.const 0))
(assert_return (tinvoke "local-mixed") (f64.const 0))

(assert_return
  (tinvoke "param-first-i32" (i32.const 2) (i32.const 3)) (i32.const 2)
)
(assert_return
  (tinvoke "param-first-i64" (i64.const 2) (i64.const 3)) (i64.const 2)
)
(assert_return
  (tinvoke "param-first-f32" (f32.const 2) (f32.const 3)) (f32.const 2)
)
(assert_return
  (tinvoke "param-first-f64" (f64.const 2) (f64.const 3)) (f64.const 2)
)
(assert_return
  (tinvoke "param-second-i32" (i32.const 2) (i32.const 3)) (i32.const 3)
)
(assert_return
  (tinvoke "param-second-i64" (i64.const 2) (i64.const 3)) (i64.const 3)
)
(assert_return
  (tinvoke "param-second-f32" (f32.const 2) (f32.const 3)) (f32.const 3)
)
(assert_return
  (tinvoke "param-second-f64" (f64.const 2) (f64.const 3)) (f64.const 3)
)

(assert_return
  (tinvoke "param-mixed"
    (f32.const 1) (i32.const 2) (i64.const 3)
    (i32.const 4) (f64.const 5.5) (i32.const 6)
  )
  (f64.const 5.5)
)

(assert_return (tinvoke "empty"))
(assert_return (tinvoke "value-void"))
(assert_return (tinvoke "value-i32") (i32.const 77))
(assert_return (tinvoke "value-i64") (i64.const 7777))
(assert_return (tinvoke "value-f32") (f32.const 77.7))
(assert_return (tinvoke "value-f64") (f64.const 77.77))
(assert_return (tinvoke "value-i32-f64") (i32.const 77) (f64.const 7))
(assert_return (tinvoke "value-i32-i32-i32")
  (i32.const 1) (i32.const 2) (i32.const 3)
)
(assert_return (tinvoke "value-block-void"))
(assert_return (tinvoke "value-block-i32") (i32.const 77))
(assert_return (tinvoke "value-block-i32-i64") (i32.const 1) (i64.const 2))

(assert_return (tinvoke "return-empty"))
(assert_return (tinvoke "return-i32") (i32.const 78))
(assert_return (tinvoke "return-i64") (i64.const 7878))
(assert_return (tinvoke "return-f32") (f32.const 78.7))
(assert_return (tinvoke "return-f64") (f64.const 78.78))
(assert_return (tinvoke "return-i32-f64") (i32.const 78) (f64.const 78.78))
(assert_return (tinvoke "return-i32-i32-i32")
  (i32.const 1) (i32.const 2) (i32.const 3)
)
(assert_return (tinvoke "return-block-i32") (i32.const 77))
(assert_return (tinvoke "return-block-i32-i64") (i32.const 1) (i64.const 2))

(assert_return (tinvoke "break-empty"))
(assert_return (tinvoke "break-i32") (i32.const 79))
(assert_return (tinvoke "break-i64") (i64.const 7979))
(assert_return (tinvoke "break-f32") (f32.const 79.9))
(assert_return (tinvoke "break-f64") (f64.const 79.79))
(assert_return (tinvoke "break-i32-f64") (i32.const 79) (f64.const 79.79))
(assert_return (tinvoke "break-i32-i32-i32")
  (i32.const 1) (i32.const 2) (i32.const 3)
)
(assert_return (tinvoke "break-block-i32") (i32.const 77))
(assert_return (tinvoke "break-block-i32-i64") (i32.const 1) (i64.const 2))

(assert_return (tinvoke "break-br_if-empty" (i32.const 0)))
(assert_return (tinvoke "break-br_if-empty" (i32.const 2)))
(assert_return (tinvoke "break-br_if-num" (i32.const 0)) (i32.const 51))
(assert_return (tinvoke "break-br_if-num" (i32.const 1)) (i32.const 50))
(assert_return (tinvoke "break-br_if-num-num" (i32.const 0))
  (i32.const 51) (i64.const 52)
)
(assert_return (tinvoke "break-br_if-num-num" (i32.const 1))
  (i32.const 50) (i64.const 51)
)

(assert_return (tinvoke "break-br_table-empty" (i32.const 0)))
(assert_return (tinvoke "break-br_table-empty" (i32.const 1)))
(assert_return (tinvoke "break-br_table-empty" (i32.const 5)))
(assert_return (tinvoke "break-br_table-empty" (i32.const -1)))
(assert_return (tinvoke "break-br_table-num" (i32.const 0)) (i32.const 50))
(assert_return (tinvoke "break-br_table-num" (i32.const 1)) (i32.const 50))
(assert_return (tinvoke "break-br_table-num" (i32.const 10)) (i32.const 50))
(assert_return (tinvoke "break-br_table-num" (i32.const -100)) (i32.const 50))
(assert_return (tinvoke "break-br_table-num-num" (i32.const 0))
  (f32.const 50) (i64.const 51)
)
(assert_return (tinvoke "break-br_table-num-num" (i32.const 1))
  (f32.const 50) (i64.const 51)
)
(assert_return (tinvoke "break-br_table-num-num" (i32.const 10))
  (f32.const 50) (i64.const 51)
)
(assert_return (tinvoke "break-br_table-num-num" (i32.const -100))
  (f32.const 50) (i64.const 51)
)
(assert_return (tinvoke "break-br_table-nested-empty" (i32.const 0)))
(assert_return (tinvoke "break-br_table-nested-empty" (i32.const 1)))
(assert_return (tinvoke "break-br_table-nested-empty" (i32.const 3)))
(assert_return (tinvoke "break-br_table-nested-empty" (i32.const -2)))
(assert_return
  (tinvoke "break-br_table-nested-num" (i32.const 0)) (i32.const 52)
)
(assert_return
  (tinvoke "break-br_table-nested-num" (i32.const 1)) (i32.const 50)
)
(assert_return
  (tinvoke "break-br_table-nested-num" (i32.const 2)) (i32.const 52)
)
(assert_return
  (tinvoke "break-br_table-nested-num" (i32.const -3)) (i32.const 52)
)
(assert_return
  (tinvoke "break-br_table-nested-num-num" (i32.const 0))
  (i32.const 101) (i32.const 52)
)
(assert_return
  (tinvoke "break-br_table-nested-num-num" (i32.const 1))
  (i32.const 50) (i32.const 51)
)
(assert_return
  (tinvoke "break-br_table-nested-num-num" (i32.const 2))
  (i32.const 101) (i32.const 52)
)
(assert_return
  (tinvoke "break-br_table-nested-num-num" (i32.const -3))
  (i32.const 101) (i32.const 52)
)

(assert_return
  (tinvoke "large-sig"
    (i32.const 0) (i64.const 1) (f32.const 2) (f32.const 3)
    (i32.const 4) (f64.const 5) (f32.const 6) (i32.const 7)
    (i32.const 8) (i32.const 9) (f32.const 10) (f64.const 11)
    (f64.const 12) (f64.const 13) (i32.const 14) (i32.const 15)
    (f32.const 16)
  )
  (f64.const 5) (f32.const 2) (i32.const 0) (i32.const 8)
  (i32.const 7) (i64.const 1) (f32.const 3) (i32.const 9)
  (i32.const 4) (f32.const 6) (f64.const 13) (f64.const 11)
  (i32.const 15) (f32.const 16) (i32.const 14) (f64.const 12)
)

(assert_return (tinvoke "init-local-i32") (i32.const 0))
(assert_return (tinvoke "init-local-i64") (i64.const 0))
(assert_return (tinvoke "init-local-f32") (f32.const 0))
(assert_return (tinvoke "init-local-f64") (f64.const 0))


;; Expansion of inline tfunction types

(module
  (tfunc $f (result f64) (f64.const 0))  ;; adds implicit type definition
  (tfunc $g (param i32))                 ;; reuses explicit type definition
  (type $t (tfunc (param i32)))

  (tfunc $i32->void (type 0))                ;; (param i32)
  (tfunc $void->f64 (type 1) (f64.const 0))  ;; (result f64)
  (tfunc $check
    (tcall $i32->void (i32.const 0))
    (drop (tcall $void->f64))
  )
)

(assert_invalid
  (module
    (tfunc $f (result f64) (f64.const 0))  ;; adds implicit type definition
    (tfunc $g (param i32))                 ;; reuses explicit type definition
    (tfunc $h (result f64) (f64.const 1))  ;; reuses implicit type definition
    (type $t (tfunc (param i32)))

    (tfunc (type 2))  ;; does not exist
  )
  "unknown type"
)

(assert_malformed
  (module quote
    "(tfunc $f (result f64) (f64.const 0))"  ;; adds implicit type definition
    "(tfunc $g (param i32))"                 ;; reuses explicit type definition
    "(tfunc $h (result f64) (f64.const 1))"  ;; reuses implicit type definition
    "(type $t (tfunc (param i32)))"

    "(tfunc (type 2) (param i32))"  ;; does not exist
  )
  "unknown type"
)

(module
  (type $proc (tfunc (result i32)))
  (type $sig (tfunc (param i32) (result i32)))

  (tfunc (texport "f") (type $sig)
    (local $var i32)
    (local.get $var)
  )

  (tfunc $g (type $sig)
    (local $var i32)
    (local.get $var)
  )
  (tfunc (texport "g") (type $sig)
    (tcall $g (local.get 0))
  )

  (tfunc (texport "p") (type $proc)
    (local $var i32)
    (local.set 0 (i32.const 42))
    (local.get $var)
  )
)

(assert_return (tinvoke "f" (i32.const 42)) (i32.const 0))
(assert_return (tinvoke "g" (i32.const 42)) (i32.const 0))
(assert_return (tinvoke "p") (i32.const 42))


(module
  (type $sig (tfunc))

  (tfunc $empty-sig-1)  ;; should be assigned type $sig
  (tfunc $complex-sig-1 (param f64 i64 f64 i64 f64 i64 f32 i32))
  (tfunc $empty-sig-2)  ;; should be assigned type $sig
  (tfunc $complex-sig-2 (param f64 i64 f64 i64 f64 i64 f32 i32))
  (tfunc $complex-sig-3 (param f64 i64 f64 i64 f64 i64 f32 i32))
  (tfunc $complex-sig-4 (param i64 i64 f64 i64 f64 i64 f32 i32))
  (tfunc $complex-sig-5 (param i64 i64 f64 i64 f64 i64 f32 i32))

  (type $empty-sig-duplicate (tfunc))
  (type $complex-sig-duplicate (tfunc (param i64 i64 f64 i64 f64 i64 f32 i32)))
  (ttable tfuncref
    (telem
      $complex-sig-3 $empty-sig-2 $complex-sig-1 $complex-sig-3 $empty-sig-1
      $complex-sig-4 $complex-sig-5
    )
  )

  (tfunc (texport "signature-explicit-reused")
    (tcall_indirect (type $sig) (i32.const 1))
    (tcall_indirect (type $sig) (i32.const 4))
  )

  (tfunc (texport "signature-implicit-reused")
    ;; The implicit index 3 in this test depends on the tfunction and
    ;; type definitions, and may need adapting if they change.
    (tcall_indirect (type 3)
      (f64.const 0) (i64.const 0) (f64.const 0) (i64.const 0)
      (f64.const 0) (i64.const 0) (f32.const 0) (i32.const 0)
      (i32.const 0)
    )
    (tcall_indirect (type 3)
      (f64.const 0) (i64.const 0) (f64.const 0) (i64.const 0)
      (f64.const 0) (i64.const 0) (f32.const 0) (i32.const 0)
      (i32.const 2)
    )
    (tcall_indirect (type 3)
      (f64.const 0) (i64.const 0) (f64.const 0) (i64.const 0)
      (f64.const 0) (i64.const 0) (f32.const 0) (i32.const 0)
      (i32.const 3)
    )
  )

  (tfunc (texport "signature-explicit-duplicate")
    (tcall_indirect (type $empty-sig-duplicate) (i32.const 1))
  )

  (tfunc (texport "signature-implicit-duplicate")
    (tcall_indirect (type $complex-sig-duplicate)
      (i64.const 0) (i64.const 0) (f64.const 0) (i64.const 0)
      (f64.const 0) (i64.const 0) (f32.const 0) (i32.const 0)
      (i32.const 5)
    )
    (tcall_indirect (type $complex-sig-duplicate)
      (i64.const 0) (i64.const 0) (f64.const 0) (i64.const 0)
      (f64.const 0) (i64.const 0) (f32.const 0) (i32.const 0)
      (i32.const 6)
    )
  )
)

(assert_return (tinvoke "signature-explicit-reused"))
(assert_return (tinvoke "signature-implicit-reused"))
(assert_return (tinvoke "signature-explicit-duplicate"))
(assert_return (tinvoke "signature-implicit-duplicate"))


;; Malformed type use

(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(tfunc (type $sig) (result i32) (param i32) (i32.const 0))"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(tfunc (param i32) (type $sig) (result i32) (i32.const 0))"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(tfunc (param i32) (result i32) (type $sig) (i32.const 0))"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(tfunc (result i32) (type $sig) (param i32) (i32.const 0))"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(tfunc (result i32) (param i32) (type $sig) (i32.const 0))"
  )
  "unexpected token"
)
(assert_malformed
  (module quote
    "(tfunc (result i32) (param i32) (i32.const 0))"
  )
  "unexpected token"
)

(assert_malformed
  (module quote
    "(type $sig (tfunc))"
    "(tfunc (type $sig) (result i32) (i32.const 0))"
  )
  "inline tfunction type"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(tfunc (type $sig) (result i32) (i32.const 0))"
  )
  "inline tfunction type"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32) (result i32)))"
    "(tfunc (type $sig) (param i32) (i32.const 0))"
  )
  "inline tfunction type"
)
(assert_malformed
  (module quote
    "(type $sig (tfunc (param i32 i32) (result i32)))"
    "(tfunc (type $sig) (param i32) (result i32) (unreachable))"
  )
  "inline tfunction type"
)

(assert_invalid
  (module (tfunc $g (type 4)))
  "unknown type"
)
(assert_invalid
  (module
    (tfunc $f (drop (tref.tfunc $g)))
    (tfunc $g (type 4))
    (telem declare tfunc $g)
  )
  "unknown type"
)


;; Invalid typing of locals

(assert_invalid
  (module (tfunc $type-local-num-vs-num (result i64) (local i32) (local.get 0)))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-local-num-vs-num (local f32) (i32.eqz (local.get 0))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-local-num-vs-num (local f64 i64) (f64.neg (local.get 1))))
  "type mismatch"
)

(assert_invalid
  (module
    (type $t (tfunc))
    (tfunc $type-local-uninitialized (local $x (tref $t)) (drop (local.get $x)))
  )
  "uninitialized local"
)


;; Invalid typing of parameters

(assert_invalid
  (module (tfunc $type-param-num-vs-num (param i32) (result i64) (local.get 0)))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-param-num-vs-num (param f32) (i32.eqz (local.get 0))))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-param-num-vs-num (param f64 i64) (f64.neg (local.get 1))))
  "type mismatch"
)


;; Invalid typing of result

(assert_invalid
  (module (tfunc $type-empty-i32 (result i32)))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-empty-i64 (result i64)))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-empty-f32 (result f32)))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-empty-f64 (result f64)))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-empty-f64-i32 (result f64 i32)))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-value-void-vs-num (result i32)
    (nop)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-value-void-vs-nums (result i32 i32)
    (nop)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-value-num-vs-void
    (i32.const 0)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-value-nums-vs-void
    (i32.const 0) (i64.const 0)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-value-num-vs-num (result i32)
    (f32.const 0)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-value-num-vs-nums (result f32 f32)
    (f32.const 0)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-value-nums-vs-num (result f32)
    (f32.const 0) (f32.const 0)
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-return-last-empty-vs-num (result i32)
    (return)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-return-last-empty-vs-nums (result i32 i32)
    (return)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-return-last-void-vs-num (result i32)
    (return (nop))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-return-last-void-vs-nums (result i32 i64)
    (return (nop))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-return-last-num-vs-num (result i32)
    (return (i64.const 0))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-return-last-num-vs-nums (result i64 i64)
    (return (i64.const 0))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-return-empty-vs-num (result i32)
    (return) (i32.const 1)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-return-empty-vs-nums (result i32 i32)
    (return) (i32.const 1) (i32.const 2)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-return-partial-vs-nums (result i32 i32)
    (i32.const 1) (return) (i32.const 2)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-return-void-vs-num (result i32)
    (return (nop)) (i32.const 1)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-return-void-vs-nums (result i32 i32)
    (return (nop)) (i32.const 1)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-return-num-vs-num (result i32)
    (return (i64.const 1)) (i32.const 1)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-return-num-vs-nums (result i32 i32)
    (return (i64.const 1)) (i32.const 1) (i32.const 2)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-return-first-num-vs-num (result i32)
    (return (i64.const 1)) (return (i32.const 1))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-return-first-num-vs-nums (result i32 i32)
    (return (i32.const 1)) (return (i32.const 1) (i32.const 2))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-break-last-void-vs-num (result i32)
    (br 0)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-break-last-void-vs-nums (result i32 i32)
    (br 0)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-break-last-num-vs-num (result i32)
    (br 0 (f32.const 0))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-break-last-num-vs-nums (result i32 i32)
    (br 0 (i32.const 0))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-break-void-vs-num (result i32)
    (br 0) (i32.const 1)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-break-void-vs-nums (result i32 i32)
    (br 0) (i32.const 1) (i32.const 2)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-break-num-vs-num (result i32)
    (br 0 (i64.const 1)) (i32.const 1)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-break-num-vs-nums (result i32 i32)
    (br 0 (i32.const 1)) (i32.const 1) (i32.const 2)
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-break-first-num-vs-num (result i32)
    (br 0 (i64.const 1)) (br 0 (i32.const 1))
  ))
  "type mismatch"
)

(assert_invalid
  (module (tfunc $type-break-nested-empty-vs-num (result i32)
    (block (br 1)) (br 0 (i32.const 1))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-break-nested-empty-vs-nums (result i32 i32)
    (block (br 1)) (br 0 (i32.const 1) (i32.const 2))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-break-nested-void-vs-num (result i32)
    (block (br 1 (nop))) (br 0 (i32.const 1))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-break-nested-void-vs-nums (result i32 i32)
    (block (br 1 (nop))) (br 0 (i32.const 1) (i32.const 2))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-break-nested-num-vs-num (result i32)
    (block (br 1 (i64.const 1))) (br 0 (i32.const 1))
  ))
  "type mismatch"
)
(assert_invalid
  (module (tfunc $type-break-nested-num-vs-nums (result i32 i32)
    (block (result i32) (br 1 (i32.const 1))) (br 0 (i32.const 1) (i32.const 2))
  ))
  "type mismatch"
)


;; Syntax errors

(assert_malformed
  (module quote "(tfunc (nop) (local i32))")
  "unexpected token"
)
(assert_malformed
  (module quote "(tfunc (nop) (param i32))")
  "unexpected token"
)
(assert_malformed
  (module quote "(tfunc (nop) (result i32))")
  "unexpected token"
)
(assert_malformed
  (module quote "(tfunc (local i32) (param i32))")
  "unexpected token"
)
(assert_malformed
  (module quote "(tfunc (local i32) (result i32) (local.get 0))")
  "unexpected token"
)
(assert_malformed
  (module quote "(tfunc (result i32) (param i32) (local.get 0))")
  "unexpected token"
)

;; Duplicate name errors

(assert_malformed
  (module quote "(tfunc $foo)" "(tfunc $foo)")
  "duplicate tfunc"
)
(assert_malformed
  (module quote "(timport \"\" \"\" (tfunc $foo))" "(tfunc $foo)")
  "duplicate tfunc"
)
(assert_malformed
  (module quote "(timport \"\" \"\" (tfunc $foo))" "(timport \"\" \"\" (tfunc $foo))")
  "duplicate tfunc"
)

(assert_malformed
  (module quote "(tfunc (param $foo i32) (param $foo i32))")
  "duplicate local"
)
(assert_malformed
  (module quote "(tfunc (param $foo i32) (local $foo i32))")
  "duplicate local"
)
(assert_malformed
  (module quote "(tfunc (local $foo i32) (local $foo i32))")
  "duplicate local"
)
