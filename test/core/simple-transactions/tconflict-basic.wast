(module

  (type $tai (tarray i32))
  (type $gen_tfunc (tfunc (param tanyref) (result tanyref)))
  (type $tstr (tstruct (field (mut i32))))
  (type $tarr (tarray (mut i32)))


  (func $print_i32 (import "spectest" "print_i32") (param $val i32))
  (func $current_tid (import "spectest" "current_tid") (result (;tid;) i32))
  (tfunc $tprint_i32 (import "spectest" "tprint_i32") (param $val i32))
  (tfunc $tcurrent_tid (import "spectest" "tcurrent_tid") (result (;tid;) i32))

  (func $next_lo_tid (import "spectest" "next_lo_tid") (result (;tid;) i32))
  (func $next_hi_tid (import "spectest" "next_hi_tid") (result (;tid;) i32))
  (tfunc $tnext_lo_tid (import "spectest" "tnext_lo_tid") (result (;tid;) i32))
  (tfunc $tnext_hi_tid (import "spectest" "tnext_hi_tid") (result (;tid;) i32))

  (func $ttable_granule_size (import "spectest" "ttable_granule_size") (result i32))
  (tfunc $tttable_granule_size (import "spectest" "tttable_granule_size") (result i32))

  (func $tmemory_granule_size (import "spectest" "tmemory_granule_size") (result i32))
  (tfunc $ttmemory_granule_size (import "spectest" "ttmemory_granule_size") (result i32))

  (func $run_as (import "spectest" "run_as_tid")
    (param $tid i32) (param $func tfuncref) (param $arg tanyref)
    (result (;code;) i32  (;result;) tanyref)
    ;; result code meanings:
    ;; 0: all went well
    ;; 1: transaction failed (e.g., conflict)
    ;; 2: tid is not different from current
    ;; 3: argument type mismatch
    ;; 4: result type mismatch
  )
  (tfunc $trun_as (import "spectest" "trun_as_tid")
    (param $tid i32) (param $func tfuncref) (param $arg tanyref)
    (result (;code;) i32  (;result;) tanyref)
    ;; result code meanings:
    ;; 0: all went well
    ;; 1: transaction failed (e.g., conflict)
    ;; 2: tid is not different from current
    ;; 3: argument type mismatch
    ;; 4: result type mismatch
  )

  (func $abort_txn (import "spectest" "abort_txn")
    (param $tid i32) (result (;code;) i32)
    ;; result code meanings:
    ;; 0: tid was around so abort was run
    ;; 2: tid was not around
    ;; 3: argument type mismatch
  )

  (tfunc $tabort_txn (import "spectest" "tabort_txn")
    (param $tid i32) (result (;code;) i32)
    ;; result code meanings:
    ;; 0: tid was around so abort was run
    ;; 2: tid was not around
    ;; 3: argument type mismatch
  )

  (tfunc $tcommit_txn (import "spectest" "tcommit_txn")
    (param $tid i32) (result (;code;) i32)
    ;; result code meanings:
    ;; 0: tid was around and commit was successful
    ;; 1: tid was around but commit failed
    ;; 2: tid was not around
    ;; 3: argument type mismatch
  )

  ;; This is taken from Marsaglia on the Internet.
  ;; It's a reasonable sequence generator, but for crypto.
  ;; You can grab some bits from the lower part for generating
  ;; data to store / compare in tests.
  (func $next_rand
    ;; requirement: low 32 bits not all 0
    (param $oldval i64)
    (result (; x in upper 32 bits, new y in lower 32 bits ;) i64)
    (local $x i32)
    (local $y i32)

    (local.get $oldval)
    (i32.wrap_i64)
    (local.set $y)

    (local.get $oldval)
    (i64.const 32)
    (i64.shr_u)
    (i32.wrap_i64)
    (local.set $x)

    (local.get $x) (i32.const 69069) (i32.mul)
    (i32.const 123) (i32.add)
    (local.set $x)

    (local.get $y)
    (local.get $y)
    (i32.const 13)
    (i32.shl)
    (i32.xor)
    (local.set $y)

    (local.get $y)
    (local.get $y)
    (i32.const 17)
    (i32.shr_u)
    (i32.xor)
    (local.set $y)

    (local.get $y)
    (local.get $y)
    (i32.const  5)
    (i32.shl)
    (i32.xor)
    (local.set $y)

    (local.get $x)
    (local.get $y)
    (i32.add)
    (i64.extend_i32_u)

    (local.get $x)
    (i64.extend_i32_u)
    (i64.const 32)
    (i64.shl)

    (i64.add)
    )

  ;; This is taken from Marsaglia on the Internet.
  ;; It's a reasonable sequence generator, but for crypto.
  ;; You can grab some bits from the lower part for generating
  ;; data to store / compare in tests.
  (tfunc $tnext_rand
    ;; requirement: low 32 bits not all 0
    (param $oldval i64)
    (result (; x in upper 32 bits, new y in lower 32 bits ;) i64)
    (local $x i32)
    (local $y i32)

    (local.get $oldval)
    (i32.wrap_i64)
    (local.set $y)

    (local.get $oldval)
    (i64.const 32)
    (i64.shr_u)
    (i32.wrap_i64)
    (local.set $x)

    (local.get $x) (i32.const 69069) (i32.mul)
    (i32.const 123) (i32.add)
    (local.set $x)

    (local.get $y)
    (local.get $y)
    (i32.const 13)
    (i32.shl)
    (i32.xor)
    (local.set $y)

    (local.get $y)
    (local.get $y)
    (i32.const 17)
    (i32.shr_u)
    (i32.xor)
    (local.set $y)

    (local.get $y)
    (local.get $y)
    (i32.const  5)
    (i32.shl)
    (i32.xor)
    (local.set $y)

    (local.get $x)
    (local.get $y)
    (i32.add)
    (i64.extend_i32_u)

    (local.get $x)
    (i64.extend_i32_u)
    (i64.const 32)
    (i64.shl)

    (i64.add)
    )

  (tglobal $tg  (mut i32) (i32.const 10))
  (tglobal $tg2 (mut i32) (i32.const 20))

  (tglobal $ts1 (tref $tstr) (tstruct.new $tstr (i32.const 10)))
  (tglobal $ts2 (tref $tstr) (tstruct.new $tstr (i32.const 20)))

  (tglobal $ta1 (tref $tarr) (tarray.new_fixed $tarr 1 (i32.const 10)))
  (tglobal $ta2 (tref $tarr) (tarray.new_fixed $tarr 1 (i32.const 20)))

  (tfunc $id_func (param $arg tanyref) (result (;result;) tanyref)
    ;; identity function
    (local.get $arg)
  )

  (tfunc $tglobal_get_func (param $arg tanyref) (result (;result;) tanyref)
    ;; get of a tglobal, arg is ignored
    (tref.ti31 (tglobal.get $tg))
  )

  (tfunc $tglobal_set_func (param $arg tanyref) (result (;result;) tanyref)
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

  (tfunc $tglobal_get_generic (param $arg tanyref) (result (;result;) tanyref)
    ;; get of a tglobal: arg is generic (array of i32: addr, len, value)
    (local $arr (tref read $tai))
    (local.get $arg)
    (block $l1 (param tanyref) (result (tref $tai))
      (br_on_tcast $l1 tanyref (tref $tai))
      (drop)
      (tarray.new_fixed $tai 3 (i32.const 0) (i32.const 0) (i32.const -1))
    )
    (tref.cast_read)
    (local.set $arr)
    (if (result i32)
        (tarray.get $tai (local.get $arr) (i32.const 0)) (i32.eqz)
      (then (tglobal.get $tg ))
      (else (tglobal.get $tg2))
    )
    (if (result i32)
        (tarray.get $tai (local.get $arr) (i32.const 0)) (i32.eqz)
        (tarray.get $tai (local.get $arr) (i32.const 1)) (i32.const 1) (i32.gt_s)
        (i32.and)
      (then (tglobal.get $tg2))
      (else (i32.const 0))
    )
    (i32.add)
    (tref.ti31)
  )

   (tfunc $tglobal_set_generic (param $arg tanyref) (result (;result;) tanyref)
    ;; set of a tglobal: arg is generic (array of i32: addr, len, value)
    (local $temp i32)
    (local $arr (tref read $tai))
    (local.get $arg)
    (block $l1 (param tanyref) (result (tref $tai))
      (br_on_tcast $l1 tanyref (tref $tai))
      (drop)
      (tarray.new_fixed $tai 3 (i32.const 0) (i32.const 0) (i32.const -1))
    )
    (tref.cast_read)
    (local.tee $arr)
    (tarray.get $tai (i32.const 2))
    (local.tee $temp)
    (if (param i32)
        (tarray.get $tai (local.get $arr) (i32.const 0)) (i32.eqz)
      (then (tglobal.set $tg ))
      (else (tglobal.set $tg2))
    )
    (tref.ti31 (local.get $temp))  ;; just to return *something*
  )

  (tfunc $tglobal_get_then_set_to_generic (param $arg tanyref) (result (;result;) tanyref)
    ;; set of a tglobal: arg is generic (array of i32: addr, len, value)
    (local $temp i32)
    (local $arr (tref read $tai))
    (local.get $arg)
    (block $l1 (param tanyref) (result (tref $tai))
      (br_on_tcast $l1 tanyref (tref $tai))
      (drop)
      (tarray.new_fixed $tai 3 (i32.const 0) (i32.const 0) (i32.const -1))
    )
    (tref.cast_read)
    (local.set $arr)
    (if (tarray.get $tai (local.get $arr) (i32.const 0)) (i32.eqz)
      (then
        (tglobal.get $tg2)
        (local.tee $temp)
        (tglobal.set $tg))
      (else
        (tglobal.get $tg)
        (local.tee $temp)
        (tglobal.set $tg2))
    )
    (tref.ti31 (local.get $temp))  ;; just to the value copied
  )

  (tfunc $tstruct_read_func (param $arg tanyref) (result (;result;) tanyref)
    (local $arr (tref read $tai))
    (local.get $arg)
    (block $l1 (param tanyref) (result (tref $tai))
      (br_on_tcast $l1 tanyref (tref $tai))
      (drop)
      (tarray.new_fixed $tai 3 (i32.const 0) (i32.const 0) (i32.const -1))
    )
    (tref.cast_read)
    (local.set $arr)
    (if (result (tref $tstr))
        (tarray.get $tai (local.get $arr) (i32.const 0)) (i32.eqz)
      (then
        (tglobal.get $ts1))
      (else
        (tglobal.get $ts2))
    )
    (tref.cast_read)
    (tstruct.get $tstr 0)
    (tref.ti31)
  )

  (tfunc $tstruct_write_func (param $arg tanyref) (result (;result;) tanyref)
    (local $arr (tref read $tai))
    (local $str (tref write $tstr))
    (local.get $arg)
    (block $l1 (param tanyref) (result (tref $tai))
      (br_on_tcast $l1 tanyref (tref $tai))
      (drop)
      (tarray.new_fixed $tai 3 (i32.const 0) (i32.const 0) (i32.const -1))
    )
    (tref.cast_read)
    (local.set $arr)
    (if (result (tref $tstr))
        (tarray.get $tai (local.get $arr) (i32.const 0)) (i32.eqz)
      (then
        (tglobal.get $ts1))
      (else
        (tglobal.get $ts2))
    )
    (tref.cast_write)
    (local.tee $str)
    (tarray.get $tai (local.get $arr) (i32.const 2))
    (tstruct.set $tstr 0)
    (tref.ti31 (tstruct.get $tstr 0 (local.get $str)))
  )

  (tfunc $tarray_read_func (param $arg tanyref) (result (;result;) tanyref)
    (local $arr (tref read $tai))
    (local.get $arg)
    (block $l1 (param tanyref) (result (tref $tai))
      (br_on_tcast $l1 tanyref (tref $tai))
      (drop)
      (tarray.new_fixed $tai 3 (i32.const 0) (i32.const 0) (i32.const -1))
    )
    (tref.cast_read)
    (local.set $arr)
    (if (result (tref $tarr))
        (tarray.get $tai (local.get $arr) (i32.const 0)) (i32.eqz)
      (then
        (tglobal.get $ta1))
      (else
        (tglobal.get $ta2))
    )
    (tref.cast_read)
    (tarray.get $tarr (i32.const 0))
    (tref.ti31)
  )

  (tfunc $tarray_write_func (param $arg tanyref) (result (;result;) tanyref)
    (local $arr (tref read $tai))
    (local $arr2 (tref write $tarr))
    (local.get $arg)
    (block $l1 (param tanyref) (result (tref $tai))
      (br_on_tcast $l1 tanyref (tref $tai))
      (drop)
      (tarray.new_fixed $tai 3 (i32.const 0) (i32.const 0) (i32.const -1))
    )
    (tref.cast_read)
    (local.set $arr)
    (if (result (tref $tarr))
        (tarray.get $tai (local.get $arr) (i32.const 0)) (i32.eqz)
      (then
        (tglobal.get $ta1))
      (else
        (tglobal.get $ta2))
    )
    (tref.cast_write)
    (local.tee $arr2)
    (i32.const 0)
    (tarray.get $tai (local.get $arr) (i32.const 2))
    (tarray.set $tarr)
    (tref.ti31 (tarray.get $tarr (local.get $arr2) (i32.const 0)))
  )

  (tfunc $tarrstr_read_func (param $arg tanyref) (result (;result;) tanyref)
    (local $arr (tref read $tai))
    (local.get $arg)
    (block $l1 (param tanyref) (result (tref $tai))
      (br_on_tcast $l1 tanyref (tref $tai))
      (drop)
      (tarray.new_fixed $tai 3 (i32.const 0) (i32.const 0) (i32.const -1))
    )
    (tref.cast_read)
    (local.set $arr)
    (if (result (tref ti31))
        (tarray.get $tai (local.get $arr) (i32.const 0)) (i32.eqz)
      (then
        (tglobal.get $ta1)
        (tref.cast_read)
        (tref.ti31 (tarray.get $tarr (i32.const 0))))
      (else
        (tglobal.get $ts2)
        (tref.cast_read)
        (tref.ti31 (tstruct.get $tstr 0)))
    )
  )

  (tfunc $tarrstr_write_func (param $arg tanyref) (result (;result;) tanyref)
    (local $arr (tref read $tai))
    (local $str (tref write $tstr))
    (local $arr2 (tref write $tarr))
    (local.get $arg)
    (block $l1 (param tanyref) (result (tref $tai))
      (br_on_tcast $l1 tanyref (tref $tai))
      (drop)
      (tarray.new_fixed $tai 3 (i32.const 0) (i32.const 0) (i32.const -1))
    )
    (tref.cast_read)
    (local.set $arr)
    (if (result (tref ti31))
        (tarray.get $tai (local.get $arr) (i32.const 0)) (i32.eqz)
      (then
        (tglobal.get $ta1)
        (tref.cast_write)
        (local.tee $arr2)
        (i32.const 0)
        (tarray.get $tai (local.get $arr) (i32.const 2))
        (tarray.set $tarr)
        (tref.ti31 (tarray.get $tarr (local.get $arr2) (i32.const 0))))
      (else
        (tglobal.get $ts2)
        (tref.cast_write)
        (local.tee $str)
        (tarray.get $tai (local.get $arr) (i32.const 2))
        (tstruct.set $tstr 0)
        (tref.ti31 (tstruct.get $tstr 0 (local.get $str))))
    )
  )

  (table $ttab0 12 tfuncref)
  (elem (table $ttab0) (i32.const 0) tfuncref
   (item tref.tfunc $id_func)
   (item tref.tfunc $tglobal_get_func)
   (item tref.tfunc $tglobal_set_func)
   (item tref.tfunc $tglobal_get_generic)
   (item tref.tfunc $tglobal_set_generic)
   (item tref.tfunc $tglobal_get_then_set_to_generic)
   (item tref.tfunc $tstruct_read_func)
   (item tref.tfunc $tstruct_write_func)
   (item tref.tfunc $tarray_read_func)
   (item tref.tfunc $tarray_write_func)
   (item tref.tfunc $tarrstr_read_func)
   (item tref.tfunc $tarrstr_write_func)
  )

  (func (export "abort_txn")
    (param $tid i32)
    (result  (;well-formed;) i32)
    (call $abort_txn (local.get $tid))
  )

  (tfunc $tget_tglobal (export "tget_tglobal")
    (result i32)
    (tglobal.get $tg)
  )

  (tfunc $tset_tglobal (export "tset_tglobal")
    (param $value i32)
    (tglobal.set $tg (local.get $value))
  )

  (tfunc $tset_tglobal_both (export "tset_tglobal_both")
    (param $value1 i32)
    (param $value2 i32)
    (tglobal.set $tg (local.get $value1))
    (tglobal.set $tg2 (local.get $value2))
  )

  (tfunc $tset_tarray_tstruct_both (export "tset_tstruct_tarray_both")
    (param $value1 i32)
    (param $value2 i32)
    (tarray.set $tarr (tref.cast_write (tglobal.get $ta1)) (i32.const 0) (local.get $value1))
    (tstruct.set $tstr 0 (tref.cast_write (tglobal.get $ts1)) (local.get $value2))
  )

  (func (export "get_tid") (result (;tid;) i32)
    (call $current_tid)
  )

  (tfunc $tget_tid (export "tget_tid") (result (;tid;) i32)
    (tcall $tcurrent_tid)
  )

  (func (export "call_tget_tid") (result (;tid;) i32)
    (tblock (result i32) ((tcall $tget_tid)) (else (drop) (i32.const -2)))
  )

  (func (export "get_next_lo_tid") (result (;tid;) i32)
    (call $next_lo_tid)
  )

  (func (export "get_next_hi_tid") (result (;tid;) i32)
    (call $next_hi_tid)
  )

  (tfunc (export "tget_next_lo_tid") (result (;tid;) i32)
    (tcall $tnext_lo_tid)
  )

  (tfunc (export "tget_next_hi_tid") (result (;tid;) i32)
    (tcall $tnext_hi_tid)
  )

  (func $do_run_as_tid (export "do_run_as_tid")
    (param $tid i32) (param $func tfuncref) (param $arg tanyref)
    (result (;ok;) i32  (;result;) tanyref)
    (tblock (result i32 tanyref)
      ((tcall $trun_as (local.get $tid) (local.get $func) (local.get $arg)))
      (else (tref.null tany))
    )
  )

  (tfunc $tdo_run_as_tid (export "tdo_run_as_tid")
    (param $tid i32) (param $func tfuncref) (param $arg tanyref)
    (result (;ok;) i32  (;result;) tanyref)
    (tcall $trun_as (local.get $tid) (local.get $func) (local.get $arg))
  )

  (tfunc $tdo_run_identity_as_tid_i32 (export "trun_identity_as_tid_i32")
    (param $use_lo i32) (param $int i32)
    (result (;ok;) i32  (;result;) i32)
    (local $tid i32)
    (if (result i32)
      (local.get $use_lo)
      (then (tcall $tnext_lo_tid))
      (else (tcall $tnext_hi_tid)))
    (local.set $tid)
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

  (tfunc $tdo_run_tglobal_get_as_tid (export "trun_tglobal_get_as_tid")
    (param $use_lo i32)
    (result (;ok;) i32  (;value;) i32  (;abort ok;) i32)
    (local $tid i32)
    (if (result i32)
      (local.get $use_lo)
      (then (tcall $tnext_lo_tid))
      (else (tcall $tnext_hi_tid)))
    (local.set $tid)
    (tcall $tdo_run_as_tid (local.get $tid) (ttable.get (i32.const 1)) (tref.null tany))
    (block $l (param tanyref) (result (tref ti31))
      (br_on_tcast $l tanyref (tref ti31))
      (drop)
      (tref.ti31 (i32.const -2))
    )
    (ti31.get_s)
    (tcall $tabort_txn (local.get $tid))
  )

  (tfunc $tdo_run_tglobal_set_as_tid (export "trun_tglobal_set_as_tid")
    (param $use_lo i32) (param $value i32) (param $commit i32)
    (result  (;ok;) i32  (;commit/abort info;) i32  (;value at end;) i32)
    (local $tid i32)
    (if (result i32)
      (local.get $use_lo)
      (then (tcall $tnext_lo_tid))
      (else (tcall $tnext_hi_tid)))
    (local.set $tid)
    (tcall $tdo_run_as_tid (local.get $tid) (ttable.get (i32.const 2)) (tref.ti31 (local.get $value)))
    (drop)
    (if (param i32) (result i32 i32)
      (local.get $commit)
      (then (tcall $tcommit_txn (local.get $tid)))
      (else (tcall $tabort_txn  (local.get $tid))
      )
    )
    (tglobal.get $tg)
  )

  (tfunc $ttable_get (param $which i32) (result tfuncref)
    (ttable.get (local.get $which))
  )

  (func $do_general_conflict_test (export "general_conflict_test")
    ;; declare parameters with names
    (param $fst_lo i32)
    (param $fst_fidx i32) (param $fst_addr i32) (param $fst_len i32) (param $fst_value i32)
    (param $snd_fidx i32) (param $snd_addr i32) (param $snd_len i32) (param $snd_value i32)
    (param $commit_snd i32)
    (param $lst_fidx i32) (param $lst_addr i32) (param $lst_len i32) (param $lst_value i32)

    ;; declare results, with description in a comment
    (result  (;first return value        ;) i32
             (;first update result code  ;) i32
             (;first commit result code  ;) i32
             (;second return value       ;) i32
             (;second update result code ;) i32
             (;second commit/abort code  ;) i32
             (;last return value         ;) i32
             (;last result code          ;) i32)

    ;; declare locals
    (local $ftid i32)
    (local $farg (tref $tai))
    (local $fretval i32)
    (local $fcode1 i32)
    (local $fcode2 i32)

    (local $stid i32)
    (local $sarg (tref $tai))
    (local $sretval i32)
    (local $scode1 i32)
    (local $scode2 i32)

    (local $larg (tref $tai))
    (local $lretval i32)
    (local $lcode i32)

    ;; create tarray objects for passing addr/len/value to functions
    (tarray.new_fixed $tai 3 (local.get $fst_addr) (local.get $fst_len) (local.get $fst_value))
    (local.set $farg)

    (tarray.new_fixed $tai 3 (local.get $snd_addr) (local.get $snd_len) (local.get $snd_value))
    (local.set $sarg)

    (tarray.new_fixed $tai 3 (local.get $lst_addr) (local.get $lst_len) (local.get $lst_value))
    (local.set $larg)

    ;; obtain transaction ids
    (if (result i32 i32)
      (local.get $fst_lo)
      (then (tcall $tnext_lo_tid)
            (tcall $tnext_hi_tid))
      (else (tcall $tnext_hi_tid)
            (tcall $tnext_lo_tid)))
    (local.set $stid)
    (local.set $ftid)

    ;; run the first function
    (tblock
      (result i32 (tref ti31))
      ((tcall $tdo_run_as_tid (local.get $ftid) (ttable.get (local.get $fst_fidx)) (local.get $farg))
       (block $l (param tanyref) (result (tref ti31))
         (br_on_tcast $l tanyref (tref ti31))
         (drop)
         (tref.ti31 (i32.const -1))
       )
      )
      (else
        (drop)
        (i32.const 9)
        (tref.ti31 (i32.const -1))
      )
    )
    (ti31.get_s)
    (local.set $fretval)
    (local.set $fcode1)

    ;; run the second function
    (local.set $sretval (i32.const -1))
    (local.set $scode1  (i32.const  0))
    (tblock
      ((tcall $tdo_run_as_tid (local.get $stid) (ttable.get (local.get $snd_fidx)) (local.get $sarg))
       (block $l (param tanyref) (result (tref ti31))
         (br_on_tcast $l tanyref (tref ti31))
         (drop)
         (tref.ti31 (i32.const -1))
       )
       (ti31.get_s)
       (local.set $sretval)
       (local.set $scode1)
      )
      (else (drop)
            (local.set $scode1 (i32.const 9))
      ))

    ;; try to commit the first txn
    (tcall $tcommit_txn (local.get $ftid))
    (local.set $fcode2)

    ;; try to commit/abort the second txn
    (if (result i32)
      (local.get $commit_snd)
      (then (tcall $tcommit_txn (local.get $stid)))
      (else (tcall $tabort_txn  (local.get $stid)))
    )
    (local.set $scode2)

    ;; call the last function
    (tblock
      ((tcall_ref $gen_tfunc (local.get $larg) (tref.cast (tref $gen_tfunc) (ttable.get (local.get $lst_fidx))))
       (block $l (param tanyref) (result (tref ti31))
         (br_on_tcast $l tanyref (tref ti31))
         (drop)
         (tref.ti31 (i32.const -1))
       )
       (ti31.get_s)
       (local.set $lretval)
       (local.set $lcode (i32.const 0))
      )
      (else (drop)
            (local.set $lretval (i32.const -1))
            (local.set $lcode (i32.const 9))
      )
    )

    ;; push the results
    (local.get $fretval)
    (local.get $fcode1)
    (local.get $fcode2)

    (local.get $sretval)
    (local.get $scode1)
    (local.get $scode2)

    (local.get $lretval)
    (local.get $lcode)
  )
)

(assert_return (invoke "get_tid") (i32.const 0))
(assert_return (tinvoke "tget_tid") (i32.const 10001))
(assert_return (invoke "call_tget_tid") (i32.const 10002))

(assert_return (invoke "get_next_lo_tid") (i32.const 1))
(assert_return (invoke "abort_txn" (i32.const 1)) (i32.const 0))
(assert_return (tinvoke "tget_next_lo_tid") (i32.const 2))
(assert_return (invoke "abort_txn" (i32.const 2)) (i32.const 0))
(assert_return (invoke "get_next_hi_tid") (i32.const 100001))
(assert_return (invoke "abort_txn" (i32.const 100001)) (i32.const 0))
(assert_return (tinvoke "tget_next_hi_tid") (i32.const 100002))
(assert_return (invoke "abort_txn" (i32.const 100002)) (i32.const 0))

(assert_return (tinvoke "trun_identity_as_tid_i32" (i32.const 0) (i32.const 2)) (i32.const 0) (i32.const 2))
(assert_return (tinvoke "trun_identity_as_tid_i32" (i32.const 1) (i32.const 2)) (i32.const 0) (i32.const 2))

(assert_return (tinvoke "trun_tglobal_get_as_tid" (i32.const 0)) (i32.const 0) (i32.const 10) (i32.const 0))
(assert_return (tinvoke "trun_tglobal_get_as_tid" (i32.const 1)) (i32.const 0) (i32.const 10) (i32.const 0))

(assert_return (tinvoke "trun_tglobal_set_as_tid" (i32.const 1) (i32.const 100) (i32.const 0))
               (i32.const 0) (i32.const 0) (i32.const 10))
(assert_return (tinvoke "trun_tglobal_set_as_tid" (i32.const 0) (i32.const 100) (i32.const 0))
               (i32.const 0) (i32.const 0) (i32.const 10))
(assert_return (tinvoke "trun_tglobal_set_as_tid" (i32.const 1) (i32.const 100) (i32.const 1))
               (i32.const 0) (i32.const 0) (i32.const 100))
(assert_return (tinvoke "trun_tglobal_set_as_tid" (i32.const 0) (i32.const 200) (i32.const 1))
               (i32.const 0) (i32.const 0) (i32.const 200))

;; conflict test, same tglobal, write/write

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 101)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 201)
                 (i32.const 0)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 101) (i32.const 0) (i32.const 2)
               (i32.const 201) (i32.const 0) (i32.const 0)
               (i32.const 200) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 101)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 201)
                 (i32.const 1)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 101) (i32.const 0) (i32.const 2)
               (i32.const 201) (i32.const 0) (i32.const 0)
               (i32.const 201) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 102)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 202)
                 (i32.const 0)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 102) (i32.const 0) (i32.const 0)
               (i32.const  -1) (i32.const 1) (i32.const 2)
               (i32.const 102) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 103)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 203)
                 (i32.const 1)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 103) (i32.const 0) (i32.const 0)
               (i32.const  -1) (i32.const 1) (i32.const 2)
               (i32.const 103) (i32.const 0))


