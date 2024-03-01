;; Unsigned LEB128 can have non-minimal length
(module binary
  "\00asm" "\01\00\00\00"
  "\10\04\01"                          ;; TMemory section with 1 entry
  "\00\82\00"                          ;; no max, minimum 2
)
(module binary
  "\00asm" "\01\00\00\00"
  "\10\07\01"                          ;; TMemory section with 1 entry
  "\00\82\80\80\80\00"                 ;; no max, minimum 2
)
(module binary
  "\00asm" "\01\00\00\00"
  "\10\06\01"                          ;; TMemory section with 1 entry
  "\01\82\00"                          ;; minimum 2
  "\82\00"                             ;; max 2
)
(module binary
  "\00asm" "\01\00\00\00"
  "\10\09\01"                          ;; TMemory section with 1 entry
  "\01\82\00"                          ;; minimum 2
  "\82\80\80\80\00"                    ;; max 2
)
(module binary
  "\00asm" "\01\00\00\00"
  "\10\03\01"                          ;; TMemory section with 1 entry
  "\00\00"                             ;; no max, minimum 0
  "\15\07\01"                          ;; TData section with 1 entry
  "\80\00"                             ;; Memory index 0, encoded with 2 bytes
  "\41\00\0b\00"                       ;; (i32.const 0) with contents ""
)
(module binary
  "\00asm" "\01\00\00\00"
  "\0f\06\01"                          ;; TTable section with 1 entry
  "\69\70\00\00\00"                    ;; no max, minimum 0, tfuncref
  "\13\09\01"                          ;; TElement section with 1 entry
  "\02"                                ;; TElement with explicit table index
  "\80\00"                             ;; TTable index 0, encoded with 2 bytes
  "\41\00\0b\00\00"                    ;; (i32.const 0) with no elements
)
(module binary
  "\00asm" "\01\00\00\00"
  "\01\09\01"                          ;; type section
  "\69\60"                             ;; tfunc type
  "\82\00"                             ;; num params 2, encoded with 2 bytes
  "\7f\7e"                             ;; param type
  "\01"                                ;; num results
  "\7f"                                ;; result type
)
(module binary
  "\00asm" "\01\00\00\00"
  "\01\09\01"                          ;; type section
  "\69\60"                             ;; tfunc type
  "\02"                                ;; num params
  "\7f\7e"                             ;; param type
  "\81\00"                             ;; num results 1, encoded with 2 bytes
  "\7f"                                ;; result type
)
(module binary
  "\00asm" "\01\00\00\00"
  "\01\06\01"                          ;; type section
  "\69\60\01\7f\00"                    ;; tfunction type
  "\0d\18\01"                          ;; timport section
  "\88\00"                             ;; module name length 8, encoded with 2 bytes
  "\73\70\65\63\74\65\73\74"           ;; module name
  "\0a"                                ;; entity name length
  "\74\70\72\69\6e\74\5f\69\33\32"     ;; entity name
  "\00"                                ;; timport kind
  "\00"                                ;; timport signature index
)
(module binary
  "\00asm" "\01\00\00\00"
  "\01\06\01"                          ;; type section
  "\69\60\01\7f\00"                    ;; tfunction type
  "\0d\18\01"                          ;; timport section
  "\08"                                ;; module name length
  "\73\70\65\63\74\65\73\74"           ;; module name
  "\8a\00"                             ;; entity name length 10, encoded with 2 bytes
  "\74\70\72\69\6e\74\5f\69\33\32"     ;; entity name
  "\00"                                ;; timport kind
  "\00"                                ;; timport signature index
)
(module binary
  "\00asm" "\01\00\00\00"
  "\01\06\01"                          ;; type section
  "\69\60\01\7f\00"                    ;; tfunction type
  "\0d\18\01"                          ;; timport section
  "\08"                                ;; module name length
  "\73\70\65\63\74\65\73\74"           ;; module name
  "\0a"                                ;; entity name length 10
  "\74\70\72\69\6e\74\5f\69\33\32"     ;; entity name
  "\00"                                ;; timport kind
  "\80\00"                             ;; timport signature index, encoded with 2 bytes
)
(module binary
  "\00asm" "\01\00\00\00"
  "\01\05\01"                          ;; type section
  "\69\60\00\00"                       ;; tfunction type
  "\0e\03\01"                          ;; tfunction section
  "\80\00"                             ;; function 0 signature index, encoded with 2 bytes
  "\14\04\01"                          ;; tcode section
  "\02\00\0b"                          ;; function body
)
(module binary
  "\00asm" "\01\00\00\00"
  "\01\05\01"                          ;; type section
  "\69\60\00\00"                       ;; tfunc type
  "\0e\02\01\00"                       ;; tfunction section
  "\12\07\01"                          ;; texport section
  "\82\00"                             ;; string length 2, encoded with 2 bytes
  "\66\31"                             ;; texport name f1
  "\00"                                ;; texport kind
  "\00"                                ;; texport func index
  "\14\04\01"                          ;; tcode section
  "\02\00\0b"                          ;; function body
)
(module binary
  "\00asm" "\01\00\00\00"
  "\01\05\01"                          ;; type section
  "\69\60\00\00"                       ;; tfunc type
  "\0e\02\01\00"                       ;; tfunction section
  "\12\07\01"                          ;; texport section
  "\02"                                ;; string length 2
  "\66\31"                             ;; texport name f1
  "\00"                                ;; texport kind
  "\80\00"                             ;; texport func index, encoded with 2 bytes
  "\14\04\01"                          ;; tcode section
  "\02\00\0b"                          ;; function body
)
(module binary
  "\00asm" "\01\00\00\00"
  "\01\05\01"                          ;; type section
  "\69\60\00\00"                       ;; tfunc type
  "\0e\02\01\00"                       ;; efunction section
  "\14"                                ;; tcode section
  "\05"                                ;; section size
  "\81\00"                             ;; num functions, encoded with 2 bytes
  "\02\00\0b"                          ;; function body
)

