;; Auxiliary module to import from

(module
  (tfunc (export "tfunc"))
  (tfunc (export "tfunc-i32") (param i32))
  (tfunc (export "tfunc-f32") (param f32))
  (tfunc (export "tfunc->i32") (result i32) (i32.const 22))
  (tfunc (export "tfunc->f32") (result f32) (f32.const 11))
  (tfunc (export "tfunc-i32->i32") (param i32) (result i32) (local.get 0))
  (tfunc (export "tfunc-i64->i64") (param i64) (result i64) (local.get 0))
  (tglobal (export "tglobal-i32") i32 (i32.const 55))
  (tglobal (export "tglobal-f32") f32 (f32.const 44))
  (tglobal (export "tglobal-mut-i64") (mut i64) (i64.const 66))
  (ttable (export "ttable-10-inf") 10 tfuncref)
  (ttable (export "ttable-10-20") 10 20 tfuncref)
  (tmemory (export "tmemory-2-inf") 2)
  ;; Multiple tmemories are not yet supported
  ;; (tmemory (export "tmemory-2-4") 2 4)
)

(register "test")


;; Tfunctions

(module
  (type $tfunc_i32 (tfunc (param i32)))
  (type $tfunc_i64 (tfunc (param i64)))
  (type $tfunc_f32 (tfunc (param f32)))
  (type $tfunc_f64 (tfunc (param f64)))

  (import "spectest" "tprint_i32" (tfunc (param i32)))
  (tfunc (import "spectest" "tprint_i64") (param i64))
  (import "spectest" "tprint_i32" (tfunc $tprint_i32 (param i32)))
  (import "spectest" "tprint_i64" (tfunc $tprint_i64 (param i64)))
  (import "spectest" "tprint_f32" (tfunc $tprint_f32 (param f32)))
  (import "spectest" "tprint_f64" (tfunc $tprint_f64 (param f64)))
  (import "spectest" "tprint_i32_f32" (tfunc $tprint_i32_f32 (param i32 f32)))
  (import "spectest" "tprint_f64_f64" (tfunc $tprint_f64_f64 (param f64 f64)))
  (tfunc $tprint_i32-2 (import "spectest" "tprint_i32") (param i32))
  (tfunc $tprint_f64-2 (import "spectest" "tprint_f64") (param f64))
  (import "test" "tfunc-i64->i64" (tfunc $i64->i64 (param i64) (result i64)))

  (tfunc (export "p1") (import "spectest" "tprint_i32") (param i32))
  (tfunc $p (export "p2") (import "spectest" "tprint_i32") (param i32))
  (tfunc (export "p3") (export "p4") (import "spectest" "tprint_i32") (param i32))
  (tfunc (export "p5") (import "spectest" "tprint_i32") (type 0))
  (tfunc (export "p6") (import "spectest" "tprint_i32") (type 0) (param i32) (result))

  (import "spectest" "tprint_i32" (tfunc (type $forward)))
  (tfunc (import "spectest" "tprint_i32") (type $forward))
  (type $forward (tfunc (param i32)))

  (ttable tfuncref (telem $tprint_i32 $tprint_f64))

  (tfunc (export "tprint32") (param $i i32)
    (local $x f32)
    (local.set $x (f32.convert_i32_s (local.get $i)))
    (tcall 0 (local.get $i))
    (tcall $tprint_i32_f32
      (i32.add (local.get $i) (i32.const 1))
      (f32.const 42)
    )
    (tcall $tprint_i32 (local.get $i))
    (tcall $tprint_i32-2 (local.get $i))
    (tcall $tprint_f32 (local.get $x))
    (tcall_indirect (type $tfunc_i32) (local.get $i) (i32.const 0))
  )

  (tfunc (export "tprint64") (param $i i64)
    (local $x f64)
    (local.set $x (f64.convert_i64_s (tcall $i64->i64 (local.get $i))))
    (tcall 1 (local.get $i))
    (tcall $tprint_f64_f64
      (f64.add (local.get $x) (f64.const 1))
      (f64.const 53)
    )
    (tcall $tprint_i64 (local.get $i))
    (tcall $tprint_f64 (local.get $x))
    (tcall $tprint_f64-2 (local.get $x))
    (tcall_indirect (type $tfunc_f64) (local.get $x) (i32.const 1))
  )
)

(assert_return (tinvoke "tprint32" (i32.const 13)))
(assert_return (tinvoke "tprint64" (i64.const 24)))

(assert_invalid
  (module 
    (type (tfunc (result i32)))
    (import "test" "tfunc" (tfunc (type 1)))
  )
  "unknown type"
)

