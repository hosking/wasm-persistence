(module
  (rec
    (type $t1 (tfunc (param i32 (tref $t3))))
    (type $t2 (tfunc (param i32 (tref $t1))))
    (type $t3 (tfunc (param i32 (tref $t2))))
  )
)

(module
  (rec
    (type $t0 (tfunc (param i32 (tref $t2) (tref $t3))))
    (type $t1 (tfunc (param i32 (tref $t0) i32 (tref $t4))))
    (type $t2 (tfunc (param i32 (tref $t2) (tref $t1))))
    (type $t3 (tfunc (param i32 (tref $t2) i32 (tref $t4))))
    (type $t4 (tfunc (param (tref $t0) (tref $t2))))
  )
)