;; Signed LEB128 can have non-minimal length
(module binary
  "\00asm" "\01\00\00\00"
  "\06\08\01"                          ;; Global section with 1 entry
  "\7f\00\01"                          ;; i32, immutable, TxnGlobal
  "\41\80\00"                          ;; i32.const 0
  "\0b"                                ;; end
)
(module binary
  "\00asm" "\01\00\00\00"
  "\06\08\01"                          ;; Global section with 1 entry
  "\7f\00\01"                          ;; i32, immutable, TxnGlobal
  "\41\ff\7f"                          ;; i32.const -1
  "\0b"                                ;; end
)
(module binary
  "\00asm" "\01\00\00\00"
  "\06\0b\01"                          ;; Global section with 1 entry
  "\7f\00\01"                          ;; i32, immutable, TxnGlobal
  "\41\80\80\80\80\00"                 ;; i32.const 0
  "\0b"                                ;; end
)
(module binary
  "\00asm" "\01\00\00\00"
  "\06\0b\01"                          ;; Global section with 1 entry
  "\7f\00\01"                          ;; i32, immutable, TxnGlobal
  "\41\ff\ff\ff\ff\7f"                 ;; i32.const -1
  "\0b"                                ;; end
)

(module binary
  "\00asm" "\01\00\00\00"
  "\06\08\01"                          ;; Global section with 1 entry
  "\7e\00\01"                          ;; i64, immutable, TxnGlobal
  "\42\80\00"                          ;; i64.const 0 with unused bits set
  "\0b"                                ;; end
)
(module binary
  "\00asm" "\01\00\00\00"
  "\06\08\01"                          ;; Global section with 1 entry
  "\7e\00\01"                          ;; i64, immutable, TxnGlocal
  "\42\ff\7f"                          ;; i64.const -1 with unused bits unset
  "\0b"                                ;; end
)
(module binary
  "\00asm" "\01\00\00\00"
  "\06\10\01"                          ;; Global section with 1 entry
  "\7e\00\01"                          ;; i64, immutable, TxnGlocal
  "\42\80\80\80\80\80\80\80\80\80\00"  ;; i64.const 0 with unused bits set
  "\0b"                                ;; end
)
(module binary
  "\00asm" "\01\00\00\00"
  "\06\10\01"                          ;; Global section with 1 entry
  "\7e\00\01"                          ;; i64, immutable, TxnGlocal
  "\42\ff\ff\ff\ff\ff\ff\ff\ff\ff\7f"  ;; i64.const -1 with unused bits unset
  "\0b"                                ;; end
)

