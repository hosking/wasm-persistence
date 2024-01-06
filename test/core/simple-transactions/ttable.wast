;; Test ttable section structure

(module (ttable 0 tfuncref))
(module (ttable 1 tfuncref))
(module (ttable 0 0 tfuncref))
(module (ttable 0 1 tfuncref))
(module (ttable 1 256 tfuncref))
(module (ttable 0 65536 tfuncref))
(module (ttable 0 0xffff_ffff tfuncref))

(module (ttable 1 (tref null tfunc)))
(module (ttable 1 (tref null textern)))
(module (ttable 1 (tref null $t)) (type $t (tfunc)))

(module (ttable 0 tfuncref) (ttable 0 tfuncref))
(module (ttable (timport "spectest" "ttable") 0 tfuncref) (ttable 0 tfuncref))

(module (ttable 0 tfuncref (tref.null tfunc)))
(module (ttable 1 tfuncref (tref.null tfunc)))
(module (ttable 1 (tref null tfunc) (tref.null tfunc)))

(assert_invalid (module (telem (i32.const 0))) "unknown ttable")
(assert_invalid (module (telem (i32.const 0) $f) (tfunc $f)) "unknown ttable")


(assert_invalid
  (module (ttable 1 0 tfuncref))
  "size minimum must not be greater than maximum"
)
(assert_invalid
  (module (ttable 0xffff_ffff 0 tfuncref))
  "size minimum must not be greater than maximum"
)

(assert_malformed
  (module quote "(ttable 0x1_0000_0000 tfuncref)")
  "i32 constant out of range"
)
(assert_malformed
  (module quote "(ttable 0x1_0000_0000 0x1_0000_0000 tfuncref)")
  "i32 constant out of range"
)
(assert_malformed
  (module quote "(ttable 0 0x1_0000_0000 tfuncref)")
  "i32 constant out of range"
)

(assert_invalid
  (module (ttable 1 (tref null tfunc) (i32.const 0)))
  "type mismatch"
)
(assert_invalid
  (module (ttable 1 (tref tfunc) (tref.null textern)))
  "type mismatch"
)
(assert_invalid
  (module (type $t (tfunc)) (ttable 1 (tref $t) (tref.null tfunc)))
  "type mismatch"
)
(assert_invalid
  (module (ttable 1 (tref tfunc) (tref.null tfunc)))
  "type mismatch"
)
(assert_invalid
  (module (ttable 0 (tref tfunc)))
  "type mismatch"
)
(assert_invalid
  (module (ttable 0 (tref textern)))
  "type mismatch"
)
(assert_invalid
  (module (type $t (tfunc)) (ttable 0 (tref $t)))
  "type mismatch"
)


;; Table initializer

(module
  (tglobal (texport "g") (tref $f) (tref.tfunc $f))
  (type $f (tfunc))
  (tfunc $f)
)
(tregister "M")

(module
  (tglobal $g (timport "M" "g") (tref $dummy))

  (type $dummy (tfunc))
  (tfunc $dummy)

  (ttable $t1 10 tfuncref)
  (ttable $t2 10 tfuncref (tref.tfunc $dummy))
  (ttable $t3 10 (tref $dummy) (tref.tfunc $dummy))
  (ttable $t4 10 tfuncref (tglobal.get $g))
  (ttable $t5 10 (tref $dummy) (tglobal.get $g))

  (tfunc (texport "get1") (result tfuncref) (ttable.get $t1 (i32.const 1)))
  (tfunc (texport "get2") (result tfuncref) (ttable.get $t2 (i32.const 4)))
  (tfunc (texport "get3") (result tfuncref) (ttable.get $t3 (i32.const 7)))
  (tfunc (texport "get4") (result tfuncref) (ttable.get $t4 (i32.const 8)))
  (tfunc (texport "get5") (result tfuncref) (ttable.get $t5 (i32.const 9)))
)

(assert_return (tinvoke "get1") (tref.null))
(assert_return (tinvoke "get2") (tref.tfunc))
(assert_return (tinvoke "get3") (tref.tfunc))
(assert_return (tinvoke "get4") (tref.tfunc))
(assert_return (tinvoke "get5") (tref.tfunc))


(assert_invalid
  (module
    (type $f (tfunc))
    (ttable 10 (tref $f))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type $f (tfunc))
    (ttable 0 (tref $f))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (type $f (tfunc))
    (ttable 0 0 (tref $f))
  )
  "type mismatch"
)


;; Duplicate table identifiers

(assert_malformed
  (module quote
    "(ttable $foo 1 tfuncref)"
    "(ttable $foo 1 tfuncref)"
  )
  "duplicate ttable"
)
(assert_malformed
  (module quote
    "(timport \"\" \"\" (ttable $foo 1 tfuncref))"
    "(ttable $foo 1 tfuncref)"
  )
  "duplicate ttable"
)
(assert_malformed
  (module quote
    "(timport \"\" \"\" (ttable $foo 1 tfuncref))"
    "(timport \"\" \"\" (ttable $foo 1 tfuncref))"
  )
  "duplicate ttable"
)
