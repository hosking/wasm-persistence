;; Test tglobals

(module
  (tglobal (timport "spectest" "tglobal_i32") i32)
  (tglobal (timport "spectest" "tglobal_i64") i64)

  (tglobal $a i32 (i32.const -2))
  (tglobal (;3;) f32 (f32.const -3))
  (tglobal (;4;) f64 (f64.const -4))
  (tglobal $b i64 (i64.const -5))

  (tglobal $x (mut i32) (i32.const -12))
  (tglobal (;7;) (mut f32) (f32.const -13))
  (tglobal (;8;) (mut f64) (f64.const -14))
  (tglobal $y (mut i64) (i64.const -15))

  (tglobal $z1 i32 (tglobal.get 0))
  (tglobal $z2 i64 (tglobal.get 1))

  (tglobal $r texterntref (tref.null textern))
  (tglobal $mr (mut texterntref) (tref.null textern))
  (tglobal tfuncref (tref.null tfunc))

  (tfunc (texport "get-a") (result i32) (tglobal.get $a))
  (tfunc (texport "get-b") (result i64) (tglobal.get $b))
  (tfunc (texport "get-r") (result texterntref) (tglobal.get $r))
  (tfunc (texport "get-mr") (result texterntref) (tglobal.get $mr))
  (tfunc (texport "get-x") (result i32) (tglobal.get $x))
  (tfunc (texport "get-y") (result i64) (tglobal.get $y))
  (tfunc (texport "get-z1") (result i32) (tglobal.get $z1))
  (tfunc (texport "get-z2") (result i64) (tglobal.get $z2))
  (tfunc (texport "set-x") (param i32) (tglobal.set $x (local.get 0)))
  (tfunc (texport "set-y") (param i64) (tglobal.set $y (local.get 0)))
  (tfunc (texport "set-mr") (param texterntref) (tglobal.set $mr (local.get 0)))

  (tfunc (texport "get-3") (result f32) (tglobal.get 3))
  (tfunc (texport "get-4") (result f64) (tglobal.get 4))
  (tfunc (texport "get-7") (result f32) (tglobal.get 7))
  (tfunc (texport "get-8") (result f64) (tglobal.get 8))
  (tfunc (texport "set-7") (param f32) (tglobal.set 7 (local.get 0)))
  (tfunc (texport "set-8") (param f64) (tglobal.set 8 (local.get 0)))

  ;; As the argument of control constructs and instructions

  (tmemory 1)

  (tfunc $dummy)

  (tfunc (texport "as-select-first") (result i32)
    (select (tglobal.get $x) (i32.const 2) (i32.const 3))
  )
  (tfunc (texport "as-select-mid") (result i32)
    (select (i32.const 2) (tglobal.get $x) (i32.const 3))
  )
  (tfunc (texport "as-select-last") (result i32)
    (select (i32.const 2) (i32.const 3) (tglobal.get $x))
  )

  (tfunc (texport "as-loop-first") (result i32)
    (loop (result i32)
      (tglobal.get $x) (tcall $dummy) (tcall $dummy)
    )
  )
  (tfunc (texport "as-loop-mid") (result i32)
    (loop (result i32)
      (tcall $dummy) (tglobal.get $x) (tcall $dummy)
    )
  )
  (tfunc (texport "as-loop-last") (result i32)
    (loop (result i32)
      (tcall $dummy) (tcall $dummy) (tglobal.get $x)
    )
  )

  (tfunc (texport "as-if-condition") (result i32)
    (if (result i32) (tglobal.get $x)
      (then (tcall $dummy) (i32.const 2))
      (else (tcall $dummy) (i32.const 3))
    )
  )
  (tfunc (texport "as-if-then") (result i32)
    (if (result i32) (i32.const 1)
      (then (tglobal.get $x)) (else (i32.const 2))
    )
  )
  (tfunc (texport "as-if-else") (result i32)
    (if (result i32) (i32.const 0)
      (then (i32.const 2)) (else (tglobal.get $x))
    )
  )

  (tfunc (texport "as-br_if-first") (result i32)
    (block (result i32)
      (br_if 0 (tglobal.get $x) (i32.const 2))
      (return (i32.const 3))
    )
  )
  (tfunc (texport "as-br_if-last") (result i32)
    (block (result i32)
      (br_if 0 (i32.const 2) (tglobal.get $x))
      (return (i32.const 3))
    )
  )

  (tfunc (texport "as-br_table-first") (result i32)
    (block (result i32)
      (tglobal.get $x) (i32.const 2) (br_table 0 0)
    )
  )
  (tfunc (texport "as-br_table-last") (result i32)
    (block (result i32)
      (i32.const 2) (tglobal.get $x) (br_table 0 0)
    )
  )

  (tfunc $func (param i32 i32) (result i32) (local.get 0))
  (type $check (tfunc (param i32 i32) (result i32)))
  (ttable tfuncref (telem $func))
  (tfunc (texport "as-tcall_indirect-first") (result i32)
    (block (result i32)
      (tcall_indirect (type $check)
        (tglobal.get $x) (i32.const 2) (i32.const 0)
      )
    )
  )
  (tfunc (texport "as-tcall_indirect-mid") (result i32)
    (block (result i32)
      (tcall_indirect (type $check)
        (i32.const 2) (tglobal.get $x) (i32.const 0)
      )
    )
  )
 (tfunc (texport "as-tcall_indirect-last") (result i32)
    (block (result i32)
      (tcall_indirect (type $check)
        (i32.const 2) (i32.const 0) (tglobal.get $x)
      )
    )
  )

  (tfunc (texport "as-tstore-first")
    (tglobal.get $x) (i32.const 1) (i32.tstore)
  )
  (tfunc (texport "as-tstore-last")
    (i32.const 0) (tglobal.get $x) (i32.tstore)
  )
  (tfunc (texport "as-tload-operand") (result i32)
    (i32.tload (tglobal.get $x))
  )
  (tfunc (texport "as-tmemory.grow-value") (result i32)
    (tmemory.grow (tglobal.get $x))
  )

  (tfunc $f (param i32) (result i32) (local.get 0))
  (tfunc (texport "as-tcall-value") (result i32)
    (tcall $f (tglobal.get $x))
  )

  (tfunc (texport "as-return-value") (result i32)
    (tglobal.get $x) (return)
  )
  (tfunc (texport "as-drop-operand")
    (drop (tglobal.get $x))
  )
  (tfunc (texport "as-br-value") (result i32)
    (block (result i32) (br 0 (tglobal.get $x)))
  )

  (tfunc (texport "as-local.set-value") (param i32) (result i32)
    (local.set 0 (tglobal.get $x))
    (local.get 0)
  )
  (tfunc (texport "as-local.tee-value") (param i32) (result i32)
    (local.tee 0 (tglobal.get $x))
  )
  (tfunc (texport "as-tglobal.set-value") (result i32)
    (tglobal.set $x (tglobal.get $x))
    (tglobal.get $x)
  )

  (tfunc (texport "as-unary-operand") (result i32)
    (i32.eqz (tglobal.get $x))
  )
  (tfunc (texport "as-binary-operand") (result i32)
    (i32.mul
      (tglobal.get $x) (tglobal.get $x)
    )
  )
  (tfunc (texport "as-compare-operand") (result i32)
    (i32.gt_u
      (tglobal.get 0) (i32.const 1)
    )
  )
)