;; Unsigned LEB128 must not be overlong
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\08\01"                          ;; TMemory section with 1 entry
    "\00\82\80\80\80\80\00"              ;; no max, minimum 2 with one byte too many
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\0a\01"                          ;; TMemory section with 1 entry
    "\01\82\00"                          ;; minimum 2
    "\82\80\80\80\80\00"                 ;; max 2 with one byte too many
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\03\01"                          ;; TMemory section with 1 entry
    "\00\00"                             ;; no max, minimum 0
    "\0b\0b\01"                          ;; Data section with 1 entry
    "\80\80\80\80\80\00"                 ;; Memory index 0 with one byte too many
    "\41\00\0b\00"                       ;; (i32.const 0) with contents ""
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\0f\06\01"                          ;; TTable section with 1 entry
    "\69\70\00\00\00"                    ;; no max, minimum 0, funcref
    "\13\0b\01"                          ;; TElement section with 1 entry
    "\80\80\80\80\80\00"                 ;; TTable index 0 with one byte too many
    "\41\00\0b\00"                       ;; (i32.const 0) with no elements
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\0d\01"                          ;; type section
    "\69\60"                             ;; tfunc type
    "\82\80\80\80\80\00"                 ;; num params 2 with one byte too many
    "\7f\7e"                             ;; param type
    "\01"                                ;; num result
    "\7f"                                ;; result type
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\0d\01"                          ;; type section
    "\69\60"                             ;; func type
    "\02"                                ;; num params
    "\7f\7e"                             ;; param type
    "\81\80\80\80\80\00"                 ;; num result 1 with one byte too many
    "\7f"                                ;; result type
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\06\01"                          ;; type section
    "\69\60\01\7f\00"                    ;; function type
    "\0d\1b\01"                          ;; timport section
    "\88\80\80\80\80\00"                 ;; module name length 8 with one byte too many
    "\73\70\65\63\74\65\73\74"           ;; module name
    "\09"                                ;; entity name length
    "\70\72\69\6e\74\5f\69\33\32"        ;; entity name
    "\00"                                ;; timport kind
    "\00"                                ;; timport signature index
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\06\01"                          ;; type section
    "\69\60\01\7f\00"                    ;; tfunction type
    "\0d\1b\01"                          ;; timport section
    "\08"                                ;; module name length
    "\73\70\65\63\74\65\73\74"           ;; module name
    "\89\80\80\80\80\00"                 ;; entity name length 9 with one byte too many
    "\70\72\69\6e\74\5f\69\33\32"        ;; entity name
    "\00"                                ;; timport kind
    "\00"                                ;; timport signature index
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\06\01"                          ;; type section
    "\69\60\01\7f\00"                    ;; tfunction type
    "\0d\1b\01"                          ;; timport section
    "\08"                                ;; module name length
    "\73\70\65\63\74\65\73\74"           ;; module name
    "\09"                                ;; entity name length 9
    "\70\72\69\6e\74\5f\69\33\32"        ;; entity name
    "\00"                                ;; timport kind
    "\80\80\80\80\80\00"                 ;; timport signature index 0 with one byte too many
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                          ;; type section
    "\69\60\00\00"                       ;; tfunction type
    "\0e\03\01"                          ;; tfunction section
    "\80\80\80\80\80\00"                 ;; function 0 signature index with one byte too many
    "\14\04\01"                          ;; tcode section
    "\02\00\0b"                          ;; function body
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                          ;; type section
    "\69\60\00\00"                       ;; tfunc type
    "\0e\02\01\00"                       ;; tfunction section
    "\12\0b\01"                          ;; texport section
    "\82\80\80\80\80\00"                 ;; string length 2 with one byte too many
    "\66\31"                             ;; texport name f1
    "\00"                                ;; texport kind
    "\00"                                ;; texport func index
    "\14\04\01"                          ;; tcode section
    "\02\00\0b"                          ;; function body
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                          ;; type section
    "\69\60\00\00"                       ;; tfunc type
    "\0e\02\01\00"                       ;; tfunction section
    "\12\0b\01"                          ;; texport section
    "\02"                                ;; string length 2
    "\66\31"                             ;; texport name f1
    "\00"                                ;; texport kind
    "\80\80\80\80\80\00"                 ;; texport func index 0 with one byte too many
    "\14\04\01"                          ;; tcode section
    "\02\00\0b"                          ;; function body
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                          ;; type section
    "\69\60\00\00"                       ;; tfunc type
    "\0e\02\01\00"                       ;; tfunction section
    "\14"                                ;; tcode section
    "\05"                                ;; section size
    "\81\80\80\80\80\00"                 ;; num functions 1 with one byte too many
    "\02\00\0b"                          ;; function body
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"              ;; Type section
    "\0e\02\01\00"                       ;; TFunction section
    "\10\03\01\00\01"                    ;; TMemory section
    "\14\11\01"                          ;; TCode section
    ;; function 0
    "\0f\01\01"                          ;; local type count
    "\7f"                                ;; i32
    "\41\00"                             ;; i32.const 0
    "\28"                                ;; i32.load
    "\02"                                ;; alignment 2
    "\82\80\80\80\80\80\80\80\80\80\00"  ;; offset 2 with one byte too many
    "\1a"                                ;; drop
    "\0b"                                ;; end
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\01"          ;; TMemory section
    "\14\11\01"                ;; TCode section
    ;; function 0
    "\0f\01\01"                ;; local type count
    "\7f"                      ;; i32
    "\41\00"                   ;; i32.const 0
    "\28"                      ;; i32.load
    "\82\80\80\80\80\00"       ;; alignment 2 with one byte too many
    "\00"                      ;; offset 0
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\01"          ;; TMemory section
    "\14\12\01"                ;; TCode section
    ;; function 0
    "\10\01\01"                ;; local type count
    "\7f"                      ;; i32
    "\41\00"                   ;; i32.const 0
    "\41\03"                   ;; i32.const 3
    "\36"                      ;; i32.store
    "\82\80\80\80\80\00"       ;; alignment 2 with one byte too many
    "\03"                      ;; offset 3
    "\0b"                      ;; end
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"              ;; Type section
    "\0e\02\01\00"                       ;; Function section
    "\10\03\01\00\01"                    ;; TMemory section
    "\14\12\01"                          ;; TCode section
    ;; function 0
    "\10\01\01"                          ;; local type count
    "\7f"                                ;; i32
    "\41\00"                             ;; i32.const 0
    "\41\03"                             ;; i32.const 3
    "\36"                                ;; i32.store
    "\02"                                ;; alignment 2
    "\82\80\80\80\80\80\80\80\80\80\00"  ;; offset 2 with one byte too many
    "\0b"                                ;; end
  )
  "integer representation too long"
)

