;; Test the telement section

;; Syntax
(module
  (ttable $t 10 tfuncref)
  (tfunc $f)
  (tfunc $g)

  ;; Passive
  (telem tfuncref)
  (telem tfuncref (tref.tfunc $f) (titem tref.tfunc $f) (titem (tref.null tfunc)) (tref.tfunc $g))
  (telem tfunc)
  (telem tfunc $f $f $g $g)

  (telem $p1 tfuncref)
  (telem $p2 tfuncref (tref.tfunc $f) (tref.tfunc $f) (tref.null tfunc) (tref.tfunc $g))
  (telem $p3 tfunc)
  (telem $p4 tfunc $f $f $g $g)

  ;; Active
  (telem (ttable $t) (i32.const 0) tfuncref)
  (telem (ttable $t) (i32.const 0) tfuncref (tref.tfunc $f) (tref.null tfunc))
  (telem (ttable $t) (i32.const 0) tfunc)
  (telem (ttable $t) (i32.const 0) tfunc $f $g)
  (telem (ttable $t) (offset (i32.const 0)) tfuncref)
  (telem (ttable $t) (offset (i32.const 0)) tfunc $f $g)
  (telem (ttable 0) (i32.const 0) tfunc)
  (telem (ttable 0x0) (i32.const 0) tfunc $f $f)
  (telem (ttable 0x000) (offset (i32.const 0)) tfunc)
  (telem (ttable 0) (offset (i32.const 0)) tfunc $f $f)
  (telem (ttable $t) (i32.const 0) tfunc)
  (telem (ttable $t) (i32.const 0) tfunc $f $f)
  (telem (ttable $t) (offset (i32.const 0)) tfunc)
  (telem (ttable $t) (offset (i32.const 0)) tfunc $f $f)
  (telem (offset (i32.const 0)))
  (telem (offset (i32.const 0)) tfuncref (tref.tfunc $f) (tref.null tfunc))
  (telem (offset (i32.const 0)) tfunc $f $f)
  (telem (offset (i32.const 0)) $f $f)
  (telem (i32.const 0))
  (telem (i32.const 0) tfuncref (tref.tfunc $f) (tref.null tfunc))
  (telem (i32.const 0) tfunc $f $f)
  (telem (i32.const 0) $f $f)
  (telem (i32.const 0) tfuncref (titem (tref.tfunc $f)) (titem (tref.null tfunc)))

  (telem $a1 (ttable $t) (i32.const 0) tfuncref)
  (telem $a2 (ttable $t) (i32.const 0) tfuncref (tref.tfunc $f) (tref.null tfunc))
  (telem $a3 (ttable $t) (i32.const 0) tfunc)
  (telem $a4 (ttable $t) (i32.const 0) tfunc $f $g)
  (telem $a9 (ttable $t) (offset (i32.const 0)) tfuncref)
  (telem $a10 (ttable $t) (offset (i32.const 0)) tfunc $f $g)
  (telem $a11 (ttable 0) (i32.const 0) tfunc)
  (telem $a12 (ttable 0x0) (i32.const 0) tfunc $f $f)
  (telem $a13 (ttable 0x000) (offset (i32.const 0)) tfunc)
  (telem $a14 (ttable 0) (offset (i32.const 0)) tfunc $f $f)
  (telem $a15 (ttable $t) (i32.const 0) tfunc)
  (telem $a16 (ttable $t) (i32.const 0) tfunc $f $f)
  (telem $a17 (ttable $t) (offset (i32.const 0)) tfunc)
  (telem $a18 (ttable $t) (offset (i32.const 0)) tfunc $f $f)
  (telem $a19 (offset (i32.const 0)))
  (telem $a20 (offset (i32.const 0)) tfuncref (tref.tfunc $f) (tref.null tfunc))
  (telem $a21 (offset (i32.const 0)) tfunc $f $f)
  (telem $a22 (offset (i32.const 0)) $f $f)
  (telem $a23 (i32.const 0))
  (telem $a24 (i32.const 0) tfuncref (tref.tfunc $f) (tref.null tfunc))
  (telem $a25 (i32.const 0) tfunc $f $f)
  (telem $a26 (i32.const 0) $f $f)

  ;; Declarative
  (telem declare tfuncref)
  (telem declare tfuncref (tref.tfunc $f) (tref.tfunc $f) (tref.null tfunc) (tref.tfunc $g))
  (telem declare tfunc)
  (telem declare tfunc $f $f $g $g)

  (telem $d1 declare tfuncref)
  (telem $d2 declare tfuncref (tref.tfunc $f) (tref.tfunc $f) (tref.null tfunc) (tref.tfunc $g))
  (telem $d3 declare tfunc)
  (telem $d4 declare tfunc $f $f $g $g)
)