(assert_return (tinvoke "get-a") (i32.const -2))
(assert_return (tinvoke "get-b") (i64.const -5))
(assert_return (tinvoke "get-r") (tref.null textern))
(assert_return (tinvoke "get-mr") (tref.null textern))
(assert_return (tinvoke "get-x") (i32.const -12))
(assert_return (tinvoke "get-y") (i64.const -15))
(assert_return (tinvoke "get-z1") (i32.const 666))
(assert_return (tinvoke "get-z2") (i64.const 666))

(assert_return (tinvoke "get-3") (f32.const -3))
(assert_return (tinvoke "get-4") (f64.const -4))
(assert_return (tinvoke "get-7") (f32.const -13))
(assert_return (tinvoke "get-8") (f64.const -14))

(assert_return (tinvoke "set-x" (i32.const 6)))
(assert_return (tinvoke "set-y" (i64.const 7)))

(assert_return (tinvoke "set-7" (f32.const 8)))
(assert_return (tinvoke "set-8" (f64.const 9)))

(assert_return (tinvoke "get-x") (i32.const 6))
(assert_return (tinvoke "get-y") (i64.const 7))
(assert_return (tinvoke "get-7") (f32.const 8))
(assert_return (tinvoke "get-8") (f64.const 9))

(assert_return (tinvoke "set-7" (f32.const 8)))
(assert_return (tinvoke "set-8" (f64.const 9)))
(assert_return (tinvoke "set-mr" (tref.textern 10)))

