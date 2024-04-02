;; TFunction with missing end marker (between two functions)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section: 1 type
    "\03\03\02\00\00"          ;; Function section: 2 functions
    "\0a\0c\02"                ;; Code section: 2 functions
    ;; function 0
    "\04\00"                   ;; Function size and local type count
    "\41\01"                   ;; i32.const 1
    "\1a"                      ;; drop
    ;; Missing end marker here
    ;; function 1
    "\05\00"                   ;; Function size and local type count
    "\41\01"                   ;; i32.const 1
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "END opcode expected"
)

;; TFunction with missing end marker (at EOF)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section: 1 type
    "\03\02\01\00"             ;; Function section: 1 function
    "\0a\06\01"                ;; Code section: 1 function
    ;; function 0
    "\04\00"                   ;; Function size and local type count
    "\41\01"                   ;; i32.const 1
    "\1a"                      ;; drop
    ;; Missing end marker here
  )
  "unexpected end of section or function"
)

;; TFunction with missing end marker (at end of code sections)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section: 1 type
    "\03\02\01\00"             ;; Function section: 1 function
    "\0a\06\01"                ;; Code section: 1 function
    ;; function 0
    "\04\00"                   ;; Function size and local type count
    "\41\01"                   ;; i32.const 1
    "\1a"                      ;; drop
    ;; Missing end marker here
    "\0b\03\01\01\00"          ;; Data section
  )
  ;; The spec interpreter consumes the `\0b` (data section start) as an
  ;; END instruction (also happens to be `\0b`) and reports the code section as
  ;; being larger than declared.
  "section size mismatch"
)

;; Init expression with missing end marker
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section: 1 type
    "\03\02\01\00"             ;; Function section: 1 function
    "\06\06\01\7f\00\00\41\00" ;; Global section: 1 entry with missing end marker
    ;; Missing end marker here
    "\0a\04\01\02\00\0b"       ;; Code section: 1 function
  )
  "illegal opcode"
)

;; tmemory.grow reserved byte equal to zero.
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section
    "\03\02\01\00"             ;; Function section
    "\10\03\01\00\00"          ;; TMemory section
    "\0a\09\01"                ;; Code section

    ;; function 0
    "\08\00"
    "\41\00"                   ;; i32.const 0
    "\fa\40"                   ;; tmemory.grow
    "\01"                      ;; tmemory.grow reserved byte is not equal to zero!
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "zero byte expected"
)

;; tmemory.grow reserved byte should not be a "long" LEB128 zero.
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section
    "\03\02\01\00"             ;; Function section
    "\10\03\01\00\00"          ;; TMemory section
    "\0a\0a\01"                ;; Code section

    ;; function 0
    "\08\00"
    "\41\00"                   ;; i32.const 0
    "\fa\40"                   ;; tmemory.grow
    "\80\00"                   ;; tmemory.grow reserved byte
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "zero byte expected"
)

;; Same as above for 3, 4, and 5-byte zero encodings.
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section
    "\03\02\01\00"             ;; Function section
    "\10\03\01\00\00"          ;; TMemory section
    "\0a\0b\01"                ;; Code section

    ;; function 0
    "\0a\00"
    "\41\00"                   ;; i32.const 0
    "\fa\40"                   ;; memory.grow
    "\80\80\00"                ;; memory.grow reserved byte
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "zero byte expected"
)

(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section
    "\03\02\01\00"             ;; Function section
    "\10\03\01\00\00"          ;; TMemory section
    "\0a\0c\01"                ;; Code section

    ;; function 0
    "\0b\00"
    "\41\00"                   ;; i32.const 0
    "\fa\40"                   ;; memory.grow
    "\80\80\80\00"             ;; memory.grow reserved byte
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "zero byte expected"
)

(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section
    "\03\02\01\00"             ;; Function section
    "\10\03\01\00\00"          ;; TMemory section
    "\0a\0d\01"                ;; Code section

    ;; function 0
    "\0c\00"
    "\41\00"                   ;; i32.const 0
    "\fa\40"                   ;; tmemory.grow
    "\80\80\80\80\00"          ;; memory.grow reserved byte
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "zero byte expected"
)