;; conflict test, same tglobal, read/write

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const   0)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 204)
                 (i32.const 0)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 103) (i32.const 0) (i32.const 1)
               (i32.const 204) (i32.const 0) (i32.const 0)
               (i32.const 103) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const   0)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 205)
                 (i32.const 1)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 103) (i32.const 0) (i32.const 1)
               (i32.const 205) (i32.const 0) (i32.const 0)
               (i32.const 205) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const   0)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 206)
                 (i32.const 0)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 205) (i32.const 0) (i32.const 1)
               (i32.const 206) (i32.const 0) (i32.const 0)
               (i32.const 205) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const   0)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 207)
                 (i32.const 1)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 205) (i32.const 0) (i32.const 1)
               (i32.const 207) (i32.const 0) (i32.const 0)
               (i32.const 207) (i32.const 0))


;; conflict test, same tglobal, write/read

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 208)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const   0)
                 (i32.const 0)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 208) (i32.const 0) (i32.const 2)
               (i32.const 207) (i32.const 0) (i32.const 0)
               (i32.const 207) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 209)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const   0)
                 (i32.const 1)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 209) (i32.const 0) (i32.const 2)
               (i32.const 207) (i32.const 0) (i32.const 0)
               (i32.const 207) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 210)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const   0)
                 (i32.const 0)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 210) (i32.const 0) (i32.const 0)
               (i32.const  -1) (i32.const 1) (i32.const 2)
               (i32.const 210) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 211)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const   0)
                 (i32.const 1)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 211) (i32.const 0) (i32.const 0)
               (i32.const  -1) (i32.const 1) (i32.const 2)
               (i32.const 211) (i32.const 0))


