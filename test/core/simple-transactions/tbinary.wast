;; TFunction with missing end marker (between two functions)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section: 1 type
    "\0e\03\02\00\00"          ;; TFunction section: 2 functions
    "\14\0c\02"                ;; TCode section: 2 functions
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
    "\0e\02\01\00"             ;; TFunction section: 1 function
    "\14\06\01"                ;; TCode section: 1 function
    ;; function 0
    "\04\00"                   ;; Function size and local type count
    "\41\01"                   ;; i32.const 1
    "\1a"                      ;; drop
    ;; Missing end marker here
  )
  "unexpected end of section or function"
)

;; TFunction with missing end marker (at end of tcode sections)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section: 1 type
    "\0e\02\01\00"             ;; TFunction section: 1 function
    "\14\06\01"                ;; TCode section: 1 function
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
    "\0e\02\01\00"             ;; TFunction section: 1 function
    "\11\05\01\7f\00\41\00"    ;; TGlobal section: 1 entry with missing end marker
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
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\00"          ;; TMemory section
    "\14\09\01"                ;; TCode section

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
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\00"          ;; TMemory section
    "\14\0a\01"                ;; TCode section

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
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\00"          ;; TMemory section
    "\14\0b\01"                ;; TCode section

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
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\00"          ;; TMemory section
    "\14\0c\01"                ;; TCode section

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
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\00"          ;; TMemory section
    "\14\0d\01"                ;; TCode section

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
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\00"          ;; TMemory section
    "\14\08\01"                ;; TCode section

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
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\00"          ;; TMemory section
    "\14\08\01"                ;; TCode section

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
    "\03\02\01\00"             ;; TFunction section
    "\10\03\01\00\00"          ;; TMemory section
    "\14\09\01"                ;; TCode section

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
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\00"          ;; TMemory section
    "\14\0a\01"                ;; TCode section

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
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\00"          ;; TMemory section
    "\14\0b\01"                ;; TCode section

    ;; function 0
    "\0a\00"
    "\fa\3f"                   ;; tmemory.size
    "\80\80\80\80\00"          ;; tmemory.size reserved byte
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "zero byte expected"
)

;; TFunction section has non-zero count, but tcode section is absent.
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"  ;; Type section
    "\0e\03\02\00\00"        ;; TFunction section with 2 functions
  )
  "tfunction and tcode section have inconsistent lengths"
)

;; TCode section has non-zero count, but tfunction section is absent.
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\14\04\01\02\00\0b"  ;; TCode section with 1 empty function
  )
  "tfunction and tcode section have inconsistent lengths"
)

;; TFunction section count > tcode section count
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"  ;; Type section
    "\0e\03\02\00\00"        ;; TFunction section with 2 functions
    "\14\04\01\02\00\0b"     ;; TCode section with 1 empty function
  )
  "tfunction and tcode section have inconsistent lengths"
)

;; TFunction section count < tcode section count
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"        ;; Type section
    "\0e\02\01\00"                 ;; TFunction section with 1 function
    "\14\07\02\02\00\0b\02\00\0b"  ;; TCode section with 2 empty functions
  )
  "tfunction and tcode section have inconsistent lengths"
)

;; TFunction section has zero count, and tcode section is absent.
(module binary
  "\00asm" "\01\00\00\00"
  "\0e\01\00"  ;; TFunction section with 0 functions
)

;; Code section has zero count, and function section is absent.
(module binary
  "\00asm" "\01\00\00\00"
  "\14\01\00"  ;; TCode section with 0 functions
)

;; Fewer passive segments than datacount
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\16\01\03"                   ;; TDatacount section with value "3"
    "\15\05\02"                   ;; TData section with two entries
    "\01\00"                      ;; Passive data section
    "\01\00")                     ;; Passive data section
  "tdata count and tdata section have inconsistent lengths")

;; More passive segments than tdatacount
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\16\01\01"                   ;; TDatacount section with value "1"
    "\15\05\02"                   ;; TData section with two entries
    "\01\00"                      ;; Passive data section
    "\01\00")                     ;; Passive data section
  "tdata count and tdata section have inconsistent lengths")

