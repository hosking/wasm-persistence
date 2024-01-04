;; Syntax

(module
  (type $t (tfunc))

  (tfunc
    (param
      tfuncref
      texterntref
      (tref tfunc)
      (tref textern)
      (tref 0)
      (tref $t)
      (tref 0)
      (tref $t)
      (tref null tfunc)
      (tref null textern)
      (tref null 0)
      (tref null $t)
    )
  )
)


;; Undefined type index.

(assert_invalid
  (module (type $type-tfunc-param-invalid (tfunc (param (tref 1)))))
  "unknown type"
)
(assert_invalid
  (module (type $type-tfunc-result-invalid (tfunc (result (tref 1)))))
  "unknown type"
)

(assert_invalid
  (module (tglobal $global-invalid (tref null 1) (tref.null 1)))
  "unknown type"
)

(assert_invalid
  (module (ttable $table-invalid 10 (tref null 1)))
  "unknown type"
)

(assert_invalid
  (module (telem $elem-invalid (tref 1)))
  "unknown type"
)

(assert_invalid
  (module (tfunc $tfunc-param-invalid (param (tref 1))))
  "unknown type"
)
(assert_invalid
  (module (tfunc $tfunc-result-invalid (result (tref 1))))
  "unknown type"
)
(assert_invalid
  (module (tfunc $tfunc-local-invalid (local (tref null 1))))
  "unknown type"
)

(assert_invalid
  (module (tfunc $block-result-invalid (drop (block (result (tref 1)) (unreachable)))))
  "unknown type"
)
(assert_invalid
  (module (tfunc $loop-result-invalid (drop (loop (result (tref 1)) (unreachable)))))
  "unknown type"
)
(assert_invalid
  (module (tfunc $if-invalid (drop (if (result (tref 1)) (then) (else)))))
  "unknown type"
)

(assert_invalid
  (module (tfunc $select-result-invalid (drop (select (result (tref 1)) (unreachable)))))
  "unknown type"
)
