# Regions: Enabling Optimizations for WASM Linear Transactional Memory

## Motivation

* As things stand, every access to linear transaction memory requires a check
  that the addresses accessed have been added to the current transaction's
  read (or write) set - in addition to checking that accesses lie within the
  bounds of the memory.  This contrasts with accesses to transactional heap
  objects, which need to be checked only once per transaction via a `tref`
  cast operator.  (Of course, in practice a given object may be checked more
  than once since the cast reference may not be directly propagated from one
  context to another.  Still, we expect that this type cast approach will tend
  to elide many checks in local contexts.)

* This may show transactional linear memory performance to be artificially
  poor compared to that of transactional heap memory.

* Thus, it may be desirable to develop means to reduce transactional access
  checks to linear memory analogously to the references casts used for
  transactional heap memory.  A challenge is that WASM does not have pointers
  into linear memory, much less *typed* pointers.  The essence of this
  proposal is a form of "pointer" with a type just strong enough to allow
  eliding many transactional access checks in local contexts.

## Requirements

* Avoid repeated transaction read/write set checks for the same addresses in
  linear transactional memory.

* Exploit static typing to the extent possible.

* Keep the extension minimal.

## Approach

* Add a new kind of run-time value, a *(transactional memory) region*.  A
  region value comprises a starting *offset* and a *length*.  For 32-bit
  memories, these will each be 32 bits (which fits nicely within a 64-bit
  space within the stack, registers, etc.).  A 64-bit implementation would
  employ a 128-bit offset-length pair.

  - As explained below, the length may be statically known or dynamic.  Static
    length and dynamic length region values have different types, though
    values of each kind may be converted to values of the other.  Static
    length values need carry only their offset, which saves space.

  - We also add ordinary (non-transactional) regions since the additional
    complexity is small and they are perhaps of some modest use to package
    together information that might be stored, passed in calls, etc., and
    static length regions can eliminate some memory bounds checks.

* Regions have a *type*, which indicates their (statically known) *memory
  number* (0, unless the multi-memory proposal is adopted), the *alignment* of
  their starting offset, their *minimum length*, and (for transactional regions)
  their *permissions* (as for transactional references).  The region length may
  be *static* (which requires no length to be included in the run-time value)
  or *dynamic* (which requires the value to carry to actual length, which must
  be at least as large as the minimum length).

* In wast we might write non-transactional region types as: `(region MEM ALIGN
  LEN KIND)` where
  - `MEM` is either empty (meaning memory 0) or `mem=nn` where `nn` is a
    decimal number indicating the memory.
  - 'ALIGN` is either empty or `align=nn` where `nn` is the alignment, as in
    load and store instructions.
  - `LEN` is a decimal number giving the minimum length.
  - `KIND` is either empty (meaning static length) or `dyn` (meaning dynamic
    length).

* In wast we might write transactional region types as: `(tregion MEM ALIGN
  LEN PERM KIND)` where `MEM`, `ALIGN`, `LEN`, and `KIND` are as for
  non-transactional region types and `PERM` can be empty (meaning no
  permissions), `read`, or `write`, for the transactional permissions.

* For two region types `t1 = (region mem=m1 align=a1 len1 kind1)` and `t2 =
  (region mem=m2 align=a2 len2 kind2)`, `t1` is a subtype of `t2` iff `m1 =
  m2`, `a2 <= a1`, `len2 <= len1`, and `kind1 = kind2`.  If `t1` is a subtype
  of `t2`, then values of type `t1` may be assigned to variables of type `t2`,
  etc.

* For two transactional region types `t1 = (tregion mem=m1 align=a1 len1 perm1
  kind1)` and `t2 = (tregion mem-m2 align=a2 len2 perm2 kind2)`, `t1` is a
  subtype of `t2` iff `m1 = m2`, `a2 <= a1`, `len2 <= len1`, `kind1 = kind2`,
  and `perm2` is included in `perm1`.  If `t1` is a subtype of `t2`, then
  values of type `t1` may be assigned to variables of type `t2`, etc.

* There are no other sub- or super-type relationships for regions and no "null
  pointer" values.  A region type with minimal alignment and minimum length of
  0 is like a top type for its memory.  This is somewhat useful in the dynamic
  length case if it describes an array whose size is not statically known.  In
  the static length case it could serve to pass an offset around but itself
  does not enable eliminating any checks.

* Region values of static length may be created by giving a statically known
  memory number and alignment, and for transactional regions the desired
  permissions, and a dynamically supplied offset.  The range of addresses is
  checked to make sure that it lies entirely within the indicated memory.  The
  offset is checked to ensure it satisfies the given alignment.  For
  transactional regions, the permissions are acquired on the granules covering
  the address range, performing transactional concurrency control as
  necessary.  The first immediate byte can indicate: (1) whether the memory is
  non-zero, in which case another immediate follows; (2) the alignment; and
  (3) the permissions (for `tregion.new_static`).
  - `region.new_static  mm aa     nn : [i32] -> [region  mem=mm align=aa     nn]`
  - `tregion.new_static mm aa ppp nn : [i32] -> [tregion mem=mm align=aa ppp nn]`

* Region values of dynamic length may be created by giving a statically known
  memory number and alignment, and for transactional regions the desired
  permissions, a dynamically supplied offset, and the dynamically supplied
  length.  The range of addresses is checked to make sure that it lies
  entirely within the indicated memory.  The offset is checked to ensure it
  satisfies the given alignment.  The length is checked to make sure it is at
  least the minimum length of the region type. For transactional regions, the
  permissions are acquired on the granules covering the address range,
  performing transactional concurrency control as necessary.  The encoding of
  immediates is as for `region.new_static` and `tregion.new_static`.
  - `region.new_dynamic  mm aa     nn : [i32, i32] -> [region  mem=mm align=aa     nn dyn]`
  - `tregion.new_dynamic mm aa ppp nn : [i32, i32] -> [tregion mem=mm align=aa ppp nn dyn]`

