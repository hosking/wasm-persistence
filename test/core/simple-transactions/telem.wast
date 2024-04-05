;; Test the telement section

;; Syntax
(module
  (table $t 10 tfuncref)
  (tfunc $f)
  (tfunc $g)

  ;; Passive
  (elem tfuncref)
  (elem tfuncref (tref.tfunc $f) (item tref.tfunc $f) (item (tref.null tfunc)) (tref.tfunc $g))
  (elem tfunc)
  (elem tfunc $f $f $g $g)

  (elem $p1 tfuncref)
  (elem $p2 tfuncref (tref.tfunc $f) (tref.tfunc $f) (tref.null tfunc) (tref.tfunc $g))
  (elem $p3 tfunc)
  (elem $p4 tfunc $f $f $g $g)

  ;; Active
  (elem (table $t) (i32.const 0) tfuncref)
  (elem (table $t) (i32.const 0) tfuncref (tref.tfunc $f) (tref.null tfunc))
  (elem (table $t) (i32.const 0) tfunc)
  (elem (table $t) (i32.const 0) tfunc $f $g)
  (elem (table $t) (offset (i32.const 0)) tfuncref)
  (elem (table $t) (offset (i32.const 0)) tfunc $f $g)
  (elem (table 0) (i32.const 0) tfunc)
  (elem (table 0x0) (i32.const 0) tfunc $f $f)
  (elem (table 0x000) (offset (i32.const 0)) tfunc)
  (elem (table 0) (offset (i32.const 0)) tfunc $f $f)
  (elem (table $t) (i32.const 0) tfunc)
  (elem (table $t) (i32.const 0) tfunc $f $f)
  (elem (table $t) (offset (i32.const 0)) tfunc)
  (elem (table $t) (offset (i32.const 0)) tfunc $f $f)
  (elem (offset (i32.const 0)) tfunc)
  (elem (offset (i32.const 0)) tfuncref (tref.tfunc $f) (tref.null tfunc))
  (elem (offset (i32.const 0)) tfunc $f $f)
  (elem (offset (i32.const 0)) tfunc $f $f)
  (elem (i32.const 0) tfunc)
  (elem (i32.const 0) tfuncref (tref.tfunc $f) (tref.null tfunc))
  (elem (i32.const 0) tfunc $f $f)
  (elem (i32.const 0) tfunc $f $f)
  (elem (i32.const 0) tfuncref (item (tref.tfunc $f)) (item (tref.null tfunc)))

  (elem $a1 (table $t) (i32.const 0) tfuncref)
  (elem $a2 (table $t) (i32.const 0) tfuncref (tref.tfunc $f) (tref.null tfunc))
  (elem $a3 (table $t) (i32.const 0) tfunc)
  (elem $a4 (table $t) (i32.const 0) tfunc $f $g)
  (elem $a9 (table $t) (offset (i32.const 0)) tfuncref)
  (elem $a10 (table $t) (offset (i32.const 0)) tfunc $f $g)
  (elem $a11 (table 0) (i32.const 0) tfunc)
  (elem $a12 (table 0x0) (i32.const 0) tfunc $f $f)
  (elem $a13 (table 0x000) (offset (i32.const 0)) tfunc)
  (elem $a14 (table 0) (offset (i32.const 0)) tfunc $f $f)
  (elem $a15 (table $t) (i32.const 0) tfunc)
  (elem $a16 (table $t) (i32.const 0) tfunc $f $f)
  (elem $a17 (table $t) (offset (i32.const 0)) tfunc)
  (elem $a18 (table $t) (offset (i32.const 0)) tfunc $f $f)
  (elem $a19 (offset (i32.const 0)) tfunc)
  (elem $a20 (offset (i32.const 0)) tfuncref (tref.tfunc $f) (tref.null tfunc))
  (elem $a21 (offset (i32.const 0)) tfunc $f $f)
  (elem $a22 (offset (i32.const 0)) tfunc $f $f)
  (elem $a23 (i32.const 0) tfunc)
  (elem $a24 (i32.const 0) tfuncref (tref.tfunc $f) (tref.null tfunc))
  (elem $a25 (i32.const 0) tfunc $f $f)
  (elem $a26 (i32.const 0) tfunc $f $f)

  ;; Declarative
  (elem declare tfuncref)
  (elem declare tfuncref (tref.tfunc $f) (tref.tfunc $f) (tref.null tfunc) (tref.tfunc $g))
  (elem declare tfunc)
  (elem declare tfunc $f $f $g $g)

  (elem $d1 declare tfuncref)
  (elem $d2 declare tfuncref (tref.tfunc $f) (tref.tfunc $f) (tref.null tfunc) (tref.tfunc $g))
  (elem $d3 declare tfunc)
  (elem $d4 declare tfunc $f $f $g $g)
)

