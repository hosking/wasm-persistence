;; segment syntax
(module
  (tmemory 1)
  (tdata "foo"))

(module
  (ttable 3 tfuncref)
  (telem tfuncref (tref.tfunc 0) (tref.null tfunc) (tref.tfunc 1))
  (tfunc)
  (tfunc))

;; tmemory.fill
(module
  (tmemory 1)

  (tfunc (texport "fill") (param i32 i32 i32)
    (tmemory.fill
      (local.get 0)
      (local.get 1)
      (local.get 2)))

  (tfunc (texport "load8_u") (param i32) (result i32)
    (i32.tload8_u (local.get 0)))
)

;; Basic fill test.
(tinvoke "fill" (i32.const 1) (i32.const 0xff) (i32.const 3))
(assert_return (tinvoke "load8_u" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "load8_u" (i32.const 1)) (i32.const 0xff))
(assert_return (tinvoke "load8_u" (i32.const 2)) (i32.const 0xff))
(assert_return (tinvoke "load8_u" (i32.const 3)) (i32.const 0xff))
(assert_return (tinvoke "load8_u" (i32.const 4)) (i32.const 0))

;; Fill value is stored as a byte.
(tinvoke "fill" (i32.const 0) (i32.const 0xbbaa) (i32.const 2))
(assert_return (tinvoke "load8_u" (i32.const 0)) (i32.const 0xaa))
(assert_return (tinvoke "load8_u" (i32.const 1)) (i32.const 0xaa))

;; Fill all of tmemory
(tinvoke "fill" (i32.const 0) (i32.const 0) (i32.const 0x10000))

;; Out-of-bounds writes trap, and nothing is written
(assert_trap (tinvoke "fill" (i32.const 0xff00) (i32.const 1) (i32.const 0x101))
    "out of bounds tmemory access")
(assert_return (tinvoke "load8_u" (i32.const 0xff00)) (i32.const 0))
(assert_return (tinvoke "load8_u" (i32.const 0xffff)) (i32.const 0))

;; Succeed when writing 0 bytes at the end of the region.
(tinvoke "fill" (i32.const 0x10000) (i32.const 0) (i32.const 0))

;; Writing 0 bytes outside the tmemory traps.
(assert_trap (tinvoke "fill" (i32.const 0x10001) (i32.const 0) (i32.const 0))
    "out of bounds tmemory access")


;; tmemory.copy
(module
  (tmemory (tdata "\aa\bb\cc\dd"))

  (tfunc (texport "copy") (param i32 i32 i32)
    (tmemory.copy
      (local.get 0)
      (local.get 1)
      (local.get 2)))

  (tfunc (texport "load8_u") (param i32) (result i32)
    (i32.tload8_u (local.get 0)))
)

;; Non-overlapping copy.
(tinvoke "copy" (i32.const 10) (i32.const 0) (i32.const 4))

(assert_return (tinvoke "load8_u" (i32.const 9)) (i32.const 0))
(assert_return (tinvoke "load8_u" (i32.const 10)) (i32.const 0xaa))
(assert_return (tinvoke "load8_u" (i32.const 11)) (i32.const 0xbb))
(assert_return (tinvoke "load8_u" (i32.const 12)) (i32.const 0xcc))
(assert_return (tinvoke "load8_u" (i32.const 13)) (i32.const 0xdd))
(assert_return (tinvoke "load8_u" (i32.const 14)) (i32.const 0))

;; Overlap, source > dest
(tinvoke "copy" (i32.const 8) (i32.const 10) (i32.const 4))
(assert_return (tinvoke "load8_u" (i32.const 8)) (i32.const 0xaa))
(assert_return (tinvoke "load8_u" (i32.const 9)) (i32.const 0xbb))
(assert_return (tinvoke "load8_u" (i32.const 10)) (i32.const 0xcc))
(assert_return (tinvoke "load8_u" (i32.const 11)) (i32.const 0xdd))
(assert_return (tinvoke "load8_u" (i32.const 12)) (i32.const 0xcc))
(assert_return (tinvoke "load8_u" (i32.const 13)) (i32.const 0xdd))

;; Overlap, source < dest
(tinvoke "copy" (i32.const 10) (i32.const 7) (i32.const 6))
(assert_return (tinvoke "load8_u" (i32.const 10)) (i32.const 0))
(assert_return (tinvoke "load8_u" (i32.const 11)) (i32.const 0xaa))
(assert_return (tinvoke "load8_u" (i32.const 12)) (i32.const 0xbb))
(assert_return (tinvoke "load8_u" (i32.const 13)) (i32.const 0xcc))
(assert_return (tinvoke "load8_u" (i32.const 14)) (i32.const 0xdd))
(assert_return (tinvoke "load8_u" (i32.const 15)) (i32.const 0xcc))
(assert_return (tinvoke "load8_u" (i32.const 16)) (i32.const 0))

;; Copy ending at tmemory limit is ok.
(tinvoke "copy" (i32.const 0xff00) (i32.const 0) (i32.const 0x100))
(tinvoke "copy" (i32.const 0xfe00) (i32.const 0xff00) (i32.const 0x100))