;; Signed LEB128 must not be overlong
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\0c\01"                          ;; Global section with 1 entry
    "\7f\00\01"                          ;; i32, immutable, TxnGlocal
    "\41\80\80\80\80\80\00"              ;; i32.const 0 with one byte too many
    "\0b"                                ;; end
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\0c\01"                          ;; Global section with 1 entry
    "\7f\00\01"                          ;; i32, immutable, TxnGlocal
    "\41\ff\ff\ff\ff\ff\7f"              ;; i32.const -1 with one byte too many
    "\0b"                                ;; end
  )
  "integer representation too long"
)

(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\11\01"                          ;; Global section with 1 entry
    "\7e\00\01"                          ;; i64, immutable, TxnGlocal
    "\42\80\80\80\80\80\80\80\80\80\80\00"  ;; i64.const 0 with one byte too many
    "\0b"                                ;; end
  )
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\11\01"                          ;; Global section with 1 entry
    "\7e\00\01"                          ;; i64, immutable, TxnGlocal
    "\42\ff\ff\ff\ff\ff\ff\ff\ff\ff\ff\7f"  ;; i64.const -1 with one byte too many
    "\0b"                                ;; end
  )
  "integer representation too long"
)

;; Unsigned LEB128s zero-extend
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\07\01"                          ;; TMemory section with 1 entry
    "\00\82\80\80\80\70"                 ;; no max, minimum 2 with unused bits set
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\07\01"                          ;; TMemory section with 1 entry
    "\00\82\80\80\80\40"                 ;; no max, minimum 2 with some unused bits set
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\09\01"                          ;; TMemory section with 1 entry
    "\01\82\00"                          ;; minimum 2
    "\82\80\80\80\10"                    ;; max 2 with unused bits set
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\09\01"                          ;; TMemory section with 1 entry
    "\01\82\00"                          ;; minimum 2
    "\82\80\80\80\40"                    ;; max 2 with some unused bits set
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\10\03\01"                          ;; TMemory section with 1 entry
    "\00\00"                             ;; no max, minimum 0
    "\15\0a\01"                          ;; TData section with 1 entry
    "\80\80\80\80\10"                    ;; TMemory index 0 with unused bits set
    "\41\00\0b\00"                       ;; (i32.const 0) with contents ""
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\0f\06\01"                          ;; TTable section with 1 entry
    "\69\70\00\00\00"                    ;; no max, minimum 0, tfuncref
    "\13\0a\01"                          ;; TElement section with 1 entry
    "\80\80\80\80\10"                    ;; TTable index 0 with unused bits set
    "\41\00\0b\00"                       ;; (i32.const 0) with no elements
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\0c\01"                          ;; type section
    "\69\60"                             ;; tfunc type
    "\82\80\80\80\10"                    ;; num params 2 with unused bits set
    "\7f\7e"                             ;; param type
    "\01"                                ;; num result
    "\7f"                                ;; result type
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\0c\01"                          ;; type section
    "\69\60"                             ;; tfunc type
    "\02"                                ;; num params
    "\7f\7e"                             ;; param type
    "\81\80\80\80\40"                    ;; num result 1 with unused bits set
    "\7f"                                ;; result type
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\06\01"                          ;; type section
    "\69\60\01\7f\00"                    ;; tfunction type
    "\0d\1a\01"                          ;; timport section
    "\88\80\80\80\10"                    ;; module name length 8 with unused bits set
    "\73\70\65\63\74\65\73\74"           ;; module name
    "\09"                                ;; entity name length
    "\70\72\69\6e\74\5f\69\33\32"        ;; entity name
    "\00"                                ;; timport kind
    "\00"                                ;; timport signature index
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\06\01"                          ;; type section
    "\69\60\01\7f\00"                    ;; tfunction type
    "\0d\1a\01"                          ;; timport section
    "\08"                                ;; module name length
    "\73\70\65\63\74\65\73\74"           ;; module name
    "\89\80\80\80\40"                    ;; entity name length 9 with unused bits set
    "\70\72\69\6e\74\5f\69\33\32"        ;; entity name
    "\00"                                ;; timport kind
    "\00"                                ;; timport signature index
  )
  "integer too large"
)
(assert_malformed
(module binary
  "\00asm" "\01\00\00\00"
  "\01\06\01"                          ;; type section
  "\69\60\01\7f\00"                    ;; tfunction type
  "\0d\1a\01"                          ;; timport section
  "\08"                                ;; module name length
  "\73\70\65\63\74\65\73\74"           ;; module name
  "\09"                                ;; entity name length 9
  "\70\72\69\6e\74\5f\69\33\32"        ;; entity name
  "\00"                                ;; timport kind
  "\80\80\80\80\10"                    ;; timport signature index 0 with unused bits set
)
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                          ;; type section
    "\69\60\00\00"                       ;; tfunction type
    "\0e\06\01"                          ;; tfunction section
    "\80\80\80\80\10"                    ;; function 0 signature index with unused bits set
    "\14\04\01"                          ;; tcode section
    "\02\00\0b"                          ;; function body
  )
  "integer too large"
)

