;; Tfunctions

(module (tfunc) (export "a" (tfunc 0)))
(module (tfunc) (export "a" (tfunc 0)) (export "b" (tfunc 0)))
(module (tfunc) (tfunc) (export "a" (tfunc 0)) (export "b" (tfunc 1)))

(module (tfunc (export "a")))
(module (tfunc (export "a") (export "b") (export "c")))
(module (tfunc (export "a") (export "b") (param i32)))
(module (tfunc) (export "a" (tfunc 0)))
(module (tfunc $a (export "a")))
(module (tfunc $a) (export "a" (tfunc $a)))
(module (export "a" (tfunc 0)) (tfunc))
(module (export "a" (tfunc $a)) (tfunc $a))

(module $Tfunc
  (export "e" (tfunc $f))
  (tfunc $f (param $n i32) (result i32)
    (return (i32.add (local.get $n) (i32.const 1)))
  )
)
(assert_return (tinvoke "e" (i32.const 42)) (i32.const 43))
(assert_return (tinvoke $Tfunc "e" (i32.const 42)) (i32.const 43))
(module)
(module $Other1)
(assert_return (tinvoke $Tfunc "e" (i32.const 42)) (i32.const 43))

(module
  (type (;0;) (tfunc (result i32)))
  (tfunc (;0;) (type 0) (result i32) i32.const 42)
  (export "a" (tfunc 0))
  (export "b" (tfunc 0))
  (export "c" (tfunc 0)))
(assert_return (tinvoke "a") (i32.const 42))
(assert_return (tinvoke "b") (i32.const 42))
(assert_return (tinvoke "c") (i32.const 42))

(assert_invalid
  (module (export "a" (tfunc 0)))
  "unknown function"
)
(assert_invalid
  (module (tfunc) (export "a" (tfunc 1)))
  "unknown function"
)
(assert_invalid
  (module (import "spectest" "tprint_i32" (tfunc (param i32))) (export "a" (tfunc 1)))
  "unknown function"
)
(assert_invalid
  (module (tfunc) (export "a" (tfunc 0)) (export "a" (tfunc 0)))
  "duplicate export name"
)
(assert_invalid
  (module (tfunc) (tfunc) (export "a" (tfunc 0)) (export "a" (tfunc 1)))
  "duplicate export name"
)
(assert_invalid
  (module (tfunc) (tglobal i32 (i32.const 0)) (export "a" (tfunc 0)) (export "a" (tglobal 0)))
  "duplicate export name"
)
(assert_invalid
  (module (tfunc) (ttable 0 tfuncref) (export "a" (tfunc 0)) (export "a" (ttable 0)))
  "duplicate export name"
)
(assert_invalid
  (module (tfunc) (tmemory 0) (export "a" (tfunc 0)) (export "a" (tmemory 0)))
  "duplicate export name"
)


;; Tglobals

(module (tglobal i32 (i32.const 0)) (export "a" (tglobal 0)))
(module (tglobal i32 (i32.const 0)) (export "a" (tglobal 0)) (export "b" (tglobal 0)))
(module (tglobal i32 (i32.const 0)) (tglobal i32 (i32.const 0)) (export "a" (tglobal 0)) (export "b" (tglobal 1)))

(module (tglobal (export "a") i32 (i32.const 0)))
(module (tglobal i32 (i32.const 0)) (export "a" (tglobal 0)))
(module (tglobal $a (export "a") i32 (i32.const 0)))
(module (tglobal $a i32 (i32.const 0)) (export "a" (tglobal $a)))
(module (export "a" (tglobal 0)) (tglobal i32 (i32.const 0)))
(module (export "a" (tglobal $a)) (tglobal $a i32 (i32.const 0)))

(module $Tglobal
  (export "e" (tglobal $g))
  (tglobal $g i32 (i32.const 42))
)
(assert_return (tget "e") (i32.const 42))
(assert_return (tget $Tglobal "e") (i32.const 42))
(module)
(module $Other2)
(assert_return (tget $Tglobal "e") (i32.const 42))

(assert_invalid
  (module (export "a" (tglobal 0)))
  "unknown tglobal"
)
(assert_invalid
  (module (tglobal i32 (i32.const 0)) (export "a" (tglobal 1)))
  "unknown tglobal"
)
(assert_invalid
  (module (import "spectest" "tglobal_i32" (tglobal i32)) (export "a" (tglobal 1)))
  "unknown tglobal"
)
(assert_invalid
  (module (tglobal i32 (i32.const 0)) (export "a" (tglobal 0)) (export "a" (tglobal 0)))
  "duplicate export name"
)
(assert_invalid
  (module (tglobal i32 (i32.const 0)) (tglobal i32 (i32.const 0)) (export "a" (tglobal 0)) (export "a" (tglobal 1)))
  "duplicate export name"
)
(assert_invalid
  (module (tglobal i32 (i32.const 0)) (tfunc) (export "a" (tglobal 0)) (export "a" (tfunc 0)))
  "duplicate export name"
)
(assert_invalid
  (module (tglobal i32 (i32.const 0)) (ttable 0 tfuncref) (export "a" (tglobal 0)) (export "a" (ttable 0)))
  "duplicate export name"
)
(assert_invalid
  (module (tglobal i32 (i32.const 0)) (tmemory 0) (export "a" (tglobal 0)) (export "a" (tmemory 0)))
  "duplicate export name"
)