;; Succeed when copying 0 bytes at the end of the region.
(tinvoke "copy" (i32.const 0x10000) (i32.const 0) (i32.const 0))
(tinvoke "copy" (i32.const 0) (i32.const 0x10000) (i32.const 0))

;; Copying 0 bytes outside the tmemory traps.
(assert_trap (tinvoke "copy" (i32.const 0x10001) (i32.const 0) (i32.const 0))
    "out of bounds tmemory access")
(assert_trap (tinvoke "copy" (i32.const 0) (i32.const 0x10001) (i32.const 0))
    "out of bounds tmemory access")


;; tmemory.init
(module
  (tmemory 1)
  (tdata "\aa\bb\cc\dd")

  (tfunc (texport "init") (param i32 i32 i32)
    (tmemory.init 0
      (local.get 0)
      (local.get 1)
      (local.get 2)))

  (tfunc (texport "load8_u") (param i32) (result i32)
    (i32.tload8_u (local.get 0)))
)

(tinvoke "init" (i32.const 0) (i32.const 1) (i32.const 2))
(assert_return (tinvoke "load8_u" (i32.const 0)) (i32.const 0xbb))
(assert_return (tinvoke "load8_u" (i32.const 1)) (i32.const 0xcc))
(assert_return (tinvoke "load8_u" (i32.const 2)) (i32.const 0))

;; Init ending at tmemory limit and segment limit is ok.
(tinvoke "init" (i32.const 0xfffc) (i32.const 0) (i32.const 4))

;; Out-of-bounds writes trap, and nothing is written.
(assert_trap (tinvoke "init" (i32.const 0xfffe) (i32.const 0) (i32.const 3))
    "out of bounds tmemory access")
(assert_return (tinvoke "load8_u" (i32.const 0xfffe)) (i32.const 0xcc))
(assert_return (tinvoke "load8_u" (i32.const 0xffff)) (i32.const 0xdd))

;; Succeed when writing 0 bytes at the end of either region.
(tinvoke "init" (i32.const 0x10000) (i32.const 0) (i32.const 0))
(tinvoke "init" (i32.const 0) (i32.const 4) (i32.const 0))

;; Writing 0 bytes outside the tmemory traps.
(assert_trap (tinvoke "init" (i32.const 0x10001) (i32.const 0) (i32.const 0))
    "out of bounds tmemory access")
(assert_trap (tinvoke "init" (i32.const 0) (i32.const 5) (i32.const 0))
    "out of bounds tmemory access")

;; tdata.drop
(module
  (tmemory 1)
  (tdata $p "x")
  (tdata $a (tmemory 0) (i32.const 0) "x")

  (tfunc (texport "drop_passive") (tdata.drop $p))
  (tfunc (texport "init_passive") (param $len i32)
    (tmemory.init $p (i32.const 0) (i32.const 0) (local.get $len)))

  (tfunc (texport "drop_active") (tdata.drop $a))
  (tfunc (texport "init_active") (param $len i32)
    (tmemory.init $a (i32.const 0) (i32.const 0) (local.get $len)))
)

(tinvoke "init_passive" (i32.const 1))
(tinvoke "drop_passive")
(tinvoke "drop_passive")
(assert_return (tinvoke "init_passive" (i32.const 0)))
(assert_trap (tinvoke "init_passive" (i32.const 1)) "out of bounds tmemory access")
(tinvoke "init_passive" (i32.const 0))
(tinvoke "drop_active")
(assert_return (tinvoke "init_active" (i32.const 0)))
(assert_trap (tinvoke "init_active" (i32.const 1)) "out of bounds tmemory access")
(tinvoke "init_active" (i32.const 0))

;; Test that the tdata segment index is properly encoded as an unsigned (not
;; signed) LEB.
(module
  ;; 65 tdata segments. 64 is the smallest positive number that is encoded
  ;; differently as a signed LEB.
  (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "")
  (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "")
  (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "")
  (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "")
  (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "")
  (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "")
  (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "")
  (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "") (tdata "")
  (tdata "")
  (tfunc (tdata.drop 64)))

;; No tmemory is required for the tdata.drop instruction.
(module (tdata "goodbye") (tfunc (tdata.drop 0)))

;; ttable.init
(module
  (ttable 3 tfuncref)
  (telem tfuncref
    (tref.tfunc $zero) (tref.tfunc $one) (tref.tfunc $zero) (tref.tfunc $one))

  (tfunc $zero (result i32) (i32.const 0))
  (tfunc $one (result i32) (i32.const 1))

  (tfunc (texport "init") (param i32 i32 i32)
    (ttable.init 0
      (local.get 0)
      (local.get 1)
      (local.get 2)))

  (tfunc (texport "call") (param i32) (result i32)
    (tcall_indirect (result i32)
      (local.get 0)))
)

;; Out-of-bounds stores trap, and nothing is written.
(assert_trap (tinvoke "init" (i32.const 2) (i32.const 0) (i32.const 2))
    "out of bounds ttable access")
(assert_trap (tinvoke "call" (i32.const 2))
    "uninitialized telement 2")

