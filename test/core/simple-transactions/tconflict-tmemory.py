module_template =  """ 
        (module 
            (type $str1 (tstruct 
                (field i32)
                (field <TYPE1>)
            ))
            (type $str2 (tstruct 
                (field i32)
                (field <TYPE2>)
            ))
            (type $str3 (tstruct 
                (field i32)
                (field <TYPE3>)
            ))
            (type $ft (tfunc (param tanyref) (result tanyref)))
            (func $tmemory_granule_size (import "spectest" "tmemory_granule_size") (result i32)) 
            (tfunc $ttmemory_granule_size (import "spectest" "ttmemory_granule_size") (result i32)) 
            (func $run_as (import "spectest" "run_as_tid") (param $tid i32) (param $func tfuncref) (param $arg tanyref) (result (;code;) i32  (;result;) tanyref)) 
            (tfunc $trun_as (import "spectest" "trun_as_tid") (param $tid i32) (param $func tfuncref) (param $arg tanyref) (result (;code;) i32  (;result;) tanyref)) 
            (func $abort_txn (import "spectest" "abort_txn") (param $tid i32) (result (;code;) i32)) 
            (tfunc $tabort_txn (import "spectest" "tabort_txn") (param $tid i32) (result (;code;) i32)) 
            (tfunc $tcommit_txn (import "spectest" "tcommit_txn") (param $tid i32) (result (;code;) i32)) 
            (tfunc $tnext_lo_tid (import "spectest" "tnext_lo_tid") (result (;tid;) i32))
            (tfunc $tnext_hi_tid (import "spectest" "tnext_hi_tid") (result (;tid;) i32))
            
            (tmemory 1)
            
            (tfunc $t1_get_func (param $arg tanyref) (result tanyref)
                (local $s (tref read $str1))
                (local $v <TYPE1>)
                (local.get $arg)
                (block $l1 (param tanyref) (result (tref $str1))
                    (br_on_tcast $l1 tanyref (tref $str1))
                    (drop)
                    (tstruct.new $str1 (i32.const 0) (<CONST1> 0))
                )
                (tref.cast_read)
                (local.set $s)
                (<TYPE1>.tload (tstruct.get $str1 0 (local.get $s)))
                (local.set $v)
                (tstruct.new $str1 (i32.const 0) (local.get $v))
            )
            (tfunc $t1_set_func (param $arg tanyref) (result tanyref)
                (local $s (tref write $str1))
                (local $v <TYPE1>)
                (local.get $arg)
                (block $l1 (param tanyref) (result (tref $str1))
                    (br_on_tcast $l1 tanyref (tref $str1))
                    (drop)
                    (tstruct.new $str1 (i32.const 0) (<CONST1> 0))
                )
                (tref.cast_write)
                (local.set $s)
                (<TYPE1>.tstore (tstruct.get $str1 0 (local.get $s)) (tstruct.get $str1 1 (local.get $s)))
                (local.get $s)
            )
            (tfunc $t2_get_func (param $arg tanyref) (result tanyref)
                (local $s (tref read $str2))
                (local $v <TYPE2>)
                (local.get $arg)
                (block $l1 (param tanyref) (result (tref $str2))
                    (br_on_tcast $l1 tanyref (tref $str2))
                    (drop)
                    (tstruct.new $str2 (i32.const 0) (<CONST2> 0))
                )
                (tref.cast_read)
                (local.set $s)
                (<TYPE2>.tload (tstruct.get $str2 0 (local.get $s)))
                (local.set $v)
                (tstruct.new $str2 (i32.const 0) (local.get $v))
            )
            (tfunc $t2_set_func (param $arg tanyref) (result tanyref)
                (local $s (tref write $str2))
                (local $v <TYPE2>)
                (local.get $arg)
                (block $l1 (param tanyref) (result (tref $str2))
                    (br_on_tcast $l1 tanyref (tref $str2))
                    (drop)
                    (tstruct.new $str2 (i32.const 0) (<CONST2> 0))
                )
                (tref.cast_write)
                (local.set $s)
                (<TYPE2>.tstore (tstruct.get $str2 0 (local.get $s)) (tstruct.get $str2 1 (local.get $s)))
                (local.get $s)
            )
            (tfunc $t3_get_func (param $arg tanyref) (result tanyref)
                (local $s (tref read $str3))
                (local $v <TYPE3>)
                (local.get $arg)
                (block $l1 (param tanyref) (result (tref $str3))
                    (br_on_tcast $l1 tanyref (tref $str3))
                    (drop)
                    (tstruct.new $str3 (i32.const 0) (<CONST3> 0))
                )
                (tref.cast_read)
                (local.set $s)
                (<TYPE3>.tload (tstruct.get $str3 0 (local.get $s)))
                (local.set $v)
                (tstruct.new $str3 (i32.const 0) (local.get $v))
            )
            (tfunc $t3_set_func (param $arg tanyref) (result tanyref)
                (local $s (tref write $str3))
                (local $v <TYPE3>)
                (local.get $arg)
                (block $l1 (param tanyref) (result (tref $str3))
                    (br_on_tcast $l1 tanyref (tref $str3))
                    (drop)
                    (tstruct.new $str3 (i32.const 0) (<CONST3> 0))
                )
                (tref.cast_write)
                (local.set $s)
                (<TYPE3>.tstore (tstruct.get $str3 0 (local.get $s)) (tstruct.get $str3 1 (local.get $s)))
                (local.get $s)
            )
            (tfunc $t1_make_func (param $fst i32) (param $snd <TYPE1>)  (result (tref write $str1))
                (tstruct.new $str1 (local.get $fst) (local.get $snd))
            )
            (tfunc $tdo_run_as_tid (export "tdo_run_as_tid")
                (param $tid i32) (param $func tfuncref) (param $arg tanyref)
                (result (;ok;) i32  (;result;) tanyref)
                (tcall $trun_as (local.get $tid) (local.get $func) (local.get $arg))
            )
            (table $ttab0 6 tfuncref)
            (elem (table $ttab0) (i32.const 0) tfuncref
                (item tref.tfunc $t1_get_func)
                (item tref.tfunc $t1_set_func)
                (item tref.tfunc $t2_get_func)
                (item tref.tfunc $t2_set_func)
                (item tref.tfunc $t3_get_func)
                (item tref.tfunc $t3_set_func)
            )
            (func $do_general_conflict_test (export "general_conflict_test")
                ;; declare parameters with names
                (param $fst_lo i32)
                (param $fst_fidx i32) (param $fst_addr i32) (param $fst_value <TYPE1>)
                (param $snd_fidx i32) (param $snd_addr i32) (param $snd_value <TYPE2>)
                (param $commit_snd i32)
                (param $lst_fidx i32) (param $lst_addr i32) (param $lst_value <TYPE3>)

                ;; declare results, with description in a comment
                (result  (;first return value        ;) <TYPE1>
                        (;first update result code  ;) i32
                        (;first commit result code  ;) i32
                        (;second return value       ;) <TYPE2>
                        (;second update result code ;) i32
                        (;second commit/abort code  ;) i32
                        (;last return value         ;) <TYPE3>
                        (;last result code          ;) i32)

                ;; declare locals
                (local $ftid i32)
                (local $fretval <TYPE1>)
                (local $fcode1 i32)
                (local $fcode2 i32)

                (local $stid i32)
                (local $sretval <TYPE2>)
                (local $scode1 i32)
                (local $scode2 i32)

                (local $lretval <TYPE3>)
                (local $lcode i32)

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
                    (result i32 <TYPE1>)
                    (
                        (tcall $tdo_run_as_tid (local.get $ftid) (ttable.get (local.get $fst_fidx)) 
                            (tstruct.new $str1 (local.get $fst_addr) (local.get $fst_value)))
                        (block $l (param tanyref) (result (tref $str1))
                            (br_on_tcast $l tanyref (tref $str1))
                            (drop)
                            (tstruct.new $str1 (i32.const 0) (<CONST1> 0))
                        )
                        (tref.cast_read)
                        (tstruct.get $str1 1)
                    )
                    (else
                        (drop)
                        (i32.const 9)
                        (<CONST1> 0)
                    )
                )
                (local.set $fretval)
                (local.set $fcode1)

                ;; run the second function
                (local.set $sretval (<CONST2> -1))
                (local.set $scode1  (i32.const  0))
                (tblock (return i32 <TYPE2>)
                ((tcall $tdo_run_as_tid (local.get $stid) (ttable.get (local.get $snd_fidx)) 
                    (tstruct.new $str2 (local.get $snd_addr) (local.get $snd_value)))
                (block $l (param tanyref) (result <TYPE2>)
                    (br_on_tcast $l tanyref (tref $str2))
                    (drop)
                    (<CONST2> -1)
                )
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
                    ((tcall_ref $ft (ttable.get (local.get $lst_fidx)) 
                        (tstruct.new $str3 (local.get $lst_addr) (local.get $lst_value)) )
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
        )"""