(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                          ;; type section
    "\69\60\00\00"                       ;; tfunc type
    "\0e\02\01\00"                       ;; tfunction section
    "\12\0a\01"                          ;; texport section
    "\82\80\80\80\10"                    ;; string length 2 with unused bits set
    "\66\31"                             ;; texport name f1
    "\00"                                ;; texport kind
    "\00"                                ;; texport func index
    "\14\04\01"                          ;; tcode section
    "\02\00\0b"                          ;; function body
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                          ;; type section
    "\69\60\00\00"                       ;; tfunc type
    "\0e\02\01\00"                       ;; tfunction section
    "\12\0a\01"                          ;; texport section
    "\02"                                ;; string length 2
    "\66\31"                             ;; texport name f1
    "\00"                                ;; texport kind
    "\80\80\80\80\10"                    ;; texport func index with unused bits set
    "\14\04\01"                          ;; tcode section
    "\02\00\0b"                          ;; function body
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                          ;; type section
    "\69\60\00\00"                       ;; tfunc type
    "\0e\02\01\00"                       ;; tfunction section
    "\14"                                ;; tcode section
    "\08"                                ;; section size
    "\81\80\80\80\10"                    ;; num functions 1 with unused bits set
    "\02\00\0b"                          ;; function body
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"           ;; Type section
    "\0e\02\01\00"                    ;; TFunction section
    "\10\03\01\00\01"                 ;; TMemory section
    "\14\10\01"                       ;; TCode section
    ;; function 0
    "\0e\01\01"                       ;; local type count
    "\7f"                             ;; i32
    "\41\00"                          ;; i32.const 0
    "\28"                             ;; i32.load
    "\02"                             ;; alignment 2
    "\82\80\80\80\80\80\80\80\80\10"  ;; offset 2 with unused bits set
    "\1a"                             ;; drop
    "\0b"                             ;; end
  )
  ;; TODO: This changes to "integer too large" with memory64.
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"           ;; Type section
    "\0e\02\01\00"                    ;; TFunction section
    "\10\03\01\00\01"                 ;; TMemory section
    "\14\10\01"                       ;; TCode section
    ;; function 0
    "\0e\01\01"                       ;; local type count
    "\7f"                             ;; i32
    "\41\00"                          ;; i32.const 0
    "\28"                             ;; i32.load
    "\02"                             ;; alignment 2
    "\82\80\80\80\80\80\80\80\80\40"  ;; offset 2 with some unused bits set
    "\1a"                             ;; drop
    "\0b"                             ;; end
  )
  ;; TODO: This changes to "integer too large" with memory64.
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\01"          ;; TMemory section
    "\14\10\01"                ;; TCode section
    "\0e\01\01"                ;; local type count
    "\7f"                      ;; i32
    "\41\00"                   ;; i32.const 0
    "\28"                      ;; i32.load
    "\82\80\80\80\10"          ;; alignment 2 with unused bits set
    "\00"                      ;; offset 0
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\01"          ;; TMemory section
    "\14\10\01"                ;; TCode section
    ;; function 0
    "\0e\01\01"                ;; local type count
    "\7f"                      ;; i32
    "\41\00"                   ;; i32.const 0
    "\28"                      ;; i32.load
    "\82\80\80\80\40"          ;; alignment 2 with some unused bits set
    "\00"                      ;; offset 0
    "\1a"                      ;; drop
    "\0b"                      ;; end
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\01"          ;; TMemory section
    "\14\11\01"                ;; TCode section
    ;; function 0
    "\0f\01\01"                ;; local type count
    "\7f"                      ;; i32
    "\41\00"                   ;; i32.const 0
    "\41\03"                   ;; i32.const 3
    "\36"                      ;; i32.store
    "\82\80\80\80\10"          ;; alignment 2 with unused bits set
    "\03"                      ;; offset 3
    "\0b"                      ;; end
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"    ;; Type section
    "\0e\02\01\00"             ;; TFunction section
    "\10\03\01\00\01"          ;; TMemory section
    "\14\11\01"                ;; TCode section
    ;; function 0
    "\0f\01\01"                ;; local type count
    "\7f"                      ;; i32
    "\41\00"                   ;; i32.const 0
    "\41\03"                   ;; i32.const 3
    "\36"                      ;; i32.store
    "\82\80\80\80\40"          ;; alignment 2 with some unused bits set
    "\03"                      ;; offset 3
    "\0b"                      ;; end
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"           ;; Type section
    "\0e\02\01\00"                    ;; TFunction section
    "\10\03\01\00\01"                 ;; TMemory section
    "\14\11\01"                       ;; TCode section
    ;; function 0
    "\0f\01\01"                       ;; local type count
    "\7f"                             ;; i32
    "\41\00"                          ;; i32.const 0
    "\41\03"                          ;; i32.const 3
    "\36"                             ;; i32.store
    "\02"                             ;; alignment 2
    "\82\80\80\80\80\80\80\80\80\10"  ;; offset 2 with unused bits set
    "\0b"                             ;; end
  )
  ;; TODO: This changes to "integer too large" with memory64.
  "integer representation too long"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01\69\60\00\00"           ;; Type section
    "\0e\02\01\00"                    ;; TFunction section
    "\10\03\01\00\01"                 ;; TMemory section
    "\14\11\01"                       ;; TCode section
    ;; function 0
    "\0f\01\01"                       ;; local type count
    "\7f"                             ;; i32
    "\41\00"                          ;; i32.const 0
    "\41\03"                          ;; i32.const 3
    "\36"                             ;; i32.store
    "\02"                             ;; alignment 2
    "\82\80\80\80\80\80\80\80\80\40"  ;; offset 2 with some unused bits set
    "\0b"                             ;; end
  )
  ;; TODO: This changes to "integer too large" with memory64.
  "integer representation too long"
)

