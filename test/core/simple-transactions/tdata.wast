;; Test the tdata section

;; Syntax

(module
  (tmemory $m 1)
  (tdata (i32.const 0))
  (tdata (i32.const 1) "a" "" "bcd")
  (tdata (offset (i32.const 0)))
  (tdata (offset (i32.const 0)) "" "a" "bc" "")
  (tdata (tmemory 0) (i32.const 0))
  (tdata (tmemory 0x0) (i32.const 1) "a" "" "bcd")
  (tdata (tmemory 0x000) (offset (i32.const 0)))
  (tdata (tmemory 0) (offset (i32.const 0)) "" "a" "bc" "")
  (tdata (tmemory $m) (i32.const 0))
  (tdata (tmemory $m) (i32.const 1) "a" "" "bcd")
  (tdata (tmemory $m) (offset (i32.const 0)))
  (tdata (tmemory $m) (offset (i32.const 0)) "" "a" "bc" "")
  (tdata $d1 (i32.const 0))
  (tdata $d2 (i32.const 1) "a" "" "bcd")
  (tdata $d3 (offset (i32.const 0)))
  (tdata $d4 (offset (i32.const 0)) "" "a" "bc" "")
  (tdata $d5 (tmemory 0) (i32.const 0))
  (tdata $d6 (tmemory 0x0) (i32.const 1) "a" "" "bcd")
  (tdata $d7 (tmemory 0x000) (offset (i32.const 0)))
  (tdata $d8 (tmemory 0) (offset (i32.const 0)) "" "a" "bc" "")
  (tdata $d9 (tmemory $m) (i32.const 0))
  (tdata $d10 (tmemory $m) (i32.const 1) "a" "" "bcd")
  (tdata $d11 (tmemory $m) (offset (i32.const 0)))
  (tdata $d12 (tmemory $m) (offset (i32.const 0)) "" "a" "bc" "")
)

;; Basic use

(module
  (tmemory 1)
  (tdata (i32.const 0) "a")
)
(module
  (timport "spectest" "tmemory" (tmemory 1))
  (tdata (i32.const 0) "a")
)

(module
  (tmemory 1)
  (tdata (i32.const 0) "a")
  (tdata (i32.const 3) "b")
  (tdata (i32.const 100) "cde")
  (tdata (i32.const 5) "x")
  (tdata (i32.const 3) "c")
)
(module
  (timport "spectest" "tmemory" (tmemory 1))
  (tdata (i32.const 0) "a")
  (tdata (i32.const 1) "b")
  (tdata (i32.const 2) "cde")
  (tdata (i32.const 3) "f")
  (tdata (i32.const 2) "g")
  (tdata (i32.const 1) "h")
)

(module
  (tglobal (timport "spectest" "tglobal_i32") i32)
  (tmemory 1)
  (tdata (tglobal.get 0) "a")
)
(module
  (tglobal (timport "spectest" "tglobal_i32") i32)
  (timport "spectest" "tmemory" (tmemory 1))
  (tdata (tglobal.get 0) "a")
)

(module
  (tglobal $g (timport "spectest" "tglobal_i32") i32)
  (tmemory 1)
  (tdata (tglobal.get $g) "a")
)
(module
  (tglobal $g (timport "spectest" "tglobal_i32") i32)
  (timport "spectest" "tmemory" (tmemory 1))
  (tdata (tglobal.get $g) "a")
)

(module (tmemory 1) (tglobal i32 (i32.const 0)) (tdata (tglobal.get 0) "a"))
(module (tmemory 1) (tglobal $g i32 (i32.const 0)) (tdata (tglobal.get $g) "a"))


;; Corner cases

(module
  (tmemory 1)
  (tdata (i32.const 0) "a")
  (tdata (i32.const 0xffff) "b")
)
(module
  (timport "spectest" "tmemory" (tmemory 1))
  (tdata (i32.const 0) "a")
  (tdata (i32.const 0xffff) "b")
)

(module
  (tmemory 2)
  (tdata (i32.const 0x1_ffff) "a")
)

(module
  (tmemory 0)
  (tdata (i32.const 0))
)
(module
  (timport "spectest" "tmemory" (tmemory 0))
  (tdata (i32.const 0))
)

(module
  (tmemory 0 0)
  (tdata (i32.const 0))
)

(module
  (tmemory 1)
  (tdata (i32.const 0x1_0000) "")
)