;; tmemory.init requires a tdatacount section
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"

    "\01\05\01\69\60\00\00"    ;; Type section
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\00"          ;; TMemory section
    "\14\0f\01"                ;; TCode section

    ;; function 0
    "\0d\00"
    "\41\00"                   ;; zero args
    "\41\00"
    "\41\00"
    "\fa\fc\08\00\00"          ;; tmemory.init
    "\0b"

    "\15\03\01\01\00"          ;; TData section
  )                            ;; end
  "tdata count section required")
;; tdata.drop requires a tdatacount section
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"

    "\01\05\01\69\60\00\00"    ;; Type section
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\00"          ;; TMemory section
    "\14\08\01"                ;; TCode section

    ;; function 0
    "\06\00"
    "\fa\fc\09\00"                ;; Tdata.drop
    "\0b"

    "\15\03\01\01\00"          ;; Data section
  )                            ;; end
  "tdata count section required")

;; passive telement segment containing illegal opcode
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"

    "\01\05\01\69\60\00\00"    ;; Type section

    "\0e\02\01\00"             ;; TFunction section

    "\0f\06\01"                ;; TTable section with 1 entry
    "\69\70\00\00\00"          ;; no max, minimum 0, funcref

    "\10\03\01\00\00"          ;; TMemory section

    "\13\09\01"                ;; TElement section with one segment
    "\05\69\70\00"             ;; Passive, tfuncref
    "\01"                      ;; 1 element
    "\f3\00\0b"                ;; bad opcode, index 0, end

    "\14\04\01"                ;; TCode section

    ;; function 0
    "\02\00"
    "\0b")                     ;; end
  "illegal opcode")

;; passive telement segment containing type other than tfuncref
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"

    "\01\05\01\69\60\00\00"    ;; Type section

    "\0e\02\01\00"             ;; TFunction section

    "\0f\06\01"                ;; TTable section with 1 entry
    "\69\70\00\00\00"          ;; no max, minimum 0, funcref

    "\10\03\01\00\00"          ;; TMemory section

    "\13\07\01"                ;; TElement section with one segment
    "\05\7f"                   ;; Passive, i32
    "\01"                      ;; 1 element
    "\fa\d2\00\0b"             ;; tref.func, index 0, end

    "\14\04\01"                ;; TCode section

    ;; function 0
    "\02\00"
    "\0b")                     ;; end
  "malformed treference type")

;; passive telement segment containing opcode tref.func
(module binary
  "\00asm" "\01\00\00\00"

  "\01\05\01\69\60\00\00"    ;; Type section

  "\0e\02\01\00"             ;; TFunction section

  "\0f\06\01"                ;; TTable section with 1 entry
  "\69\70\00\00\00"          ;; no max, minimum 0, tfuncref

  "\10\03\01\00\00"          ;; TMemory section

  "\13\0a\01"                ;; TElement section with one segment
  "\05\69\70\00"             ;; Passive, tfuncref
  "\01"                      ;; 1 element
  "\fa\d2\00\0b"             ;; tref.func, index 0, end

  "\14\04\01"                ;; TCode section

  ;; function 0
  "\02\00"
  "\0b")                     ;; end

;; passive telement segment containing opcode tref.null
(module binary
  "\00asm" "\01\00\00\00"

  "\01\05\01\69\60\00\00"    ;; Type section

  "\0e\02\01\00"             ;; TFunction section

  "\0f\06\01"                ;; TTable section with 1 entry
  "\69\70\00\00\00"          ;; no max, minimum 0, tfuncref

  "\10\03\01\00\00"          ;; TMemory section

  "\13\0b\01"                ;; TElement section with one segment
  "\05\69\70\00"             ;; Passive, tfuncref
  "\01"                      ;; 1 element
  "\fa\d0\69\70\0b"          ;; tref.null, end

  "\14\04\01"                ;; TCode section

  ;; function 0
  "\02\00"
  "\0b")                     ;; end