;; tmemory.size reserved byte equal to zero.
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section
    "\03\02\01\00"             ;; Function section
    "\10\03\01\00\00"          ;; TMemory section
    "\0a\08\01"                ;; Code section

    ;; function 0
    "\06\00"
    "\fa\3f"                   ;; tmemory.size
    "\01"                      ;; tmemory.size reserved byte is not equal to zero!
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "zero byte expected"
)

;; tmemory.size reserved byte should not be a "long" LEB128 zero.
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section
    "\03\02\01\00"             ;; Function section
    "\10\03\01\00\00"          ;; TMemory section
    "\0a\08\01"                ;; Code section

    ;; function 0
    "\07\00"
    "\fa\3f"                   ;; tmemory.size
    "\80\00"                   ;; tmemory.size reserved byte
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "zero byte expected"
)

;; Same as above for 3, 4, and 5-byte zero encodings.
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section
    "\03\02\01\00"             ;; Function section
    "\10\03\01\00\00"          ;; TMemory section
    "\0a\09\01"                ;; Code section

    ;; function 0
    "\08\00"
    "\fa\3f"                   ;; tmemory.size
    "\80\80\00"                ;; tmemory.size reserved byte
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "zero byte expected"
)

(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section
    "\03\02\01\00"             ;; Function section
    "\10\03\01\00\00"          ;; TMemory section
    "\0a\0a\01"                ;; Code section

    ;; function 0
    "\09\00"
    "\fa\3f"                   ;; tmemory.size
    "\80\80\80\00"             ;; tmemory.size reserved byte
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "zero byte expected"
)

(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section
    "\03\02\01\00"             ;; Function section
    "\10\03\01\00\00"          ;; TMemory section
    "\0a\0b\01"                ;; Code section

    ;; function 0
    "\0a\00"
    "\fa\3f"                   ;; tmemory.size
    "\80\80\80\80\00"          ;; tmemory.size reserved byte
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "zero byte expected"
)

;; Function section has non-zero count, but code section is absent.
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"  ;; Type section
    "\03\03\02\00\00"        ;; Function section with 2 functions
  )
  "function and code section have inconsistent lengths"
)

;; Code section has non-zero count, but tfunction section is absent.
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\0a\04\01\02\00\0b"  ;; Code section with 1 empty function
  )
  "function and code section have inconsistent lengths"
)

;; Function section count > code section count
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"  ;; Type section
    "\03\03\02\00\00"        ;; Function section with 2 functions
    "\0a\04\01\02\00\0b"     ;; Code section with 1 empty function
  )
  "function and code section have inconsistent lengths"
)

;; Function section count < code section count
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"        ;; Type section
    "\03\02\01\00"                 ;; Function section with 1 function
    "\0a\07\02\02\00\0b\02\00\0b"  ;; Code section with 2 empty functions
  )
  "function and code section have inconsistent lengths"
)

;; Function section has zero count, and code section is absent.
(module binary
  "\00asm" "\01\00\00\00"
  "\03\01\00"  ;; Function section with 0 functions
)

;; Code section has zero count, and function section is absent.
(module binary
  "\00asm" "\01\00\00\00"
  "\0a\01\00"  ;; Code section with 0 functions
)

;; Fewer passive segments than datacount
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\0c\01\03"                   ;; Datacount section with value "3"
    "\0b\09\02"                   ;; Data section with two entries
    "\fa\01\01\00"                ;; Passive tdata section
    "\fa\01\01\00")               ;; Passive tdata section
  "data count and data section have inconsistent lengths")

;; More passive segments than datacount
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\0c\01\01"                   ;; Datacount section with value "1"
    "\0b\09\02"                   ;; Data section with two entries
    "\fa\01\01\00"                ;; Passive tdata section
    "\fa\01\01\00")               ;; Passive tdata section
  "data count and data section have inconsistent lengths")

;; tmemory.init requires a datacount section
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"

    "\01\05\01\69\60\00\00"    ;; Type section
    "\03\02\01\00"             ;; Function section
    "\10\03\01\00\00"          ;; TMemory section
    "\0a\0f\01"                ;; Code section

    ;; function 0
    "\0d\00"
    "\41\00"                   ;; zero args
    "\41\00"
    "\41\00"
    "\fa\fc\08\00\00"          ;; tmemory.init
    "\0b"

    "\0b\05\01\fa\01\01\00"    ;; TData section
  )                            ;; end
  "data count section required")