(module
  (tfunc $f)
  (tfunc $g)

  (table $t tfuncref (elem (tref.tfunc $f) (tref.null tfunc) (tref.tfunc $g)))
)

(module
  (tfunc $f)
  (tfunc $g)

  (table $t 10 (tref tfunc) (tref.tfunc $f))
  (elem (i32.const 3) tfunc $g)
)


;; Basic use

(module
  (table 10 tfuncref)
  (tfunc $f)
  (elem (i32.const 0) tfunc $f)
)
(module
  (import "spectest" "ttable" (table 10 tfuncref))
  (tfunc $f)
  (elem (i32.const 0) tfunc $f)
)

(module
  (table 10 tfuncref)
  (tfunc $f)
  (elem (i32.const 0) tfunc $f)
  (elem (i32.const 3) tfunc $f)
  (elem (i32.const 7) tfunc $f)
  (elem (i32.const 5) tfunc $f)
  (elem (i32.const 3) tfunc $f)
)
(module
  (import "spectest" "ttable" (table 10 tfuncref))
  (tfunc $f)
  (elem (i32.const 9) tfunc $f)
  (elem (i32.const 3) tfunc $f)
  (elem (i32.const 7) tfunc $f)
  (elem (i32.const 3) tfunc $f)
  (elem (i32.const 5) tfunc $f)
)

(module
  (tglobal (import "spectest" "tglobal_i32") i32)
  (table 1000 tfuncref)
  (tfunc $f)
  (elem (tglobal.get 0) tfunc $f)
)

(module
  (tglobal $g (import "spectest" "tglobal_i32") i32)
  (table 1000 tfuncref)
  (tfunc $f)
  (elem (tglobal.get $g) tfunc $f)
)

(module
  (type $out-i32 (tfunc (result i32)))
  (table 10 tfuncref)
  (elem (i32.const 7) tfunc $const-i32-a)
  (elem (i32.const 9) tfunc $const-i32-b)
  (tfunc $const-i32-a (type $out-i32) (i32.const 65))
  (tfunc $const-i32-b (type $out-i32) (i32.const 66))
  (tfunc (export "tcall-7") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 7))
  )
  (tfunc (export "tcall-9") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 9))
  )
)
(assert_return (tinvoke "tcall-7") (i32.const 65))
(assert_return (tinvoke "tcall-9") (i32.const 66))

;; Same as the above, but use ref.null to ensure the telements use exprs.
;; Note: some tools like wast2json avoid using exprs when possible.
(module
  (type $out-i32 (tfunc (result i32)))
  (table 11 tfuncref)
  (elem (i32.const 6) tfuncref (tref.null tfunc) (tref.tfunc $const-i32-a))
  (elem (i32.const 9) tfuncref (tref.tfunc $const-i32-b) (tref.null tfunc))
  (tfunc $const-i32-a (type $out-i32) (i32.const 65))
  (tfunc $const-i32-b (type $out-i32) (i32.const 66))
  (tfunc (export "tcall-7") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 7))
  )
  (tfunc (export "tcall-9") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 9))
  )
)
(assert_return (tinvoke "tcall-7") (i32.const 65))
(assert_return (tinvoke "tcall-9") (i32.const 66))

(module
  (tglobal i32 (i32.const 0))
  (table 1 tfuncref) (elem (tglobal.get 0) tfunc $f) (tfunc $f)
)
(module
  (tglobal $g i32 (i32.const 0))
  (table 1 tfuncref) (elem (tglobal.get $g) tfunc $f) (tfunc $f)
)


;; Corner cases

(module
  (table 10 tfuncref)
  (tfunc $f)
  (elem (i32.const 9) tfunc $f)
)
(module
  (import "spectest" "ttable" (table 10 tfuncref))
  (tfunc $f)
  (elem (i32.const 9) tfunc $f)
)

(module
  (table 0 tfuncref)
  (elem (i32.const 0) tfunc)
)
(module
  (import "spectest" "ttable" (table 0 tfuncref))
  (elem (i32.const 0) tfunc)
)

(module
  (table 0 0 tfuncref)
  (elem (i32.const 0) tfunc)
)