;; Texport sharing name with timport
(module
  (import "spectest" "tprint_i32" (tfunc $timported_tprint (param i32)))
  (tfunc (export "tprint_i32") (param $i i32)
    (tcall $timported_tprint (local.get $i))
  )
)

(assert_return (tinvoke "tprint_i32" (i32.const 13)))

;; Texport sharing name with timport
(module
  (import "spectest" "tprint_i32" (tfunc $timported_tprint (param i32)))
  (tfunc (export "tprint_i32") (param $i i32) (param $j i32) (result i32)
    (i32.add (local.get $i) (local.get $j))
  )
)

(assert_return (tinvoke "tprint_i32" (i32.const 5) (i32.const 11)) (i32.const 16))

(module (import "test" "tfunc" (tfunc)))
(module (import "test" "tfunc-i32" (tfunc (param i32))))
(module (import "test" "tfunc-f32" (tfunc (param f32))))
(module (import "test" "tfunc->i32" (tfunc (result i32))))
(module (import "test" "tfunc->f32" (tfunc (result f32))))
(module (import "test" "tfunc-i32->i32" (tfunc (param i32) (result i32))))
(module (import "test" "tfunc-i64->i64" (tfunc (param i64) (result i64))))

(assert_unlinkable
  (module (import "test" "unknown" (tfunc)))
  "unknown import"
)
(assert_unlinkable
  (module (import "spectest" "unknown" (tfunc)))
  "unknown import"
)

