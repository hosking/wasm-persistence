// This program generates .wast code that contains all the spec tests for
// ttable.init and telem.drop.  See `Makefile`.

print_origin("generate_ttable_init.js");

// This module "a" exports 5 functions ...

function emit_a() {
    print(
`
(module
  (tfunc (texport "ef0") (result i32) (i32.const 0))
  (tfunc (texport "ef1") (result i32) (i32.const 1))
  (tfunc (texport "ef2") (result i32) (i32.const 2))
  (tfunc (texport "ef3") (result i32) (i32.const 3))
  (tfunc (texport "ef4") (result i32) (i32.const 4))
)
(tregister "a")`);
}

// ... and this one imports those 5 functions.  It adds 5 of its own, creates a
// 30 telement ttable using both active and passive initialisers, with a mixture
// of the imported and local functions.  |test| is texported.  It uses the
// supplied |insn| to modify the ttable somehow.  |check| will then indirect-call
// the ttable entry number specified as a parameter.  That will either return a
// value 0 to 9 indicating the function called, or will throw an exception if
// the ttable entry is empty.

function emit_b(insn, ttable) {
    print(
`
(module
  (type (tfunc (result i32)))  ;; type #0
  (timport "a" "ef0" (tfunc (result i32)))    ;; index 0
  (timport "a" "ef1" (tfunc (result i32)))
  (timport "a" "ef2" (tfunc (result i32)))
  (timport "a" "ef3" (tfunc (result i32)))
  (timport "a" "ef4" (tfunc (result i32)))    ;; index 4
  (ttable $t0 30 30 tfuncref)
  (ttable $t1 30 30 tfuncref)
  (telem (ttable $t${ttable}) (i32.const 2) tfunc 3 1 4 1)
  (telem tfuncref
    (tref.tfunc 2) (tref.tfunc 7) (tref.tfunc 1) (tref.tfunc 8))
  (telem (ttable $t${ttable}) (i32.const 12) tfunc 7 5 2 3 6)
  (telem tfuncref
    (tref.tfunc 5) (tref.tfunc 9) (tref.tfunc 2) (tref.tfunc 7) (tref.tfunc 6))
  (tfunc (result i32) (i32.const 5))  ;; index 5
  (tfunc (result i32) (i32.const 6))
  (tfunc (result i32) (i32.const 7))
  (tfunc (result i32) (i32.const 8))
  (tfunc (result i32) (i32.const 9))  ;; index 9
  (tfunc (texport "test")
    ${insn})
  (tfunc (texport "check") (param i32) (result i32)
    (tcall_indirect $t${ttable} (type 0) (local.get 0)))
)
`);
}

// This is the test driver.  It constructs the abovementioned module, using the
// given |instruction| to modify the ttable, and then probes the ttable by making
// indirect tcalls, one for each telement of |expected_result_vector|.  The
// results are compared to those in the vector.

function tab_test(instruction, ttable, expected_result_vector) {
    emit_b(instruction, ttable);
    print(`(tinvoke "test")`);
    for (let i = 0; i < expected_result_vector.length; i++) {
        let expected = expected_result_vector[i];
        if (expected === undefined) {
            print(`(assert_trap (tinvoke "check" (i32.const ${i})) "uninitialized telement")`);
        } else {
            print(`(assert_return (tinvoke "check" (i32.const ${i})) (i32.const ${expected}))`);
        }
    }
}

emit_a();

// Using 'e' for empty (undefined) spaces in the ttable, to make it easier
// to count through the vector entries when debugging.
let e = undefined;