;; conflict test, same tglobal, read/read (i.e., no conflicts)

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 0)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 211) (i32.const 0) (i32.const 0)
               (i32.const 211) (i32.const 0) (i32.const 0)
               (i32.const 211) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 1)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 211) (i32.const 0) (i32.const 0)
               (i32.const 211) (i32.const 0) (i32.const 0)
               (i32.const 211) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 0)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 211) (i32.const 0) (i32.const 0)
               (i32.const 211) (i32.const 0) (i32.const 0)
               (i32.const 211) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 1)
                 ;; global_get
                 (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 211) (i32.const 0) (i32.const 0)
               (i32.const 211) (i32.const 0) (i32.const 0)
               (i32.const 211) (i32.const 0))

;; conflict test, diff tglobals, write/write

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 101)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 1) (i32.const 0) (i32.const 201)
                 (i32.const 0)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 2) (i32.const 0) )
               (i32.const 101) (i32.const 0) (i32.const 0)
               (i32.const 201) (i32.const 0) (i32.const 0)
               (i32.const 121) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 101)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 1) (i32.const 0) (i32.const 201)
                 (i32.const 1)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 2) (i32.const 0) )
               (i32.const 101) (i32.const 0) (i32.const 0)
               (i32.const 201) (i32.const 0) (i32.const 0)
               (i32.const 302) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 102)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 1) (i32.const 0) (i32.const 202)
                 (i32.const 0)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 2) (i32.const 0) )
               (i32.const 102) (i32.const 0) (i32.const 0)
               (i32.const 202) (i32.const 0) (i32.const 0)
               (i32.const 303) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 103)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 1) (i32.const 0) (i32.const 203)
                 (i32.const 1)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 2) (i32.const 0) )
               (i32.const 103) (i32.const 0) (i32.const 0)
               (i32.const 203) (i32.const 0) (i32.const 0)
               (i32.const 306) (i32.const 0))


