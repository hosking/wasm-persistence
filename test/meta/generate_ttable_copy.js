// This program generates .wast code that contains all the spec tests for
// ttable.copy.  See `Makefile`.

print_origin("generate_ttable_copy.js");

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
// 30 element ttable using both active and passive initialisers, with a mixture
// of the imported and local functions.  |test| is texported.  It uses the
// supplied |insn| to modify the ttable somehow.  |check| will then indirect-call
// the ttable entry number specified as a parameter.  That will either return a
// value 0 to 9 indicating the function called, or will throw an exception if
// the ttable entry is empty.

function emit_b(insn, t0, t1) {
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
  (telem (ttable $t${t0}) (i32.const 2) tfunc 3 1 4 1)
  (telem tfuncref
    (tref.tfunc 2) (tref.tfunc 7) (tref.tfunc 1) (tref.tfunc 8))
  (telem (ttable $t${t0}) (i32.const 12) tfunc 7 5 2 3 6)
  (telem tfuncref
    (tref.tfunc 5) (tref.tfunc 9) (tref.tfunc 2) (tref.tfunc 7) (tref.tfunc 6))
  (telem (ttable $t${t1}) (i32.const 3) tfunc 1 3 1 4)
  (telem (ttable $t${t1}) (i32.const 11) tfunc 6 3 2 5 7)
  (tfunc (result i32) (i32.const 5))  ;; index 5
  (tfunc (result i32) (i32.const 6))
  (tfunc (result i32) (i32.const 7))
  (tfunc (result i32) (i32.const 8))
  (tfunc (result i32) (i32.const 9))  ;; index 9
  (tfunc (texport "test")
    ${insn})
  (tfunc (texport "check_t0") (param i32) (result i32)
    (tcall_indirect $t${t0} (type 0) (local.get 0)))
  (tfunc (texport "check_t1") (param i32) (result i32)
    (tcall_indirect $t${t1} (type 0) (local.get 0)))
)
`);
}

// This is the test driver.  It constructs the abovementioned module, using the
// given |instruction| to modify the ttable, and then probes the ttable by making
// indirect tcalls, one for each telement of |expected_result_vector|.  The
// results are compared to those in the vector.
//
// "dest_ttable" may be t0 or t1.

function tab_test(args, t0, t1, dest_ttable, expected_t0, expected_t1) {
    if (typeof args != "string")
        emit_b("(nop)", t0, t1);
    else
        emit_b(`(ttable.copy $t${dest_ttable} $t${t0} ${args})`, t0, t1);
    print(`(tinvoke "test")`);
    for (let i = 0; i < expected_t0.length; i++) {
        let expected = expected_t0[i];
        if (expected === undefined) {
            print(`(assert_trap (tinvoke "check_t0" (i32.const ${i})) "uninitialized telement")`);
        } else {
            print(`(assert_return (tinvoke "check_t0" (i32.const ${i})) (i32.const ${expected}))`);
        }
    }
    for (let i = 0; i < expected_t1.length; i++) {
        let expected = expected_t1[i];
        if (expected === undefined) {
            print(`(assert_trap (tinvoke "check_t1" (i32.const ${i})) "uninitialized telement")`);
        } else {
            print(`(assert_return (tinvoke "check_t1" (i32.const ${i})) (i32.const ${expected}))`);
        }
    }
}

emit_a();

// Using 'e' for empty (undefined) spaces in the ttable, to make it easier
// to count through the vector entries when debugging.
let e = undefined;

for ( let ttable of [0,1] ) {
    let other_ttable = (ttable + 1) % 2;

    // Tests for copying in a single ttable.

    // This just gives the initial state of the ttable, with its active
    // initialisers applied
    tab_test(false, ttable, other_ttable, ttable,
             [e,e,3,1,4, 1,e,e,e,e, e,e,7,5,2, 3,6,e,e,e, e,e,e,e,e, e,e,e,e,e],
             [e,e,e,1,3, 1,4,e,e,e, e,6,3,2,5, 7,e,e,e,e, e,e,e,e,e, e,e,e,e,e]);

    // Copy non-null over non-null
    tab_test("(i32.const 13) (i32.const 2) (i32.const 3)", ttable, other_ttable, ttable,
             [e,e,3,1,4, 1,e,e,e,e, e,e,7,3,1, 4,6,e,e,e, e,e,e,e,e, e,e,e,e,e],
             [e,e,e,1,3, 1,4,e,e,e, e,6,3,2,5, 7,e,e,e,e, e,e,e,e,e, e,e,e,e,e]);

    // Copy non-null over null
    tab_test("(i32.const 25) (i32.const 15) (i32.const 2)", ttable, other_ttable, ttable,
             [e,e,3,1,4, 1,e,e,e,e, e,e,7,5,2, 3,6,e,e,e, e,e,e,e,e, 3,6,e,e,e],
             [e,e,e,1,3, 1,4,e,e,e, e,6,3,2,5, 7,e,e,e,e, e,e,e,e,e, e,e,e,e,e]);

    // Copy null over non-null
    tab_test("(i32.const 13) (i32.const 25) (i32.const 3)", ttable, other_ttable, ttable,
             [e,e,3,1,4, 1,e,e,e,e, e,e,7,e,e, e,6,e,e,e, e,e,e,e,e, e,e,e,e,e],
             [e,e,e,1,3, 1,4,e,e,e, e,6,3,2,5, 7,e,e,e,e, e,e,e,e,e, e,e,e,e,e]);

    // Copy null over null
    tab_test("(i32.const 20) (i32.const 22) (i32.const 4)", ttable, other_ttable, ttable,
             [e,e,3,1,4, 1,e,e,e,e, e,e,7,5,2, 3,6,e,e,e, e,e,e,e,e, e,e,e,e,e],
             [e,e,e,1,3, 1,4,e,e,e, e,6,3,2,5, 7,e,e,e,e, e,e,e,e,e, e,e,e,e,e]);

    // Copy null and non-null entries, non overlapping
    tab_test("(i32.const 25) (i32.const 1) (i32.const 3)", ttable, other_ttable, ttable,
             [e,e,3,1,4, 1,e,e,e,e, e,e,7,5,2, 3,6,e,e,e, e,e,e,e,e, e,3,1,e,e],
             [e,e,e,1,3, 1,4,e,e,e, e,6,3,2,5, 7,e,e,e,e, e,e,e,e,e, e,e,e,e,e]);

    // Copy null and non-null entries, overlapping, backwards
    tab_test("(i32.const 10) (i32.const 12) (i32.const 7)", ttable, other_ttable, ttable,
             [e,e,3,1,4, 1,e,e,e,e, 7,5,2,3,6, e,e,e,e,e, e,e,e,e,e, e,e,e,e,e],
             [e,e,e,1,3, 1,4,e,e,e, e,6,3,2,5, 7,e,e,e,e, e,e,e,e,e, e,e,e,e,e]);

    // Copy null and non-null entries, overlapping, forwards
    tab_test("(i32.const 12) (i32.const 10) (i32.const 7)", ttable, other_ttable, ttable,
             [e,e,3,1,4, 1,e,e,e,e, e,e,e,e,7, 5,2,3,6,e, e,e,e,e,e, e,e,e,e,e],
             [e,e,e,1,3, 1,4,e,e,e, e,6,3,2,5, 7,e,e,e,e, e,e,e,e,e, e,e,e,e,e]);

    // Tests for copying from one ttable to the other.  Here, overlap and copy
    // direction don't matter.

    tab_test("(i32.const 10) (i32.const 0) (i32.const 20)", ttable, other_ttable, other_ttable,
             [e,e,3,1,4, 1,e,e,e,e, e,e,7,5,2, 3,6,e,e,e, e,e,e,e,e, e,e,e,e,e],
             [e,e,e,1,3, 1,4,e,e,e, e,e,3,1,4, 1,e,e,e,e, e,e,7,5,2, 3,6,e,e,e]);
}

// Out-of-bounds checks.

function do_test(insn1, insn2, errText)
{
    print(`
