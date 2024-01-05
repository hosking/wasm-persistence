(module
  (tfunc (texport "fac-expr") (param $n i64) (result i64)
    (local $i i64)
    (local $res i64)
    (local.set $i (local.get $n))
    (local.set $res (i64.const 1))
    (block $done
      (loop $loop
        (if
          (i64.eq (local.get $i) (i64.const 0))
          (then (br $done))
          (else
            (local.set $res (i64.mul (local.get $i) (local.get $res)))
            (local.set $i (i64.sub (local.get $i) (i64.const 1)))
          )
        )
        (br $loop)
      )
    )
    (local.get $res)
  )

  (tfunc (texport "fac-stack") (param $n i64) (result i64)
    (local $i i64)
    (local $res i64)
    (local.get $n)
    (local.set $i)
    (i64.const 1)
    (local.set $res)
    (block $done
      (loop $loop
        (local.get $i)
        (i64.const 0)
        (i64.eq)
        (if
          (then (br $done))
          (else
            (local.get $i)
            (local.get $res)
            (i64.mul)
            (local.set $res)
            (local.get $i)
            (i64.const 1)
            (i64.sub)
            (local.set $i)
          )
        )
        (br $loop)
      )
    )
    (local.get $res)
  )

  (tfunc (texport "fac-stack-raw") (param $n i64) (result i64)
    (local $i i64)
    (local $res i64)
    local.get $n
    local.set $i
    i64.const 1
    local.set $res
    block $done
      loop $loop
        local.get $i
        i64.const 0
        i64.eq
        if $body
          br $done
        else $body
          local.get $i
          local.get $res
          i64.mul
          local.set $res
          local.get $i
          i64.const 1
          i64.sub
          local.set $i
        end $body
        br $loop
      end $loop
    end $done
    local.get $res
  )

  (tfunc (texport "fac-mixed") (param $n i64) (result i64)
    (local $i i64)
    (local $res i64)
    (local.set $i (local.get $n))
    (local.set $res (i64.const 1))
    (block $done
      (loop $loop
        (i64.eq (local.get $i) (i64.const 0))
        (if
          (then (br $done))
          (else
            (i64.mul (local.get $i) (local.get $res))
            (local.set $res)
            (i64.sub (local.get $i) (i64.const 1))
            (local.set $i)
          )
        )
        (br $loop)
      )
    )
    (local.get $res)
  )

  (tfunc (texport "fac-mixed-raw") (param $n i64) (result i64)
    (local $i i64)
    (local $res i64)
    (local.set $i (local.get $n))
    (local.set $res (i64.const 1))
    block $done
      loop $loop
        (i64.eq (local.get $i) (i64.const 0))
        if
          br $done
        else
          (i64.mul (local.get $i) (local.get $res))
          local.set $res
          (i64.sub (local.get $i) (i64.const 1))
          local.set $i
        end
        br $loop
      end
    end
    local.get $res
  )

  (tglobal $temp (mut i32) (i32.const 0))
  (tfunc $add_one_to_tglobal (result i32)
    (local i32)
    (tglobal.set $temp (i32.add (i32.const 1) (tglobal.get $temp)))
    (tglobal.get $temp)
  )
  (tfunc $add_one_to_tglobal_and_drop
    (drop (tcall $add_one_to_tglobal))
  )
  (tfunc (texport "not-quite-a-tree") (result i32)
    tcall $add_one_to_tglobal
    tcall $add_one_to_tglobal
    tcall $add_one_to_tglobal_and_drop
    i32.add
  )
)

(assert_return (tinvoke "fac-expr" (i64.const 25)) (i64.const 7034535277573963776))
(assert_return (tinvoke "fac-stack" (i64.const 25)) (i64.const 7034535277573963776))
(assert_return (tinvoke "fac-mixed" (i64.const 25)) (i64.const 7034535277573963776))

(assert_return (tinvoke "not-quite-a-tree") (i32.const 3))
(assert_return (tinvoke "not-quite-a-tree") (i32.const 9))