(module
  (tmemory 0)
  (tdata (i32.const 0) "" "")
)
(module
  (timport "spectest" "tmemory" (tmemory 0))
  (tdata (i32.const 0) "" "")
)

(module
  (tmemory 0 0)
  (tdata (i32.const 0) "" "")
)

(module
  (timport "spectest" "tmemory" (tmemory 0))
  (tdata (i32.const 0) "a")
)

(module
  (timport "spectest" "tmemory" (tmemory 0 3))
  (tdata (i32.const 0) "a")
)

(module
  (tglobal (timport "spectest" "tglobal_i32") i32)
  (timport "spectest" "tmemory" (tmemory 0))
  (tdata (tglobal.get 0) "a")
)

(module
  (tglobal (timport "spectest" "tglobal_i32") i32)
  (timport "spectest" "tmemory" (tmemory 0 3))
  (tdata (tglobal.get 0) "a")
)

(module
  (timport "spectest" "tmemory" (tmemory 0))
  (tdata (i32.const 1) "a")
)

(module
  (timport "spectest" "tmemory" (tmemory 0 3))
  (tdata (i32.const 1) "a")
)

;; Invalid bounds for tdata

(assert_trap
  (module
    (tmemory 0)
    (tdata (i32.const 0) "a")
  )
  "out of bounds tmemory access"
)

(assert_trap
  (module
    (tmemory 0 0)
    (tdata (i32.const 0) "a")
  )
  "out of bounds tmemory access"
)

(assert_trap
  (module
    (tmemory 0 1)
    (tdata (i32.const 0) "a")
  )
  "out of bounds tmemory access"
)
(assert_trap
  (module
    (tmemory 0)
    (tdata (i32.const 1))
  )
  "out of bounds tmemory access"
)
(assert_trap
  (module
    (tmemory 0 1)
    (tdata (i32.const 1))
  )
  "out of bounds tmemory access"
)

;; This seems to cause a time-out on Travis.
(;assert_unlinkable
  (module
    (tmemory 0x10000)
    (tdata (i32.const 0xffffffff) "ab")
  )
  ""  ;; either out of tmemory or out of bounds
;)

(assert_trap
  (module
    (tglobal (timport "spectest" "tglobal_i32") i32)
    (tmemory 0)
    (tdata (tglobal.get 0) "a")
  )
  "out of bounds tmemory access"
)

(assert_trap
  (module
    (tmemory 1 2)
    (tdata (i32.const 0x1_0000) "a")
  )
  "out of bounds tmemory access"
)
(assert_trap
  (module
    (timport "spectest" "tmemory" (tmemory 1))
    (tdata (i32.const 0x1_0000) "a")
  )
  "out of bounds tmemory access"
)

(assert_trap
  (module
    (tmemory 2)
    (tdata (i32.const 0x2_0000) "a")
  )
  "out of bounds tmemory access"
)

(assert_trap
  (module
    (tmemory 2 3)
    (tdata (i32.const 0x2_0000) "a")
  )
  "out of bounds tmemory access"
)

(assert_trap
  (module
    (tmemory 1)
    (tdata (i32.const -1) "a")
  )
  "out of bounds tmemory access"
)
(assert_trap
  (module
    (timport "spectest" "tmemory" (tmemory 1))
    (tdata (i32.const -1) "a")
  )
  "out of bounds tmemory access"
)

(assert_trap
  (module
    (tmemory 2)
    (tdata (i32.const -100) "a")
  )
  "out of bounds tmemory access"
)
(assert_trap
  (module
    (timport "spectest" "tmemory" (tmemory 1))
    (tdata (i32.const -100) "a")
  )
  "out of bounds tmemory access"
)

;; Tdata without tmemory

(assert_invalid
  (module
    (tdata (i32.const 0) "")
  )
  "unknown tmemory"
)

;; Tdata segment with tmemory index 1 (only tmemory 0 available)
(assert_invalid
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\03\01"                             ;; tmemory section
    "\00\00"                                ;; tmemory 0
    "\15\07\01"                             ;; tdata section
    "\02\01\41\00\0b"                       ;; active tdata segment 0 for tmemory 1
    "\00"                                   ;; empty vec(byte)
  )
  "unknown tmemory 1"
)

;; Tdata segment with tmemory index 0 (no tmemory section)
(assert_invalid
  (module binary
    "\00asm" "\01\00\00\00"
    "\15\06\01"                             ;; tdata section
    "\00\41\00\0b"                          ;; active tdata segment 0 for tmemory 0
    "\00"                                   ;; empty vec(byte)
  )
  "unknown tmemory 0"
)