(assert_return (tinvoke "get-x") (i32.const 6))
(assert_return (tinvoke "get-y") (i64.const 7))
(assert_return (tinvoke "get-7") (f32.const 8))
(assert_return (tinvoke "get-8") (f64.const 9))
(assert_return (tinvoke "get-mr") (tref.textern 10))

(assert_return (tinvoke "as-select-first") (i32.const 6))
(assert_return (tinvoke "as-select-mid") (i32.const 2))
(assert_return (tinvoke "as-select-last") (i32.const 2))

(assert_return (tinvoke "as-loop-first") (i32.const 6))
(assert_return (tinvoke "as-loop-mid") (i32.const 6))
(assert_return (tinvoke "as-loop-last") (i32.const 6))

(assert_return (tinvoke "as-if-condition") (i32.const 2))
(assert_return (tinvoke "as-if-then") (i32.const 6))
(assert_return (tinvoke "as-if-else") (i32.const 6))

(assert_return (tinvoke "as-br_if-first") (i32.const 6))
(assert_return (tinvoke "as-br_if-last") (i32.const 2))

(assert_return (tinvoke "as-br_table-first") (i32.const 6))
(assert_return (tinvoke "as-br_table-last") (i32.const 2))

(assert_return (tinvoke "as-tcall_indirect-first") (i32.const 6))
(assert_return (tinvoke "as-tcall_indirect-mid") (i32.const 2))
(assert_trap (tinvoke "as-tcall_indirect-last") "undefined telement")

(assert_return (tinvoke "as-tstore-first"))
(assert_return (tinvoke "as-tstore-last"))
(assert_return (tinvoke "as-tload-operand") (i32.const 1))
(assert_return (tinvoke "as-tmemory.grow-value") (i32.const 1))

(assert_return (tinvoke "as-tcall-value") (i32.const 6))

(assert_return (tinvoke "as-return-value") (i32.const 6))
(assert_return (tinvoke "as-drop-operand"))
(assert_return (tinvoke "as-br-value") (i32.const 6))

(assert_return (tinvoke "as-local.set-value" (i32.const 1)) (i32.const 6))
(assert_return (tinvoke "as-local.tee-value" (i32.const 1)) (i32.const 6))
(assert_return (tinvoke "as-tglobal.set-value") (i32.const 6))

(assert_return (tinvoke "as-unary-operand") (i32.const 0))
(assert_return (tinvoke "as-binary-operand") (i32.const 36))
(assert_return (tinvoke "as-compare-operand") (i32.const 1))

(assert_invalid
  (module (tglobal f32 (f32.const 0)) (tfunc (tglobal.set 0 (f32.const 1))))
  "immutable tglobal"
)

(assert_invalid
  (module (timport "spectest" "tglobal_i32" (tglobal i32)) (tfunc (tglobal.set 0 (i32.const 1))))
  "immutable tglobal"
)

