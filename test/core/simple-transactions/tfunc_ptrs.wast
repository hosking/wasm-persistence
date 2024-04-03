(module
  (type    (tfunc))                           ;; 0: void -> void
  (type $S (tfunc))                           ;; 1: void -> void
  (type    (tfunc (param)))                   ;; 2: void -> void
  (type    (tfunc (result i32)))              ;; 3: void -> i32
  (type    (tfunc (param) (result i32)))      ;; 4: void -> i32
  (type $T (tfunc (param i32) (result i32)))  ;; 5: i32 -> i32
  (type $U (tfunc (param i32)))               ;; 6: i32 -> void

  (tfunc $print (import "spectest" "tprint_i32") (type 6))

  (tfunc (type 0))
  (tfunc (type $S))

  (tfunc (export "one") (type 4) (i32.const 13))
  (tfunc (export "two") (type $T) (i32.add (local.get 0) (i32.const 1)))

  ;; Both signature and parameters are allowed (and required to match)
  ;; since this allows the naming of parameters.
  (tfunc (export "three") (type $T) (param $a i32) (result i32)
    (i32.sub (local.get 0) (i32.const 2))
  )

  (tfunc (export "four") (type $U) (tcall $print (local.get 0)))
)

(assert_return (tinvoke "one") (i32.const 13))
(assert_return (tinvoke "two" (i32.const 13)) (i32.const 14))
(assert_return (tinvoke "three" (i32.const 13)) (i32.const 11))
(tinvoke "four" (i32.const 83))

(assert_invalid (module (elem (i32.const 0))) "unknown table")
(assert_invalid (module (elem (i32.const 0) tfunc 0) (tfunc)) "unknown table")

(assert_invalid
  (module (table 1 tfuncref) (elem (i64.const 0)))
  "type mismatch"
)
(assert_invalid
  (module (table 1 tfuncref) (elem (i32.ctz (i32.const 0)) tfunc))
  "constant expression required"
)
(assert_invalid
  (module (table 1 tfuncref) (elem (nop) tfunc))
  "constant expression required"
)

(assert_invalid (module (tfunc (type 42))) "unknown type")
(assert_invalid (module (import "spectest" "tprint_i32" (tfunc (type 43)))) "unknown type")

(module
  (type $T (tfunc (param) (result i32)))
  (type $U (tfunc (param) (result i32)))
  (table tfuncref (elem $t1 $t2 $t3 $u1 $u2 $t1 $t3))

  (tfunc $t1 (type $T) (i32.const 1))
  (tfunc $t2 (type $T) (i32.const 2))
  (tfunc $t3 (type $T) (i32.const 3))
  (tfunc $u1 (type $U) (i32.const 4))
  (tfunc $u2 (type $U) (i32.const 5))

  (tfunc (export "callt") (param $i i32) (result i32)
    (tcall_indirect (type $T) (local.get $i))
  )

  (tfunc (export "callu") (param $i i32) (result i32)
    (tcall_indirect (type $U) (local.get $i))
  )
)

(assert_return (tinvoke "callt" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "callt" (i32.const 1)) (i32.const 2))
(assert_return (tinvoke "callt" (i32.const 2)) (i32.const 3))
(assert_return (tinvoke "callt" (i32.const 3)) (i32.const 4))
(assert_return (tinvoke "callt" (i32.const 4)) (i32.const 5))
(assert_return (tinvoke "callt" (i32.const 5)) (i32.const 1))
(assert_return (tinvoke "callt" (i32.const 6)) (i32.const 3))
(assert_trap (tinvoke "callt" (i32.const 7)) "undefined telement")
(assert_trap (tinvoke "callt" (i32.const 100)) "undefined telement")
(assert_trap (tinvoke "callt" (i32.const -1)) "undefined telement")

(assert_return (tinvoke "callu" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "callu" (i32.const 1)) (i32.const 2))
(assert_return (tinvoke "callu" (i32.const 2)) (i32.const 3))
(assert_return (tinvoke "callu" (i32.const 3)) (i32.const 4))
(assert_return (tinvoke "callu" (i32.const 4)) (i32.const 5))
(assert_return (tinvoke "callu" (i32.const 5)) (i32.const 1))
(assert_return (tinvoke "callu" (i32.const 6)) (i32.const 3))
(assert_trap (tinvoke "callu" (i32.const 7)) "undefined telement")
(assert_trap (tinvoke "callu" (i32.const 100)) "undefined telement")
(assert_trap (tinvoke "callu" (i32.const -1)) "undefined telement")

(module
  (type $T (tfunc (result i32)))
  (table tfuncref (elem 0 1))

  (tfunc $t1 (type $T) (i32.const 1))
  (tfunc $t2 (type $T) (i32.const 2))

  (tfunc (export "callt") (param $i i32) (result i32)
    (tcall_indirect (type $T) (local.get $i))
  )
)

(assert_return (tinvoke "callt" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "callt" (i32.const 1)) (i32.const 2))
