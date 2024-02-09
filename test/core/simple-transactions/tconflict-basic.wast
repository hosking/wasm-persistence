(module

  (func $print_i32 (import "spectest" "print_i32") (param $val i32))
  (func $current_tid (import "spectest" "current_tid") (result (;tid;) i32))
  (tfunc $tprint_i32 (timport "spectest" "tprint_i32") (param $val i32))
  (tfunc $tcurrent_tid (timport "spectest" "tcurrent_tid") (result (;tid;) i32))

  (func $next_lo_tid (import "spectest" "next_lo_tid") (result (;tid;) i32))
  (func $next_hi_tid (import "spectest" "next_hi_tid") (result (;tid;) i32))
  (tfunc $tnext_lo_tid (timport "spectest" "tnext_lo_tid") (result (;tid;) i32))
  (tfunc $tnext_hi_tid (timport "spectest" "tnext_hi_tid") (result (;tid;) i32))

  (func $run_as (import "spectest" "run_as_tid")
    (param $tid i32) (param $func tfuncref) (param $arg tanyref)
    (result (;ok;) i32  (;result;) tanyref)
  )
  (tfunc $trun_as (timport "spectest" "trun_as_tid")
    (param $tid i32) (param $func tfuncref) (param $arg tanyref)
    (result (;ok;) i32  (;result;) tanyref)
  )

  (tfunc $tabort_txn (timport "spectest" "tabort_txn")
    (param $tid i32) (result (;well-formed;) i32)
  )

  (tfunc $tcommit_txn (timport "spectest" "tcommit_txn")
    (param $tid i32) (result (;well-formed;) i32  (;ok;) i32)
  )

  (tglobal $tg (mut i32) (i32.const 10))

  ;; index 7
  (tfunc (param $arg tanyref) (result (;result;) tanyref)
    ;; identity function
    (local.get $arg)
  )

  ;; index 8
  (tfunc (param $arg tanyref) (result (;result;) tanyref)
    ;; get of a tglobal, arg is ignored
    (tref.ti31 (tglobal.get $tg))
  )

  ;; index 9
  (tfunc (param $arg tanyref) (result (;result;) tanyref)
    ;; set of a tglobal
    (local.get $arg)
    (block $l (param tanyref) (result (tref ti31))
      (br_on_tcast $l tanyref (tref ti31))
      (drop)
      (tref.ti31 (i32.const -1))
    )
    (ti31.get_s)
    (tglobal.set $tg)
    (local.get $arg) ;; just to return *something*
  )

  (ttable $ttab0 3 3 tfuncref)
  (telem (ttable $ttab0) (i32.const 0) tfunc 7 8 9)

  (func (export "get_tid") (result (;tid;) i32)
    (call $current_tid)
  )

  (tfunc $tget_tid (texport "tget_tid") (result (;tid;) i32)
    (tcall $tcurrent_tid)
  )

  (func (export "call_tget_tid") (result (;tid;) i32)
    (ttry (result i32) ((tcall $tget_tid)) (else (drop) (i32.const -2)))
  )

  (func (export "get_next_lo_tid") (result (;tid;) i32)
    (call $next_lo_tid)
  )

  (func (export "get_next_hi_tid") (result (;tid;) i32)
    (call $next_hi_tid)
  )

  (tfunc (texport "tget_next_lo_tid") (result (;tid;) i32)
    (tcall $tnext_lo_tid)
  )

  (tfunc (texport "tget_next_hi_tid") (result (;tid;) i32)
    (tcall $tnext_hi_tid)
  )

  (func $do_run_as_tid (export "do_run_as_tid")
    (param $tid i32) (param $func tfuncref) (param $arg tanyref)
    (result (;ok;) i32  (;result;) tanyref)
    (ttry (result i32 tanyref)
      ((tcall $trun_as (local.get $tid) (local.get $func) (local.get $arg)))
      (else (tref.null tany))
    )
  )

  (tfunc $tdo_run_as_tid (texport "tdo_run_as_tid")
    (param $tid i32) (param $func tfuncref) (param $arg tanyref)
    (result (;ok;) i32  (;result;) tanyref)
    (tcall $trun_as (local.get $tid) (local.get $func) (local.get $arg))
  )

  (tfunc $tdo_run_identity_as_tid_i32 (texport "trun_identity_as_tid_i32")
    (param $tid i32) (param $int i32)
    (result (;ok;) i32  (;result;) i32)
    (local $arg (tref tany))
    (tcall $tdo_run_as_tid (local.get $tid) (ttable.get (i32.const 0)) (tref.ti31 (local.get $int)))
    (block $l (param tanyref) (result (tref ti31))
      (br_on_tcast $l tanyref (tref ti31))
      (drop)
      (tref.ti31 (i32.const -1))
    )
    (ti31.get_s)
    (tcall $tabort_txn (local.get $tid))
    (drop)
  )

  (tfunc $tdo_run_tglobal_get_as_tid (texport "trun_tglobal_get_as_tid")
    (param $tid i32)
    (result (;ok;) i32  (;value;) i32  (;abort ok;) i32)
    (local (tref tany))
    (tcall $tdo_run_as_tid (local.get $tid) (ttable.get (i32.const 1)) (tref.null tany))
    (block $l (param tanyref) (result (tref ti31))
      (br_on_tcast $l tanyref (tref ti31))
      (drop)
      (tref.ti31 (i32.const -2))
    )
    (ti31.get_s)
    (tcall $tabort_txn (local.get $tid))
  )

  (tfunc $tdo_run_tglobal_set_as_tid (texport "trun_tglobal_set_as_tid")
    (param $tid i32) (param $value i32) (param $commit i32)
    (result (;ok;) i32  (;commit/abort info;) i32  (;value at end;) i32)
    (local (tref tany))
    (tcall $tdo_run_as_tid (local.get $tid) (ttable.get (i32.const 2)) (tref.ti31 (local.get $value)))
    (drop)
    (if (param i32) (result i32 i32)
      (local.get $commit)
      (then (tcall $tcommit_txn (local.get $tid))
            (i32.add))
      (else (tcall $tabort_txn (local.get $tid))
      )
    )
    (tglobal.get $tg)
  )
)

(assert_return (invoke "get_tid") (i32.const 0))
(assert_return (tinvoke "tget_tid") (i32.const 10001))
(assert_return (invoke "call_tget_tid") (i32.const 10002))

(assert_return (invoke "get_next_lo_tid") (i32.const 1))
(assert_return (tinvoke "tget_next_lo_tid") (i32.const 2))
(assert_return (invoke "get_next_hi_tid") (i32.const 100001))
(assert_return (tinvoke "tget_next_hi_tid") (i32.const 100002))

(assert_return (tinvoke "trun_identity_as_tid_i32" (i32.const 17) (i32.const 2)) (i32.const 1) (i32.const 2))
(assert_return (tinvoke "trun_tglobal_get_as_tid" (i32.const 18)) (i32.const 1) (i32.const 10) (i32.const 1))
(assert_return (tinvoke "trun_tglobal_set_as_tid" (i32.const 17) (i32.const 100) (i32.const 0))
               (i32.const 1) (i32.const 1) (i32.const 10))
(assert_return (tinvoke "trun_tglobal_set_as_tid" (i32.const 17) (i32.const 100) (i32.const 1))
               (i32.const 1) (i32.const 2) (i32.const 100))