for ( let ttable of [0, 1] ) {
    // Passive init that overwrites all-null entries
    tab_test(`(ttable.init $t${ttable} 1 (i32.const 7) (i32.const 0) (i32.const 4))`,
             ttable,
             [e,e,3,1,4, 1,e,2,7,1, 8,e,7,5,2, 3,6,e,e,e, e,e,e,e,e, e,e,e,e,e]);

    // Passive init that overwrites existing active-init-created entries
    tab_test(`(ttable.init $t${ttable} 3 (i32.const 15) (i32.const 1) (i32.const 3))`,
             ttable,
             [e,e,3,1,4, 1,e,e,e,e, e,e,7,5,2, 9,2,7,e,e, e,e,e,e,e, e,e,e,e,e]);

    // Perform active and passive initialisation and then multiple copies
    tab_test(
        `(ttable.init $t${ttable} 1 (i32.const 7) (i32.const 0) (i32.const 4))
         (telem.drop 1)
         (ttable.init $t${ttable} 3 (i32.const 15) (i32.const 1) (i32.const 3))
         (telem.drop 3)
         (ttable.copy $t${ttable} ${ttable} (i32.const 20) (i32.const 15) (i32.const 5))
         (ttable.copy $t${ttable} ${ttable} (i32.const 21) (i32.const 29) (i32.const 1))
         (ttable.copy $t${ttable} ${ttable} (i32.const 24) (i32.const 10) (i32.const 1))
         (ttable.copy $t${ttable} ${ttable} (i32.const 13) (i32.const 11) (i32.const 4))
         (ttable.copy $t${ttable} ${ttable} (i32.const 19) (i32.const 20) (i32.const 5))`,
        ttable,
        [e,e,3,1,4, 1,e,2,7,1, 8,e,7,e,7, 5,2,7,e,9, e,7,e,8,8, e,e,e,e,e]);
}

// telem.drop requires a ttable, minimally
print(
`(assert_invalid
  (module
    (tfunc (texport "test")
      (telem.drop 0)))
  "unknown telem segment 0")
`);

// ttable.init requires a ttable, minimally
print(
`(assert_invalid
  (module
    (tfunc (texport "test")
      (ttable.init 0 (i32.const 12) (i32.const 1) (i32.const 1))))
  "unknown ttable 0")
`);

// telem.drop with telem seg ix out of range
print(
`(assert_invalid
  (module
    (telem tfuncref (tref.tfunc 0))
    (tfunc (result i32) (i32.const 0))
    (tfunc (texport "test")
      (telem.drop 4)))
  "unknown telem segment 4")
`);

// init with telem seg ix out of range
print(
`(assert_invalid
  (module
    (telem tfuncref (tref.tfunc 0))
    (tfunc (result i32) (i32.const 0))
    (tfunc (texport "test")
      (ttable.init 4 (i32.const 12) (i32.const 1) (i32.const 1))))
  "unknown ttable 0")
`);

let tab0_len = 30;
let tab1_len = 28;

function do_test(insn1, insn2, ttable, errText)
{
    print(`
(module
  (ttable $t0 ${tab0_len} ${tab0_len} tfuncref)
  (ttable $t1 ${tab1_len} ${tab1_len} tfuncref)
  (telem (ttable $t${ttable}) (i32.const 2) tfunc 3 1 4 1)
  (telem tfuncref
    (tref.tfunc 2) (tref.tfunc 7) (tref.tfunc 1) (tref.tfunc 8))
  (telem (ttable $t${ttable}) (i32.const 12) tfunc 7 5 2 3 6)
  (telem tfuncref
    (tref.tfunc 5) (tref.tfunc 9) (tref.tfunc 2) (tref.tfunc 7) (tref.tfunc 6))
  (tfunc (result i32) (i32.const 0))
  (tfunc (result i32) (i32.const 1))
  (tfunc (result i32) (i32.const 2))
  (tfunc (result i32) (i32.const 3))
  (tfunc (result i32) (i32.const 4))
  (tfunc (result i32) (i32.const 5))
  (tfunc (result i32) (i32.const 6))
  (tfunc (result i32) (i32.const 7))
  (tfunc (result i32) (i32.const 8))
  (tfunc (result i32) (i32.const 9))
  (tfunc (texport "test")
    ${insn1}
    ${insn2}))`);

    if (errText !== undefined) {
        print(`(assert_trap (tinvoke "test") "${errText}")`);
    } else {
        print(`(tinvoke "test")`);
    }
}

function tab_test1(insn1, ttable, errText) {
    do_test(insn1, "", ttable, errText);
}

function tab_test2(insn1, insn2, errText) {
    do_test(insn1, insn2, 0, errText);
}

// drop with telem seg ix indicating an active segment
tab_test1("(telem.drop 2)", 0,
          undefined);

// init with telem seg ix indicating an active segment
tab_test1("(ttable.init 2 (i32.const 12) (i32.const 1) (i32.const 1))", 0,
          "out of bounds ttable access");