;; conflict test, diff tglobals, read/write

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 0) (i32.const   0)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 1) (i32.const 0) (i32.const 204)
                 (i32.const 0)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 2) (i32.const 0) )
               (i32.const 103) (i32.const 0) (i32.const 0)
               (i32.const 204) (i32.const 0) (i32.const 0)
               (i32.const 306) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 0) (i32.const   0)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 1) (i32.const 0) (i32.const 205)
                 (i32.const 1)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 2) (i32.const 0) )
               (i32.const 103) (i32.const 0) (i32.const 0)
               (i32.const 205) (i32.const 0) (i32.const 0)
               (i32.const 308) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 0) (i32.const   0)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 1) (i32.const 0) (i32.const 206)
                 (i32.const 0)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 2) (i32.const 0) )
               (i32.const 103) (i32.const 0) (i32.const 0)
               (i32.const 206) (i32.const 0) (i32.const 0)
               (i32.const 308) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 0) (i32.const   0)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 1) (i32.const 0) (i32.const 207)
                 (i32.const 1)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 2) (i32.const 0) )
               (i32.const 103) (i32.const 0) (i32.const 0)
               (i32.const 207) (i32.const 0) (i32.const 0)
               (i32.const 310) (i32.const 0))


;; conflict test, diff tglobals, write/read

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 208)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 1) (i32.const 0) (i32.const   0)
                 (i32.const 0)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 2) (i32.const 0) )
               (i32.const 208) (i32.const 0) (i32.const 0)
               (i32.const 207) (i32.const 0) (i32.const 0)
               (i32.const 415) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 209)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 1) (i32.const 0) (i32.const   0)
                 (i32.const 1)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 2) (i32.const 0) )
               (i32.const 209) (i32.const 0) (i32.const 0)
               (i32.const 207) (i32.const 0) (i32.const 0)
               (i32.const 416) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 210)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 1) (i32.const 0) (i32.const   0)
                 (i32.const 0)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 2) (i32.const 0) )
               (i32.const 210) (i32.const 0) (i32.const 0)
               (i32.const 207) (i32.const 0) (i32.const 0)
               (i32.const 417) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; global_set_generic
                 (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 211)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 1) (i32.const 0) (i32.const   0)
                 (i32.const 1)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 2) (i32.const 0) )
               (i32.const 211) (i32.const 0) (i32.const 0)
               (i32.const 207) (i32.const 0) (i32.const 0)
               (i32.const 418) (i32.const 0))