;; Signed LEB128s sign-extend
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\0b\01"                          ;; Global section with 1 entry
    "\7f\00\01"                          ;; i32, immutable, TxnGlocal
    "\41\80\80\80\80\70"                 ;; i32.const 0 with unused bits set
    "\0b"                                ;; end
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\0b\01"                          ;; Global section with 1 entry
    "\7f\00\01"                          ;; i32, immutable, TxnGlocal
    "\41\ff\ff\ff\ff\0f"                 ;; i32.const -1 with unused bits unset
    "\0b"                                ;; end
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\0b\01"                          ;; Global section with 1 entry
    "\7f\00\01"                          ;; i32, immutable, TxnGlocal
    "\41\80\80\80\80\1f"                 ;; i32.const 0 with some unused bits set
    "\0b"                                ;; end
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\0b\01"                          ;; Global section with 1 entry
    "\7f\00\01"                          ;; i32, immutable, TxnGlocal
    "\41\ff\ff\ff\ff\4f"                 ;; i32.const -1 with some unused bits unset
    "\0b"                                ;; end
  )
  "integer too large"
)

(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\10\01"                          ;; Global section with 1 entry
    "\7e\00\01"                          ;; i64, immutable, TxnGlocal
    "\42\80\80\80\80\80\80\80\80\80\7e"  ;; i64.const 0 with unused bits set
    "\0b"                                ;; end
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\10\01"                          ;; Global section with 1 entry
    "\7e\00\01"                          ;; i64, immutable, TxnGlocal
    "\42\ff\ff\ff\ff\ff\ff\ff\ff\ff\01"  ;; i64.const -1 with unused bits unset
    "\0b"                                ;; end
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\10\01"                          ;; Global section with 1 entry
    "\7e\00\01"                          ;; i64, immutable, TxnGlocal
    "\42\80\80\80\80\80\80\80\80\80\02"  ;; i64.const 0 with some unused bits set
    "\0b"                                ;; end
  )
  "integer too large"
)
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\06\10\01"                          ;; Global section with 1 entry
    "\7e\00\01"                          ;; i64, immutable, TxnGlocal
    "\42\ff\ff\ff\ff\ff\ff\ff\ff\ff\41"  ;; i64.const -1 with some unused bits unset
    "\0b"                                ;; end
  )
  "integer too large"
)

