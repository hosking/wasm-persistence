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

;; Function with missing end marker (at EOF)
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


;; Type count can be zero
(module binary
  "\00asm" "\01\00\00\00"
  "\01\01\00"                               ;; type count can be zero
)

;; 2 type declared, 1 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\07\02"                             ;; type section with inconsistent count (2 declared, 1 given)
    "\60\00\00"                             ;; 1st type
    ;; "\60\00\00"                          ;; 2nd type (missed)
  )
  "length out of bounds"
)

;; 1 type declared, 2 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\07\01"                             ;; type section with inconsistent count (1 declared, 2 given)
    "\60\00\00"                             ;; 1st type
    "\60\00\00"                             ;; 2nd type (redundant)
  )
  "section size mismatch"
)

;; Import count can be zero
(module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                             ;; type section
    "\60\01\7f\00"                          ;; type 0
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
      "\01\05\01"                           ;; type section
      "\60\01\7f\00"                        ;; type 0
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
      "\01\09\02"                           ;; type section
      "\60\01\7f\00"                        ;; type 0
      "\60\01\7d\00"                        ;; type 1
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

;; Table count can be zero
(module binary
    "\00asm" "\01\00\00\00"
    "\04\01\00"                             ;; table count can be zero
)

;; 1 table declared, 0 given
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\04\01\01"                           ;; table section with inconsistent count (1 declared, 0 given)
      ;; "\70\01\00\00"                     ;; table entity
  )
  "unexpected end of section or function"
)

;; Malformed table limits flag
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\04\03\01"                           ;; table section with one entry
      "\70"                                 ;; anyfunc
      "\02"                                 ;; malformed table limits flag
  )
  "integer too large"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\04\04\01"                           ;; table section with one entry
      "\70"                                 ;; anyfunc
      "\02"                                 ;; malformed table limits flag
      "\00"                                 ;; dummy byte
  )
  "integer too large"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\04\06\01"                           ;; table section with one entry
      "\70"                                 ;; anyfunc
      "\81\00"                              ;; malformed table limits flag as LEB128
      "\00\00"                              ;; dummy bytes
  )
  "integer representation too long"
)

;; Memory count can be zero
(module binary
    "\00asm" "\01\00\00\00"
    "\05\01\00"                             ;; memory count can be zero
)

;; 1 memory declared, 0 given
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\05\01\01"                           ;; memory section with inconsistent count (1 declared, 0 given)
      ;; "\00\00"                           ;; memory 0 (missed)
  )
  "unexpected end of section or function"
)

;; Malformed memory limits flag
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\05\02\01"                           ;; memory section with one entry
      "\02"                                 ;; malformed memory limits flag
  )
  "integer too large"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\05\03\01"                           ;; memory section with one entry
      "\02"                                 ;; malformed memory limits flag
      "\00"                                 ;; dummy byte
  )
  "integer too large"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\05\05\01"                           ;; memory section with one entry
      "\81\00"                              ;; malformed memory limits flag as LEB128
      "\00\00"                              ;; dummy bytes
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
      "\00asm" "\01\00\00\00"
      "\05\05\01"                           ;; memory section with one entry
      "\81\01"                              ;; malformed memory limits flag as LEB128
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
    "\06\06\02"                             ;; global section with inconsistent count (2 declared, 1 given)
    "\7f\00\41\00\0b"                       ;; global 0
    ;; "\7f\00\41\00\0b"                    ;; global 1 (missed)
  )
  "unexpected end of section or function"
)

;; 1 global declared, 2 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\0b\01"                             ;; global section with inconsistent count (1 declared, 2 given)
    "\7f\00\41\00\0b"                       ;; global 0
    "\7f\00\41\00\0b"                       ;; global 1 (redundant)
  )
  "section size mismatch"
)