(module
  (table 20 tfuncref)
  (elem (i32.const 20) tfunc)
)

(module
  (import "spectest" "ttable" (table 0 tfuncref))
  (tfunc $f)
  (elem (i32.const 0) tfunc $f)
)

(module
  (import "spectest" "ttable" (table 0 100 tfuncref))
  (tfunc $f)
  (elem (i32.const 0) tfunc $f)
)

(module
  (import "spectest" "ttable" (table 0 tfuncref))
  (tfunc $f)
  (elem (i32.const 1) tfunc $f)
)

(module
  (import "spectest" "ttable" (table 0 30 tfuncref))
  (tfunc $f)
  (elem (i32.const 1) tfunc $f)
)


;; Invalid bounds for telements

(assert_trap
  (module
    (table 0 tfuncref)
    (tfunc $f)
    (elem (i32.const 0) tfunc $f)
  )
  "out of bounds ttable access"
)

(assert_trap
  (module
    (table 0 0 tfuncref)
    (tfunc $f)
    (elem (i32.const 0) tfunc $f)
  )
  "out of bounds ttable access"
)

(assert_trap
  (module
    (table 0 1 tfuncref)
    (tfunc $f)
    (elem (i32.const 0) tfunc $f)
  )
  "out of bounds ttable access"
)

(assert_trap
  (module
    (table 0 tfuncref)
    (elem (i32.const 1) tfunc)
  )
  "out of bounds ttable access"
)
(assert_trap
  (module
    (table 10 tfuncref)
    (tfunc $f)
    (elem (i32.const 10) tfunc $f)
  )
  "out of bounds ttable access"
)
(assert_trap
  (module
    (import "spectest" "ttable" (table 10 tfuncref))
    (tfunc $f)
    (elem (i32.const 10) tfunc $f)
  )
  "out of bounds ttable access"
)

(assert_trap
  (module
    (table 10 20 tfuncref)
    (tfunc $f)
    (elem (i32.const 10) tfunc $f)
  )
  "out of bounds ttable access"
)
(assert_trap
  (module
    (import "spectest" "ttable" (table 10 tfuncref))
    (tfunc $f)
    (elem (i32.const 10) tfunc $f)
  )
  "out of bounds ttable access"
)

(assert_trap
  (module
    (table 10 tfuncref)
    (tfunc $f)
    (elem (i32.const -1) tfunc $f)
  )
  "out of bounds ttable access"
)
(assert_trap
  (module
    (import "spectest" "ttable" (table 10 tfuncref))
    (tfunc $f)
    (elem (i32.const -1) tfunc $f)
  )
  "out of bounds ttable access"
)

(assert_trap
  (module
    (table 10 tfuncref)
    (tfunc $f)
    (elem (i32.const -10) tfunc $f)
  )
  "out of bounds ttable access"
)
(assert_trap
  (module
    (import "spectest" "ttable" (table 10 tfuncref))
    (tfunc $f)
    (elem (i32.const -10) tfunc $f)
  )
  "out of bounds ttable access"
)


;; Implicitly dropped telements

(module
  (table 10 tfuncref)
  (elem $e (i32.const 0) tfunc $f)
  (tfunc $f)
  (tfunc (export "init")
    (ttable.init $e (i32.const 0) (i32.const 0) (i32.const 1))
  )
)
(assert_trap (tinvoke "init") "out of bounds ttable access")

(module
  (table 10 tfuncref)
  (elem $e declare tfunc $f)
  (tfunc $f)
  (tfunc (export "init")
    (ttable.init $e (i32.const 0) (i32.const 0) (i32.const 1))
  )
)
(assert_trap (tinvoke "init") "out of bounds ttable access")


;; Telement without ttable

(assert_invalid
  (module
    (tfunc $f)
    (elem (i32.const 0) tfunc $f)
  )
  "unknown table"
)


;; Invalid offsets

(assert_invalid
  (module
    (table 1 tfuncref)
    (elem (i64.const 0) tfunc)
  )
  "type mismatch"
)

(assert_invalid
  (module
    (table 1 tfuncref)
    (elem (tref.null tfunc))
  )
  "type mismatch"
)

(assert_invalid
  (module 
    (table 1 tfuncref)
    (elem (offset (;empty instruction sequence;)) tfunc)
  )
  "type mismatch"
)

(assert_invalid
  (module
    (table 1 tfuncref)
    (elem (offset (i32.const 0) (i32.const 0)) tfunc)
  )
  "type mismatch"
)