(module
  (tfunc $f)
  (tfunc $g)

  (ttable $t tfuncref (telem (tref.tfunc $f) (tref.null tfunc) (tref.tfunc $g)))
)

(module
  (tfunc $f)
  (tfunc $g)

  (ttable $t 10 (tref tfunc) (tref.tfunc $f))
  (telem (i32.const 3) $g)
)


;; Basic use

(module
  (ttable 10 tfuncref)
  (tfunc $f)
  (telem (i32.const 0) $f)
)
(module
  (timport "spectest" "ttable" (ttable 10 tfuncref))
  (tfunc $f)
  (telem (i32.const 0) $f)
)

(module
  (ttable 10 tfuncref)
  (tfunc $f)
  (telem (i32.const 0) $f)
  (telem (i32.const 3) $f)
  (telem (i32.const 7) $f)
  (telem (i32.const 5) $f)
  (telem (i32.const 3) $f)
)
(module
  (timport "spectest" "ttable" (ttable 10 tfuncref))
  (tfunc $f)
  (telem (i32.const 9) $f)
  (telem (i32.const 3) $f)
  (telem (i32.const 7) $f)
  (telem (i32.const 3) $f)
  (telem (i32.const 5) $f)
)

(module
  (tglobal (timport "spectest" "tglobal_i32") i32)
  (ttable 1000 tfuncref)
  (tfunc $f)
  (telem (tglobal.get 0) $f)
)

(module
  (tglobal $g (timport "spectest" "tglobal_i32") i32)
  (ttable 1000 tfuncref)
  (tfunc $f)
  (telem (tglobal.get $g) $f)
)

(module
  (type $out-i32 (tfunc (result i32)))
  (ttable 10 tfuncref)
  (telem (i32.const 7) $const-i32-a)
  (telem (i32.const 9) $const-i32-b)
  (tfunc $const-i32-a (type $out-i32) (i32.const 65))
  (tfunc $const-i32-b (type $out-i32) (i32.const 66))
  (tfunc (texport "tcall-7") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 7))
  )
  (tfunc (texport "tcall-9") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 9))
  )
)
(assert_return (tinvoke "tcall-7") (i32.const 65))
(assert_return (tinvoke "tcall-9") (i32.const 66))

;; Same as the above, but use ref.null to ensure the telements use exprs.
;; Note: some tools like wast2json avoid using exprs when possible.
(module
  (type $out-i32 (tfunc (result i32)))
  (ttable 11 tfuncref)
  (telem (i32.const 6) tfuncref (tref.null tfunc) (tref.tfunc $const-i32-a))
  (telem (i32.const 9) tfuncref (tref.tfunc $const-i32-b) (tref.null tfunc))
  (tfunc $const-i32-a (type $out-i32) (i32.const 65))
  (tfunc $const-i32-b (type $out-i32) (i32.const 66))
  (tfunc (texport "tcall-7") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 7))
  )
  (tfunc (texport "tcall-9") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 9))
  )
)
(assert_return (tinvoke "tcall-7") (i32.const 65))
(assert_return (tinvoke "tcall-9") (i32.const 66))

(module
  (tglobal i32 (i32.const 0))
  (ttable 1 tfuncref) (telem (tglobal.get 0) $f) (tfunc $f)
)
(module
  (tglobal $g i32 (i32.const 0))
  (ttable 1 tfuncref) (telem (tglobal.get $g) $f) (tfunc $f)
)


;; Corner cases

(module
  (ttable 10 tfuncref)
  (tfunc $f)
  (telem (i32.const 9) $f)
)
(module
  (timport "spectest" "ttable" (ttable 10 tfuncref))
  (tfunc $f)
  (telem (i32.const 9) $f)
)

(module
  (ttable 0 tfuncref)
  (telem (i32.const 0))
)
(module
  (timport "spectest" "ttable" (ttable 0 tfuncref))
  (telem (i32.const 0))
)

(module
  (ttable 0 0 tfuncref)
  (telem (i32.const 0))
)