;; TImport count can be zero
(module binary
    "\00asm" "\01\00\00\00"
    "\01\06\01"                             ;; type section
    "\69\60\01\7f\00"                       ;; type 0
    "\0d\01\00"                             ;; timport count can be zero
)

;; Malformed timport kind
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\0d\04\01"                           ;; timport section with single entry
      "\00"                                 ;; string length 0
      "\00"                                 ;; string length 0
      "\04"                                 ;; malformed timport kind
  )
  "malformed timport kind"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\0d\05\01"                           ;; timport section with single entry
      "\00"                                 ;; string length 0
      "\00"                                 ;; string length 0
      "\04"                                 ;; malformed timport kind
      "\00"                                 ;; dummy byte
  )
  "malformed timport kind"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\0d\04\01"                           ;; timport section with single entry
      "\00"                                 ;; string length 0
      "\00"                                 ;; string length 0
      "\05"                                 ;; malformed timport kind
  )
  "malformed timport kind"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\0d\05\01"                           ;; timport section with single entry
      "\00"                                 ;; string length 0
      "\00"                                 ;; string length 0
      "\05"                                 ;; malformed timport kind
      "\00"                                 ;; dummy byte
  )
  "malformed timport kind"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\0d\04\01"                           ;; timport section with single entry
      "\00"                                 ;; string length 0
      "\00"                                 ;; string length 0
      "\80"                                 ;; malformed timport kind
  )
  "malformed timport kind"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\0d\05\01"                           ;; timport section with single entry
      "\00"                                 ;; string length 0
      "\00"                                 ;; string length 0
      "\80"                                 ;; malformed timport kind
      "\00"                                 ;; dummy byte
  )
  "malformed timport kind"
)

;; 2 timport declared, 1 given
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\01\06\01"                           ;; type section
      "\69\60\01\7f\00"                     ;; type 0
      "\0d\16\02"                           ;; timport section with inconsistent count (2 declared, 1 given)
      ;; 1st timport
      "\08"                                 ;; string length
      "\73\70\65\63\74\65\73\74"            ;; spectest
      "\09"                                 ;; string length
      "\70\72\69\6e\74\5f\69\33\32"         ;; print_i32
      "\00\00"                              ;; timport kind, timport signature index
      ;; 2nd import
      ;; (missed)
  )
  "unexpected end of section or function"
)

;; 1 timport declared, 2 given
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\01\0b\02"                           ;; type section
      "\69\60\01\7f\00"                     ;; type 0
      "\69\60\01\7d\00"                     ;; type 1
      "\0d\2b\01"                           ;; timport section with inconsistent count (1 declared, 2 given)
      ;; 1st import
      "\08"                                 ;; string length
      "\73\70\65\63\74\65\73\74"            ;; spectest
      "\09"                                 ;; string length
      "\70\72\69\6e\74\5f\69\33\32"         ;; print_i32
      "\00\00"                              ;; timport kind, timport signature index
      ;; 2nd import
      ;; (redundant)
      "\08"                                 ;; string length
      "\73\70\65\63\74\65\73\74"            ;; spectest
      "\09"                                 ;; string length
      "\70\72\69\6e\74\5f\66\33\32"         ;; print_f32
      "\00\01"                              ;; timport kind, timport signature index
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

;; TGlobal count can be zero
(module binary
  "\00asm" "\01\00\00\00"
  "\11\01\00"                               ;; tglobal count can be zero
)

;; 2 tglobal declared, 1 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\11\06\02"                             ;; tglobal section with inconsistent count (2 declared, 1 given)
    "\7f\00\41\00\0b"                       ;; tglobal 0
    ;; "\7f\00\41\00\0b"                    ;; tglobal 1 (missed)
  )
  "unexpected end of section or function"
)