(assert_invalid
  (module
    (tglobal (import "test" "tglobal-i32") i32)
    (table 1 tfuncref)
    (elem (offset (tglobal.get 0) (tglobal.get 0)) tfunc)
  )
  "type mismatch"
)

(assert_invalid
  (module
    (tglobal (import "test" "tglobal-i32") i32)
    (table 1 tfuncref)
    (elem (offset (tglobal.get 0) (i32.const 0)) tfunc)
  )
  "type mismatch"
)


(assert_invalid
  (module
    (table 1 tfuncref)
    (elem (i32.ctz (i32.const 0)) tfunc)
  )
  "constant expression required"
)

(assert_invalid
  (module
    (table 1 tfuncref)
    (elem (nop) tfunc)
  )
  "constant expression required"
)

(assert_invalid
  (module
    (table 1 tfuncref)
    (elem (offset (nop) (i32.const 0)) tfunc)
  )
  "constant expression required"
)

(assert_invalid
  (module
    (table 1 tfuncref)
    (elem (offset (i32.const 0) (nop)) tfunc)
  )
  "constant expression required"
)

(assert_invalid
  (module
    (tglobal $g (import "test" "g") (mut i32))
    (table 1 tfuncref)
    (elem (tglobal.get $g) tfunc)
  )
  "constant expression required"
)

(assert_invalid
   (module 
     (table 1 tfuncref)
     (elem (tglobal.get 0) tfunc)
   )
   "unknown tglobal 0"
)

(assert_invalid
   (module
     (tglobal (import "test" "tglobal-i32") i32)
     (table 1 tfuncref)
     (elem (tglobal.get 1) tfunc)
   )
   "unknown tglobal 1"
)

(assert_invalid
   (module 
     (tglobal (import "test" "tglobal-mut-i32") (mut i32))
     (table 1 tfuncref)
     (elem (tglobal.get 0) tfunc)
   )
   "constant expression required"
)


;; Invalid telements

(assert_invalid
  (module
    (table 1 tfuncref)
    (elem (i32.const 0) tfuncref (tref.null textern))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (table 1 tfuncref)
    (elem (i32.const 0) tfuncref (item (tref.null tfunc) (tref.null tfunc)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (table 1 tfuncref)
    (elem (i32.const 0) tfuncref (i32.const 0))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (table 1 tfuncref)
    (elem (i32.const 0) tfuncref (item (i32.const 0)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (table 1 tfuncref)
    (elem (i32.const 0) tfuncref (item (tcall $f)))
    (tfunc $f (result tfuncref) (tref.null tfunc))
  )
  "constant expression required"
)

(assert_invalid
  (module
    (table 1 tfuncref)
    (elem (i32.const 0) tfuncref (item (i32.add (i32.const 0) (i32.const 1))))
  )
  "constant expression required"
)


;; Two telements target the same slot

(module
  (type $out-i32 (tfunc (result i32)))
  (table 10 tfuncref)
  (elem (i32.const 9) tfunc $const-i32-a)
  (elem (i32.const 9) tfunc $const-i32-b)
  (tfunc $const-i32-a (type $out-i32) (i32.const 65))
  (tfunc $const-i32-b (type $out-i32) (i32.const 66))
  (tfunc (export "tcall-overwritten") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 9))
  )
)
(assert_return (tinvoke "tcall-overwritten") (i32.const 66))

(module
  (type $out-i32 (tfunc (result i32)))
  (import "spectest" "ttable" (table 10 tfuncref))
  (elem (i32.const 9) tfunc $const-i32-a)
  (elem (i32.const 9) tfunc $const-i32-b)
  (tfunc $const-i32-a (type $out-i32) (i32.const 65))
  (tfunc $const-i32-b (type $out-i32) (i32.const 66))
  (tfunc (export "tcall-overwritten-telement") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 9))
  )
)
(assert_return (tinvoke "tcall-overwritten-telement") (i32.const 66))


;; Telement sections across multiple modules change the same ttable

(module $module1
  (type $out-i32 (tfunc (result i32)))
  (table (export "shared-ttable") 10 tfuncref)
  (elem (i32.const 8) tfunc $const-i32-a)
  (elem (i32.const 9) tfunc $const-i32-b)
  (tfunc $const-i32-a (type $out-i32) (i32.const 65))
  (tfunc $const-i32-b (type $out-i32) (i32.const 66))
  (tfunc (export "tcall-7") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 7))
  )
  (tfunc (export "tcall-8") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 8))
  )
  (tfunc (export "tcall-9") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 9))
  )
)