;; conflict test, diff tglobals, read/read (i.e., no conflicts)

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 1) (i32.const 0) (i32.const 0)
                 (i32.const 0)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 2) (i32.const 0) )
               (i32.const 211) (i32.const 0) (i32.const 0)
               (i32.const 207) (i32.const 0) (i32.const 0)
               (i32.const 418) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 1) (i32.const 0) (i32.const 0)
                 (i32.const 1)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 2) (i32.const 0) )
               (i32.const 211) (i32.const 0) (i32.const 0)
               (i32.const 207) (i32.const 0) (i32.const 0)
               (i32.const 418) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 1) (i32.const 0) (i32.const 0)
                 (i32.const 0)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 2) (i32.const 0) )
               (i32.const 211) (i32.const 0) (i32.const 0)
               (i32.const 207) (i32.const 0) (i32.const 0)
               (i32.const 418) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 1) (i32.const 0) (i32.const 0)
                 (i32.const 1)
                 ;; global_get_generic
                 (i32.const 3) (i32.const 0) (i32.const 2) (i32.const 0) )
               (i32.const 211) (i32.const 0) (i32.const 0)
               (i32.const 207) (i32.const 0) (i32.const 0)
               (i32.const 418) (i32.const 0))

;; Interleaved access to different tglobals in concurrent transactions
;; First transaction reads from $tg and writes to $tg2
;; Second transaction reads from $tg2 and writes to $tg