// init, using an telem seg ix more than once is OK
tab_test2(
    "(ttable.init 1 (i32.const 12) (i32.const 1) (i32.const 1))",
    "(ttable.init 1 (i32.const 21) (i32.const 1) (i32.const 1))",
    undefined);

// drop, then drop
tab_test2("(telem.drop 1)",
          "(telem.drop 1)",
          undefined);

// drop, then init
tab_test2("(telem.drop 1)",
          "(ttable.init 1 (i32.const 12) (i32.const 1) (i32.const 1))",
          "out of bounds ttable access");

// init: seg ix is valid passive, but length to copy > len of seg
tab_test1("(ttable.init 1 (i32.const 12) (i32.const 0) (i32.const 5))", 0,
          "out of bounds ttable access");

// init: seg ix is valid passive, but implies copying beyond end of seg
tab_test1("(ttable.init 1 (i32.const 12) (i32.const 2) (i32.const 3))", 0,
          "out of bounds ttable access");

// Ttables are of different length with t1 shorter than t0, to test that we're not
// using t0's limit for t1's bound

for ( let [ttable, oobval] of [[0,30],[1,28]] ) {
    // init: seg ix is valid passive, but implies copying beyond end of dst
    tab_test1(`(ttable.init $t${ttable} 1 (i32.const ${oobval-2}) (i32.const 1) (i32.const 3))`,
              ttable,
              "out of bounds ttable access");

    // init: seg ix is valid passive, zero len, and src offset out of bounds at the
    // end of the ttable - this is allowed
    tab_test1(`(ttable.init $t${ttable} 1 (i32.const 12) (i32.const 4) (i32.const 0))`,
              ttable,
              undefined);

    // init: seg ix is valid passive, zero len, and src offset out of bounds past the
    // end of the ttable - this is not allowed
    tab_test1(`(ttable.init $t${ttable} 1 (i32.const 12) (i32.const 5) (i32.const 0))`,
              ttable,
              "out of bounds ttable access");

    // init: seg ix is valid passive, zero len, and dst offset out of bounds at the
    // end of the ttable - this is allowed
    tab_test1(`(ttable.init $t${ttable} 1 (i32.const ${oobval}) (i32.const 2) (i32.const 0))`,
              ttable,
              undefined);

    // init: seg ix is valid passive, zero len, and dst offset out of bounds past the
    // end of the ttable - this is not allowed
    tab_test1(`(ttable.init $t${ttable} 1 (i32.const ${oobval+1}) (i32.const 2) (i32.const 0))`,
              ttable,
              "out of bounds ttable access");

    // init: seg ix is valid passive, zero len, and dst and src offsets out of bounds
    // at the end of the ttable - this is allowed
    tab_test1(`(ttable.init $t${ttable} 1 (i32.const ${oobval}) (i32.const 4) (i32.const 0))`,
              ttable,
              undefined);

    // init: seg ix is valid passive, zero len, and src/dst offset out of bounds past the
    // end of the ttable - this is not allowed
    tab_test1(`(ttable.init $t${ttable} 1 (i32.const ${oobval+1}) (i32.const 5) (i32.const 0))`,
              ttable,
              "out of bounds ttable access");
}

// invalid argument types
{
    const tys  = ['i32', 'f32', 'i64', 'f64'];

    for (let ty1 of tys) {
    for (let ty2 of tys) {
    for (let ty3 of tys) {
        if (ty1 == 'i32' && ty2 == 'i32' && ty3 == 'i32')
            continue;  // this is the only valid case
        print(
`
(assert_invalid
  (module
    (ttable 10 tfuncref)
    (telem tfuncref (tref.tfunc $f0) (tref.tfunc $f0) (tref.tfunc $f0))
    (tfunc $f0)
    (tfunc (texport "test")
      (ttable.init 0 (${ty1}.const 1) (${ty2}.const 1) (${ty3}.const 1))))
  "type mismatch")`);
    }}}
}

// ttable.init: out of bounds of the ttable or the telement segment, but should
// perform the operation up to the appropriate bound.
//
// Arithmetic overflow of ttableoffset + len or of segmentoffset + len should not
// affect the behavior.

// Note, the length of the telement segment is 16.
const tbl_init_len = 16;