(module
  (ttable 20 tfuncref)
  (telem (i32.const 20))
)

(module
  (timport "spectest" "ttable" (ttable 0 tfuncref))
  (tfunc $f)
  (telem (i32.const 0) $f)
)

(module
  (timport "spectest" "ttable" (ttable 0 100 tfuncref))
  (tfunc $f)
  (telem (i32.const 0) $f)
)

(module
  (timport "spectest" "ttable" (ttable 0 tfuncref))
  (tfunc $f)
  (telem (i32.const 1) $f)
)

(module
  (timport "spectest" "ttable" (ttable 0 30 tfuncref))
  (tfunc $f)
  (telem (i32.const 1) $f)
)


;; Invalid bounds for telements

(assert_trap
  (module
    (ttable 0 tfuncref)
    (tfunc $f)
    (telem (i32.const 0) $f)
  )
  "out of bounds ttable access"
)

(assert_trap
  (module
    (ttable 0 0 tfuncref)
    (tfunc $f)
    (telem (i32.const 0) $f)
  )
  "out of bounds ttable access"
)

(assert_trap
  (module
    (ttable 0 1 tfuncref)
    (tfunc $f)
    (telem (i32.const 0) $f)
  )
  "out of bounds ttable access"
)

(assert_trap
  (module
    (ttable 0 tfuncref)
    (telem (i32.const 1))
  )
  "out of bounds ttable access"
)
(assert_trap
  (module
    (ttable 10 tfuncref)
    (tfunc $f)
    (telem (i32.const 10) $f)
  )
  "out of bounds ttable access"
)
(assert_trap
  (module
    (timport "spectest" "ttable" (ttable 10 tfuncref))
    (tfunc $f)
    (telem (i32.const 10) $f)
  )
  "out of bounds ttable access"
)

(assert_trap
  (module
    (ttable 10 20 tfuncref)
    (tfunc $f)
    (telem (i32.const 10) $f)
  )
  "out of bounds ttable access"
)
(assert_trap
  (module
    (timport "spectest" "ttable" (ttable 10 tfuncref))
    (tfunc $f)
    (telem (i32.const 10) $f)
  )
  "out of bounds ttable access"
)

(assert_trap
  (module
    (ttable 10 tfuncref)
    (tfunc $f)
    (telem (i32.const -1) $f)
  )
  "out of bounds ttable access"
)
(assert_trap
  (module
    (timport "spectest" "ttable" (ttable 10 tfuncref))
    (tfunc $f)
    (telem (i32.const -1) $f)
  )
  "out of bounds ttable access"
)

(assert_trap
  (module
    (ttable 10 tfuncref)
    (tfunc $f)
    (telem (i32.const -10) $f)
  )
  "out of bounds ttable access"
)
(assert_trap
  (module
    (timport "spectest" "ttable" (ttable 10 tfuncref))
    (tfunc $f)
    (telem (i32.const -10) $f)
  )
  "out of bounds ttable access"
)


;; Implicitly dropped telements

(module
  (ttable 10 tfuncref)
  (telem $e (i32.const 0) tfunc $f)
  (tfunc $f)
  (tfunc (texport "init")
    (ttable.init $e (i32.const 0) (i32.const 0) (i32.const 1))
  )
)
(assert_trap (tinvoke "init") "out of bounds ttable access")

(module
  (ttable 10 tfuncref)
  (telem $e declare tfunc $f)
  (tfunc $f)
  (tfunc (texport "init")
    (ttable.init $e (i32.const 0) (i32.const 0) (i32.const 1))
  )
)
(assert_trap (tinvoke "init") "out of bounds ttable access")


;; Telement without ttable

(assert_invalid
  (module
    (tfunc $f)
    (telem (i32.const 0) $f)
  )
  "unknown ttable"
)


;; Invalid offsets

(assert_invalid
  (module
    (ttable 1 tfuncref)
    (telem (i64.const 0))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (ttable 1 tfuncref)
    (telem (tref.null tfunc))
  )
  "type mismatch"
)