;; Tdata segment with tmemory index 1 (no tmemory section)
(assert_invalid
  (module binary
    "\00asm" "\01\00\00\00"
    "\15\07\01"                             ;; tdata section
    "\02\01\41\00\0b"                       ;; active tdata segment 0 for tmemory 1
    "\00"                                   ;; empty vec(byte)
  )
  "unknown tmemory 1"
)

;; Tdata segment with tmemory index 1 and vec(byte) as above,
;; only tmemory 0 available.
(assert_invalid
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\03\01"                             ;; tmemory section
    "\00\00"                                ;; tmemory 0
    "\15\45\01"                             ;; tdata section
    "\02"                                   ;; active segment
    "\01"                                   ;; tmemory index
    "\41\00\0b"                             ;; offset constant expression
    "\3e"                                   ;; vec(byte) length
    "\00\01\02\03\04\05\06\07\08\09\0a\0b\0c\0d\0e\0f"
    "\10\11\12\13\14\15\16\17\18\19\1a\1b\1c\1d\1e\1f"
    "\20\21\22\23\24\25\26\27\28\29\2a\2b\2c\2d\2e\2f"
    "\30\31\32\33\34\35\36\37\38\39\3a\3b\3c\3d"
  )
  "unknown tmemory 1"
)

;; Tdata segment with tmemory index 1 and specially crafted vec(byte) after.
;; This is to detect incorrect validation where tmemory index is interpreted
;; as a flag followed by "\41" interpreted as the size of vec(byte)
;; with the expected number of bytes following.
(assert_invalid
  (module binary
    "\00asm" "\01\00\00\00"
    "\15\45\01"                             ;; tdata section
    "\02"                                   ;; active segment
    "\01"                                   ;; tmemory index
    "\41\00\0b"                             ;; offset constant expression
    "\3e"                                   ;; vec(byte) length
    "\00\01\02\03\04\05\06\07\08\09\0a\0b\0c\0d\0e\0f"
    "\10\11\12\13\14\15\16\17\18\19\1a\1b\1c\1d\1e\1f"
    "\20\21\22\23\24\25\26\27\28\29\2a\2b\2c\2d\2e\2f"
    "\30\31\32\33\34\35\36\37\38\39\3a\3b\3c\3d"
  )
  "unknown tmemory 1"
)


;; Invalid offsets

(assert_invalid
  (module
    (tmemory 1)
    (tdata (i64.const 0))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (tmemory 1)
    (tdata (tref.null tfunc))
  )
  "type mismatch"
)

(assert_invalid
  (module 
    (tmemory 1)
    (tdata (offset (;empty instruction sequence;)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (tmemory 1)
    (tdata (offset (i32.const 0) (i32.const 0)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (tglobal (timport "test" "tglobal-i32") i32)
    (tmemory 1)
    (tdata (offset (tglobal.get 0) (tglobal.get 0)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (tglobal (timport "test" "tglobal-i32") i32)
    (tmemory 1)
    (tdata (offset (tglobal.get 0) (i32.const 0)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (tmemory 1)
    (tdata (i32.ctz (i32.const 0)))
  )
  "constant expression required"
)

(assert_invalid
  (module
    (tmemory 1)
    (tdata (nop))
  )
  "constant expression required"
)

(assert_invalid
  (module
    (tmemory 1)
    (tdata (offset (nop) (i32.const 0)))
  )
  "constant expression required"
)

(assert_invalid
  (module
    (tmemory 1)
    (tdata (offset (i32.const 0) (nop)))
  )
  "constant expression required"
)

(assert_invalid
  (module
    (tglobal $g (timport "test" "g") (mut i32))
    (tmemory 1)
    (tdata (tglobal.get $g))
  )
  "constant expression required"
)

(assert_invalid
   (module 
     (tmemory 1)
     (tdata (tglobal.get 0))
   )
   "unknown tglobal 0"
)

(assert_invalid
   (module
     (tglobal (timport "test" "tglobal-i32") i32)
     (tmemory 1)
     (tdata (tglobal.get 1))
   )
   "unknown tglobal 1"
)

(assert_invalid
   (module 
     (tglobal (timport "test" "tglobal-mut-i32") (mut i32))
     (tmemory 1)
     (tdata (tglobal.get 0))
   )
   "constant expression required"
)