(assert_return (tinvoke "tset_tglobal_both" (i32.const 100) (i32.const 300)))
(assert_return (invoke "general_conflict_test" (i32.const 0)
               ;; Read from $tg2, write to $tg
               (i32.const 5) (i32.const 0) (i32.const 0) (i32.const 0)
               ;; Read from $tg, write to $tg2
               (i32.const 5) (i32.const 1) (i32.const 0) (i32.const 0)
               (i32.const 1)
               ;; Final read from $tg to check final value
               (i32.const 3) (i32.const 0) (i32.const 0) (i32.const 0) )
             (i32.const 300) (i32.const 0) (i32.const 2)
             (i32.const 100) (i32.const 0) (i32.const 0)
             (i32.const 100) (i32.const 0))
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed

(assert_return (tinvoke "tset_tglobal_both" (i32.const 100) (i32.const 300)))
(assert_return (invoke "general_conflict_test" (i32.const 1)
               ;; Read from $tg2, write to $tg
               (i32.const 5) (i32.const 0) (i32.const 0) (i32.const 0)
               ;; Read from $tg, write to $tg2
               (i32.const 5) (i32.const 1) (i32.const 0) (i32.const 0)
               (i32.const 1)
               ;; Final read from $tg to check final value
               (i32.const 3) (i32.const 0) (i32.const 0) (i32.const 0) )
             (i32.const 300) (i32.const 0) (i32.const 0)
             ;; return null  Aborted      Not found, aborted       
             (i32.const -1) (i32.const 1) (i32.const 2)
             (i32.const 300) (i32.const 0))