(tinvoke "init" (i32.const 0) (i32.const 1) (i32.const 2))
(assert_return (tinvoke "call" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "call" (i32.const 1)) (i32.const 0))
(assert_trap (tinvoke "call" (i32.const 2)) "uninitialized telement")

;; Init ending at ttable limit and segment limit is ok.
(tinvoke "init" (i32.const 1) (i32.const 2) (i32.const 2))

;; Succeed when storing 0 telements at the end of either region.
(tinvoke "init" (i32.const 3) (i32.const 0) (i32.const 0))
(tinvoke "init" (i32.const 0) (i32.const 4) (i32.const 0))

;; Writing 0 telements outside the ttable traps.
(assert_trap (tinvoke "init" (i32.const 4) (i32.const 0) (i32.const 0))
    "out of bounds ttable access")
(assert_trap (tinvoke "init" (i32.const 0) (i32.const 5) (i32.const 0))
    "out of bounds ttable access")


;; telem.drop
(module
  (ttable 1 tfuncref)
  (tfunc $f)
  (telem $p tfuncref (tref.tfunc $f))
  (telem $a (ttable 0) (i32.const 0) tfunc $f)

  (tfunc (texport "drop_passive") (telem.drop $p))
  (tfunc (texport "init_passive") (param $len i32)
    (ttable.init $p (i32.const 0) (i32.const 0) (local.get $len))
  )

  (tfunc (texport "drop_active") (telem.drop $a))
  (tfunc (texport "init_active") (param $len i32)
    (ttable.init $a (i32.const 0) (i32.const 0) (local.get $len))
  )
)

(tinvoke "init_passive" (i32.const 1))
(tinvoke "drop_passive")
(tinvoke "drop_passive")
(assert_return (tinvoke "init_passive" (i32.const 0)))
(assert_trap (tinvoke "init_passive" (i32.const 1)) "out of bounds ttable access")
(tinvoke "init_passive" (i32.const 0))
(tinvoke "drop_active")
(assert_return (tinvoke "init_active" (i32.const 0)))
(assert_trap (tinvoke "init_active" (i32.const 1)) "out of bounds ttable access")
(tinvoke "init_active" (i32.const 0))

;; Test that the telem segment index is properly encoded as an unsigned (not
;; signed) LEB.
(module
  ;; 65 telem segments. 64 is the smallest positive number that is encoded
  ;; differently as a signed LEB.
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref)
  (tfunc (telem.drop 64)))

;; No ttable is required for the telem.drop instruction.
(module (telem tfuncref (tref.tfunc 0)) (tfunc (telem.drop 0)))

;; ttable.copy
(module
  (ttable 10 tfuncref)
  (telem (i32.const 0) $zero $one $two)
  (tfunc $zero (result i32) (i32.const 0))
  (tfunc $one (result i32) (i32.const 1))
  (tfunc $two (result i32) (i32.const 2))

  (tfunc (texport "copy") (param i32 i32 i32)
    (ttable.copy
      (local.get 0)
      (local.get 1)
      (local.get 2)))

  (tfunc (texport "call") (param i32) (result i32)
    (tcall_indirect (result i32)
      (local.get 0)))
)

;; Non-overlapping copy.
(tinvoke "copy" (i32.const 3) (i32.const 0) (i32.const 3))
;; Now [$zero, $one, $two, $zero, $one, $two, ...]
(assert_return (tinvoke "call" (i32.const 3)) (i32.const 0))
(assert_return (tinvoke "call" (i32.const 4)) (i32.const 1))
(assert_return (tinvoke "call" (i32.const 5)) (i32.const 2))

;; Overlap, source > dest
(tinvoke "copy" (i32.const 0) (i32.const 1) (i32.const 3))
;; Now [$one, $two, $zero, $zero, $one, $two, ...]
(assert_return (tinvoke "call" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "call" (i32.const 1)) (i32.const 2))
(assert_return (tinvoke "call" (i32.const 2)) (i32.const 0))

;; Overlap, source < dest
(tinvoke "copy" (i32.const 2) (i32.const 0) (i32.const 3))
;; Now [$one, $two, $one, $two, $zero, $two, ...]
(assert_return (tinvoke "call" (i32.const 2)) (i32.const 1))
(assert_return (tinvoke "call" (i32.const 3)) (i32.const 2))
(assert_return (tinvoke "call" (i32.const 4)) (i32.const 0))

;; Copy ending at ttable limit is ok.
(tinvoke "copy" (i32.const 6) (i32.const 8) (i32.const 2))
(tinvoke "copy" (i32.const 8) (i32.const 6) (i32.const 2))

;; Succeed when copying 0 telements at the end of the region.
(tinvoke "copy" (i32.const 10) (i32.const 0) (i32.const 0))
(tinvoke "copy" (i32.const 0) (i32.const 10) (i32.const 0))

;; Fail on out-of-bounds when copying 0 telements outside of ttable.
(assert_trap (tinvoke "copy" (i32.const 11) (i32.const 0) (i32.const 0))
  "out of bounds ttable access")
(assert_trap (tinvoke "copy" (i32.const 0) (i32.const 11) (i32.const 0))
  "out of bounds ttable access")