;; Export count can be 0
(module binary
  "\00asm" "\01\00\00\00"
  "\01\04\01"                               ;; type section
  "\60\00\00"                               ;; type 0
  "\03\03\02\00\00"                         ;; func section
  "\07\01\00"                               ;; export count can be zero
  "\0a\07\02"                               ;; code section
  "\02\00\0b"                               ;; function body 0
  "\02\00\0b"                               ;; function body 1
)

;; 2 export declared, 1 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01"                             ;; type section
    "\60\00\00"                             ;; type 0
    "\03\03\02\00\00"                       ;; func section
    "\07\06\02"                             ;; export section with inconsistent count (2 declared, 1 given)
    "\02"                                   ;; export 0
    "\66\31"                                ;; export name
    "\00\00"                                ;; export kind, export func index
    ;; "\02"                                ;; export 1 (missed)
    ;; "\66\32"                             ;; export name
    ;; "\00\01"                             ;; export kind, export func index
    "\0a\07\02"                             ;; code section
    "\02\00\0b"                             ;; function body 0
    "\02\00\0b"                             ;; function body 1
  )
  "length out of bounds"
)

;; 1 export declared, 2 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01"                             ;; type section
    "\60\00\00"                             ;; type 0
    "\03\03\02\00\00"                       ;; func section
    "\07\0b\01"                             ;; export section with inconsistent count (1 declared, 2 given)
    "\02"                                   ;; export 0
    "\66\31"                                ;; export name
    "\00\00"                                ;; export kind, export func index
    "\02"                                   ;; export 1 (redundant)
    "\66\32"                                ;; export name
    "\00\01"                                ;; export kind, export func index
    "\0a\07\02"                             ;; code section
    "\02\00\0b"                             ;; function body 0
    "\02\00\0b"                             ;; function body 1
  )
  "section size mismatch"
)

;; elem segment count can be zero
(module binary
  "\00asm" "\01\00\00\00"
  "\01\04\01"                               ;; type section
  "\60\00\00"                               ;; type 0
  "\03\02\01\00"                            ;; func section
  "\04\04\01"                               ;; table section
  "\70\00\01"                               ;; table 0
  "\09\01\00"                               ;; elem segment count can be zero
  "\0a\04\01"                               ;; code section
  "\02\00\0b"                               ;; function body
)

;; 2 elem segment declared, 1 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01"                             ;; type section
    "\60\00\00"                             ;; type 0
    "\03\02\01\00"                          ;; func section
    "\04\04\01"                             ;; table section
    "\70\00\01"                             ;; table 0
    "\09\07\02"                             ;; elem with inconsistent segment count (2 declared, 1 given)
    "\00\41\00\0b\01\00"                    ;; elem 0
    ;; "\00\41\00\0b\01\00"                 ;; elem 1 (missed)
  )
  "unexpected end"
)

;; 2 elem segment declared, 1.5 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01"                             ;; type section
    "\60\00\00"                             ;; type 0
    "\03\02\01\00"                          ;; func section
    "\04\04\01"                             ;; table section
    "\70\00\01"                             ;; table 0
    "\09\0a\02"                             ;; elem with inconsistent segment count (2 declared, 1 given)
    "\00\41\00\0b\01\00"                    ;; elem 0
    "\00\41\00"                             ;; elem 1 (partial)
    ;; "\0b\01\00"                          ;; elem 1 (missing part)
  )
  "unexpected end"
)

;; 1 elem segment declared, 2 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01"                             ;; type section
    "\60\00\00"                             ;; type 0
    "\03\02\01\00"                          ;; func section
    "\04\04\01"                             ;; table section
    "\70\00\01"                             ;; table 0
    "\09\0d\01"                             ;; elem with inconsistent segment count (1 declared, 2 given)
    "\00\41\00\0b\01\00"                    ;; elem 0
    "\00\41\00\0b\01\00"                    ;; elem 1 (redundant)
    "\0a\04\01"                             ;; code section
    "\02\00\0b"                             ;; function body
  )
  "section size mismatch"
)

;; data segment count can be zero
(module binary
  "\00asm" "\01\00\00\00"
  "\05\03\01"                               ;; memory section
  "\00\01"                                  ;; memory 0
  "\0b\01\00"                               ;; data segment count can be zero
)