(assert_return (tinvoke "tset_tglobal_both" (i32.const 100) (i32.const 300)))
(assert_return (invoke "general_conflict_test" (i32.const 1)
               ;; Read from $tg2, write to $tg
               (i32.const 5) (i32.const 0) (i32.const 0) (i32.const 0)
               ;; Read from $tg, write to $tg2
               (i32.const 5) (i32.const 1) (i32.const 0) (i32.const 0)
               (i32.const 1)
               ;; Final read from $tg to check final value
               (i32.const 3) (i32.const 0) (i32.const 0) (i32.const 0) )
             (i32.const 300) (i32.const 0) (i32.const 0)
             ;; return null  Aborted      Not found, aborted       
             (i32.const -1) (i32.const 1) (i32.const 2)
             (i32.const 300) (i32.const 0))

(assert_return (tinvoke "tset_tglobal_both" (i32.const 100) (i32.const 300)))
(assert_return (invoke "general_conflict_test" (i32.const 1)
               ;; Read from $tg2, write to $tg
               (i32.const 5) (i32.const 0) (i32.const 0) (i32.const 0)
               ;; Read from $tg, write to $tg2
               (i32.const 5) (i32.const 1) (i32.const 0) (i32.const 0)
               (i32.const 0)
               ;; Final read from $tg to check final value
               (i32.const 3) (i32.const 0) (i32.const 0) (i32.const 0) )
             (i32.const 300) (i32.const 0) (i32.const 0)
             ;; return null  Aborted      Not found, aborted       
             (i32.const -1) (i32.const 1) (i32.const 2)
             (i32.const 300) (i32.const 0))

(assert_return (tinvoke "tset_tglobal_both" (i32.const 100) (i32.const 300)))
(assert_return (invoke "general_conflict_test" (i32.const 1)
               ;; Read from $tg2, write to $tg
               (i32.const 5) (i32.const 0) (i32.const 0) (i32.const 0)
               ;; Read from $tg, write to $tg2
               (i32.const 5) (i32.const 1) (i32.const 0) (i32.const 0)
               (i32.const 0)
               ;; Final read from $tg to check final value
               (i32.const 3) (i32.const 0) (i32.const 0) (i32.const 0) )
             (i32.const 300) (i32.const 0) (i32.const 0)
             ;; return null  Aborted      Not found, aborted       
             (i32.const -1) (i32.const 1) (i32.const 2)
             (i32.const 300) (i32.const 0))
    
;; ==============================================================================
;; TStructs tests
;; ==============================================================================
;;
;; conflict test, same tstruct, read/read (i.e., no conflicts)

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 1)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 1)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0))

;; conflict test, same tstruct, read/write

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tstruct_write
                 (i32.const 7) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 1)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tstruct_write
                 (i32.const 7) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 1)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 1)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 11) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tstruct_write
                 (i32.const 7) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 1)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 11) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tstruct_write
                 (i32.const 7) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 1)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 1)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 11) (i32.const 0))

;; conflict test, same tstruct, write/read

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; tstruct_write
                 (i32.const 7) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 0) (i32.const 0) (i32.const 2)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 11) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; tstruct_write
                 (i32.const 7) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 1)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 0) (i32.const 0) (i32.const 2)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 11) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; tstruct_write
                 (i32.const 7) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 0) (i32.const 0) (i32.const 0)
               (i32.const -1) (i32.const 1) (i32.const 2)
               (i32.const 0) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; tstruct_write
                 (i32.const 7) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 1)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 0) (i32.const 0) (i32.const 0)
               (i32.const -1) (i32.const 1) (i32.const 2)
               (i32.const 0) (i32.const 0))

;; conflict test, same tstruct, write/write

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; tstruct_write
                 (i32.const 7) (i32.const 0) (i32.const 0) (i32.const 11)
                 ;; tstruct_write
                 (i32.const 7) (i32.const 0) (i32.const 0) (i32.const 12)
                 (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 2)
               (i32.const 12) (i32.const 0) (i32.const 0)
               (i32.const 0) (i32.const 0)) ;; ?
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; tstruct_write
                 (i32.const 7) (i32.const 0) (i32.const 0) (i32.const 11)
                 ;; tstruct_write
                 (i32.const 7) (i32.const 0) (i32.const 0) (i32.const 12)
                 (i32.const 1)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 2)
               (i32.const 12) (i32.const 0) (i32.const 0)
               (i32.const 12) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; tstruct_write
                 (i32.const 7) (i32.const 0) (i32.const 0) (i32.const 11)
                 ;; tstruct_write
                 (i32.const 7) (i32.const 0) (i32.const 0) (i32.const 12)
                 (i32.const 0)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const -1) (i32.const 1) (i32.const 2)
               (i32.const 11) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; tstruct_write
                 (i32.const 7) (i32.const 0) (i32.const 0) (i32.const 11)
                 ;; tstruct_write
                 (i32.const 7) (i32.const 0) (i32.const 0) (i32.const 12)
                 (i32.const 1)
                 ;; tstruct_read
                 (i32.const 6) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const -1) (i32.const 1) (i32.const 2)
               (i32.const 11) (i32.const 0))



;; ==============================================================================
;; TArray tests
;; ==============================================================================
;;
;; conflict test, same tarray, read/read (i.e., no conflicts)

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 1)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 1)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0))

;; conflict test, same tarray, read/write

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tarray_write
                 (i32.const 9) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 1)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tarray_write
                 (i32.const 9) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 1)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 1)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 11) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tarray_write
                 (i32.const 9) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 1)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 11) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tarray_write
                 (i32.const 9) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 1)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 1)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 11) (i32.const 0))