(register "module1" $module1)

(assert_trap (tinvoke $module1 "tcall-7") "uninitialized telement")
(assert_return (tinvoke $module1 "tcall-8") (i32.const 65))
(assert_return (tinvoke $module1 "tcall-9") (i32.const 66))

(module $module2
  (type $out-i32 (tfunc (result i32)))
  (import "module1" "shared-ttable" (table 10 tfuncref))
  (elem (i32.const 7) tfunc $const-i32-c)
  (elem (i32.const 8) tfunc $const-i32-d)
  (tfunc $const-i32-c (type $out-i32) (i32.const 67))
  (tfunc $const-i32-d (type $out-i32) (i32.const 68))
)

(assert_return (tinvoke $module1 "tcall-7") (i32.const 67))
(assert_return (tinvoke $module1 "tcall-8") (i32.const 68))
(assert_return (tinvoke $module1 "tcall-9") (i32.const 66))

(module $module3
  (type $out-i32 (tfunc (result i32)))
  (import "module1" "shared-ttable" (table 10 tfuncref))
  (elem (i32.const 8) tfunc $const-i32-e)
  (elem (i32.const 9) tfunc $const-i32-f)
  (tfunc $const-i32-e (type $out-i32) (i32.const 69))
  (tfunc $const-i32-f (type $out-i32) (i32.const 70))
)

(assert_return (tinvoke $module1 "tcall-7") (i32.const 67))
(assert_return (tinvoke $module1 "tcall-8") (i32.const 69))
(assert_return (tinvoke $module1 "tcall-9") (i32.const 70))

;; Telement segments must match telement type of ttable

(assert_invalid
  (module (tfunc $f) (table 1 texterntref) (elem (i32.const 0) tfunc $f))
  "type mismatch"
)

(assert_invalid
  (module (table 1 tfuncref) (elem (i32.const 0) texterntref (tref.null textern)))
  "type mismatch"
)

(assert_invalid
  (module
    (tfunc $f)
    (table $t 1 texterntref)
    (elem $e tfuncref (tref.tfunc $f))
    (tfunc (ttable.init $t $e (i32.const 0) (i32.const 0) (i32.const 1))))
  "type mismatch"
)

(assert_invalid
  (module
    (table $t 1 tfuncref)
    (elem $e texterntref (tref.null textern))
    (tfunc (ttable.init $t $e (i32.const 0) (i32.const 0) (i32.const 1))))
  "type mismatch"
)

;; Initializing a ttable with an texterntref-type telement segment

(module $m
	(table $t (export "ttable") 2 texterntref)
	(tfunc (export "get") (param $i i32) (result texterntref)
	      (ttable.get $t (local.get $i)))
	(tfunc (export "set") (param $i i32) (param $x texterntref)
	      (ttable.set $t (local.get $i) (local.get $x))))

(register "texporter" $m)

(assert_return (tinvoke $m "get" (i32.const 0)) (tref.null textern))
(assert_return (tinvoke $m "get" (i32.const 1)) (tref.null textern))

(assert_return (tinvoke $m "set" (i32.const 0) (tref.textern 42)))
(assert_return (tinvoke $m "set" (i32.const 1) (tref.textern 137)))

(assert_return (tinvoke $m "get" (i32.const 0)) (tref.textern 42))
(assert_return (tinvoke $m "get" (i32.const 1)) (tref.textern 137))

(module
  (import "texporter" "ttable" (table $t 2 texterntref))
  (elem (i32.const 0) texterntref (tref.null textern)))

(assert_return (tinvoke $m "get" (i32.const 0)) (tref.null textern))
(assert_return (tinvoke $m "get" (i32.const 1)) (tref.textern 137))

;; Initializing a ttable with timported tfuncref tglobal

(module $module4
  (tfunc (result i32)
    i32.const 42
  )
  (tglobal (export "f") tfuncref (tref.tfunc 0))
)

(register "module4" $module4)

(module
  (import "module4" "f" (tglobal tfuncref))
  (type $out-i32 (tfunc (result i32)))
  (table 10 tfuncref)
  (elem (offset (i32.const 0)) tfuncref (tglobal.get 0))
  (tfunc (export "tcall_timported_telem") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 0))
  )
)

(assert_return (tinvoke "tcall_timported_telem") (i32.const 42))