;; data.drop requires a datacount section
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"

    "\01\05\01\69\60\00\00"    ;; Type section
    "\03\02\01\00"             ;; Function section
    "\10\03\01\00\00"          ;; TMemory section
    "\0a\08\01"                ;; Code section

    ;; function 0
    "\06\00"
    "\fa\fc\09\00"             ;; Data.drop
    "\0b"

    "\0b\05\01\fa\01\01\00"    ;; TData section
  )                            ;; end
  "data count section required")

;; passive telement segment containing illegal opcode
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"

    "\01\05\01\69\60\00\00"    ;; Type section

    "\03\02\01\00"             ;; Function section

    "\0f\06\01"                ;; TTable section with 1 entry
    "\69\70\00\00\00"          ;; no max, minimum 0, funcref

    "\10\03\01\00\00"          ;; TMemory section

    "\09\09\01"                ;; Element section with one segment
    "\45\69\70\00"             ;; Passive, tfuncref
    "\01"                      ;; 1 telement
    "\f3\00\0b"                ;; bad opcode, index 0, end

    "\0a\04\01"                ;; Code section

    ;; function 0
    "\02\00"
    "\0b")                     ;; end
  "illegal opcode")

;; passive telement segment containing type other than tfuncref
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"

    "\01\05\01\69\60\00\00"    ;; Type section

    "\03\02\01\00"             ;; Function section

    "\0f\06\01"                ;; TTable section with 1 entry
    "\69\70\00\00\00"          ;; no max, minimum 0, funcref

    "\10\03\01\00\00"          ;; TMemory section

    "\09\07\01"                ;; Element section with one segment
    "\45\7f"                   ;; Passive, i32
    "\01"                      ;; 1 telement
    "\fa\d2\00\0b"             ;; tref.func, index 0, end

    "\0a\04\01"                ;; Code section

    ;; function 0
    "\02\00"
    "\0b")                     ;; end
  "malformed treference type")

;; passive telement segment containing opcode tref.func
(module binary
  "\00asm" "\01\00\00\00"

  "\01\05\01\69\60\00\00"    ;; Type section

  "\03\02\01\00"             ;; Function section

  "\0f\06\01"                ;; TTable section with 1 entry
  "\69\70\00\00\00"          ;; no max, minimum 0, tfuncref

  "\10\03\01\00\00"          ;; TMemory section

  "\09\0a\01"                ;; Element section with one segment
  "\45\69\70\00"             ;; Passive, tfuncref
  "\01"                      ;; 1 telement
  "\fa\d2\00\0b"             ;; tref.func, index 0, end

  "\0a\04\01"                ;; Code section

  ;; function 0
  "\02\00"
  "\0b")                     ;; end

;; passive telement segment containing opcode tref.null
(module binary
  "\00asm" "\01\00\00\00"

  "\01\05\01\69\60\00\00"    ;; Type section

  "\03\02\01\00"             ;; Function section

  "\0f\06\01"                ;; TTable section with 1 entry
  "\69\70\00\00\00"          ;; no max, minimum 0, tfuncref

  "\10\03\01\00\00"          ;; TMemory section

  "\09\0b\01"                ;; Element section with one segment
  "\45\69\70\00"             ;; Passive, tfuncref
  "\01"                      ;; 1 telement
  "\fa\d0\69\70\0b"          ;; tref.null, end

  "\0a\04\01"                ;; Code section

  ;; function 0
  "\02\00"
  "\0b")                     ;; end


;; Import count can be zero
(module binary
    "\00asm" "\01\00\00\00"
    "\01\06\01"                             ;; type section
    "\69\60\01\7f\00"                       ;; type 0
    "\02\01\00"                             ;; import count can be zero
)