(module binary
  "\00asm" "\01\00\00\00"
  "\01\05\01"                          ;; type section
  "\69\60\00\00"                       ;; empty tfunction type
  "\0e\02\01"                          ;; tfunction section
  "\00"                                ;; function 0, type 0
  "\14\1b\01\19"                       ;; tcode section
  "\00"                                ;; no locals
  "\00"                                ;; unreachable
  "\fc\80\00"                          ;; i32_trunc_sat_f32_s with 2 bytes
  "\00"                                ;; unreachable
  "\fc\81\80\00"                       ;; i32_trunc_sat_f32_u with 3 bytes
  "\00"                                ;; unreachable
  "\fc\86\80\80\00"                    ;; i64_trunc_sat_f64_s with 4 bytes
  "\00"                                ;; unreachable
  "\fc\87\80\80\80\00"                 ;; i64_trunc_sat_f64_u with 5 bytes
  "\00"                                ;; unreachable
  "\0b"                                ;; end
)

(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01\05\01"                          ;; type section
    "\69\60\00\00"                       ;; empty tfunction type
    "\0e\02\01"                          ;; tfunction section
    "\00"                                ;; function 0, type 0
    "\14\0d\01\0b"                       ;; tcode section
    "\00"                                ;; no locals
    "\00"                                ;; unreachable
    "\fc\87\80\80\80\80\00"              ;; i64_trunc_sat_f64_u with 6 bytes
    "\00"                                ;; unreachable
    "\0b"                                ;; end
  )
  "integer representation too long"
)