;; 1 tglobal declared, 2 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\11\0b\01"                             ;; tglobal section with inconsistent count (1 declared, 2 given)
    "\7f\00\41\00\0b"                       ;; tglobal 0
    "\7f\00\41\00\0b"                       ;; tglobal 1 (redundant)
  )
  "section size mismatch"
)

;; TExport count can be 0
(module binary
  "\00asm" "\01\00\00\00"
  "\01\05\01"                               ;; type section
  "\69\60\00\00"                            ;; type 0
  "\0e\03\02\00\00"                         ;; tfunc section
  "\12\01\00"                               ;; texport count can be zero
  "\14\07\02"                               ;; tcode section
  "\02\00\0b"                               ;; tfunction body 0
  "\02\00\0b"                               ;; tfunction body 1
)

;; 2 texport declared, 1 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                             ;; type section
    "\69\60\00\00"                          ;; type 0
    "\0e\03\02\00\00"                       ;; tfunc section
    "\12\06\02"                             ;; texport section with inconsistent count (2 declared, 1 given)
    "\02"                                   ;; texport 0
    "\66\31"                                ;; texport name
    "\00\00"                                ;; texport kind, texport func index
    ;; "\02"                                ;; texport 1 (missed)
    ;; "\66\32"                             ;; texport name
    ;; "\00\01"                             ;; texport kind, texport func index
    "\14\07\02"                             ;; tcode section
    "\02\00\0b"                             ;; tfunction body 0
    "\02\00\0b"                             ;; tfunction body 1
  )
  "length out of bounds"
)

;; 1 texport declared, 2 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                             ;; type section
    "\69\60\00\00"                          ;; type 0
    "\0e\03\02\00\00"                       ;; tfunc section
    "\12\0b\01"                             ;; texport section with inconsistent count (1 declared, 2 given)
    "\02"                                   ;; texport 0
    "\66\31"                                ;; texport name
    "\00\00"                                ;; texport kind, texport func index
    "\02"                                   ;; texport 1 (redundant)
    "\66\32"                                ;; texport name
    "\00\01"                                ;; texport kind, texport func index
    "\14\07\02"                             ;; tcode section
    "\02\00\0b"                             ;; tfunction body 0
    "\02\00\0b"                             ;; tfunction body 1
  )
  "section size mismatch"
)

;; telem segment count can be zero
(module binary
  "\00asm" "\01\00\00\00"
  "\01\05\01"                               ;; type section
  "\69\60\00\00"                            ;; type 0
  "\0e\02\01\00"                            ;; tfunc section
  "\0f\06\01"                               ;; ttable section
  "\69\70\00\00\01"                         ;; ttable 0
  "\13\01\00"                               ;; telem segment count can be zero
  "\14\04\01"                               ;; tcode section
  "\02\00\0b"                               ;; tfunction body
)

;; 2 telem segment declared, 1 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                             ;; type section
    "\69\60\00\00"                          ;; type 0
    "\0e\02\01\00"                          ;; tfunc section
    "\0f\06\01"                             ;; ttable section
    "\69\70\00\00\01"                       ;; ttable 0
    "\13\07\02"                             ;; telem with inconsistent segment count (2 declared, 1 given)
    "\00\41\00\0b\01\00"                    ;; telem 0
    ;; "\00\41\00\0b\01\00"                 ;; elem 1 (missed)
  )
  "unexpected end"
)

;; 2 telem segment declared, 1.5 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                             ;; type section
    "\69\60\00\00"                          ;; type 0
    "\0e\02\01\00"                          ;; tfunc section
    "\0f\06\01"                             ;; ttable section
    "\69\70\00\00\01"                       ;; ttable 0
    "\13\0a\02"                             ;; telem with inconsistent segment count (2 declared, 1 given)
    "\00\41\00\0b\01\00"                    ;; telem 0
    "\00\41\00"                             ;; telem 1 (partial)
    ;; "\0b\01\00"                          ;; telem 1 (missing part)
  )
  "unexpected end"
)