;; Malformed import kind
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\02\04\01"                           ;; import section with single entry
      "\00"                                 ;; string length 0
      "\00"                                 ;; string length 0
      "\04"                                 ;; malformed import kind
  )
  "malformed import kind"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\02\05\01"                           ;; import section with single entry
      "\00"                                 ;; string length 0
      "\00"                                 ;; string length 0
      "\04"                                 ;; malformed import kind
      "\00"                                 ;; dummy byte
  )
  "malformed import kind"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\02\04\01"                           ;; import section with single entry
      "\00"                                 ;; string length 0
      "\00"                                 ;; string length 0
      "\05"                                 ;; malformed import kind
  )
  "malformed import kind"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\02\05\01"                           ;; import section with single entry
      "\00"                                 ;; string length 0
      "\00"                                 ;; string length 0
      "\05"                                 ;; malformed import kind
      "\00"                                 ;; dummy byte
  )
  "malformed import kind"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\02\04\01"                           ;; import section with single entry
      "\00"                                 ;; string length 0
      "\00"                                 ;; string length 0
      "\80"                                 ;; malformed import kind
  )
  "malformed import kind"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\02\05\01"                           ;; import section with single entry
      "\00"                                 ;; string length 0
      "\00"                                 ;; string length 0
      "\80"                                 ;; malformed import kind
      "\00"                                 ;; dummy byte
  )
  "malformed import kind"
)

;; 2 import declared, 1 given
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\01\06\01"                           ;; type section
      "\69\60\01\7f\00"                     ;; type 0
      "\02\16\02"                           ;; import section with inconsistent count (2 declared, 1 given)
      ;; 1st import
      "\08"                                 ;; string length
      "\73\70\65\63\74\65\73\74"            ;; spectest
      "\09"                                 ;; string length
      "\70\72\69\6e\74\5f\69\33\32"         ;; print_i32
      "\00\00"                              ;; import kind, import signature index
      ;; 2nd import
      ;; (missed)
  )
  "unexpected end of section or function"
)

;; 1 import declared, 2 given
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\01\0b\02"                           ;; type section
      "\69\60\01\7f\00"                     ;; type 0
      "\69\60\01\7d\00"                     ;; type 1
      "\02\2b\01"                           ;; import section with inconsistent count (1 declared, 2 given)
      ;; 1st import
      "\08"                                 ;; string length
      "\73\70\65\63\74\65\73\74"            ;; spectest
      "\09"                                 ;; string length
      "\70\72\69\6e\74\5f\69\33\32"         ;; print_i32
      "\00\00"                              ;; import kind, import signature index
      ;; 2nd import
      ;; (redundant)
      "\08"                                 ;; string length
      "\73\70\65\63\74\65\73\74"            ;; spectest
      "\09"                                 ;; string length
      "\70\72\69\6e\74\5f\66\33\32"         ;; print_f32
      "\00\01"                              ;; import kind, import signature index
  )
  "section size mismatch"
)

;; TTable count can be zero
(module binary
    "\00asm" "\01\00\00\00"
    "\0f\01\00"                             ;; ttable count can be zero
)

;; 1 ttable declared, 0 given
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\0f\01\01"                           ;; ttable section with inconsistent count (1 declared, 0 given)
      ;; "\70\01\00\00"                     ;; table entity
  )
  "unexpected end of section or function"
)

;; Malformed ttable limits flag
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\0f\05\01"                           ;; ttable section with one entry
      "\69\70\00"                           ;; tanyfunc
      "\02"                                 ;; malformed ttable limits flag
  )
  "integer too large"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\0f\06\01"                           ;; ttable section with one entry
      "\69\70\00"                           ;; tanyfunc
      "\02"                                 ;; malformed ttable limits flag
      "\00"                                 ;; dummy byte
  )
  "integer too large"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\0f\08\01"                           ;; ttable section with one entry
      "\69\70\00"                           ;; tanyfunc
      "\81\00"                              ;; malformed ttable limits flag as LEB128
      "\00\00"                              ;; dummy bytes
  )
  "integer representation too long"
)

;; TMemory count can be zero
(module binary
    "\00asm" "\01\00\00\00"
    "\10\01\00"                             ;; tmemory count can be zero
)

;; 1 tmemory declared, 0 given
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\10\01\01"                           ;; tmemory section with inconsistent count (1 declared, 0 given)
      ;; "\00\00"                           ;; memory 0 (missed)
  )
  "unexpected end of section or function"
)

;; Malformed tmemory limits flag
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\10\02\01"                           ;; tmemory section with one entry
      "\02"                                 ;; malformed tmemory limits flag
  )
  "integer too large"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\10\03\01"                           ;; tmemory section with one entry
      "\02"                                 ;; malformed tmemory limits flag
      "\00"                                 ;; dummy byte
  )
  "integer too large"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\10\05\01"                           ;; tmemory section with one entry
      "\81\00"                              ;; malformed tmemory limits flag as LEB128
      "\00\00"                              ;; dummy bytes
  )
  "integer representation too long"
)