;; Syntax of flat tcall_indirect

(module
  (type $proc (tfunc))
  (ttable 1 tfuncref)

  (tfunc
    (block i32.const 0 tcall_indirect)
    (loop i32.const 0 tcall_indirect)
    (if (i32.const 0) (then i32.const 0 tcall_indirect))
    (if (i32.const 0)
      (then i32.const 0 tcall_indirect)
      (else i32.const 0 tcall_indirect)
    )
    (block i32.const 0 tcall_indirect (type $proc))
    (loop i32.const 0 tcall_indirect (type $proc))
    (if (i32.const 0) (then i32.const 0 tcall_indirect (type $proc)))
    (if (i32.const 0)
      (then i32.const 0 tcall_indirect (type $proc))
      (else i32.const 0 tcall_indirect (type $proc))
    )
    (block i32.const 0 i32.const 0 tcall_indirect (param i32))
    (loop i32.const 0 i32.const 0 tcall_indirect (param i32))
    (if (i32.const 0) (then i32.const 0 i32.const 0 tcall_indirect (param i32)))
    (if (i32.const 0)
      (then i32.const 0 i32.const 0 tcall_indirect (param i32))
      (else i32.const 0 i32.const 0 tcall_indirect (param i32))
    )
    (block (result i32) i32.const 0 tcall_indirect (result i32)) (drop)
    (loop (result i32) i32.const 0 tcall_indirect (result i32)) (drop)
    (if (result i32) (i32.const 0)
      (then i32.const 0 tcall_indirect (result i32))
      (else i32.const 0 tcall_indirect (result i32))
    ) (drop)
    (block i32.const 0 tcall_indirect (type $proc) (param) (result))
    (loop i32.const 0 tcall_indirect (type $proc) (param) (result))
    (if (i32.const 0)
      (then i32.const 0 tcall_indirect (type $proc) (param) (result))
    )
    (if (i32.const 0)
      (then i32.const 0 tcall_indirect (type $proc) (param) (param) (result))
      (else i32.const 0 tcall_indirect (type $proc) (param) (result) (result))
    )

    block i32.const 0 tcall_indirect end
    loop i32.const 0 tcall_indirect end
    i32.const 0 if i32.const 0 tcall_indirect end
    i32.const 0 if i32.const 0 tcall_indirect else i32.const 0 tcall_indirect end
    block i32.const 0 tcall_indirect (type $proc) end
    loop i32.const 0 tcall_indirect (type $proc) end
    i32.const 0 if i32.const 0 tcall_indirect (type $proc) end
    i32.const 0
    if
      i32.const 0 tcall_indirect (type $proc)
    else
      i32.const 0 tcall_indirect (type $proc)
    end
    block i32.const 0 i32.const 0 tcall_indirect (param i32) end
    loop i32.const 0 i32.const 0 tcall_indirect (param i32) end
    i32.const 0 if i32.const 0 i32.const 0 tcall_indirect (param i32) end
    i32.const 0
    if
      i32.const 0 i32.const 0 tcall_indirect (param i32)
    else
      i32.const 0 i32.const 0 tcall_indirect (param i32)
    end
    block (result i32) i32.const 0 tcall_indirect (result i32) end drop
    loop (result i32) i32.const 0 tcall_indirect (result i32) end drop
    i32.const 0
    if (result i32)
      i32.const 0 tcall_indirect (result i32)
    else
      i32.const 0 tcall_indirect (result i32)
    end drop
    block i32.const 0 tcall_indirect (type $proc) (param) (result) end
    loop i32.const 0 tcall_indirect (type $proc) (param) (result) end
    i32.const 0 if i32.const 0 tcall_indirect (type $proc) (param) (result) end
    i32.const 0
    if
      i32.const 0 tcall_indirect (type $proc) (param) (result)
    else
      i32.const 0 tcall_indirect (type $proc) (param) (param) (result) (result)
    end
    i32.const 0 tcall_indirect
  )
)