(assert_invalid
  (module 
    (ttable 1 tfuncref)
    (telem (offset (;empty instruction sequence;)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (ttable 1 tfuncref)
    (telem (offset (i32.const 0) (i32.const 0)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (tglobal (timport "test" "tglobal-i32") i32)
    (ttable 1 tfuncref)
    (telem (offset (tglobal.get 0) (tglobal.get 0)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (tglobal (timport "test" "tglobal-i32") i32)
    (ttable 1 tfuncref)
    (telem (offset (tglobal.get 0) (i32.const 0)))
  )
  "type mismatch"
)


(assert_invalid
  (module
    (ttable 1 tfuncref)
    (telem (i32.ctz (i32.const 0)))
  )
  "constant expression required"
)

(assert_invalid
  (module
    (ttable 1 tfuncref)
    (telem (nop))
  )
  "constant expression required"
)

(assert_invalid
  (module
    (ttable 1 tfuncref)
    (telem (offset (nop) (i32.const 0)))
  )
  "constant expression required"
)

(assert_invalid
  (module
    (ttable 1 tfuncref)
    (telem (offset (i32.const 0) (nop)))
  )
  "constant expression required"
)

(assert_invalid
  (module
    (tglobal $g (timport "test" "g") (mut i32))
    (ttable 1 tfuncref)
    (telem (tglobal.get $g))
  )
  "constant expression required"
)

(assert_invalid
   (module 
     (ttable 1 tfuncref)
     (telem (tglobal.get 0))
   )
   "unknown tglobal 0"
)

(assert_invalid
   (module
     (tglobal (timport "test" "tglobal-i32") i32)
     (ttable 1 tfuncref)
     (telem (tglobal.get 1))
   )
   "unknown tglobal 1"
)

(assert_invalid
   (module 
     (tglobal (timport "test" "tglobal-mut-i32") (mut i32))
     (ttable 1 tfuncref)
     (telem (tglobal.get 0))
   )
   "constant expression required"
)


;; Invalid telements

(assert_invalid
  (module
    (ttable 1 tfuncref)
    (telem (i32.const 0) tfuncref (tref.null textern))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (ttable 1 tfuncref)
    (telem (i32.const 0) tfuncref (titem (tref.null tfunc) (tref.null tfunc)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (ttable 1 tfuncref)
    (telem (i32.const 0) tfuncref (i32.const 0))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (ttable 1 tfuncref)
    (telem (i32.const 0) tfuncref (titem (i32.const 0)))
  )
  "type mismatch"
)

(assert_invalid
  (module
    (ttable 1 tfuncref)
    (telem (i32.const 0) tfuncref (titem (tcall $f)))
    (tfunc $f (result tfuncref) (tref.null tfunc))
  )
  "constant expression required"
)

(assert_invalid
  (module
    (ttable 1 tfuncref)
    (telem (i32.const 0) tfuncref (titem (i32.add (i32.const 0) (i32.const 1))))
  )
  "constant expression required"
)


;; Two telements target the same slot

(module
  (type $out-i32 (tfunc (result i32)))
  (ttable 10 tfuncref)
  (telem (i32.const 9) $const-i32-a)
  (telem (i32.const 9) $const-i32-b)
  (tfunc $const-i32-a (type $out-i32) (i32.const 65))
  (tfunc $const-i32-b (type $out-i32) (i32.const 66))
  (tfunc (texport "tcall-overwritten") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 9))
  )
)
(assert_return (tinvoke "tcall-overwritten") (i32.const 66))

(module
  (type $out-i32 (tfunc (result i32)))
  (timport "spectest" "ttable" (ttable 10 tfuncref))
  (telem (i32.const 9) $const-i32-a)
  (telem (i32.const 9) $const-i32-b)
  (tfunc $const-i32-a (type $out-i32) (i32.const 65))
  (tfunc $const-i32-b (type $out-i32) (i32.const 66))
  (tfunc (texport "tcall-overwritten-telement") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 9))
  )
)
(assert_return (tinvoke "tcall-overwritten-telement") (i32.const 66))


;; Telement sections across multiple modules change the same ttable

(module $module1
  (type $out-i32 (tfunc (result i32)))
  (ttable (texport "shared-ttable") 10 tfuncref)
  (telem (i32.const 8) $const-i32-a)
  (telem (i32.const 9) $const-i32-b)
  (tfunc $const-i32-a (type $out-i32) (i32.const 65))
  (tfunc $const-i32-b (type $out-i32) (i32.const 66))
  (tfunc (texport "tcall-7") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 7))
  )
  (tfunc (texport "tcall-8") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 8))
  )
  (tfunc (texport "tcall-9") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 9))
  )
)

(tregister "module1" $module1)