same_granule_cases = """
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
"""

diff_granule_cases = """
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
"""

def gen_typed_module(t1, t2, t3, c1, c2, c3):
    return module_template.replace('<TYPE1>', t1).replace('<TYPE2>', t2).replace('<TYPE3>', t3)\
        .replace('<CONST1>', c1).replace('<CONST2>', c2).replace('<CONST3>', c3)

def gen_tests(t1, t2, t3):
    print("placeholder")
# generate for all data type
# load/store
# all primitives types
# load/store 1 2 4 8 16 byte data types
# No need to check value, check conflict
# Test load/store address across granual
# Two address at each case, 25 pairs
# Different granule, same granule,
# SIMD v128

def gen_demo_test():
    print(gen_typed_module('i32', 'i64', 'v128', 'i32.const', 'i64.const', 'v128.const i64x2 0'))
    print("""
(assert_return (invoke "general_conflict_test" (i32.const 1)
                 ;; t1_set
                 (i32.const 1) (i32.const 0) (i32.const 1)
                 ;; t2_get
                 (i32.const 2) (i32.const 128) (i64.const 0) 
                 (i32.const 1)
                 ;; t3_get
                 (i32.const 4) (i32.const 0) (v128.const i64x2 0 0) )
               (i32.const 1) (i32.const 0) (i32.const 0)
               (i64.const 0) (i32.const 0) (i32.const 0)
               (v128.const i64x2 0 0) (i32.const 0))
""")

def main():
    gen_demo_test()
    # gen_tests()

if __name__ == '__main__':
    main() 