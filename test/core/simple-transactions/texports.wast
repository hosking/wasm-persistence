;; Tfunctions

(module (tfunc) (texport "a" (tfunc 0)))
(module (tfunc) (texport "a" (tfunc 0)) (texport "b" (tfunc 0)))
(module (tfunc) (tfunc) (texport "a" (tfunc 0)) (texport "b" (tfunc 1)))

(module (tfunc (texport "a")))
(module (tfunc (texport "a") (texport "b") (texport "c")))
(module (tfunc (texport "a") (texport "b") (param i32)))
(module (tfunc) (texport "a" (tfunc 0)))
(module (tfunc $a (texport "a")))
(module (tfunc $a) (texport "a" (tfunc $a)))
(module (texport "a" (tfunc 0)) (tfunc))
(module (texport "a" (tfunc $a)) (tfunc $a))

(module $Tfunc
  (texport "e" (tfunc $f))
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
  (texport "a" (tfunc 0))
  (texport "b" (tfunc 0))
  (texport "c" (tfunc 0)))
(assert_return (tinvoke "a") (i32.const 42))
(assert_return (tinvoke "b") (i32.const 42))
(assert_return (tinvoke "c") (i32.const 42))

(assert_invalid
  (module (texport "a" (tfunc 0)))
  "unknown tfunction"
)
(assert_invalid
  (module (tfunc) (texport "a" (tfunc 1)))
  "unknown tfunction"
)
(assert_invalid
  (module (timport "spectest" "tprint_i32" (tfunc (param i32))) (texport "a" (tfunc 1)))
  "unknown tfunction"
)
(assert_invalid
  (module (tfunc) (texport "a" (tfunc 0)) (texport "a" (tfunc 0)))
  "duplicate texport name"
)
(assert_invalid
  (module (tfunc) (tfunc) (texport "a" (tfunc 0)) (texport "a" (tfunc 1)))
  "duplicate texport name"
)
(assert_invalid
  (module (tfunc) (tglobal i32 (i32.const 0)) (texport "a" (tfunc 0)) (texport "a" (tglobal 0)))
  "duplicate texport name"
)
(assert_invalid
  (module (tfunc) (ttable 0 tfuncref) (texport "a" (tfunc 0)) (texport "a" (ttable 0)))
  "duplicate texport name"
)
(assert_invalid
  (module (tfunc) (tmemory 0) (texport "a" (tfunc 0)) (texport "a" (tmemory 0)))
  "duplicate texport name"
)


;; Tglobals

(module (tglobal i32 (i32.const 0)) (texport "a" (tglobal 0)))
(module (tglobal i32 (i32.const 0)) (texport "a" (tglobal 0)) (texport "b" (tglobal 0)))
(module (tglobal i32 (i32.const 0)) (tglobal i32 (i32.const 0)) (texport "a" (tglobal 0)) (texport "b" (tglobal 1)))

(module (tglobal (texport "a") i32 (i32.const 0)))
(module (tglobal i32 (i32.const 0)) (texport "a" (tglobal 0)))
(module (tglobal $a (texport "a") i32 (i32.const 0)))
(module (tglobal $a i32 (i32.const 0)) (texport "a" (tglobal $a)))
(module (texport "a" (tglobal 0)) (tglobal i32 (i32.const 0)))
(module (texport "a" (tglobal $a)) (tglobal $a i32 (i32.const 0)))

(module $Tglobal
  (texport "e" (tglobal $g))
  (tglobal $g i32 (i32.const 42))
)
(assert_return (tget "e") (i32.const 42))
(assert_return (tget $Tglobal "e") (i32.const 42))
(module)
(module $Other2)
(assert_return (tget $Tglobal "e") (i32.const 42))

(assert_invalid
  (module (texport "a" (tglobal 0)))
  "unknown tglobal"
)
(assert_invalid
  (module (tglobal i32 (i32.const 0)) (texport "a" (tglobal 1)))
  "unknown tglobal"
)
(assert_invalid
  (module (timport "spectest" "tglobal_i32" (tglobal i32)) (texport "a" (tglobal 1)))
  "unknown tglobal"
)
(assert_invalid
  (module (tglobal i32 (i32.const 0)) (texport "a" (tglobal 0)) (texport "a" (tglobal 0)))
  "duplicate texport name"
)
(assert_invalid
  (module (tglobal i32 (i32.const 0)) (tglobal i32 (i32.const 0)) (texport "a" (tglobal 0)) (texport "a" (tglobal 1)))
  "duplicate texport name"
)
(assert_invalid
  (module (tglobal i32 (i32.const 0)) (tfunc) (texport "a" (tglobal 0)) (texport "a" (tfunc 0)))
  "duplicate texport name"
)
(assert_invalid
  (module (tglobal i32 (i32.const 0)) (ttable 0 tfuncref) (texport "a" (tglobal 0)) (texport "a" (ttable 0)))
  "duplicate texport name"
)
(assert_invalid
  (module (tglobal i32 (i32.const 0)) (tmemory 0) (texport "a" (tglobal 0)) (texport "a" (tmemory 0)))
  "duplicate texport name"
)