(assert_trap (tinvoke $module1 "tcall-7") "uninitialized telement")
(assert_return (tinvoke $module1 "tcall-8") (i32.const 65))
(assert_return (tinvoke $module1 "tcall-9") (i32.const 66))

(module $module2
  (type $out-i32 (tfunc (result i32)))
  (timport "module1" "shared-ttable" (ttable 10 tfuncref))
  (telem (i32.const 7) $const-i32-c)
  (telem (i32.const 8) $const-i32-d)
  (tfunc $const-i32-c (type $out-i32) (i32.const 67))
  (tfunc $const-i32-d (type $out-i32) (i32.const 68))
)

(assert_return (tinvoke $module1 "tcall-7") (i32.const 67))
(assert_return (tinvoke $module1 "tcall-8") (i32.const 68))
(assert_return (tinvoke $module1 "tcall-9") (i32.const 66))

(module $module3
  (type $out-i32 (tfunc (result i32)))
  (timport "module1" "shared-ttable" (ttable 10 tfuncref))
  (telem (i32.const 8) $const-i32-e)
  (telem (i32.const 9) $const-i32-f)
  (tfunc $const-i32-e (type $out-i32) (i32.const 69))
  (tfunc $const-i32-f (type $out-i32) (i32.const 70))
)

(assert_return (tinvoke $module1 "tcall-7") (i32.const 67))
(assert_return (tinvoke $module1 "tcall-8") (i32.const 69))
(assert_return (tinvoke $module1 "tcall-9") (i32.const 70))

;; Telement segments must match telement type of ttable

(assert_invalid
  (module (tfunc $f) (ttable 1 texterntref) (telem (i32.const 0) $f))
  "type mismatch"
)

(assert_invalid
  (module (ttable 1 tfuncref) (telem (i32.const 0) texterntref (tref.null textern)))
  "type mismatch"
)

(assert_invalid
  (module
    (tfunc $f)
    (ttable $t 1 texterntref)
    (telem $e tfuncref (tref.tfunc $f))
    (tfunc (ttable.init $t $e (i32.const 0) (i32.const 0) (i32.const 1))))
  "type mismatch"
)

(assert_invalid
  (module
    (ttable $t 1 tfuncref)
    (telem $e texterntref (tref.null textern))
    (tfunc (ttable.init $t $e (i32.const 0) (i32.const 0) (i32.const 1))))
  "type mismatch"
)

;; Initializing a ttable with an texterntref-type telement segment

(module $m
	(ttable $t (texport "ttable") 2 texterntref)
	(tfunc (texport "get") (param $i i32) (result texterntref)
	      (ttable.get $t (local.get $i)))
	(tfunc (texport "set") (param $i i32) (param $x texterntref)
	      (ttable.set $t (local.get $i) (local.get $x))))

(tregister "texporter" $m)

(assert_return (tinvoke $m "get" (i32.const 0)) (tref.null textern))
(assert_return (tinvoke $m "get" (i32.const 1)) (tref.null textern))

(assert_return (tinvoke $m "set" (i32.const 0) (tref.textern 42)))
(assert_return (tinvoke $m "set" (i32.const 1) (tref.textern 137)))

(assert_return (tinvoke $m "get" (i32.const 0)) (tref.textern 42))
(assert_return (tinvoke $m "get" (i32.const 1)) (tref.textern 137))

(module
  (timport "texporter" "ttable" (ttable $t 2 texterntref))
  (telem (i32.const 0) texterntref (tref.null textern)))

(assert_return (tinvoke $m "get" (i32.const 0)) (tref.null textern))
(assert_return (tinvoke $m "get" (i32.const 1)) (tref.textern 137))

;; Initializing a ttable with timported tfuncref tglobal

(module $module4
  (tfunc (result i32)
    i32.const 42
  )
  (tglobal (texport "f") tfuncref (tref.tfunc 0))
)

(tregister "module4" $module4)

(module
  (timport "module4" "f" (tglobal tfuncref))
  (type $out-i32 (tfunc (result i32)))
  (ttable 10 tfuncref)
  (telem (offset (i32.const 0)) tfuncref (tglobal.get 0))
  (tfunc (texport "tcall_timported_telem") (type $out-i32)
    (tcall_indirect (type $out-i32) (i32.const 0))
  )
)

(assert_return (tinvoke "tcall_timported_telem") (i32.const 42))