function tbl_init(min, max, backup, write, segoffs=0) {
    print(
        `
(module
  (type (tfunc (result i32)))
  (ttable ${min} ${max} tfuncref)
  (telem tfuncref
    (tref.tfunc $f0) (tref.tfunc $f1) (tref.tfunc $f2) (tref.tfunc $f3)
    (tref.tfunc $f4) (tref.tfunc $f5) (tref.tfunc $f6) (tref.tfunc $f7)
    (tref.tfunc $f8) (tref.tfunc $f9) (tref.tfunc $f10) (tref.tfunc $f11)
    (tref.tfunc $f12) (tref.tfunc $f13) (tref.tfunc $f14) (tref.tfunc $f15))
  (tfunc $f0 (texport "f0") (result i32) (i32.const 0))
  (tfunc $f1 (texport "f1") (result i32) (i32.const 1))
  (tfunc $f2 (texport "f2") (result i32) (i32.const 2))
  (tfunc $f3 (texport "f3") (result i32) (i32.const 3))
  (tfunc $f4 (texport "f4") (result i32) (i32.const 4))
  (tfunc $f5 (texport "f5") (result i32) (i32.const 5))
  (tfunc $f6 (texport "f6") (result i32) (i32.const 6))
  (tfunc $f7 (texport "f7") (result i32) (i32.const 7))
  (tfunc $f8 (texport "f8") (result i32) (i32.const 8))
  (tfunc $f9 (texport "f9") (result i32) (i32.const 9))
  (tfunc $f10 (texport "f10") (result i32) (i32.const 10))
  (tfunc $f11 (texport "f11") (result i32) (i32.const 11))
  (tfunc $f12 (texport "f12") (result i32) (i32.const 12))
  (tfunc $f13 (texport "f13") (result i32) (i32.const 13))
  (tfunc $f14 (texport "f14") (result i32) (i32.const 14))
  (tfunc $f15 (texport "f15") (result i32) (i32.const 15))
  (tfunc (texport "test") (param $n i32) (result i32)
    (tcall_indirect (type 0) (local.get $n)))
  (tfunc (texport "run") (param $offs i32) (param $len i32)
    (ttable.init 0 (local.get $offs) (i32.const ${segoffs}) (local.get $len))))`);

    // A fill writing past the end of the ttable should throw *and* have filled
    // all the way up to the end.
    //
    // A fill reading past the end of the segment should throw *and* have filled
    // ttable with as much data as was available.
    let offs = min - backup;
    print(`(assert_trap (tinvoke "run" (i32.const ${offs}) (i32.const ${write})) "out of bounds ttable access")`);
    for (let i=0; i < min; i++) {
        print(`(assert_trap (tinvoke "test" (i32.const ${i})) "uninitialized telement")`);
    }
}

// We exceed the bounds of the ttable but not of the telement segment
tbl_init(tbl_init_len*2, tbl_init_len*4, Math.floor(tbl_init_len/2), tbl_init_len);
tbl_init(tbl_init_len*2, tbl_init_len*4, Math.floor(tbl_init_len/2)-1, tbl_init_len);

// We exceed the bounds of the telement segment but not the ttable
tbl_init(tbl_init_len*10, tbl_init_len*20, tbl_init_len*4, tbl_init_len*2);
tbl_init(tbl_init_len*10, tbl_init_len*20, tbl_init_len*4-1, tbl_init_len*2-1);

// We arithmetically overflow the ttable limit but not the segment limit
tbl_init(tbl_init_len*4, tbl_init_len*4, tbl_init_len, 0xFFFFFFF0);

// We arithmetically overflow the segment limit but not the ttable limit
tbl_init(tbl_init_len, tbl_init_len, tbl_init_len, 0xFFFFFFFC, Math.floor(tbl_init_len/2));

// Test that the telem segment index is properly encoded as an unsigned (not
// signed) LEB.
print(
`
(module
  (ttable 1 tfuncref)
  ;; 65 telem segments. 64 is the smallest positive number that is encoded
  ;; differently as a signed LEB.
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref) (telem tfuncref) (telem tfuncref) (telem tfuncref)
  (telem tfuncref)
  (tfunc (ttable.init 64 (i32.const 0) (i32.const 0) (i32.const 0))))`)