(module
  (ttable $t0 30 30 tfuncref)
  (ttable $t1 30 30 tfuncref)
  (telem (ttable $t0) (i32.const 2) tfunc 3 1 4 1)
  (telem tfuncref
    (tref.tfunc 2) (tref.tfunc 7) (tref.tfunc 1) (tref.tfunc 8))
  (telem (ttable $t0) (i32.const 12) tfunc 7 5 2 3 6)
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
    ${insn2}))
`);

    if (errText !== undefined) {
        print(`(assert_trap (tinvoke "test") "${errText}")`);
    } else {
        print(`(tinvoke "test")`);
    }
}

function tab_test2(insn1, insn2, errKind, errText) {
    do_test(insn1, insn2, errKind, errText);
}

function tab_test_nofail(insn1, insn2) {
    do_test(insn1, insn2, undefined, undefined);
}

for ( let dest of ["$t0","$t1"] ) {
    // Here we test the boundary-failure cases.  The ttable's valid indices are 0..29
    // inclusive.

    // copy: dst range invalid
    tab_test2(`(ttable.copy ${dest} $t0 (i32.const 28) (i32.const 1) (i32.const 3))`,
              "",
              "out of bounds ttable access");

    // copy: dst wraparound end of 32 bit offset space
    tab_test2(`(ttable.copy ${dest} $t0 (i32.const 0xFFFFFFFE) (i32.const 1) (i32.const 2))`,
              "",
              "out of bounds ttable access");

    // copy: src range invalid
    tab_test2(`(ttable.copy ${dest} $t0 (i32.const 15) (i32.const 25) (i32.const 6))`,
              "",
              "out of bounds ttable access");

    // copy: src wraparound end of 32 bit offset space
    tab_test2(`(ttable.copy ${dest} $t0 (i32.const 15) (i32.const 0xFFFFFFFE) (i32.const 2))`,
              "",
              "out of bounds ttable access");

    // copy: zero length with both offsets in-bounds is OK
    tab_test_nofail(
        `(ttable.copy ${dest} $t0 (i32.const 15) (i32.const 25) (i32.const 0))`,
        "");

    // copy: zero length with dst offset out of bounds at the end of the ttable is allowed
    tab_test2(`(ttable.copy ${dest} $t0 (i32.const 30) (i32.const 15) (i32.const 0))`,
              "",
              undefined);

    // copy: zero length with dst offset out of bounds past the end of the ttable is not allowed
    tab_test2(`(ttable.copy ${dest} $t0 (i32.const 31) (i32.const 15) (i32.const 0))`,
              "",
              "out of bounds ttable access");

    // copy: zero length with src offset out of bounds at the end of the ttable is allowed
    tab_test2(`(ttable.copy ${dest} $t0 (i32.const 15) (i32.const 30) (i32.const 0))`,
              "",
              undefined);

    // copy: zero length with src offset out of bounds past the end of the ttable is not allowed
    tab_test2(`(ttable.copy ${dest} $t0 (i32.const 15) (i32.const 31) (i32.const 0))`,
              "",
              "out of bounds ttable access");

    // copy: zero length with both dst and src offset out of bounds at the end of the ttable is allowed
    tab_test2(`(ttable.copy ${dest} $t0 (i32.const 30) (i32.const 30) (i32.const 0))`,
              "",
              undefined);

    // copy: zero length with both dst and src offset out of bounds past the end of the ttable is not allowed
    tab_test2(`(ttable.copy ${dest} $t0 (i32.const 31) (i32.const 31) (i32.const 0))`,
              "",
              "out of bounds ttable access");
}

// ttable.copy: out of bounds of the ttable for the source or target, but should
// perform the operation up to the appropriate bound.  Major cases:
//
// - non-overlapping regions
// - overlapping regions with src > dest
// - overlapping regions with src == dest
// - overlapping regions with src < dest
// - arithmetic overflow on src addresses
// - arithmetic overflow on target addresses
//
// for each of those,
//
// - src address oob
// - target address oob
// - both oob

const tbl_copy_len = 16;

function tbl_copy(min, max, srcOffs, targetOffs, len) {
    let copyDown = srcOffs < targetOffs;
    let tblLength = min;

    let targetAvail = tblLength - targetOffs;
    let srcAvail = tblLength - srcOffs;
    let targetLim = targetOffs + Math.min(len, targetAvail, srcAvail);
    let srcLim = srcOffs + Math.min(len, targetAvail, srcAvail);

    print(
        `