;; 2 data segment declared, 1 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\05\03\01"                             ;; memory section
    "\00\01"                                ;; memory 0
    "\0b\07\02"                             ;; data with inconsistent segment count (2 declared, 1 given)
    "\00\41\00\0b\01\61"                    ;; data 0
    ;; "\00\41\01\0b\01\62"                 ;; data 1 (missed)
  )
  "unexpected end of section or function"
)

;; 1 data segment declared, 2 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\05\03\01"                             ;; memory section
    "\00\01"                                ;; memory 0
    "\0b\0d\01"                             ;; data with inconsistent segment count (1 declared, 2 given)
    "\00\41\00\0b\01\61"                    ;; data 0
    "\00\41\01\0b\01\62"                    ;; data 1 (redundant)
  )
  "section size mismatch"
)

;; data segment has 7 bytes declared, but 6 bytes given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\05\03\01"                             ;; memory section
    "\00\01"                                ;; memory 0
    "\0b\0c\01"                             ;; data section
    "\00\41\03\0b"                          ;; data segment 0
    "\07"                                   ;; data segment size with inconsistent lengths (7 declared, 6 given)
    "\61\62\63\64\65\66"                    ;; 6 bytes given
  )
  "unexpected end of section or function"
)

;; data segment has 5 bytes declared, but 6 bytes given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\05\03\01"                             ;; memory section
    "\00\01"                                ;; memory 0
    "\0b\0c\01"                             ;; data section
    "\00\41\00\0b"                          ;; data segment 0
    "\05"                                   ;; data segment size with inconsistent lengths (5 declared, 6 given)
    "\61\62\63\64\65\66"                    ;; 6 bytes given
  )
  "section size mismatch"
)

;; br_table target count can be zero
(module binary
  "\00asm" "\01\00\00\00"
  "\01\04\01"                               ;; type section
  "\60\00\00"                               ;; type 0
  "\03\02\01\00"                            ;; func section
  "\0a\11\01"                               ;; code section
  "\0f\00"                                  ;; func 0
  "\02\40"                                  ;; block 0
  "\41\01"                                  ;; condition of if 0
  "\04\40"                                  ;; if 0
  "\41\01"                                  ;; index of br_table element
  "\0e\00"                                  ;; br_table target count can be zero
  "\02"                                     ;; break depth for default
  "\0b\0b\0b"                               ;; end
)

;; 1 br_table target declared, 2 given
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01"                             ;; type section
    "\60\00\00"                             ;; type 0
    "\03\02\01\00"                          ;; func section
    "\0a\13\01"                             ;; code section
    "\11\00"                                ;; func 0
    "\02\40"                                ;; block 0
    "\41\01"                                ;; condition of if 0
    "\04\40"                                ;; if 0
    "\41\01"                                ;; index of br_table element
    "\0e\01"                                ;; br_table with inconsistent target count (1 declared, 2 given)
    "\00"                                   ;; break depth 0
    "\01"                                   ;; break depth 1
    "\02"                                   ;; break depth for default
    "\0b\0b\0b"                             ;; end
  )
  "unexpected end of section or function"
)

;; Start section
(module binary
  "\00asm" "\01\00\00\00"
  "\01\04\01\60\00\00"       ;; Type section
  "\03\02\01\00"             ;; Function section
  "\08\01\00"                ;; Start section: function 0

  "\0a\04\01"                ;; Code section
  ;; function 0
  "\02\00"
  "\0b"                      ;; end
)

;; Multiple start sections
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\04\01\60\00\00"       ;; Type section
    "\03\02\01\00"             ;; Function section
    "\08\01\00"                ;; Start section: function 0
    "\08\01\00"                ;; Start section: function 0

    "\0a\04\01"                ;; Code section
    ;; function 0
    "\02\00"
    "\0b"                      ;; end
  )
  "unexpected content after last section"
)