;; Global count can be zero
(module binary
  "\00asm" "\01\00\00\00"
  "\06\01\00"                               ;; global count can be zero
)

;; 2 global declared, 1 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\07\02"                             ;; global section with inconsistent count (2 declared, 1 given)
    "\7f\00\01\41\00\0b"                    ;; tglobal 0
    ;; "\7f\00\01\41\00\0b"                    ;; tglobal 1 (missed)
  )
  "unexpected end of section or function"
)

;; 1 global declared, 2 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\0d\01"                             ;; global section with inconsistent count (1 declared, 2 given)
    "\7f\00\01\41\00\0b"                    ;; tglobal 0
    "\7f\00\01\41\00\0b"                    ;; tglobal 1 (redundant)
  )
  "section size mismatch"
)

;; Export count can be 0
(module binary
  "\00asm" "\01\00\00\00"
  "\01\05\01"                               ;; type section
  "\69\60\00\00"                            ;; type 0
  "\03\03\02\00\00"                         ;; func section
  "\07\01\00"                               ;; export count can be zero
  "\0a\07\02"                               ;; code section
  "\02\00\0b"                               ;; tfunction body 0
  "\02\00\0b"                               ;; tfunction body 1
)

;; 2 export declared, 1 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                             ;; type section
    "\69\60\00\00"                          ;; type 0
    "\03\03\02\00\00"                       ;; func section
    "\07\06\02"                             ;; export section with inconsistent count (2 declared, 1 given)
    "\02"                                   ;; export 0
    "\66\31"                                ;; export name
    "\00\00"                                ;; export kind, export func index
    ;; "\02"                                ;; export 1 (missed)
    ;; "\66\32"                             ;; export name
    ;; "\00\01"                             ;; export kind, export func index
    "\0a\07\02"                             ;; code section
    "\02\00\0b"                             ;; tfunction body 0
    "\02\00\0b"                             ;; tfunction body 1
  )
  "length out of bounds"
)

;; 1 export declared, 2 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                             ;; type section
    "\69\60\00\00"                          ;; type 0
    "\03\03\02\00\00"                       ;; func section
    "\07\0b\01"                             ;; export section with inconsistent count (1 declared, 2 given)
    "\02"                                   ;; export 0
    "\66\31"                                ;; export name
    "\00\00"                                ;; export kind, export func index
    "\02"                                   ;; export 1 (redundant)
    "\66\32"                                ;; export name
    "\00\01"                                ;; export kind, export func index
    "\0a\07\02"                             ;; code section
    "\02\00\0b"                             ;; tfunction body 0
    "\02\00\0b"                             ;; tfunction body 1
  )
  "section size mismatch"
)

;; elem segment count can be zero
(module binary
  "\00asm" "\01\00\00\00"
  "\01\05\01"                               ;; type section
  "\69\60\00\00"                            ;; type 0
  "\03\02\01\00"                            ;; func section
  "\0f\06\01"                               ;; ttable section
  "\69\70\00\00\01"                         ;; ttable 0
  "\09\01\00"                               ;; elem segment count can be zero
  "\0a\04\01"                               ;; code section
  "\02\00\0b"                               ;; tfunction body
)

;; 2 elem segment declared, 1 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                             ;; type section
    "\69\60\00\00"                          ;; type 0
    "\03\02\01\00"                          ;; func section
    "\0f\06\01"                             ;; ttable section
    "\69\70\00\00\01"                       ;; ttable 0
    "\09\07\02"                             ;; telem with inconsistent segment count (2 declared, 1 given)
    "\40\41\00\0b\01\00"                    ;; telem 0
    ;; "\40\41\00\0b\01\00"                 ;; elem 1 (missed)
  )
  "unexpected end"
)

;; 2 elem segment declared, 1.5 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                             ;; type section
    "\69\60\00\00"                          ;; type 0
    "\03\02\01\00"                          ;; func section
    "\0f\06\01"                             ;; ttable section
    "\69\70\00\00\01"                       ;; ttable 0
    "\09\0a\02"                             ;; telem with inconsistent segment count (2 declared, 1 given)
    "\40\41\00\0b\01\00"                    ;; telem 0
    "\40\41\00"                             ;; telem 1 (partial)
    ;; "\0b\01\00"                          ;; telem 1 (missing part)
  )
  "unexpected end"
)

