;; Test ttable section structure

(module (table 0 tfuncref))
(module (table 1 tfuncref))
(module (table 0 0 tfuncref))
(module (table 0 1 tfuncref))
(module (table 1 256 tfuncref))
(module (table 0 65536 tfuncref))
(module (table 0 0xffff_ffff tfuncref))

(module (table 1 (tref null tfunc)))
(module (table 1 (tref null textern)))
(module (table 1 (tref null $t)) (type $t (tfunc)))

(module (table 0 tfuncref) (table 0 tfuncref))
(module (table (import "spectest" "ttable") 0 tfuncref) (table 0 tfuncref))

(module (table 0 tfuncref (tref.null tfunc)))
(module (table 1 tfuncref (tref.null tfunc)))
(module (table 1 (tref null tfunc) (tref.null tfunc)))

(assert_invalid (module (elem (i32.const 0) tfunc)) "unknown table")
(assert_invalid (module (elem (i32.const 0) tfunc $f) (tfunc $f)) "unknown table")


(assert_invalid
  (module (table 1 0 tfuncref))
  "size minimum must not be greater than maximum"
)
(assert_invalid
  (module (table 0xffff_ffff 0 tfuncref))
  "size minimum must not be greater than maximum"
)

(assert_malformed
  (module quote "(table 0x1_0000_0000 tfuncref)")
  "i32 constant out of range"
)
(assert_malformed
  (module quote "(table 0x1_0000_0000 0x1_0000_0000 tfuncref)")
  "i32 constant out of range"
)
(assert_malformed
  (module quote "(table 0 0x1_0000_0000 tfuncref)")
  "i32 constant out of range"
)

(assert_invalid
  (module (table 1 (tref null tfunc) (i32.const 0)))
  "type mismatch"
)
(assert_invalid
  (module (table 1 (tref tfunc) (tref.null textern)))
  "type mismatch"
)
(assert_invalid
  (module (type $t (tfunc)) (table 1 (tref $t) (tref.null tfunc)))
  "type mismatch"
)
(assert_invalid
  (module (table 1 (tref tfunc) (tref.null tfunc)))
  "type mismatch"
)
(assert_invalid
  (module (table 0 (tref tfunc)))
  "type mismatch"
)
(assert_invalid
  (module (table 0 (tref textern)))
  "type mismatch"
)
(assert_invalid
  (module (type $t (tfunc)) (table 0 (tref $t)))
  "type mismatch"
)


;; Table initializer

(module
  (tglobal (export "g") (tref $f) (tref.tfunc $f))
  (type $f (tfunc))
  (tfunc $f)
)
(register "M")

(module
  (tglobal $g (import "M" "g") (tref $dummy))

  (type $dummy (tfunc))
  (tfunc $dummy)

  (table $t1 10 tfuncref)
  (table $t2 10 tfuncref (tref.tfunc $dummy))
  (table $t3 10 (tref $dummy) (tref.tfunc $dummy))
  (table $t4 10 tfuncref (tglobal.get $g))
  (table $t5 10 (tref $dummy) (tglobal.get $g))

  (tfunc (export "get1") (result tfuncref) (ttable.get $t1 (i32.const 1)))
  (tfunc (export "get2") (result tfuncref) (ttable.get $t2 (i32.const 4)))
  (tfunc (export "get3") (result tfuncref) (ttable.get $t3 (i32.const 7)))
  (tfunc (export "get4") (result tfuncref) (ttable.get $t4 (i32.const 8)))
  (tfunc (export "get5") (result tfuncref) (ttable.get $t5 (i32.const 9)))
)

(assert_return (tinvoke "get1") (tref.null))
(assert_return (tinvoke "get2") (tref.tfunc))
(assert_return (tinvoke "get3") (tref.tfunc))
(assert_return (tinvoke "get4") (tref.tfunc))
(assert_return (tinvoke "get5") (tref.tfunc))


(assert_invalid
  (module
    (type $f (tfunc))
    (table 10 (tref $f))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type $f (tfunc))
    (table 0 (tref $f))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type $f (tfunc))
    (table 0 0 (tref $f))
  )
  "type mismatch"
)


;; Duplicate table identifiers

(assert_malformed
  (module quote
    "(table $foo 1 tfuncref)"
    "(table $foo 1 tfuncref)"
  )
  "duplicate table"
)
(assert_malformed
  (module quote
    "(import \"\" \"\" (table $foo 1 tfuncref))"
    "(table $foo 1 tfuncref)"
  )
  "duplicate table"
)
(assert_malformed
  (module quote
    "(import \"\" \"\" (table $foo 1 tfuncref))"
    "(import \"\" \"\" (table $foo 1 tfuncref))"
  )
  "duplicate table"
)