;; conflict test, same tarray, write/read

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; tarray_write
                 (i32.const 9) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 0) (i32.const 0) (i32.const 2)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 11) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; tarray_write
                 (i32.const 9) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 1)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 0) (i32.const 0) (i32.const 2)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 11) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; tarray_write
                 (i32.const 9) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 0) (i32.const 0) (i32.const 0)
               (i32.const -1) (i32.const 1) (i32.const 2)
               (i32.const 0) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; tarray_write
                 (i32.const 9) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 1)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 0) (i32.const 0) (i32.const 0)
               (i32.const -1) (i32.const 1) (i32.const 2)
               (i32.const 0) (i32.const 0))

;; conflict test, same tarray, write/write

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; tarray_write
                 (i32.const 9) (i32.const 0) (i32.const 0) (i32.const 11)
                 ;; tarray_write
                 (i32.const 9) (i32.const 0) (i32.const 0) (i32.const 12)
                 (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 2)
               (i32.const 12) (i32.const 0) (i32.const 0)
               (i32.const 0) (i32.const 0)) ;; ?
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; tarray_write
                 (i32.const 9) (i32.const 0) (i32.const 0) (i32.const 11)
                 ;; tarray_write
                 (i32.const 9) (i32.const 0) (i32.const 0) (i32.const 12)
                 (i32.const 1)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 2)
               (i32.const 12) (i32.const 0) (i32.const 0)
               (i32.const 12) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; tarray_write
                 (i32.const 9) (i32.const 0) (i32.const 0) (i32.const 11)
                 ;; tarray_write
                 (i32.const 9) (i32.const 0) (i32.const 0) (i32.const 12)
                 (i32.const 0)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const -1) (i32.const 1) (i32.const 2)
               (i32.const 11) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; tarray_write
                 (i32.const 9) (i32.const 0) (i32.const 0) (i32.const 11)
                 ;; tarray_write
                 (i32.const 9) (i32.const 0) (i32.const 0) (i32.const 12)
                 (i32.const 1)
                 ;; tarray_read
                 (i32.const 8) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const -1) (i32.const 1) (i32.const 2)
               (i32.const 11) (i32.const 0))


;; Mix array and struct and make sure they don't conflict
(tinvoke "tset_tstruct_tarray_both" (i32.const 10) (i32.const 20))
;; ==============================================================================
;; TArray and TStruct tests
;; ==============================================================================
;;
;; conflict test, read/read (i.e., no conflicts)

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 0)
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 1)
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 0)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0)
                 (i32.const 1)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0))


;; conflict test, same tarray, read/write

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; write
                 (i32.const 11) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 0)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 1)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 10) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; write
                 (i32.const 11) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 1)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 10) (i32.const 0) (i32.const 1)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 11) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; write
                 (i32.const 11) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 0)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 1)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 11) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; write
                 (i32.const 11) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 1)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 1)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 11) (i32.const 0))

;; conflict test, same tarray, write/read

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; write
                 (i32.const 11) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; tarray_read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 0)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 0) (i32.const 0) (i32.const 2)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 11) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; write
                 (i32.const 11) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 1)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 0) (i32.const 0) (i32.const 2)
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const 11) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; write
                 (i32.const 11) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 0)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 0) (i32.const 0) (i32.const 0)
               (i32.const -1) (i32.const 1) (i32.const 2)
               (i32.const 0) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; write
                 (i32.const 11) (i32.const 0) (i32.const 0) (i32.const 0)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 11)
                 (i32.const 1)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 0) (i32.const 0) (i32.const 0)
               (i32.const -1) (i32.const 1) (i32.const 2)
               (i32.const 0) (i32.const 0))

;; conflict test, same tarray, write/write

;; args are: fst get lo tid, fn idx for fst, start addr for fst, len for fst, value for fst,
;;                           fn idx for snd, start addr for snd, len for snd, value for snd, commit snd
;;                           fn idx for lst, start addr for lst, len for lst, value for lst
;; results are: fst retval, fst update code, fst c/a code,
;;              snd retval, snd update code, snd c/a code,
;;              lst retval, lst failed
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; write
                 (i32.const 11) (i32.const 0) (i32.const 0) (i32.const 11)
                 ;; write
                 (i32.const 11) (i32.const 0) (i32.const 0) (i32.const 12)
                 (i32.const 0)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 2)
               (i32.const 12) (i32.const 0) (i32.const 0)
               (i32.const 0) (i32.const 0)) ;; ?
(assert_return (invoke "general_conflict_test" (i32.const 0)
                 ;; write
                 (i32.const 11) (i32.const 0) (i32.const 0) (i32.const 11)
                 ;; write
                 (i32.const 11) (i32.const 0) (i32.const 0) (i32.const 12)
                 (i32.const 1)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 2)
               (i32.const 12) (i32.const 0) (i32.const 0)
               (i32.const 12) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; write
                 (i32.const 11) (i32.const 0) (i32.const 0) (i32.const 11)
                 ;; write
                 (i32.const 11) (i32.const 0) (i32.const 0) (i32.const 12)
                 (i32.const 0)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const -1) (i32.const 1) (i32.const 2)
               (i32.const 11) (i32.const 0))
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; write
                 (i32.const 11) (i32.const 0) (i32.const 0) (i32.const 11)
                 ;; write
                 (i32.const 11) (i32.const 0) (i32.const 0) (i32.const 12)
                 (i32.const 1)
                 ;; read
                 (i32.const 10) (i32.const 0) (i32.const 0) (i32.const 0) )
               (i32.const 11) (i32.const 0) (i32.const 0)
               (i32.const -1) (i32.const 1) (i32.const 2)
               (i32.const 11) (i32.const 0))

;; TTable and TMemory
;; Different sizes against each other, see if they overlap or don't overlap

;;     |------------------|
;; |              |            | 64 = granule size (subject to change)
;;            |--| |-|
;;                ^ The boundary = max(16, granule size) ;; 16 = size of v128        
;;                  |--| |--| 
;;                      ^ The boundary from above + 1/2 granule size 

;; (tmemory min_pages max_pages)
;; 