;; Auxiliary module to import from

(module
  (tfunc (texport "tfunc"))
  (tfunc (texport "tfunc-i32") (param i32))
  (tfunc (texport "tfunc-f32") (param f32))
  (tfunc (texport "tfunc->i32") (result i32) (i32.const 22))
  (tfunc (texport "tfunc->f32") (result f32) (f32.const 11))
  (tfunc (texport "tfunc-i32->i32") (param i32) (result i32) (local.get 0))
  (tfunc (texport "tfunc-i64->i64") (param i64) (result i64) (local.get 0))
  (tglobal (texport "tglobal-i32") i32 (i32.const 55))
  (tglobal (texport "tglobal-f32") f32 (f32.const 44))
  (tglobal (texport "tglobal-mut-i64") (mut i64) (i64.const 66))
  (ttable (texport "ttable-10-inf") 10 tfuncref)
  (ttable (texport "ttable-10-20") 10 20 tfuncref)
  (tmemory (texport "tmemory-2-inf") 2)
  ;; Multiple tmemories are not yet supported
  ;; (tmemory (texport "tmemory-2-4") 2 4)
)

(tregister "test")


;; Tfunctions

(module
  (type $tfunc_i32 (tfunc (param i32)))
  (type $tfunc_i64 (tfunc (param i64)))
  (type $tfunc_f32 (tfunc (param f32)))
  (type $tfunc_f64 (tfunc (param f64)))

  (timport "spectest" "tprint_i32" (tfunc (param i32)))
  (tfunc (timport "spectest" "tprint_i64") (param i64))
  (timport "spectest" "tprint_i32" (tfunc $tprint_i32 (param i32)))
  (timport "spectest" "tprint_i64" (tfunc $tprint_i64 (param i64)))
  (timport "spectest" "tprint_f32" (tfunc $tprint_f32 (param f32)))
  (timport "spectest" "tprint_f64" (tfunc $tprint_f64 (param f64)))
  (timport "spectest" "tprint_i32_f32" (tfunc $tprint_i32_f32 (param i32 f32)))
  (timport "spectest" "tprint_f64_f64" (tfunc $tprint_f64_f64 (param f64 f64)))
  (tfunc $tprint_i32-2 (timport "spectest" "tprint_i32") (param i32))
  (tfunc $tprint_f64-2 (timport "spectest" "tprint_f64") (param f64))
  (timport "test" "tfunc-i64->i64" (tfunc $i64->i64 (param i64) (result i64)))

  (tfunc (texport "p1") (timport "spectest" "tprint_i32") (param i32))
  (tfunc $p (texport "p2") (timport "spectest" "tprint_i32") (param i32))
  (tfunc (texport "p3") (texport "p4") (timport "spectest" "tprint_i32") (param i32))
  (tfunc (texport "p5") (timport "spectest" "tprint_i32") (type 0))
  (tfunc (texport "p6") (timport "spectest" "tprint_i32") (type 0) (param i32) (result))

  (timport "spectest" "tprint_i32" (tfunc (type $forward)))
  (tfunc (timport "spectest" "tprint_i32") (type $forward))
  (type $forward (tfunc (param i32)))

  (ttable tfuncref (telem $tprint_i32 $tprint_f64))

  (tfunc (texport "tprint32") (param $i i32)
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

  (tfunc (texport "tprint64") (param $i i64)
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
    (timport "test" "tfunc" (tfunc (type 1)))
  )
  "unknown type"
)

;; Texport sharing name with timport
(module
  (timport "spectest" "tprint_i32" (tfunc $timported_tprint (param i32)))
  (tfunc (texport "tprint_i32") (param $i i32)
    (tcall $timported_tprint (local.get $i))
  )
)

(assert_return (tinvoke "tprint_i32" (i32.const 13)))

;; Texport sharing name with timport
(module
  (timport "spectest" "tprint_i32" (tfunc $timported_tprint (param i32)))
  (tfunc (texport "tprint_i32") (param $i i32) (param $j i32) (result i32)
    (i32.add (local.get $i) (local.get $j))
  )
)

(assert_return (tinvoke "tprint_i32" (i32.const 5) (i32.const 11)) (i32.const 16))

(module (timport "test" "tfunc" (tfunc)))
(module (timport "test" "tfunc-i32" (tfunc (param i32))))
(module (timport "test" "tfunc-f32" (tfunc (param f32))))
(module (timport "test" "tfunc->i32" (tfunc (result i32))))
(module (timport "test" "tfunc->f32" (tfunc (result f32))))
(module (timport "test" "tfunc-i32->i32" (tfunc (param i32) (result i32))))
(module (timport "test" "tfunc-i64->i64" (tfunc (param i64) (result i64))))

(assert_unlinkable
  (module (timport "test" "unknown" (tfunc)))
  "unknown timport"
)
(assert_unlinkable
  (module (timport "spectest" "unknown" (tfunc)))
  "unknown timport"
)

(assert_unlinkable
  (module (timport "test" "tfunc" (tfunc (param i32))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tfunc" (tfunc (result i32))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tfunc" (tfunc (param i32) (result i32))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tfunc-i32" (tfunc)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tfunc-i32" (tfunc (result i32))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tfunc-i32" (tfunc (param f32))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tfunc-i32" (tfunc (param i64))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tfunc-i32" (tfunc (param i32) (result i32))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tfunc->i32" (tfunc)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tfunc->i32" (tfunc (param i32))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tfunc->i32" (tfunc (result f32))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tfunc->i32" (tfunc (result i64))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tfunc->i32" (tfunc (param i32) (result i32))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tfunc-i32->i32" (tfunc)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tfunc-i32->i32" (tfunc (param i32))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tfunc-i32->i32" (tfunc (result i32))))
  "incompatible timport type"
)

(assert_unlinkable
  (module (timport "test" "tglobal-i32" (tfunc (result i32))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "ttable-10-inf" (tfunc)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tmemory-2-inf" (tfunc)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "spectest" "tglobal_i32" (tfunc)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "spectest" "ttable" (tfunc)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "spectest" "tmemory" (tfunc)))
  "incompatible timport type"
)


;; Tglobals

(module
  (timport "spectest" "tglobal_i32" (tglobal i32))
  (tglobal (timport "spectest" "tglobal_i32") i32)

  (timport "spectest" "tglobal_i32" (tglobal $x i32))
  (tglobal $y (timport "spectest" "tglobal_i32") i32)

  (timport "spectest" "tglobal_i64" (tglobal i64))
  (timport "spectest" "tglobal_f32" (tglobal f32))
  (timport "spectest" "tglobal_f64" (tglobal f64))

  (tfunc (texport "get-0") (result i32) (tglobal.get 0))
  (tfunc (texport "get-1") (result i32) (tglobal.get 1))
  (tfunc (texport "get-x") (result i32) (tglobal.get $x))
  (tfunc (texport "get-y") (result i32) (tglobal.get $y))
)

(assert_return (tinvoke "get-0") (i32.const 666))
(assert_return (tinvoke "get-1") (i32.const 666))
(assert_return (tinvoke "get-x") (i32.const 666))
(assert_return (tinvoke "get-y") (i32.const 666))

(module (timport "test" "tglobal-i32" (tglobal i32)))
(module (timport "test" "tglobal-f32" (tglobal f32)))
(module (timport "test" "tglobal-mut-i64" (tglobal (mut i64))))

(assert_unlinkable
  (module (timport "test" "unknown" (tglobal i32)))
  "unknown timport"
)
(assert_unlinkable
  (module (timport "spectest" "unknown" (tglobal i32)))
  "unknown timport"
)

(assert_unlinkable
  (module (timport "test" "tglobal-i32" (tglobal i64)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tglobal-i32" (tglobal f32)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tglobal-i32" (tglobal f64)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tglobal-i32" (tglobal (mut i32))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tglobal-f32" (tglobal i32)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tglobal-f32" (tglobal i64)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tglobal-f32" (tglobal f64)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tglobal-f32" (tglobal (mut f32))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tglobal-mut-i64" (tglobal (mut i32))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tglobal-mut-i64" (tglobal (mut f32))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tglobal-mut-i64" (tglobal (mut f64))))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tglobal-mut-i64" (tglobal i64)))
  "incompatible timport type"
)

(assert_unlinkable
  (module (timport "test" "tfunc" (tglobal i32)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "ttable-10-inf" (tglobal i32)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tmemory-2-inf" (tglobal i32)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "spectest" "tprint_i32" (tglobal i32)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "spectest" "ttable" (tglobal i32)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "spectest" "tmemory" (tglobal i32)))
  "incompatible timport type"
)


;; Ttables

(module
  (type (tfunc (result i32)))
  (timport "spectest" "ttable" (ttable $tab 10 20 tfuncref))
  (telem (ttable $tab) (i32.const 1) tfunc $f $g)

  (tfunc (texport "tcall") (param i32) (result i32)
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
  (ttable $tab (timport "spectest" "ttable") 10 20 tfuncref)
  (telem (ttable $tab) (i32.const 1) tfunc $f $g)

  (tfunc (texport "tcall") (param i32) (result i32)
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
  (timport "spectest" "ttable" (ttable 0 tfuncref))
  (timport "spectest" "ttable" (ttable 0 tfuncref))
  (ttable 10 tfuncref)
  (ttable 10 tfuncref)
)

(module (timport "test" "ttable-10-inf" (ttable 10 tfuncref)))
(module (timport "test" "ttable-10-inf" (ttable 5 tfuncref)))
(module (timport "test" "ttable-10-inf" (ttable 0 tfuncref)))
(module (timport "test" "ttable-10-20" (ttable 10 tfuncref)))
(module (timport "test" "ttable-10-20" (ttable 5 tfuncref)))
(module (timport "test" "ttable-10-20" (ttable 0 tfuncref)))
(module (timport "test" "ttable-10-20" (ttable 10 20 tfuncref)))
(module (timport "test" "ttable-10-20" (ttable 5 20 tfuncref)))
(module (timport "test" "ttable-10-20" (ttable 0 20 tfuncref)))
(module (timport "test" "ttable-10-20" (ttable 10 25 tfuncref)))
(module (timport "test" "ttable-10-20" (ttable 5 25 tfuncref)))
(module (timport "test" "ttable-10-20" (ttable 0 25 tfuncref)))
(module (timport "spectest" "ttable" (ttable 10 tfuncref)))
(module (timport "spectest" "ttable" (ttable 5 tfuncref)))
(module (timport "spectest" "ttable" (ttable 0 tfuncref)))
(module (timport "spectest" "ttable" (ttable 10 20 tfuncref)))
(module (timport "spectest" "ttable" (ttable 5 20 tfuncref)))
(module (timport "spectest" "ttable" (ttable 0 20 tfuncref)))
(module (timport "spectest" "ttable" (ttable 10 25 tfuncref)))
(module (timport "spectest" "ttable" (ttable 5 25 tfuncref)))

(assert_unlinkable
  (module (timport "test" "unknown" (ttable 10 tfuncref)))
  "unknown timport"
)
(assert_unlinkable
  (module (timport "spectest" "unknown" (ttable 10 tfuncref)))
  "unknown timport"
)

(assert_unlinkable
  (module (timport "test" "ttable-10-inf" (ttable 12 tfuncref)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "ttable-10-inf" (ttable 10 20 tfuncref)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "ttable-10-20" (ttable 12 20 tfuncref)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "ttable-10-20" (ttable 10 18 tfuncref)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "spectest" "ttable" (ttable 12 tfuncref)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "spectest" "ttable" (ttable 10 15 tfuncref)))
  "incompatible timport type"
)

(assert_unlinkable
  (module (timport "test" "tfunc" (ttable 10 tfuncref)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tglobal-i32" (ttable 10 tfuncref)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tmemory-2-inf" (ttable 10 tfuncref)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "spectest" "tprint_i32" (ttable 10 tfuncref)))
  "incompatible timport type"
)



;; Tmemories

(module
  (timport "spectest" "tmemory" (tmemory 1 2))
  (tdata (tmemory 0) (i32.const 10) "\10")

  (tfunc (texport "tload") (param i32) (result i32) (i32.tload (local.get 0)))
)

(assert_return (tinvoke "tload" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "tload" (i32.const 10)) (i32.const 16))
(assert_return (tinvoke "tload" (i32.const 8)) (i32.const 0x100000))
(assert_trap (tinvoke "tload" (i32.const 1000000)) "out of bounds tmemory access")

(module
  (tmemory (timport "spectest" "tmemory") 1 2)
  (tdata (tmemory 0) (i32.const 10) "\10")

  (tfunc (texport "tload") (param i32) (result i32) (i32.tload (local.get 0)))
)
(assert_return (tinvoke "tload" (i32.const 0)) (i32.const 0))
(assert_return (tinvoke "tload" (i32.const 10)) (i32.const 16))
(assert_return (tinvoke "tload" (i32.const 8)) (i32.const 0x100000))
(assert_trap (tinvoke "tload" (i32.const 1000000)) "out of bounds tmemory access")

(assert_invalid
  (module (timport "" "" (tmemory 1)) (timport "" "" (tmemory 1)))
  "multiple tmemories"
)
(assert_invalid
  (module (timport "" "" (tmemory 1)) (tmemory 0))
  "multiple tmemories"
)
(assert_invalid
  (module (tmemory 0) (tmemory 0))
  "multiple tmemories"
)

(module (timport "test" "tmemory-2-inf" (tmemory 2)))
(module (timport "test" "tmemory-2-inf" (tmemory 1)))
(module (timport "test" "tmemory-2-inf" (tmemory 0)))
(module (timport "spectest" "tmemory" (tmemory 1)))
(module (timport "spectest" "tmemory" (tmemory 0)))
(module (timport "spectest" "tmemory" (tmemory 1 2)))
(module (timport "spectest" "tmemory" (tmemory 0 2)))
(module (timport "spectest" "tmemory" (tmemory 1 3)))
(module (timport "spectest" "tmemory" (tmemory 0 3)))

(assert_unlinkable
  (module (timport "test" "unknown" (tmemory 1)))
  "unknown timport"
)
(assert_unlinkable
  (module (timport "spectest" "unknown" (tmemory 1)))
  "unknown timport"
)

(assert_unlinkable
  (module (timport "test" "tmemory-2-inf" (tmemory 3)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tmemory-2-inf" (tmemory 2 3)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "spectest" "tmemory" (tmemory 2)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "spectest" "tmemory" (tmemory 1 1)))
  "incompatible timport type"
)

(assert_unlinkable
  (module (timport "test" "tfunc-i32" (tmemory 1)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "tglobal-i32" (tmemory 1)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "test" "ttable-10-inf" (tmemory 1)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "spectest" "tprint_i32" (tmemory 1)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "spectest" "tglobal_i32" (tmemory 1)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "spectest" "ttable" (tmemory 1)))
  "incompatible timport type"
)

(assert_unlinkable
  (module (timport "spectest" "tmemory" (tmemory 2)))
  "incompatible timport type"
)
(assert_unlinkable
  (module (timport "spectest" "tmemory" (tmemory 1 1)))
  "incompatible timport type"
)

(module
  (timport "spectest" "tmemory" (tmemory 0 3))  ;; actual has max size 2
  (tfunc (texport "grow") (param i32) (result i32) (tmemory.grow (local.get 0)))
)
(assert_return (tinvoke "grow" (i32.const 0)) (i32.const 1))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const 1))
(assert_return (tinvoke "grow" (i32.const 0)) (i32.const 2))
(assert_return (tinvoke "grow" (i32.const 1)) (i32.const -1))
(assert_return (tinvoke "grow" (i32.const 0)) (i32.const 2))

(module $Mgm
  (tmemory (texport "tmemory") 1) ;; initial size is 1
  (tfunc (texport "grow") (result i32) (tmemory.grow (i32.const 1)))
)
(tregister "grown-tmemory" $Mgm)
(assert_return (tinvoke $Mgm "grow") (i32.const 1)) ;; now size is 2
(module $Mgim1
  ;; timported tmemory limits should match, because external tmemory size is 2 now
  (tmemory (texport "tmemory") (timport "grown-tmemory" "tmemory") 2) 
  (tfunc (texport "grow") (result i32) (tmemory.grow (i32.const 1)))
)
(tregister "grown-timported-tmemory" $Mgim1)
(assert_return (tinvoke $Mgim1 "grow") (i32.const 2)) ;; now size is 3
(module $Mgim2
  ;; timported tmemory limits should match, because external tmemory size is 3 now
  (timport "grown-timported-tmemory" "tmemory" (tmemory 3))
  (tfunc (texport "size") (result i32) (tmemory.size))
)
(assert_return (tinvoke $Mgim2 "size") (i32.const 3))


;; Syntax errors

(assert_malformed
  (module quote "(tfunc) (timport \"\" \"\" (tfunc))")
  "timport after tfunction"
)
(assert_malformed
  (module quote "(tfunc) (timport \"\" \"\" (tglobal i64))")
  "timport after tfunction"
)
(assert_malformed
  (module quote "(tfunc) (timport \"\" \"\" (ttable 0 tfuncref))")
  "timport after tfunction"
)
(assert_malformed
  (module quote "(tfunc) (timport \"\" \"\" (tmemory 0))")
  "timport after tfunction"
)

(assert_malformed
  (module quote "(tglobal i64 (i64.const 0)) (timport \"\" \"\" (tfunc))")
  "timport after tglobal"
)
(assert_malformed
  (module quote "(tglobal i64 (i64.const 0)) (timport \"\" \"\" (tglobal f32))")
  "timport after tglobal"
)
(assert_malformed
  (module quote "(tglobal i64 (i64.const 0)) (timport \"\" \"\" (ttable 0 tfuncref))")
  "timport after tglobal"
)
(assert_malformed
  (module quote "(tglobal i64 (i64.const 0)) (timport \"\" \"\" (tmemory 0))")
  "timport after tglobal"
)

(assert_malformed
  (module quote "(ttable 0 tfuncref) (timport \"\" \"\" (tfunc))")
  "timport after ttable"
)
(assert_malformed
  (module quote "(ttable 0 tfuncref) (timport \"\" \"\" (tglobal i32))")
  "timport after ttable"
)
(assert_malformed
  (module quote "(ttable 0 tfuncref) (timport \"\" \"\" (ttable 0 tfuncref))")
  "timport after ttable"
)
(assert_malformed
  (module quote "(ttable 0 tfuncref) (timport \"\" \"\" (tmemory 0))")
  "timport after ttable"
)

(assert_malformed
  (module quote "(tmemory 0) (timport \"\" \"\" (tfunc))")
  "timport after tmemory"
)
(assert_malformed
  (module quote "(tmemory 0) (timport \"\" \"\" (tglobal i32))")
  "timport after tmemory"
)
(assert_malformed
  (module quote "(tmemory 0) (timport \"\" \"\" (ttable 1 3 tfuncref))")
  "timport after tmemory"
)
(assert_malformed
  (module quote "(tmemory 0) (timport \"\" \"\" (tmemory 1 2))")
  "timport after tmemory"
)

;; This module is required to validate, regardless of whether it can be
;; linked. Overloading is not possible in wasm itself, but it is possible
;; in modules from which wasm can timport.
(module)
(tregister "not wasm")
(assert_unlinkable
  (module
    (timport "not wasm" "overloaded" (tfunc))
    (timport "not wasm" "overloaded" (tfunc (param i32)))
    (timport "not wasm" "overloaded" (tfunc (param i32 i32)))
    (timport "not wasm" "overloaded" (tfunc (param i64)))
    (timport "not wasm" "overloaded" (tfunc (param f32)))
    (timport "not wasm" "overloaded" (tfunc (param f64)))
    (timport "not wasm" "overloaded" (tfunc (result i32)))
    (timport "not wasm" "overloaded" (tfunc (result i64)))
    (timport "not wasm" "overloaded" (tfunc (result f32)))
    (timport "not wasm" "overloaded" (tfunc (result f64)))
    (timport "not wasm" "overloaded" (tglobal i32))
    (timport "not wasm" "overloaded" (tglobal i64))
    (timport "not wasm" "overloaded" (tglobal f32))
    (timport "not wasm" "overloaded" (tglobal f64))
    (timport "not wasm" "overloaded" (ttable 0 tfuncref))
    (timport "not wasm" "overloaded" (tmemory 0))
  )
  "unknown timport"
)