;; Ttables

(module (ttable 0 tfuncref) (export "a" (ttable 0)))
(module (ttable 0 tfuncref) (export "a" (ttable 0)) (export "b" (ttable 0)))
(module (ttable 0 tfuncref) (ttable 0 tfuncref) (export "a" (ttable 0)) (export "b" (ttable 1)))

(module (ttable (export "a") 0 tfuncref))
(module (ttable (export "a") 0 1 tfuncref))
(module (ttable 0 tfuncref) (export "a" (ttable 0)))
(module (ttable 0 1 tfuncref) (export "a" (ttable 0)))
(module (ttable $a (export "a") 0 tfuncref))
(module (ttable $a (export "a") 0 1 tfuncref))
(module (ttable $a 0 tfuncref) (export "a" (ttable $a)))
(module (ttable $a 0 1 tfuncref) (export "a" (ttable $a)))
(module (export "a" (ttable 0)) (ttable 0 tfuncref))
(module (export "a" (ttable 0)) (ttable 0 1 tfuncref))
(module (export "a" (ttable $a)) (ttable $a 0 tfuncref))
(module (export "a" (ttable $a)) (ttable $a 0 1 tfuncref))

(; TODO: access ttable ;)

(assert_invalid
  (module (export "a" (ttable 0)))
  "unknown ttable"
)
(assert_invalid
  (module (ttable 0 tfuncref) (export "a" (ttable 1)))
  "unknown ttable"
)
(assert_invalid
  (module  (import "spectest" "ttable" (ttable 10 20 tfuncref)) (export "a" (ttable 1)))
  "unknown ttable"
)
(assert_invalid
  (module (ttable 0 tfuncref) (export "a" (ttable 0)) (export "a" (ttable 0)))
  "duplicate export name"
)
(assert_invalid
  (module (ttable 0 tfuncref) (ttable 0 tfuncref) (export "a" (ttable 0)) (export "a" (ttable 1)))
  "duplicate export name"
)
(assert_invalid
  (module (ttable 0 tfuncref) (tfunc) (export "a" (ttable 0)) (export "a" (tfunc 0)))
  "duplicate export name"
)
(assert_invalid
  (module (ttable 0 tfuncref) (tglobal i32 (i32.const 0)) (export "a" (ttable 0)) (export "a" (tglobal 0)))
  "duplicate export name"
)
(assert_invalid
  (module (ttable 0 tfuncref) (tmemory 0) (export "a" (ttable 0)) (export "a" (tmemory 0)))
  "duplicate export name"
)


;; Tmemories

(module (tmemory 0) (export "a" (tmemory 0)))
(module (tmemory 0) (export "a" (tmemory 0)) (export "b" (tmemory 0)))
;; No multiple tmemories yet.
;; (module (tmemory 0) (tmemory 0) (export "a" (tmemory 0)) (export "b" (tmemory 1)))

(module (tmemory (export "a") 0))
(module (tmemory (export "a") 0 1))
(module (tmemory 0) (export "a" (tmemory 0)))
(module (tmemory 0 1) (export "a" (tmemory 0)))
(module (tmemory $a (export "a") 0))
(module (tmemory $a (export "a") 0 1))
(module (tmemory $a 0) (export "a" (tmemory $a)))
(module (tmemory $a 0 1) (export "a" (tmemory $a)))
(module (export "a" (tmemory 0)) (tmemory 0))
(module (export "a" (tmemory 0)) (tmemory 0 1))
(module (export "a" (tmemory $a)) (tmemory $a 0))
(module (export "a" (tmemory $a)) (tmemory $a 0 1))

(; TODO: access tmemory ;)

(assert_invalid
  (module (export "a" (tmemory 0)))
  "unknown tmemory"
)
(assert_invalid
  (module (tmemory 0) (export "a" (tmemory 1)))
  "unknown tmemory"
)
(assert_invalid
  (module  (import "spectest" "tmemory" (tmemory 1 2)) (export "a" (tmemory 1)))
  "unknown tmemory"
)
(assert_invalid
  (module (tmemory 0) (export "a" (tmemory 0)) (export "a" (tmemory 0)))
  "duplicate export name"
)
;; No multiple tmemories yet.
;; (assert_invalid
;;   (module (tmemory 0) (tmemory 0) (export "a" (tmemory 0)) (export "a" (tmemory 1)))
;;   "duplicate export name"
;; )
(assert_invalid
  (module (tmemory 0) (tfunc) (export "a" (tmemory 0)) (export "a" (tfunc 0)))
  "duplicate export name"
)
(assert_invalid
  (module (tmemory 0) (tglobal i32 (i32.const 0)) (export "a" (tmemory 0)) (export "a" (tglobal 0)))
  "duplicate export name"
)
(assert_invalid
  (module (tmemory 0) (ttable 0 tfuncref) (export "a" (tmemory 0)) (export "a" (ttable 0)))
  "duplicate export name"
)