;; Data segment tags and memory index can have non-minimal length
(module binary
  "\00asm" "\01\00\00\00"
  "\10\03\01"                          ;; TMemory section with 1 entry
  "\00\00"                             ;; no max, minimum 0
  "\15\07\01"                          ;; TData section with 1 entry
  "\80\00"                             ;; Active segment, encoded with 2 bytes
  "\41\00\0b\00"                       ;; (i32.const 0) with contents ""
)
(module binary
  "\00asm" "\01\00\00\00"
  "\10\03\01"                          ;; TMemory section with 1 entry
  "\00\00"                             ;; no max, minimum 0
  "\15\08\01"                          ;; TData section with 1 entry
  "\82\00"                             ;; Active segment, encoded with 2 bytes
  "\00"                                ;; explicit memory index
  "\41\00\0b\00"                       ;; (i32.const 0) with contents ""
)
(module binary
  "\00asm" "\01\00\00\00"
  "\10\03\01"                          ;; TMemory section with 1 entry
  "\00\00"                             ;; no max, minimum 0
  "\15\09\01"                          ;; TData section with 1 entry
  "\82\00"                             ;; Active segment, encoded with 2 bytes
  "\80\00"                             ;; explicit memory index, encoded with 2 bytes
  "\41\00\0b\00"                       ;; (i32.const 0) with contents ""
)

;; Element segment tags and table index can have non-minimal length
(module binary
  "\00asm" "\01\00\00\00"
  "\0f\06\01"                          ;; TTable section with 1 entry
  "\69\70\00\00\00"                    ;; no max, minimum 0, tfuncref
  "\13\07\01"                          ;; TElement section with 1 entry
  "\80\00"                             ;; Active segment
  "\41\00\0b\00"                       ;; (i32.const 0) with no elements
)
(module binary
  "\00asm" "\01\00\00\00"
  "\0f\06\01"                          ;; TTable section with 1 entry
  "\69\70\00\00\00"                    ;; no max, minimum 0, funcref
  "\13\09\01"                          ;; TElement section with 1 entry
  "\02"                                ;; Active segment
  "\80\00"                             ;; explicit table index, encoded with 2 bytes
  "\41\00\0b\00\00"                    ;; (i32.const 0) with no elements
)
(module binary
  "\00asm" "\01\00\00\00"
  "\0f\06\01"                          ;; TTable section with 1 entry
  "\69\70\00\00\00"                    ;; no max, minimum 0, funcref
  "\13\09\01"                          ;; TElement section with 1 entry
  "\82\00"                             ;; Active segment, encoded with 2 bytes
  "\00"                                ;; explicit table index
  "\41\00\0b\00\00"                    ;; (i32.const 0) with no elements
)
(module binary
  "\00asm" "\01\00\00\00"
  "\0f\06\01"                          ;; TTable section with 1 entry
  "\69\70\00\00\00"                    ;; no max, minimum 0, funcref
  "\13\0a\01"                          ;; TElement section with 1 entry
  "\82\00"                             ;; Active segment, encoded with 2 bytes
  "\80\00"                             ;; explicit table index, encoded with 2 bytes
  "\41\00\0b\00\00"                    ;; (i32.const 0) with no elements
)

;; Type section with signed LEB128 encoded type
(assert_malformed
  (module binary
    "\00asm" "\01\00\00\00"
    "\01"                     ;; Type section id
    "\06"                     ;; Type section length
    "\01"                     ;; Types vector length
    "\69\e0\7f"               ;; Malformed tfunctype, -0x20 in signed LEB128 encoding
    "\00\00"
  )
  "integer representation too long"
)