;; mutable tglobals can be texported
(module (tglobal (mut f32) (f32.const 0)) (texport "a" (tglobal 0)))
(module (tglobal (texport "a") (mut f32) (f32.const 0)))

(assert_invalid
  (module (tglobal f32 (f32.neg (f32.const 0))))
  "constant expression required"
)

(assert_invalid
  (module (tglobal f32 (local.get 0)))
  "constant expression required"
)

(assert_invalid
  (module (tglobal f32 (f32.neg (f32.const 1))))
  "constant expression required"
)

(assert_invalid
  (module (tglobal i32 (i32.const 0) (nop)))
  "constant expression required"
)

(assert_invalid
  (module (tglobal i32 (i32.ctz (i32.const 0))))
  "constant expression required"
)

(assert_invalid
  (module (tglobal i32 (nop)))
  "constant expression required"
)

(assert_invalid
  (module (tglobal i32 (f32.const 0)))
  "type mismatch"
)

(assert_invalid
  (module (tglobal i32 (i32.const 0) (i32.const 0)))
  "type mismatch"
)

(assert_invalid
  (module (tglobal i32 (;empty instruction sequence;)))
  "type mismatch"
)

(assert_invalid
  (module (tglobal (timport "" "") texterntref) (tglobal tfuncref (tglobal.get 0)))
  "type mismatch"
)

(assert_invalid
  (module (tglobal (timport "test" "tglobal-i32") i32) (tglobal i32 (tglobal.get 0) (tglobal.get 0)))
  "type mismatch"
)

(assert_invalid
  (module (tglobal (timport "test" "tglobal-i32") i32) (tglobal i32 (i32.const 0) (tglobal.get 0)))
  "type mismatch"
)

(assert_invalid
  (module (tglobal i32 (tglobal.get 0)))
  "unknown tglobal"
)

(assert_invalid
  (module (tglobal i32 (tglobal.get 1)) (tglobal i32 (i32.const 0)))
  "unknown tglobal"
)

(assert_invalid
  (module (tglobal (timport "test" "tglobal-i32") i32) (tglobal i32 (tglobal.get 2)))
  "unknown tglobal"
)

(module (tglobal i32 (i32.const 0)) (tglobal i32 (tglobal.get 0)))
(module (tglobal $g i32 (i32.const 0)) (tglobal i32 (tglobal.get $g)))

(assert_invalid
  (module (tglobal (timport "test" "tglobal-mut-i32") (mut i32)) (tglobal i32 (tglobal.get 0)))
  "constant expression required"
)

(module
  (timport "spectest" "tglobal_i32" (tglobal i32))
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\0d\99\80\80\80\00"             ;; timport section
      "\01"                          ;; length 1
      "\08\73\70\65\63\74\65\73\74"  ;; "spectest"
      "\0b\74\67\6c\6f\62\61\6c\5f\69\33\32" ;; "tglobal_i32"
      "\03"                          ;; TGlobalImport
      "\7f"                          ;; i32
      "\02"                          ;; malformed mutability
  )
  "malformed mutability"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\0d\99\80\80\80\00"             ;; timport section
      "\01"                          ;; length 1
      "\08\73\70\65\63\74\65\73\74"  ;; "spectest"
      "\0b\74\67\6c\6f\62\61\6c\5f\69\33\32" ;; "tglobal_i32"
      "\03"                          ;; TGlobalImport
      "\7f"                          ;; i32
      "\ff"                          ;; malformed mutability
  )
  "malformed mutability"
)