;; Ttables

(module (ttable 0 tfuncref) (texport "a" (ttable 0)))
(module (ttable 0 tfuncref) (texport "a" (ttable 0)) (texport "b" (ttable 0)))
(module (ttable 0 tfuncref) (ttable 0 tfuncref) (texport "a" (ttable 0)) (texport "b" (ttable 1)))

(module (ttable (texport "a") 0 tfuncref))
(module (ttable (texport "a") 0 1 tfuncref))
(module (ttable 0 tfuncref) (texport "a" (ttable 0)))
(module (ttable 0 1 tfuncref) (texport "a" (ttable 0)))
(module (ttable $a (texport "a") 0 tfuncref))
(module (ttable $a (texport "a") 0 1 tfuncref))
(module (ttable $a 0 tfuncref) (texport "a" (ttable $a)))
(module (ttable $a 0 1 tfuncref) (texport "a" (ttable $a)))
(module (texport "a" (ttable 0)) (ttable 0 tfuncref))
(module (texport "a" (ttable 0)) (ttable 0 1 tfuncref))
(module (texport "a" (ttable $a)) (ttable $a 0 tfuncref))
(module (texport "a" (ttable $a)) (ttable $a 0 1 tfuncref))

(; TODO: access ttable ;)

(assert_invalid
  (module (texport "a" (ttable 0)))
  "unknown ttable"
)
(assert_invalid
  (module (ttable 0 tfuncref) (texport "a" (ttable 1)))
  "unknown ttable"
)
(assert_invalid
  (module  (timport "spectest" "ttable" (ttable 10 20 tfuncref)) (texport "a" (ttable 1)))
  "unknown ttable"
)
(assert_invalid
  (module (ttable 0 tfuncref) (texport "a" (ttable 0)) (texport "a" (ttable 0)))
  "duplicate texport name"
)
(assert_invalid
  (module (ttable 0 tfuncref) (ttable 0 tfuncref) (texport "a" (ttable 0)) (texport "a" (ttable 1)))
  "duplicate texport name"
)
(assert_invalid
  (module (ttable 0 tfuncref) (tfunc) (texport "a" (ttable 0)) (texport "a" (tfunc 0)))
  "duplicate texport name"
)
(assert_invalid
  (module (ttable 0 tfuncref) (tglobal i32 (i32.const 0)) (texport "a" (ttable 0)) (texport "a" (tglobal 0)))
  "duplicate texport name"
)
(assert_invalid
  (module (ttable 0 tfuncref) (tmemory 0) (texport "a" (ttable 0)) (texport "a" (tmemory 0)))
  "duplicate texport name"
)


;; Tmemories

(module (tmemory 0) (texport "a" (tmemory 0)))
(module (tmemory 0) (texport "a" (tmemory 0)) (texport "b" (tmemory 0)))
;; No multiple tmemories yet.
;; (module (tmemory 0) (tmemory 0) (texport "a" (tmemory 0)) (texport "b" (tmemory 1)))

(module (tmemory (texport "a") 0))
(module (tmemory (texport "a") 0 1))
(module (tmemory 0) (texport "a" (tmemory 0)))
(module (tmemory 0 1) (texport "a" (tmemory 0)))
(module (tmemory $a (texport "a") 0))
(module (tmemory $a (texport "a") 0 1))
(module (tmemory $a 0) (texport "a" (tmemory $a)))
(module (tmemory $a 0 1) (texport "a" (tmemory $a)))
(module (texport "a" (tmemory 0)) (tmemory 0))
(module (texport "a" (tmemory 0)) (tmemory 0 1))
(module (texport "a" (tmemory $a)) (tmemory $a 0))
(module (texport "a" (tmemory $a)) (tmemory $a 0 1))

(; TODO: access tmemory ;)

(assert_invalid
  (module (texport "a" (tmemory 0)))
  "unknown tmemory"
)
(assert_invalid
  (module (tmemory 0) (texport "a" (tmemory 1)))
  "unknown tmemory"
)
(assert_invalid
  (module  (timport "spectest" "tmemory" (tmemory 1 2)) (texport "a" (tmemory 1)))
  "unknown tmemory"
)
(assert_invalid
  (module (tmemory 0) (texport "a" (tmemory 0)) (texport "a" (tmemory 0)))
  "duplicate texport name"
)
;; No multiple tmemories yet.
;; (assert_invalid
;;   (module (tmemory 0) (tmemory 0) (texport "a" (tmemory 0)) (texport "a" (tmemory 1)))
;;   "duplicate texport name"
;; )
(assert_invalid
  (module (tmemory 0) (tfunc) (texport "a" (tmemory 0)) (texport "a" (tfunc 0)))
  "duplicate texport name"
)
(assert_invalid
  (module (tmemory 0) (tglobal i32 (i32.const 0)) (texport "a" (tmemory 0)) (texport "a" (tglobal 0)))
  "duplicate texport name"
)
(assert_invalid
  (module (tmemory 0) (ttable 0 tfuncref) (texport "a" (tmemory 0)) (texport "a" (ttable 0)))
  "duplicate texport name"
)