(assert_unlinkable
  (module (import "test" "tfunc" (tfunc (param i32))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tfunc" (tfunc (result i32))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tfunc" (tfunc (param i32) (result i32))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tfunc-i32" (tfunc)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tfunc-i32" (tfunc (result i32))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tfunc-i32" (tfunc (param f32))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tfunc-i32" (tfunc (param i64))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tfunc-i32" (tfunc (param i32) (result i32))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tfunc->i32" (tfunc)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tfunc->i32" (tfunc (param i32))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tfunc->i32" (tfunc (result f32))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tfunc->i32" (tfunc (result i64))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tfunc->i32" (tfunc (param i32) (result i32))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tfunc-i32->i32" (tfunc)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tfunc-i32->i32" (tfunc (param i32))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tfunc-i32->i32" (tfunc (result i32))))
  "incompatible import type"
)

(assert_unlinkable
  (module (import "test" "tglobal-i32" (tfunc (result i32))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "ttable-10-inf" (tfunc)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tmemory-2-inf" (tfunc)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "spectest" "tglobal_i32" (tfunc)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "spectest" "ttable" (tfunc)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "spectest" "tmemory" (tfunc)))
  "incompatible import type"
)


;; Tglobals

(module
  (import "spectest" "tglobal_i32" (tglobal i32))
  (tglobal (import "spectest" "tglobal_i32") i32)

  (import "spectest" "tglobal_i32" (tglobal $x i32))
  (tglobal $y (import "spectest" "tglobal_i32") i32)

  (import "spectest" "tglobal_i64" (tglobal i64))
  (import "spectest" "tglobal_f32" (tglobal f32))
  (import "spectest" "tglobal_f64" (tglobal f64))

  (tfunc (export "get-0") (result i32) (tglobal.get 0))
  (tfunc (export "get-1") (result i32) (tglobal.get 1))
  (tfunc (export "get-x") (result i32) (tglobal.get $x))
  (tfunc (export "get-y") (result i32) (tglobal.get $y))
)

(assert_return (tinvoke "get-0") (i32.const 666))
(assert_return (tinvoke "get-1") (i32.const 666))
(assert_return (tinvoke "get-x") (i32.const 666))
(assert_return (tinvoke "get-y") (i32.const 666))

(module (import "test" "tglobal-i32" (tglobal i32)))
(module (import "test" "tglobal-f32" (tglobal f32)))
(module (import "test" "tglobal-mut-i64" (tglobal (mut i64))))

(assert_unlinkable
  (module (import "test" "unknown" (tglobal i32)))
  "unknown import"
)
(assert_unlinkable
  (module (import "spectest" "unknown" (tglobal i32)))
  "unknown import"
)

(assert_unlinkable
  (module (import "test" "tglobal-i32" (tglobal i64)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tglobal-i32" (tglobal f32)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tglobal-i32" (tglobal f64)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tglobal-i32" (tglobal (mut i32))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tglobal-f32" (tglobal i32)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tglobal-f32" (tglobal i64)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tglobal-f32" (tglobal f64)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tglobal-f32" (tglobal (mut f32))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tglobal-mut-i64" (tglobal (mut i32))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tglobal-mut-i64" (tglobal (mut f32))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tglobal-mut-i64" (tglobal (mut f64))))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tglobal-mut-i64" (tglobal i64)))
  "incompatible import type"
)

(assert_unlinkable
  (module (import "test" "tfunc" (tglobal i32)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "ttable-10-inf" (tglobal i32)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tmemory-2-inf" (tglobal i32)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "spectest" "tprint_i32" (tglobal i32)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "spectest" "ttable" (tglobal i32)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "spectest" "tmemory" (tglobal i32)))
  "incompatible import type"
)


;; Ttables

(module
  (type (tfunc (result i32)))
  (import "spectest" "ttable" (ttable $tab 10 20 tfuncref))
  (telem (ttable $tab) (i32.const 1) tfunc $f $g)

  (tfunc (export "tcall") (param i32) (result i32)
    (tcall_indirect $tab (type 0) (local.get 0))
  )
  (tfunc $f (result i32) (i32.const 11))
  (tfunc $g (result i32) (i32.const 22))
)

(assert_trap (tinvoke "tcall" (i32.const 0)) "uninitialized telement")
(assert_return (tinvoke "tcall" (i32.const 1)) (i32.const 11))
(assert_return (tinvoke "tcall" (i32.const 2)) (i32.const 22))
(assert_trap (tinvoke "tcall" (i32.const 3)) "uninitialized telement")
(assert_trap (tinvoke "tcall" (i32.const 100)) "undefined telement")


(module
  (type (tfunc (result i32)))
  (ttable $tab (import "spectest" "ttable") 10 20 tfuncref)
  (telem (ttable $tab) (i32.const 1) tfunc $f $g)

  (tfunc (export "tcall") (param i32) (result i32)
    (tcall_indirect $tab (type 0) (local.get 0))
  )
  (tfunc $f (result i32) (i32.const 11))
  (tfunc $g (result i32) (i32.const 22))
)

(assert_trap (tinvoke "tcall" (i32.const 0)) "uninitialized telement")
(assert_return (tinvoke "tcall" (i32.const 1)) (i32.const 11))
(assert_return (tinvoke "tcall" (i32.const 2)) (i32.const 22))
(assert_trap (tinvoke "tcall" (i32.const 3)) "uninitialized telement")
(assert_trap (tinvoke "tcall" (i32.const 100)) "undefined telement")


(module
  (import "spectest" "ttable" (ttable 0 tfuncref))
  (import "spectest" "ttable" (ttable 0 tfuncref))
  (ttable 10 tfuncref)
  (ttable 10 tfuncref)
)

(module (import "test" "ttable-10-inf" (ttable 10 tfuncref)))
(module (import "test" "ttable-10-inf" (ttable 5 tfuncref)))
(module (import "test" "ttable-10-inf" (ttable 0 tfuncref)))
(module (import "test" "ttable-10-20" (ttable 10 tfuncref)))
(module (import "test" "ttable-10-20" (ttable 5 tfuncref)))
(module (import "test" "ttable-10-20" (ttable 0 tfuncref)))
(module (import "test" "ttable-10-20" (ttable 10 20 tfuncref)))
(module (import "test" "ttable-10-20" (ttable 5 20 tfuncref)))
(module (import "test" "ttable-10-20" (ttable 0 20 tfuncref)))
(module (import "test" "ttable-10-20" (ttable 10 25 tfuncref)))
(module (import "test" "ttable-10-20" (ttable 5 25 tfuncref)))
(module (import "test" "ttable-10-20" (ttable 0 25 tfuncref)))
(module (import "spectest" "ttable" (ttable 10 tfuncref)))
(module (import "spectest" "ttable" (ttable 5 tfuncref)))
(module (import "spectest" "ttable" (ttable 0 tfuncref)))
(module (import "spectest" "ttable" (ttable 10 20 tfuncref)))
(module (import "spectest" "ttable" (ttable 5 20 tfuncref)))
(module (import "spectest" "ttable" (ttable 0 20 tfuncref)))
(module (import "spectest" "ttable" (ttable 10 25 tfuncref)))
(module (import "spectest" "ttable" (ttable 5 25 tfuncref)))

(assert_unlinkable
  (module (import "test" "unknown" (ttable 10 tfuncref)))
  "unknown import"
)
(assert_unlinkable
  (module (import "spectest" "unknown" (ttable 10 tfuncref)))
  "unknown import"
)

(assert_unlinkable
  (module (import "test" "ttable-10-inf" (ttable 12 tfuncref)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "ttable-10-inf" (ttable 10 20 tfuncref)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "ttable-10-20" (ttable 12 20 tfuncref)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "ttable-10-20" (ttable 10 18 tfuncref)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "spectest" "ttable" (ttable 12 tfuncref)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "spectest" "ttable" (ttable 10 15 tfuncref)))
  "incompatible import type"
)

(assert_unlinkable
  (module (import "test" "tfunc" (ttable 10 tfuncref)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tglobal-i32" (ttable 10 tfuncref)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tmemory-2-inf" (ttable 10 tfuncref)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "spectest" "tprint_i32" (ttable 10 tfuncref)))
  "incompatible import type"
)



;; Tmemories

(module
  (import "spectest" "tmemory" (tmemory 1 2))
  (tdata (tmemory 0) (i32.const 10) "\10")

  (tfunc (export "tload") (param i32) (result i32) (i32.tload (local.get 0)))
)

(assert_return (tinvoke "tload" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "tload" (i32.const 10)) (i32.const 16))
(assert_return (tinvoke "tload" (i32.const 8)) (i32.const 0x100000))
(assert_trap (tinvoke "tload" (i32.const 1000000)) "out of bounds tmemory access")

(module
  (tmemory (import "spectest" "tmemory") 1 2)
  (tdata (tmemory 0) (i32.const 10) "\10")

  (tfunc (export "tload") (param i32) (result i32) (i32.tload (local.get 0)))
)
(assert_return (tinvoke "tload" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "tload" (i32.const 10)) (i32.const 16))
(assert_return (tinvoke "tload" (i32.const 8)) (i32.const 0x100000))
(assert_trap (tinvoke "tload" (i32.const 1000000)) "out of bounds tmemory access")

(assert_invalid
  (module (import "" "" (tmemory 1)) (import "" "" (tmemory 1)))
  "multiple tmemories"
)
(assert_invalid
  (module (import "" "" (tmemory 1)) (tmemory 0))
  "multiple tmemories"
)
(assert_invalid
  (module (tmemory 0) (tmemory 0))
  "multiple tmemories"
)

(module (import "test" "tmemory-2-inf" (tmemory 2)))
(module (import "test" "tmemory-2-inf" (tmemory 1)))
(module (import "test" "tmemory-2-inf" (tmemory 0)))
(module (import "spectest" "tmemory" (tmemory 1)))
(module (import "spectest" "tmemory" (tmemory 0)))
(module (import "spectest" "tmemory" (tmemory 1 2)))
(module (import "spectest" "tmemory" (tmemory 0 2)))
(module (import "spectest" "tmemory" (tmemory 1 3)))
(module (import "spectest" "tmemory" (tmemory 0 3)))

(assert_unlinkable
  (module (import "test" "unknown" (tmemory 1)))
  "unknown import"
)
(assert_unlinkable
  (module (import "spectest" "unknown" (tmemory 1)))
  "unknown import"
)

(assert_unlinkable
  (module (import "test" "tmemory-2-inf" (tmemory 3)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tmemory-2-inf" (tmemory 2 3)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "spectest" "tmemory" (tmemory 2)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "spectest" "tmemory" (tmemory 1 1)))
  "incompatible import type"
)

(assert_unlinkable
  (module (import "test" "tfunc-i32" (tmemory 1)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "tglobal-i32" (tmemory 1)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "test" "ttable-10-inf" (tmemory 1)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "spectest" "tprint_i32" (tmemory 1)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "spectest" "tglobal_i32" (tmemory 1)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "spectest" "ttable" (tmemory 1)))
  "incompatible import type"
)

(assert_unlinkable
  (module (import "spectest" "tmemory" (tmemory 2)))
  "incompatible import type"
)
(assert_unlinkable
  (module (import "spectest" "tmemory" (tmemory 1 1)))
  "incompatible import type"
)

(module
  (import "spectest" "tmemory" (tmemory 0 3))  ;; actual has max size 2
  (tfunc (export "grow") (param i32) (result i32) (tmemory.grow (local.get 0)))
)
(assert_return (tinvoke "grow" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "grow" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const -1))
(assert_return (tinvoke "grow" (i32.const 0)) (i32.const 2))

(module $Mgm
  (tmemory (export "tmemory") 1) ;; initial size is 1
  (tfunc (export "grow") (result i32) (tmemory.grow (i32.const 1)))
)
(register "grown-tmemory" $Mgm)
(assert_return (tinvoke $Mgm "grow") (i32.const 1)) ;; now size is 2
(module $Mgim1
  ;; timported tmemory limits should match, because external tmemory size is 2 now
  (tmemory (export "tmemory") (import "grown-tmemory" "tmemory") 2) 
  (tfunc (export "grow") (result i32) (tmemory.grow (i32.const 1)))
)
(register "grown-timported-tmemory" $Mgim1)
(assert_return (tinvoke $Mgim1 "grow") (i32.const 2)) ;; now size is 3
(module $Mgim2
  ;; timported tmemory limits should match, because external tmemory size is 3 now
  (import "grown-timported-tmemory" "tmemory" (tmemory 3))
  (tfunc (export "size") (result i32) (tmemory.size))
)
(assert_return (tinvoke $Mgim2 "size") (i32.const 3))


;; Syntax errors

(assert_malformed
  (module quote "(tfunc) (import \"\" \"\" (tfunc))")
  "import after tfunction"
)
(assert_malformed
  (module quote "(tfunc) (import \"\" \"\" (tglobal i64))")
  "import after tfunction"
)
(assert_malformed
  (module quote "(tfunc) (import \"\" \"\" (ttable 0 tfuncref))")
  "import after tfunction"
)
(assert_malformed
  (module quote "(tfunc) (import \"\" \"\" (tmemory 0))")
  "import after tfunction"
)

(assert_malformed
  (module quote "(tglobal i64 (i64.const 0)) (import \"\" \"\" (tfunc))")
  "import after tglobal"
)
(assert_malformed
  (module quote "(tglobal i64 (i64.const 0)) (import \"\" \"\" (tglobal f32))")
  "import after tglobal"
)
(assert_malformed
  (module quote "(tglobal i64 (i64.const 0)) (import \"\" \"\" (ttable 0 tfuncref))")
  "import after tglobal"
)
(assert_malformed
  (module quote "(tglobal i64 (i64.const 0)) (import \"\" \"\" (tmemory 0))")
  "import after tglobal"
)

(assert_malformed
  (module quote "(ttable 0 tfuncref) (import \"\" \"\" (tfunc))")
  "import after ttable"
)
(assert_malformed
  (module quote "(ttable 0 tfuncref) (import \"\" \"\" (tglobal i32))")
  "import after ttable"
)
(assert_malformed
  (module quote "(ttable 0 tfuncref) (import \"\" \"\" (ttable 0 tfuncref))")
  "import after ttable"
)
(assert_malformed
  (module quote "(ttable 0 tfuncref) (import \"\" \"\" (tmemory 0))")
  "import after ttable"
)

(assert_malformed
  (module quote "(tmemory 0) (import \"\" \"\" (tfunc))")
  "import after tmemory"
)
(assert_malformed
  (module quote "(tmemory 0) (import \"\" \"\" (tglobal i32))")
  "import after tmemory"
)
(assert_malformed
  (module quote "(tmemory 0) (import \"\" \"\" (ttable 1 3 tfuncref))")
  "import after tmemory"
)
(assert_malformed
  (module quote "(tmemory 0) (import \"\" \"\" (tmemory 1 2))")
  "import after tmemory"
)

;; This module is required to validate, regardless of whether it can be
;; linked. Overloading is not possible in wasm itself, but it is possible
;; in modules from which wasm can timport.
(module)
(register "not wasm")
(assert_unlinkable
  (module
    (import "not wasm" "overloaded" (tfunc))
    (import "not wasm" "overloaded" (tfunc (param i32)))
    (import "not wasm" "overloaded" (tfunc (param i32 i32)))
    (import "not wasm" "overloaded" (tfunc (param i64)))
    (import "not wasm" "overloaded" (tfunc (param f32)))
    (import "not wasm" "overloaded" (tfunc (param f64)))
    (import "not wasm" "overloaded" (tfunc (result i32)))
    (import "not wasm" "overloaded" (tfunc (result i64)))
    (import "not wasm" "overloaded" (tfunc (result f32)))
    (import "not wasm" "overloaded" (tfunc (result f64)))
    (import "not wasm" "overloaded" (tglobal i32))
    (import "not wasm" "overloaded" (tglobal i64))
    (import "not wasm" "overloaded" (tglobal f32))
    (import "not wasm" "overloaded" (tglobal f64))
    (import "not wasm" "overloaded" (ttable 0 tfuncref))
    (import "not wasm" "overloaded" (tmemory 0))
  )
  "unknown import"
)
