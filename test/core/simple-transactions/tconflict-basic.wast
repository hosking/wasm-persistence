(module
  (func $print_i32 (import "spectest" "print_i32") (param i32))
  (func $current_tid (import "spectest" "current_tid") (result i32))
  (tfunc $tprint_i32 (timport "spectest" "tprint_i32") (param i32))
  (tfunc $tcurrent_tid (timport "spectest" "tcurrent_tid") (result i32))

  (func $next_lo_tid (import "spectest" "next_lo_tid") (result i32))
  (func $next_hi_tid (import "spectest" "next_hi_tid") (result i32))
  (tfunc $tnext_lo_tid (timport "spectest" "tnext_lo_tid") (result i32))
  (tfunc $tnext_hi_tid (timport "spectest" "tnext_hi_tid") (result i32))

  (func (export "get_tid") (result i32)
    (call $current_tid)
  )

  (tfunc $tget_tid (texport "tget_tid") (result i32)
    (tcall $tcurrent_tid)
  )

  (func (export "call_tget_tid") (result i32)
    (ttry (result i32) ((tcall $tget_tid)) (else (drop) (i32.const -2)))
  )

  (func (export "get_next_lo_tid") (result i32)
    (call $next_lo_tid)
  )

  (func (export "get_next_hi_tid") (result i32)
    (call $next_hi_tid)
  )

  (tfunc (texport "tget_next_lo_tid") (result i32)
    (tcall $tnext_lo_tid)
  )

  (tfunc (texport "tget_next_hi_tid") (result i32)
    (tcall $tnext_hi_tid)
  )
)

(assert_return (invoke "get_tid") (i32.const 0))
(assert_return (tinvoke "tget_tid") (i32.const 10001))
(assert_return (invoke "call_tget_tid") (i32.const 10002))

(assert_return (invoke "get_next_lo_tid") (i32.const 1))
(assert_return (tinvoke "tget_next_lo_tid") (i32.const 2))
(assert_return (invoke "get_next_hi_tid") (i32.const 100001))
(assert_return (tinvoke "tget_next_hi_tid") (i32.const 100002))