;; 1 elem segment declared, 2 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                             ;; type section
    "\69\60\00\00"                          ;; type 0
    "\03\02\01\00"                          ;; func section
    "\0f\06\01"                             ;; ttable section
    "\69\70\00\00\01"                       ;; ttable 0
    "\09\0d\01"                             ;; telem with inconsistent segment count (1 declared, 2 given)
    "\40\41\00\0b\01\00"                    ;; telem 0
    "\40\41\00\0b\01\00"                    ;; telem 1 (redundant)
    "\0a\04\01"                             ;; code section
    "\02\00\0b"                             ;; tfunction body
  )
  "section size mismatch"
)

;; data segment count can be zero
(module binary
  "\00asm" "\01\00\00\00"
  "\10\03\01"                               ;; tmemory section
  "\00\01"                                  ;; tmemory 0
  "\0b\01\00"                               ;; data segment count can be zero
)

;; 2 data segment declared, 1 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\03\01"                             ;; tmemory section
    "\00\01"                                ;; tmemory 0
    "\0b\09\02"                             ;; data with inconsistent segment count (2 declared, 1 given)
    "\fa\01\00\41\00\0b\01\61"              ;; tdata 0
    ;; "\fa\01\00\41\01\0b\01\62"           ;; tdata 1 (missed)
  )
  "unexpected end of section or function"
)

;; 1 data segment declared, 2 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\03\01"                             ;; tmemory section
    "\00\01"                                ;; tmemory 0
    "\0b\11\01"                             ;; tdata with inconsistent segment count (1 declared, 2 given)
    "\fa\01\00\41\00\0b\01\61"              ;; tdata 0
    "\fa\01\00\41\01\0b\01\62"              ;; tdata 1 (redundant)
  )
  "section size mismatch"
)

;; data segment has 7 bytes declared, but 6 bytes given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\03\01"                             ;; tmemory section
    "\00\01"                                ;; tmemory 0
    "\0b\0e\01"                             ;; data section
    "\fa\01\00\41\03\0b"                    ;; tdata segment 0
    "\07"                                   ;; data segment size with inconsistent lengths (7 declared, 6 given)
    "\61\62\63\64\65\66"                    ;; 6 bytes given
  )
  "unexpected end of section or function"
)

;; data segment has 5 bytes declared, but 6 bytes given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\03\01"                             ;; tmemory section
    "\00\01"                                ;; tmemory 0
    "\0b\0e\01"                             ;; data section
    "\fa\01\00\41\00\0b"                    ;; tdata segment 0
    "\05"                                   ;; data segment size with inconsistent lengths (5 declared, 6 given)
    "\61\62\63\64\65\66"                    ;; 6 bytes given
  )
  "section size mismatch"
)

;; TFunction with TRef argument, TPermNone
(module binary
  "\00asm" "\01\00\00\00"
  "\01\08\01\69\60"          ;; Type section, 1 tfunction type
  "\01\69\6e\00"             ;; 1 parameter TRefT to TAnyHT, TPermNone
  "\00"                      ;; no result
  "\03\02\01\00"             ;; Function section: 1 function
  "\0a\07\01"                ;; Code section: 1 function
  ;; function 0
  "\05\00"                   ;; Function size and local type count
  "\41\01"                   ;; i32.const 1
  "\1a"                      ;; drop
  "\0b"                      ;; end
)

;; TFunction with TRef argument, TPermRead
(module binary
  "\00asm" "\01\00\00\00"
  "\01\08\01\69\60"          ;; Type section, 1 tfunction type
  "\01\69\6e\01"             ;; 1 parameter TRefT to TAnyHT, TPermRead
  "\00"                      ;; no result
  "\03\02\01\00"             ;; Function section: 1 function
  "\0a\07\01"                ;; Code section: 1 function
  ;; function 0
  "\05\00"                   ;; Function size and local type count
  "\41\01"                   ;; i32.const 1
  "\1a"                      ;; drop
  "\0b"                      ;; end
)