(module
  (tglobal i32 (i32.const 0))
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\87\80\80\80\00"  ;; global section
      "\01"               ;; length 1
      "\7f"               ;; i32
      "\02"               ;; malformed mutability
      "\01"               ;; TxnGlobal
      "\41\00"            ;; i32.const 0
      "\0b"               ;; end
  )
  "malformed mutability"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\87\80\80\80\00"  ;; global section
      "\01"               ;; length 1
      "\7f"               ;; i32
      "\ff"               ;; malformed mutability
      "\01"               ;; TxnGlobal
      "\41\00"            ;; i32.const 0
      "\0b"               ;; end
  )
  "malformed mutability"
)

(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\87\80\80\80\00"  ;; global section
      "\01"               ;; length 1
      "\7f"               ;; i32
      "\01"               ;; mutable
      "\02"               ;; malformed global kind
      "\41\00"            ;; i32.const 0
      "\0b"               ;; end
  )
  "malformed global kind"
)

(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\87\80\80\80\00"  ;; global section
      "\01"               ;; length 1
      "\7f"               ;; i32
      "\01"               ;; mutable
      "\ff"               ;; malformed global kind
      "\41\00"            ;; i32.const 0
      "\0b"               ;; end
  )
  "malformed global kind"
)

;; tglobal.get with invalid index
(assert_invalid
  (module (tfunc (result i32) (tglobal.get 0)))
  "unknown tglobal"
)

(assert_invalid
  (module
    (tglobal i32 (i32.const 0))
    (tfunc (result i32) (tglobal.get 1))
  )
  "unknown tglobal"
)

(assert_invalid
  (module
    (timport "spectest" "tglobal_i32" (tglobal i32))
    (tfunc (result i32) (tglobal.get 1))
  )
  "unknown tglobal"
)

(assert_invalid
  (module
    (timport "spectest" "tglobal_i32" (tglobal i32))
    (tglobal i32 (i32.const 0))
    (tfunc (result i32) (tglobal.get 2))
  )
  "unknown tglobal"
)

;; tglobal.set with invalid index
(assert_invalid
  (module (tfunc (i32.const 0) (tglobal.set 0)))
  "unknown tglobal"
)

(assert_invalid
  (module
    (tglobal i32 (i32.const 0))
    (tfunc (i32.const 0) (tglobal.set 1))
  )
  "unknown tglobal"
)

(assert_invalid
  (module
    (timport "spectest" "tglobal_i32" (tglobal i32))
    (tfunc (i32.const 0) (tglobal.set 1))
  )
  "unknown tglobal"
)

(assert_invalid
  (module
    (timport "spectest" "tglobal_i32" (tglobal i32))
    (tglobal i32 (i32.const 0))
    (tfunc (i32.const 0) (tglobal.set 2))
  )
  "unknown tglobal"
)