* Region values may be kept on the stack, in local and global variables, and
  passed as arguments and returned, but may not be stored in heap objects.
  The last rule is necessary because memory numbers are relative to a module
  while heap objects are not, so the static typing of memory numbers does not
  work if they are stored in fields of heap objects.

* Region values have operations to obtain their offset, and for dynamic length
  regions, their length.  Region values may be *cast* to supertypes (with no
  work or checks necessary).  Dynamic length region values may be *cast* to
  subtypes (with checks that they satisfy the constraints of the subtype).
  Static length region values may be *converted* to dynamic length ones (with
  the same length).  Dynamic length region values may be *converted* to static
  length ones with a check that the static length is within the dynamic
  length.  (This check will always succeed if the minimum length of the
  dynamic length region value is at least the desired static length.)  Other
  cases can be handled by trying to build a new region value.  To simplify
  cases where a new value with the same offset but a different length is
  desired, we could provide a length extending operator that does a memory
  range check if constructing a longer region value than before, but we do not
  currently do so.
  - `region.offset_static  mm aa     nn : [region  mem=mm align=aa     nn] -> [i32]`
  - `tregion.offset_static mm aa ppp nn : [tregion mem=mm align=aa ppp nn] -> [i32]`
  - `region.offset_dynamic  mm aa     nn : [region  mem=mm align=aa     nn dyn] -> [i32]`
  - `tregion.offset_dynamic mm aa ppp nn : [tregion mem=mm align=aa ppp nn dyn] -> [i32]`
  - `region.length  mm aa     nn : [region  mem=mm align=aa     nn dyn] -> [i32]`
  - `tregion.length mm aa ppp nn : [tregion mem=mm align=aa ppp nn dyn] -> [i32]`
  - `region.cast <static region type> : [region mem=mm align=aa nn] ->
     [region mem=mm' align=aa' nn']` is allowed if `mm = mm'`, the region's
     offset guarantees alignment `aa'`, and `nn' <= nn`.
  - `tregion.cast <static tregion type> : [tregion mem=mm align=aa ppp nn] ->
     [tregion mem=mm' align=aa' ppp' nn']` is allowed if `mm = mm'`, the region's
     offset guarantees alignment `aa'`, and `nn' <= nn`.  If `ppp'` requires
     additional permissions, an attempt is made to acquire them.
  - `region.cast <dynamic region type> : [region mem=mm align=aa nn dyn] ->
     [region mem=mm' align=aa' nn' dyn]` is allowed if `mm = mm'`, the region's
     offset guarantees alignment `aa'`, and `nn' <= len` where `len` is the
     dynamic length of the region.
  - `tregion.cast <dynamic tregion type> : [tregion mem=mm align=aa ppp nn dyn] ->
     [tregion mem=mm' align=aa' ppp' nn' dyn]` is allowed if `mm = mm'`, the region's
     offset guarantees alignment `aa'`, and `nn' <= len` where `len` is the
     dynamic length of the region.  If `ppp'` requires additional permissions,
     an attempt is made to acquire them.
  - `region.convert <region type> : [region mem=mm align=aa nn kk] ->
     [region mem=mm' align=aa' nn' kk']` attempts to create a new region value
     using the offset and (static or dynamic) length of the incoming region.
     Succeeds if `mm = mm'`, `kk != kk'`, the offset satisfies alignment `aa'`, and the
     length is at least `nn'`.  The new region value will have the same offset
     as the incoming one.  If the new type has dynamic length, its length will
     be the incoming length.  If the new type has static length, that length
     will be `nn'`.
  - `tregion.convert <tregion type> : [tregion mem=mm align=aa ppp nn kk] ->
     [tregion mem=mm' align=aa' ppp' nn' kk']` attempts to create a new
     tregion value using the offset and (static or dynamic) length of the incoming region.
     Succeeds if `mm = mm'`, `kk != kk'`, the offset satisfies alignment `aa'`, and the length
     is at least `nn'`.  The new region value will have the same offset as the
     incoming one.  If the new type has dynamic length, its length will be
     the incoming length.  If the new type has static length, that length will
     be `nn'`.  If `ppp'` requires additional permissions, an attempt is made
     to acquire them.

* Load and store instructions are extended to allow bit 5 of the alignment
  value (currently unused) to indicate that a dynamically supplied region
  value should be used instead of a whole memory.  The type of the region
  follows the instruction's alignment and offset information.  The region
  value's memory number must match that in the instruction and its alignment
  must be at least as big as that of the instruction.  The addresses accessed
  will be relative to the starting offset of the region and must lie fully
  within the region.

* Load and store instructions are further extended to allow but 4 of the
  alignment value to be set to indicate that the instruction does not use a
  dynamically supplied offset, but only the statically supplied offset in the
  instruction.  This supports complete elision of dynamic bounds checks
  against static length regions.

* For transactional loads, the region's type must have permissions of read or
  write.

* For transactional stores, the region's type must have permissions of write.

## Observations

* The approach described avoids repeated transactional access checks very
  similarly to how transactional references to heap objects avoid those
  checks.

* The provision of static length regions further eliminates run-time checks
  when accessing things comparable to a heap struct but in linear memory.  It
  also allows those region values to be shorter, comparable to the size of a
  pointer.

* The provision of dynamic length regions supports accessing things comparable
  to a heap array but in linear memory.  The use of minimum length in the type
  even for dynamic length regions allows some run-time bounds checks to be
  eliminated even for these values.  While including the dynamic length
  doubles the size of a dynamic length region compared to a static length one,
  it is still within the size of other value types.