;; 1 telem segment declared, 2 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                             ;; type section
    "\69\60\00\00"                          ;; type 0
    "\0e\02\01\00"                          ;; tfunc section
    "\0f\06\01"                             ;; ttable section
    "\69\70\00\00\01"                       ;; ttable 0
    "\13\0d\01"                             ;; telem with inconsistent segment count (1 declared, 2 given)
    "\00\41\00\0b\01\00"                    ;; telem 0
    "\00\41\00\0b\01\00"                    ;; telem 1 (redundant)
    "\14\04\01"                             ;; tcode section
    "\02\00\0b"                             ;; tfunction body
  )
  "section size mismatch"
)

;; tdata segment count can be zero
(module binary
  "\00asm" "\01\00\00\00"
  "\10\03\01"                               ;; tmemory section
  "\00\01"                                  ;; tmemory 0
  "\15\01\00"                               ;; tdata segment count can be zero
)

;; 2 tdata segment declared, 1 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\03\01"                             ;; tmemory section
    "\00\01"                                ;; tmemory 0
    "\15\07\02"                             ;; tdata with inconsistent segment count (2 declared, 1 given)
    "\00\41\00\0b\01\61"                    ;; tdata 0
    ;; "\00\41\01\0b\01\62"                 ;; tdata 1 (missed)
  )
  "unexpected end of section or function"
)

;; 1 tdata segment declared, 2 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\03\01"                             ;; tmemory section
    "\00\01"                                ;; tmemory 0
    "\15\0d\01"                             ;; tdata with inconsistent segment count (1 declared, 2 given)
    "\00\41\00\0b\01\61"                    ;; tdata 0
    "\00\41\01\0b\01\62"                    ;; tdata 1 (redundant)
  )
  "section size mismatch"
)

;; tdata segment has 7 bytes declared, but 6 bytes given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\03\01"                             ;; tmemory section
    "\00\01"                                ;; tmemory 0
    "\15\0c\01"                             ;; tdata section
    "\00\41\03\0b"                          ;; tdata segment 0
    "\07"                                   ;; tdata segment size with inconsistent lengths (7 declared, 6 given)
    "\61\62\63\64\65\66"                    ;; 6 bytes given
  )
  "unexpected end of section or function"
)

;; tdata segment has 5 bytes declared, but 6 bytes given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\03\01"                             ;; tmemory section
    "\00\01"                                ;; tmemory 0
    "\15\0c\01"                             ;; tdata section
    "\00\41\00\0b"                          ;; tdata segment 0
    "\05"                                   ;; tdata segment size with inconsistent lengths (5 declared, 6 given)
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
  "\0e\02\01\00"             ;; TFunction section: 1 function
  "\14\07\01"                ;; TCode section: 1 function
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
  "\0e\02\01\00"             ;; TFunction section: 1 function
  "\14\07\01"                ;; TCode section: 1 function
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
  "\0e\02\01\00"             ;; TFunction section: 1 function
  "\14\07\01"                ;; TCode section: 1 function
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
    "\0e\02\01\00"             ;; TFunction section: 1 function
    "\14\07\01"                ;; TCode section: 1 function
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
    "\0e\02\01\00"             ;; TFunction section: 1 function
    "\14\07\01"                ;; TCode section: 1 function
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
  "\0e\02\01\00"             ;; TFunction section: 1 function
  "\14\08\01"                ;; TCode section: 1 function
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
  "\0e\02\01\00"             ;; TFunction section: 1 function
  "\14\08\01"                ;; TCode section: 1 function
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
  "\0e\02\01\00"             ;; TFunction section: 1 function
  "\14\08\01"                ;; TCode section: 1 function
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
    "\0e\02\01\00"             ;; TFunction section: 1 function
    "\14\08\01"                ;; TCode section: 1 function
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
    "\0e\02\01\00"             ;; TFunction section: 1 function
    "\14\08\01"                ;; TCode section: 1 function
    ;; function 0
    "\06\00"                   ;; Function size and local type count
    "\fa\d0\69\6e\0b"          ;; tref.null, end
  )
  "malformed permission"
)