;; TFunction with TRef argument, TPermWrite
(module binary
  "\00asm" "\01\00\00\00"
  "\01\08\01\69\60"          ;; Type section, 1 tfunction type
  "\01\69\6e\02"             ;; 1 parameter TRefT to TAnyHT, TPermWrite
  "\00"                      ;; no result
  "\03\02\01\00"             ;; Function section: 1 function
  "\0a\07\01"                ;; Code section: 1 function
  ;; function 0
  "\05\00"                   ;; Function size and local type count
  "\41\01"                   ;; i32.const 1
  "\1a"                      ;; drop
  "\0b"                      ;; end
)

;; TFunction with TRef argument, TPermNone with too long encoding
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\09\01\69\60"          ;; Type section, 1 tfunction type
    "\01\69\6e\80\00"          ;; 1 parameter TRefT to TAnyHT, TPermNone (too long)
    "\00"                      ;; no result
    "\03\02\01\00"             ;; Function section: 1 function
    "\0a\07\01"                ;; Code section: 1 function
    ;; function 0
    "\05\00"                   ;; Function size and local type count
    "\41\01"                   ;; i32.const 1
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "malformed permission"
)

;; TFunction with TRef argument, bad permission value
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\08\01\69\60"          ;; Type section, 1 tfunction type
    "\01\69\6e\03"             ;; 1 parameter TRefT to TAnyHT, bad permission value
    "\00"                      ;; no result
    "\03\02\01\00"             ;; Function section: 1 function
    "\0a\07\01"                ;; Code section: 1 function
    ;; function 0
    "\05\00"                   ;; Function size and local type count
    "\41\01"                   ;; i32.const 1
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "malformed permission"
)

;; TFunction with TRef result, TPermNone
(module binary
  "\00asm" "\01\00\00\00"
  "\01\08\01\69\60"          ;; Type section, 1 tfunction type
  "\00"                      ;; no parameters
  "\01\69\6e\00"             ;; 1 result: TRefT to TAnyHT, TPermNone
  "\03\02\01\00"             ;; Function section: 1 function
  "\0a\08\01"                ;; Code section: 1 function
  ;; function 0
  "\06\00"                   ;; Function size and local type count
  "\fa\d0\69\6e\0b"          ;; tref.null, end
)

;; TFunction with TRef result, TPermRead
(module binary
  "\00asm" "\01\00\00\00"
  "\01\08\01\69\60"          ;; Type section, 1 tfunction type
  "\00"                      ;; no parameters
  "\01\69\6e\01"             ;; 1 result: TRefT to TAnyHT, TPermRead
  "\03\02\01\00"             ;; Function section: 1 function
  "\0a\08\01"                ;; Code section: 1 function
  ;; function 0
  "\06\00"                   ;; Function size and local type count
  "\fa\d0\69\6e\0b"          ;; tref.null, end
)

;; TFunction with TRef result, TPermWrite
(module binary
  "\00asm" "\01\00\00\00"
  "\01\08\01\69\60"          ;; Type section, 1 tfunction type
  "\00"                      ;; no parameters
  "\01\69\6e\02"             ;; 1 result: TRefT to TAnyHT, TPermWrite
  "\03\02\01\00"             ;; Function section: 1 function
  "\0a\08\01"                ;; Code section: 1 function
  ;; function 0
  "\06\00"                   ;; Function size and local type count
  "\fa\d0\69\6e\0b"          ;; tref.null, end
)

;; TFunction with TRef result, TPermNone with too long encoding
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\09\01\69\60"          ;; Type section, 1 tfunction type
    "\00"                      ;; no parameters
    "\01\69\6e\80\00"          ;; 1 result: TRefT to TAnyHT, TPermNone (too long)
    "\03\02\01\00"             ;; Function section: 1 function
    "\0a\08\01"                ;; Code section: 1 function
    ;; function 0
    "\06\00"                   ;; Function size and local type count
    "\fa\d0\69\6e\0b"          ;; tref.null, end
  )
  "malformed permission"
)

;; TFunction with TRef argument, bad permission value
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\08\01\69\60"          ;; Type section, 1 tfunction type
    "\00"                      ;; no parameters
    "\01\69\6e\03"             ;; 1 result: TRefT to TAnyHT, bad permission
    "\03\02\01\00"             ;; Function section: 1 function
    "\0a\08\01"                ;; Code section: 1 function
    ;; function 0
    "\06\00"                   ;; Function size and local type count
    "\fa\d0\69\6e\0b"          ;; tref.null, end
  )
  "malformed permission"
)