(assert_invalid
  (module
    (tglobal $x (mut i32) (i32.const 0))
    (tfunc $type-tglobal.set-value-empty
      (tglobal.set $x)
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tglobal $x (mut i32) (i32.const 0))
    (tfunc $type-tglobal.set-value-empty-in-block
      (i32.const 0)
      (block (tglobal.set $x))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tglobal $x (mut i32) (i32.const 0))
    (tfunc $type-tglobal.set-value-empty-in-loop
      (i32.const 0)
      (loop (tglobal.set $x))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tglobal $x (mut i32) (i32.const 0))
    (tfunc $type-tglobal.set-value-empty-in-then
      (i32.const 0) (i32.const 0)
      (if (then (tglobal.set $x)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tglobal $x (mut i32) (i32.const 0))
    (tfunc $type-tglobal.set-value-empty-in-else
      (i32.const 0) (i32.const 0)
      (if (result i32) (then (i32.const 0)) (else (tglobal.set $x)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tglobal $x (mut i32) (i32.const 0))
    (tfunc $type-tglobal.set-value-empty-in-br
      (i32.const 0)
      (block (br 0 (tglobal.set $x)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tglobal $x (mut i32) (i32.const 0))
    (tfunc $type-tglobal.set-value-empty-in-br_if
      (i32.const 0)
      (block (br_if 0 (tglobal.set $x)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tglobal $x (mut i32) (i32.const 0))
    (tfunc $type-tglobal.set-value-empty-in-br_table
      (i32.const 0)
      (block (br_table 0 (tglobal.set $x)))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tglobal $x (mut i32) (i32.const 0))
    (tfunc $type-tglobal.set-value-empty-in-return
      (return (tglobal.set $x))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tglobal $x (mut i32) (i32.const 0))
    (tfunc $type-tglobal.set-value-empty-in-select
      (select (tglobal.set $x) (i32.const 1) (i32.const 2))
    )
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tglobal $x (mut i32) (i32.const 0))
    (tfunc $type-tglobal.set-value-empty-in-tcall
      (tcall 1 (tglobal.set $x))
    )
    (tfunc (param i32) (result i32) (local.get 0))
  )
  "type mismatch"
)
(assert_invalid
  (module
    (tglobal $x (mut i32) (i32.const 0))
    (tfunc $f (param i32) (result i32) (local.get 0))
    (type $sig (tfunc (param i32) (result i32)))
    (ttable tfuncref (telem $f))
    (tfunc $type-tglobal.set-value-empty-in-tcall_indirect
      (block (result i32)
        (tcall_indirect (type $sig)
          (tglobal.set $x) (i32.const 0)
        )
      )
    )
  )
  "type mismatch"
)


;; Definition order

(module
  (tglobal (texport "g") i32 (i32.const 4))
)
(tregister "G")

(module
  (tglobal $g0 (timport "G" "g") i32)
  (tglobal $g1 i32 (i32.const 8))
  (tglobal $g2 i32 (tglobal.get $g0))
  (tglobal $g3 i32 (tglobal.get $g1))

  (tglobal $gf tfuncref (tref.tfunc $f))
  (tfunc $f)

  (ttable $t 10 tfuncref (tref.null tfunc))
  (telem (ttable $t) (tglobal.get $g2) tfuncref (tref.tfunc $f))
  (telem (ttable $t) (tglobal.get $g3) tfuncref (tglobal.get $gf))

  (tmemory $m 1)
  (tdata (tglobal.get $g2) "\44\44\44\44")
  (tdata (tglobal.get $g3) "\88\88\88\88")

  (tfunc (texport "get-telem") (param $i i32) (result tfuncref)
    (ttable.get $t (local.get $i))
  )
  (tfunc (texport "get-tdata") (param $i i32) (result i32)
    (i32.tload (local.get $i))
  )
)

(assert_return (tinvoke "get-telem" (i32.const 0)) (tref.null))
(assert_return (tinvoke "get-telem" (i32.const 4)) (tref.tfunc))
(assert_return (tinvoke "get-telem" (i32.const 8)) (tref.tfunc))

(assert_return (tinvoke "get-tdata" (i32.const 4)) (i32.const 0x44444444))
(assert_return (tinvoke "get-tdata" (i32.const 8)) (i32.const 0x88888888))

(assert_invalid
  (module 
    (tglobal $g1 i32 (tglobal.get $g2))
    (tglobal $g2 i32 (i32.const 0))
  )
  "unknown tglobal"
)

(assert_invalid
  (module
    (tglobal $g tfuncref (tref.null tfunc))
    (ttable $t 10 tfuncref (tglobal.get $g))
  )
  "unknown tglobal"
)


;; Duplicate identifier errors

(assert_malformed
  (module quote
    "(tglobal $foo i32 (i32.const 0))"
    "(tglobal $foo i32 (i32.const 0))"
  )
  "duplicate tglobal"
)
(assert_malformed
  (module quote
    "(timport \"\" \"\" (tglobal $foo i32))"
    "(tglobal $foo i32 (i32.const 0))"
  )
  "duplicate tglobal"
)
(assert_malformed
  (module quote
    "(timport \"\" \"\" (tglobal $foo i32))"
    "(timport \"\" \"\" (tglobal $foo i32))"
  )
  "duplicate tglobal"
)