(module
  (type (tfunc (result i32)))
  (ttable ${min} ${max} tfuncref)
  (telem (i32.const ${srcOffs})
        ${(function () {
             var s = "";
             for (let i=srcOffs, j=0; i < srcLim; i++, j++)
               s += " $f" + j;
             return s;
         })()})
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
  (tfunc (texport "run") (param $targetOffs i32) (param $srcOffs i32) (param $len i32)
    (ttable.copy (local.get $targetOffs) (local.get $srcOffs) (local.get $len))))
`);

    let immediateOOB = copyDown && (srcOffs + len > tblLength || targetOffs + len > tblLength);

    print(`(assert_trap (tinvoke "run" (i32.const ${targetOffs}) (i32.const ${srcOffs}) (i32.const ${len}))
             "out of bounds ttable access")`);

    var s = 0;
    var i = 0;
    for (i=0; i < tblLength; i++ ) {
        if (i >= srcOffs && i < srcLim) {
            print(`(assert_return (tinvoke "test" (i32.const ${i})) (i32.const ${s++}))`);
            continue;
        }
        print(`(assert_trap (tinvoke "test" (i32.const ${i})) "uninitialized telement")`);
    }
}

// OOB target address, nonoverlapping
tbl_copy(tbl_copy_len*2, tbl_copy_len*4, 0, Math.floor(1.5*tbl_copy_len), tbl_copy_len);
tbl_copy(tbl_copy_len*2, tbl_copy_len*4, 0, Math.floor(1.5*tbl_copy_len)-1, tbl_copy_len-1);

// OOB source address, nonoverlapping
tbl_copy(tbl_copy_len*2, tbl_copy_len*4, Math.floor(1.5*tbl_copy_len), 0, tbl_copy_len);
tbl_copy(tbl_copy_len*2, tbl_copy_len*4, Math.floor(1.5*tbl_copy_len)-1, 0, tbl_copy_len-1);

// OOB target address, overlapping, src < target
tbl_copy(tbl_copy_len*2, tbl_copy_len*4, tbl_copy_len-5, Math.floor(1.5*tbl_copy_len), tbl_copy_len);

// OOB source address, overlapping, target < src
tbl_copy(tbl_copy_len*2, tbl_copy_len*4, Math.floor(1.5*tbl_copy_len), tbl_copy_len-5, tbl_copy_len);

// OOB both, overlapping, including src == target
tbl_copy(tbl_copy_len*2, tbl_copy_len*4, tbl_copy_len+5, Math.floor(1.5*tbl_copy_len), tbl_copy_len);
tbl_copy(tbl_copy_len*2, tbl_copy_len*4, Math.floor(1.5*tbl_copy_len), tbl_copy_len+5, tbl_copy_len);
tbl_copy(tbl_copy_len*2, tbl_copy_len*4, tbl_copy_len+5, tbl_copy_len+5, tbl_copy_len);

// Arithmetic overflow on source address.
tbl_copy(tbl_copy_len*8, tbl_copy_len*8, tbl_copy_len*7, 0, 0xFFFFFFE0);

// Arithmetic overflow on target adddress is an overlapping case.
tbl_copy(tbl_copy_len*8, tbl_copy_len*8, 0, tbl_copy_len*7, 0xFFFFFFE0);
