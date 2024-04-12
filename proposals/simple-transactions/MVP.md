# Simple Transactions v1 Extensions

See [overview](Overview.md) for background.

The functionality provided with this first version of simple transactions
support for Wasm is intentionally limited in the spirit of a "a minimal viable
product" (MVP).  As a rough guideline, it includes only essential
functionality and avoids features that may provide better performance in some
cases.

In particular, this MVP proposal does not include nested transaction support
(closed or open) but only "flat" nesting.  It is, however, anticipated that a
further extension supporting persistence (durability of transactional state)
will build on this proposal in a relatively straightforward way.

A number of possible extensions are discussed in the [Post-MVP](Post-MVP.md) document.
Except for persistence, they are not necessarily considered essential for
transaction support to be "complete", hence the name "simple transactions" for
this proposal.

Arguably, this proposal could be simpler still if it left out `ttable`/`telem`
or `tmemory`/`tdata` or both.  We included them because they do not really
complicate matters much, only add more "stuff", and they might enable a wider
range of applications and language implementations to exploit the transaction
facility.

## Language

Based on the following proposals:

* [GC](https://github.com/WebAssembly/gc), which introduces garbage collection

* [reference types](https://github.com/WebAssembly/reference-types), which introduces reference types

* [typed function references](https://github.com/WebAssembly/function-references), which introduces typed references `(ref null? $t)` etc.

* [exceptions](https://github.com/WebAssembly/exception-handling), which introduces an
  exception handling mechanism

All four proposals are prerequisites.

Anticipates and interoperates with:

* [multiple memories](https://github.com/WebAssembly/multi-memory), which
  introduces support for multiple memories in a module

* [threads](https://github.com/WebAssembly/threads), which introduces support
  for threads and memory atomics (interactions have not yet been considered in
  detail; the intent would be that atomics would apply only to
  non-transactional memory/heap since transactions imply a different, more
  general, kind of atomicity on transactional memory/heap).

### Types

#### Transactional Heap Types

The design approach for simple transactions keeps transactional and
non-transactional data separate.  The intent is that transactional data be
manipulated only transactionally (within and by transactions).  Thus the
extension offers a transactional heap distinct from the existing
non-transactional heap.  For reasons of both clear semantics and better
performance, the distinct heaps use distinct types.  The extension also uses
distinct transactional and non-transactional memories, which have distinct
memory types.  However, transactional and non-transactional data may refer to
each other.  Thus their heaps form a single graph for garbage collection.  GC
must respect the fact that a transaction might either succeed or fail.  In
particular, it cannot reclaim an object made unreachable by actions of a
running transaction.

The transactional heap types form a separate hierarchy analogous to the
existing hierarchy:

* `tany` is a new transactional type
  - `transtype ::= ... | tany`
  - the common supertype (a.k.a. top) of all transactional types

* `tnone` is a new transactional type
  - `transtype ::= ... | tnone`
  - the common subtype (a.k.a. bottom) of all transactional heap types

* `tnoextern` is a new heap type
  - `transtype ::= ... | tnoextern`
  - the common subtype (a.k.a. bottom) of all transactional external types

* `tnofunc` is a new transactional type
  - `transtype ::= ... | tnofunc`
  - the common subtype (a.k.a. bottom) of all transactional function types

* `teq` is a new transactional type
  - `transtype ::= ... | teq`
  - the common supertype of all transactional types on which comparison
    (`tref.eq`) is allowed

* `tfunc` is a new transactional type
  - `transtype ::= ... | tfunc`
  - the common supertype of all `tfunc` types

* `tstruct` is a new transactional type
  - `transtype ::= ... | tstruct`
  - the common supertype of all `tstruct` types

* `tarray` is a new transactional type
  - `transtype ::= ... | tarray`
  - the common supertype of all `tarray` types

* `ti31` is a new transactional type
  - `transtype ::= ... | ti31`
  - the type of transactional unboxed scalars

* `textern` is a new transctional type
  - `transtype ::= ... | textern`
  - the common supertype of all transactional external types

We distinguish these *abstract* transactional types from *concrete*
transactional types `$t` that reference actual definitions in the type
section.  Most abstract transactional types are a supertype of a class of
concrete transactional types.  Moreover, they form several small [subtype
hierarchies](#subtyping) among themselves.

#### Transactional Reference Types

Transactional reference types are based on `tref`, which is analogous to the
non-transactional `ref` types.  However, `tref` types include, in addition to
the optional `null` and a (super)type, a *permission*, which can be `none`,
`read`, or `write`.  The `none` may be omitted.

* `<treftype> ::= tref null? <permission> <transtype>`

* `<permission> ::= none? | read | write`
  - We may wish to allow abbreviations such as `n`, `r`, and `w`.

The `tref` types have abbreviations similar to those of reference types in
binary and text format:

* `tanyref` is a new transactional reference type
  - `tanyref == (tref null none tany)`

* `tnullref` is a new transactional reference type
  - `tnullref == (tref null none tnone)`

* `tnullexternref` is a new transactional reference type
  - `tnullexternref == (tref null null tnoextern)`

* `tnullfuncref` is a new transactional reference type
  - `tnullfuncref == (tfuncref null none tnofunc)`

* `teqref` is a new transactional reference type
  - `eqref == (tref null none teq)`

* `tfuncref` is a new transactional reference type
  - `tfuncref == (tref null none tfunc)`

* `tstructref` is a new transactional reference type
  - `tstructref == (tref null none tstruct)`

* `tarrayref` is a new transactional reference type
  - `tarrayref == (tref null none tarray)`

* `ti31ref` is a new transactional reference type
  - `ti31ref == (tref null none ti31)`

* `texternref` is a new transactional reference type
  - `texternref == (tref null none textern)`

#### Transactional Permission Subtyping

For each appropriate type `t`, `tref read null t` is a subtype of `tref none
    null t`, and `tref read t` is  subtype of `tref none t`.  Furthermore,
    `tref write null t` is a subtype of `tref read null t` and `tref write t`
    is a subtype of `tref read t`.  Thus a `tref` with more restrictive
    permissions may be used where a `tref` with less restrictive permissions
    is required, `write` being more restrictive than `read` and `read` being
    more restrictive than `none`.  Note that permissions have no meaning for
    `tfuncref` types since the content of functions cannot be read or written.

#### Transactional Type Definitions

* `sub` for defining subtypes applies to transactional types and defines new
  transactional types.

* `<valtype> ::= <numtype> | <reftype> | <treftype>`

* `tcomptype` is a new category of types covering the different forms of
  *composite* transactional types
  - `tcomptype ::= <tfunctype> | <tstructtype> | <tarraytype>`

* `tfunctype` describes a function that can be invoked transactionally
  - `tfunctype ::= tfunc <valtype1>* -> <valtype2>*`

* `tstructtype` describes a transactional structure with statically indexed fields
  - `tstructtype ::= tstruct <tfieldtype>*`

* `tarraytype` describes a transactional array with dynamically indexed fields
  - `tarraytype ::= tarray <tfieldtype>`

* `fieldtype` is extended to include `treftype` because `valtype` is extended

TODO: Need to be able to use `ti31` as a type definition.

##### Transactional Heap Types

The following are added for transactional heap types:

* every transactional type is a subtype of `tany`
  - `t <: tany`
    - if `t = tany/teq/tfunc/tstruct/tarray/ti31` or `t = $t` and `$t =
      <tfunctype>` or `$t = <tstructtype>` or `$t = <tarraytype>`

* every transactional type is a supertype of `tnone`
  - `tnone <: t`
    - if `t <: tany` (IS THIS RIGHT?)

* every transactional external type is a subtype of `textern`
  - `t <: textern`
    - if `t = textern`
  - note: there may be other subtypes of `textern` in the future

* every transactional external type is a supertype of `tnoextern`
  - `tnoextern <: t`
    - if `t <: extern`

* every transactional function type is a subtype of `tfunc`
  - `t <: tfunc`
    - if `t = tfunc` or `t = $t` and `$t = <tfunctype>`

* every transactional function type is a supertype of `tnofunc`
  - `tnofunc <: t`
    - if `t <: tfunc`

* `tstructref` is a subtype of `teqref`
  - `tstruct <: teq`
  - TODO: provide a way to make aggregate types non-eq, especially immutable ones?

* `tarrayref` is a subtype of `teqref`
  - `tarray <: teq`

* `ti31ref` is a subtype of `teqref`
  - `ti31 <: teq`

* Any concrete tstruct type is a subtype of `tstruct`
  - `$t <: tstruct`
     - if `$t = <tstructtype>`

* Any concrete tarray type is a subtype of `tarray`
  - `$t <: tarray`
     - if `$t = <tarraytype>`

Note: This creates a hierarchy of *abstract* Wasm transactioanl heap types that looks as follows.
```
      tany
        |
       teq
    /   |    \
ti31 tstruct tarray
```
All *concrete* transactional types (of the form `$t`) are situated below
either `tstruct` or `tarray`.
Not shown in the graph is `tnone`, which is below the other "leaf" types.

TODO: Consider whether a host environment may introduce additional inhabitants of type `tany`
that are are in none of the above leaf type categories.

Note: In the future, this hierarchy could be refined, e.g., to distinguish
aggregate types that are not subtypes of `teq`.


##### Composite Types

The subtyping rules for composite types are only invoked during validation of a `sub` [type definition](#type-definitions).

* Transactional function types are covariant on their results and
  contravariant on their parameters:
  - `tfunc <valtype11>* -> <valtype12>* <: tfunc <valtype21>* -> <valtype22>*`
    - iff `(<valtype21> <: <valtype11>)*`
    - and `(<valtype12> <: (<valtype22>)*`

* Transactional structure types support width and depth subtyping
  - `tstruct <fieldtype1>* <fieldtype1'>* <: tstruct <fieldtype2>*`
    - iff `(<fieldtype1> <: <fieldtype2>)*`

* Transactional array types support depth subtyping
  - `tarray <fieldtype1> <: tarray <fieldtype2>`
    - iff `<fieldtype1> <: <fieldtype2>`

* Transactional field types are covariant if they are immutable, invariant otherwise
  - `const <storagetype1> <: const <storagetype2>`
    - iff `<storagetype1> <: <storagetype2>`
  - `var <storagetype> <: var <storagetype>`
  - Note: mutable fields are *not* subtypes of immutable ones, so `const` really means constant, not read-only

* Transactional storage types inherit subtyping from transactional value types; packed types must be equivalent
  - `<packedtype> <: <packedtype>`

### Runtime

#### Runtime Types

* Runtime types (RTTs) for transactional types do not add any new
  considerations, only some new types.

#### Values

* Reference values of aggregate transactional type have an associated runtime type,
  namely the RTT value implictly produced upon creation.  Note that the
  permissions of `tref` types are not part of the run-time value.

### Instructions

Note: Instructions not mentioned here remain the same.  Also, the instructions
defined here could overload the corresponding non-transactional instructions
since transactional and non-transactional types are distinct.  We preferred
not to require a further case analysis on types when analyzing or executing
these instructions.

Certain instructions may be executed only within the body of a
transactional function (`tfunc`) or transactional block (`tblock`).
They are: instructions that may add to the read or write set of a
transaction, i.e., that access mutable data during a transaction, and
`tfail` (which causes a transaction to fail).  Note that `tcall` and
related call instructions *are* allowed in non-transactional code, and
will start a new transaction.

Likewise, certain instruction are *not* allowed in a `tfunc` or `tblock`,
namely ones that may access mutable *non-transactional* state.  These rules
serve to keep transactional state manipulation separate from non-transactional
state manipulation.  However, *values* may be passed around and stored,
including `ref` and `tref` values.  They may also be cast, except that
`tref.cast_read` and `tref.cast_write` are allowed only within transactions.

#### Transactions and Conflict Detection

When transactions may execute concurrently, the system needs to protect
against non-serializable executions.  To define serializability, each
transactional instruction definition indicates which items (fields of
`tstruct` and `tarray` objects in the transactional heap, indices into
transactional tables, table sizes, byte ranges of transactional memories,
memory sizes, and transactional global variables) must be included in a
transaction's read and write sets as a result of executing the instruction.
Execution *may* add to a read or write set more items than strictly necessary to simplify conflict
detection and reduce the amount of information needed for it.  The design
assumes that `tstruct` and `tarray` objects are tracked as a whole, not at the
field level, so that a `tref` with adequate permission may be used to access its
target object without further checks.  Transactional tables and memories may
be tracked on a granule basis.  Global variables are most likely tracked
individually (rather than in groups), but the spec does not require that.

Local variables do not require tracking for conflicts, since they are
not visible outside of their thread.

A thread is *running a transaction* if the thread's execution is within a
`tfunc` or `tblock`, and the transaction is also said to be *running*.  If two
running transactions' read and write sets are such that the write set of one
has a non-empty intersection with the read or write set of the other, they are
said to *conflict*.  When two transactions conflict, at least one of them must
*fail*.  The spec does not indicate when this will happen.  The intent is to
allow implementations that validate read sets before committing, rather than
requiring read locks.  The intent is also to allow timestamp based concurrency
control.  It is also the intent of the spec to allow conflict avoidance or
conflict detection.  A formalisation will simply guarantee that successful
transactions not involve a cycle of dependence on mutable items read and
written.

Transactional tail calls are considered part of the original transaction.

#### Transaction Atomicity

If a transaction succeeds then its effects become visible.  If a transaction
fails, its effects are discarded, except that newly created transactional heap
objects' state is retained.  Furthermore, it is the intent of conflict
detection that no successful transaction observe an effect of an unsuccessful
one (other than perhaps a newly created object that "escapes" the unsuccessful
transaction via its thread's local variables).

#### Transactions and Exceptions

The simple transactions model provides for exceptions that cause the
transaction to fail and ones that allow it to succeed.  An exception that can
arise from hardware transactional memory may convey only an `i32` value, while
a more general exception may convey any values, as with an ordinary exception.

An exception that allows a transaction to succeed may convey any legal values
and from the standpoint of the transaction mechanism is no different from
successfully returning from a `tfunc` or exiting a `tblock`.

While the integration of transactions with exceptions has not yet been
undertaken in detail, we envision the following:

* `tblock` is reorganized to use `catch` clauses instead of an optional
  `else`.
* If an exception's tag type is a `function` type, the exception is one that
  allows the transaction to succeed.  It simply causes a different flow of
  control.  The transaction attempts to commit at the point that control flows
  out of the scope of the transaction.
* If an exception's tag type is a `tfunction` type, the exception is one that
  causes the transaction to fail.  It also causes a different flow of
  control.  If a value passed as part of the exception is a `tref`, then if
  the `tref` refers to an object created by the transaction, it will have the
  object's state as of the point at which the exception is thrown; if the
  `tref` refers to a previously existing object, the object's state will be as
  it was before the transaction (i.e., it will be rolled back, if necessary).
* If failure is the result of an internal condition, such as transaction
  conflict, a distinguished exception tag is used, which includes one
  argument, an `i32`.  We suggest using exception tag 0xffffffff (even though
  it requires many bytes in binary representation); another approach would be
  to add special `catch` and `throw` variants.
* `tfail` could be replaced by throwing the distinguished exception tag.

An alternative to using `tfunction` vs `function` exception tag types to
distinguish succeeding from failing exceptions is to introduce `tthrow` and
`tthrow_ref` instructions to throw failing exceptions, while `throw` and
`throw_ref` throw succeeding ones.  Internally thrown exceptions will always
be failing exceptions since their purpose is to induce failure.

Explicitly thrown exceptions may be caught internally to a transaction, and
this may be suppressed, transformed, or rethrown, as desired.  If they are
caught outside the transaction, then the transaction fails.

Implicitly thrown exception may not be caught internally to a transaction,
i.e., they propagate from the transaction boundary (the search for a catcher
begins there, not from the point at which the exception is thrown, which is
not visible to the code).

#### Equality

* `tref.eq` compares two references whose types support equality
  - `tref.eq : [teqref teqref] -> [i32]`
  - has no impact on read or write sets since the references are simply values


#### Structures

* `tstruct.new <typeidx>` allocates a structure with canonical [RTT](#values) and initialises its fields with given values
  - `tstruct.new $t : [t'*] -> [(tref write $t)]`
    - iff `expand($t) = tstruct (mut t'')*`
    - and `(t' = unpacked(t''))*`
  - this is a *constant instruction*
  - adds the new `tstruct` to the transaction's write set

* `tstruct.new_default <typeidx>` allocates a structure of type `$t` with canonical [RTT](#values) and initialises its fields with default values
  - `tstruct.new_default $t : [] -> [(tref write $t)]`
    - iff `expand($t) = tstruct (mut t')*`
    - and all `t'*` are defaultable
  - this is a *constant instruction*
  - adds the new `tstruct` to the transaction's write set

* `tstruct.get_<sx>? <typeidx> <fieldidx>` reads field `i` from a structure
  - `tstruct.get_<sx>? $t i : [(tref read null $t)] -> [t]`
    - iff `expand($t) = tstruct (mut1 t1)^i (var ti) (mut2 t2)*`
    - and `t = unpacked(ti)`
    - and `_<sx>` present iff `t =/= ti`
  - `tstruct.get_<sx>? $t i : [(tref none null $t)] -> [t]`
    - iff `expand($t) = tstruct (mut1 t1)^i (const ti) (mut2 t2)*`
    - and `t = unpacked(ti)`
    - and `_<sx>` present iff `t =/= ti`
  - traps on `null`

* `tstruct.set <typeidx> <fieldidx>` writes field `i` of a structure
  - `tstruct.set $t i : [(tref write null $t) ti] -> []`
    - iff `expand($t) = tstruct (mut1 t1)^i (var ti) (mut2 t2)*`
    - and `t = unpacked(ti)`
  - traps on `null`
  - adds at least the accessed field to the transaction's write set


#### Arrays

* `tarray.new <typeidx>` allocates an array with canonical [RTT](#values)
  - `tarray.new $t : [t' i32] -> [(tref write $t)]`
    - iff `expand($t) = tarray (mut t'')`
    - and `t' = unpacked(t'')`
  - this is a *constant instruction*
  - adds the new `tarray` to the transaction's write set

* `tarray.new_default <typeidx>` allocates an array with canonical [RTT](#values) and initialises its fields with the default value
  - `tarray.new_default $t : [i32] -> [(tref write $t)]`
    - iff `expand($t) = tarray (mut t')`
    - and `t'` is defaultable
  - this is a *constant instruction*
  - adds the new `tarray` to the transaction's write set

* `array.new_fixed <typeidx> <N>` allocates an array with canonical [RTT](#values) of fixed size and initialises it from operands
  - `tarray.new_fixed $t N : [t^N] -> [(tref write $t)]`
    - iff `expand($t) = tarray (mut t'')`
    - and `t' = unpacked(t'')`
  - this is a *constant instruction*
  - adds the new `tarray` to the transaction's write set

* `tarray.new_data <typeidx> <tdataidx>` allocates an array with canonical [RTT](#values) and initialises it from a tdata segment
  - `tarray.new_data $t $d : [i32 i32] -> [(tref write $t)]`
    - iff `expand($t) = tarray (mut t')`
    - and `t'` is numeric, vector, or packed
    - and `$d` is a defined data segment
  - the 1st operand is the `offset` into the segment
  - the 2nd operand is the `size` of the array
  - traps if `offset + |t'|*size > len($d)`
  - note: for now, this is _not_ a constant instruction, in order to side-step issues of recursion between binary sections; this restriction will be lifted later
  - adds the new `tarray` to the transaction's write set
  - adds at least the `tdata` indices read to the transaction's read set
  - adds the `tdata` size to the transaction's read set

* `tarray.new_elem <typeidx> <telemidx>` allocates an array with canonical [RTT](#values) and initialises it from a `telement` segment
  - `tarray.new_elem $t $e : [i32 i32] -> [(tref write $t)]`
    - iff `expand($t) = tarray (mut t')`
    - and `$e : rt`
    - and `rt <: t'`
  - the 1st operand is the `offset` into the segment
  - the 2nd operand is the `size` of the array
  - traps if `offset + size > len($e)`
  - note: for now, this is _not_ a constant instruction, in order to side-step issues of recursion between binary sections; this restriction will be lifted later
  - adds the new `tarray` to the transaction's write set
  - adds at least the `telem` index read to the transaction's read set
  - adds the `telem`'s segement size to the transaction's read set

* `tarray.get_<sx>? <typeidx>` reads an element from an array
  - `tarray.get_<sx>? $t : [(tref read null $t) i32] -> [t]`
    - iff `expand($t) = tarray (var t')`
    - and `t = unpacked(t')`
    - and `_<sx>` present iff `t =/= t'`
  - `tarray.get_<sx>? $t : [(tref none null $t) i32] -> [t]`
    - iff `expand($t) = tarray (const t')`
    - and `t = unpacked(t')`
    - and `_<sx>` present iff `t =/= t'`
  - traps on `null` or if the dynamic index is out of bounds

* `tarray.set <typeidx>` writes an element to an array
  - `tarray.set $t : [(tref write null $t) i32 t] -> []`
    - iff `expand($t) = tarray (var t')`
    - and `t = unpacked(t')`
  - traps on `null` or if the dynamic index is out of bounds
  - adds at least the accessed field to the transaction's write set

* `tarray.len` inquires the length of an array
  - `tarray.len : [(tref none null array)] -> [i32]`
  - traps on `null`
  - Note: since the length of a given `tarray` never changes (i.e., it is a
    constant), it is never part of the read or write set of a transaction.

* `tarray.fill <typeidx>` fills a slice of an array with a given value
  - `tarray.fill $t : [(tref write null $t) i32 t i32] -> []`
    - iff `expand($t) = tarray (mut t')`
    - and `t = unpacked(t')`
  - the 1st operand is the `array` to fill
  - the 2nd operand is the `offset` into the array at which to begin filling
  - the 3rd operand is the `value` with which to fill
  - the 4th operand is the `size` of the filled slice
  - traps if `array` is null or `offset + size > len(array)`
  - TODO: Shouldn't this require the array to have `var` fields?

* `tarray.copy <typeidx> <typeidx>` copies a sequence of elements between two arrays
  - `tarray.copy $t1 $t2 : [(tref write null $t1) i32 (ref null $t2) i32 i32] -> []`
    - defined similarly to `array.copy` with a transactional target and
      non-transactional source
  - `tarray.copyt $t1 $t2 : [(tref write null $t1) i32 (tref read null $t2) i32 i32] -> []`
    - iff `expand($t2) = tarray (var t')`
    - defined similarly to `array.copy` with a transactional target and
      transactional source
  - `array.copyt $t1 $t2 : [(ref null $t1) i32 (tref none null $t2) i32 i32] -> []`
    - iff `expand($t2) = tarray (const t')`
    - defined similarly to `array.copy` with a non-transactional target and
      transactional source

* `tarray.init_elem <typeidx> <telemidx>` copies a sequence of elements from a `telement` segment to a `tarray`
  - `tarray.init_elem $t $e : [(tref write null $t) i32 i32 i32] -> []`
    - iff `expand($t) = tarray (mut t)`
    - and `$e : rt`
    - and `rt <: t`
  - the 1st operand is the `array` to be initialized
  - the 2nd operand is the `dest_offset` at which the copy will begin in `array`
  - the 3rd operand is the `src_offset` at which the copy will begin in `$e`
  - the 4th operand is the `size` of the copy
  - traps if `array` is null
  - traps if `dest_offset + size > len(array)` or `src_offset + size > len($e)`
  - if `<elemidx>` indicates a `telem` item, adds at least the `telem` index
    read to the transaction's read set
  - adds at least the `tarray` elements written to the transaction's write set
  - adds at least the `telement` items read to the transaction's read set
  - adds the `telement` segement size to the transaction's read set

* `tarray.init_data <typeidx> <tdataidx>` copies a sequence of values from a `tdata` segment to a `tarray`
  - `tarray.init_data $t $d : [(tref write null $t) i32 i32 i32] -> []`
    - iff `expand($t) = array (mut t)`
    - and `t` is numeric, vector, or packed
    - and `$d` is a defined data segment
  - the 1st operand is the `array` to be initialized
  - the 2nd operand is the `dest_offset` at which the copy will begin in `array`
  - the 3rd operand is the `src_offset` at which the copy will begin in `$d`
  - the 4th operand is the `size` of the copy in array slots
  - note: The size of the source region is `size * |t|`. If `t` is a packed
    type, the source is interpreted as packed in the same way.
  - traps if `array` is null
  - traps if `dest_offset + size > len(array)` or `src_offset + size * |t| > len($d)`
  - adds at least the `tarray` elements written to the transaction's write set
  - adds at least the `tdata` indices read to the transaction's read set
  - add the `tdata` segment size to the transaction's read set

#### Unboxed Scalars

* `tref.i31` creates a `ti31ref` from a 32 bit value, truncating the high bit
  - `tref.i31 : [i32] -> [(tref none i31)]`
  - this is a *constant instruction*
  - since creates a value, not a possibly mutable field, it is not involved in
    read or write sets and its permission does not mean anything


* `ti31.get_<sx>` extracts the value, zero- or sign-extending
  - `ti31.get_<sx> : [(tref none null i31)] -> [i32]`
  - traps if the operand is null
  - since this is a value, not a possibly mutable field, it is not involved in
    read or write sets and its permission does not mean anything


#### Casts

Casts work for both abstract and concrete types. In the latter case, they test if the operand's RTT is a sub-RTT of the target type.

* `tref.test <treftype>` tests whether a reference has a given type
  - `tref.test rt : [rt'] -> [i32]`
    - iff `rt <: rt'`, ignoring permissions
  - if `rt` contains `null`, returns 1 for null, otherwise 0
  - since this is a value, not a possibly mutable field, it is not involved in
    read or write sets

* `tref.cast <treftype>` tries to convert a transactional reference to a given type
  - `tref.cast rt : [rt'] -> [rt]`
    - iff `rt <: rt'`
  - traps if transactional reference is not of requested type
  - if `rt` contains `null`, a null operand is passed through, otherwise traps on null
  - equivalent to `(block $l (param trt) (result rt) (br_on_cast $l rt) (unreachable))`
  - since this is a value, not a possibly mutable field, it is not involved in
    read or write sets
  - permission on `rt` and `rt'` must be the same (see `tref.cast_read` and
    `tref.cast_write`)

* `tref.cast_read <treftype>` tries to convert a tranactional reference's
  permissions to include `read` within the current transaction
  - `tref.cast_read : [tref n none rt] -> [tref n read rt]`
  - adds the referenced transactional object to the transaction's read set if
    the reference is not null
  - no effect if the incoming permission is read
  - no effect if the incoming permission is write; in that case, the outgoing
    permission is also write

* `tref.cast_write <treftype>` tries to convert a tranactional reference's
  permissions to include `write` within the current transaction
  - `tref.cast_write : [tref n none/read rt] -> [tref n write rt]`
  - adds the referenced transactional object to the transaction's write set if
    the reference is not null
  - no effect if the incoming permission is already write

* `tbr_on_cast <labelidx> <treftype> <treftype>` branches if a transactional
  reference has a given type
  - `tbr_on_cast $l rt1 rt2 : [t0* rt1] -> [t0* rt1\rt2]`
    - iff `$l : [t0* rt2]`
    - and `rt2 <: rt1`
  - passes operand along with branch under target type, plus possible extra
    args
  - if `rt2` contains `null`, branches on null, otherwise does not
  - since permissions exist only in types, not in the references themselves,
    the permissions of `rt2` should always be included in the permissions of
    `rt1` or else the cast will always fail; i.e., this instruction cannot be
    used to test whether an object is already in a read or write set
  - since a reference is a value, not a possibly mutable field, this
    instruction is not involved in read or write sets

* `tbr_on_cast_fail <labelidx> <treftype> <treftype>` branches if a
  transactional reference does not have a given type
  - `tbr_on_cast_fail $l rt1 rt2 : [t0* rt1] -> [t0* rt2]`
    - iff `$l : [t0* rt1\rt2]`
    - and `rt2 <: rt1`
  - since permissions exist only in types, not in the references themselves,
    the permissions of `rt2` should always be included in the permissions of
    `rt1` or else the cast will always fail; i.e., this instruction cannot be
    used to test whether an object is alread in a read or write set
  - passes operand along with branch, plus possible extra args
  - if `rt2` contains `null`, does not branch on null, otherwise does
  - since a reference is a value, not a possibly mutable field, this
    instruction is not involved in read or write sets

where:
  - `(tref null1? ht1)\(tref null ht2) = (tref ht1)`
  - `(tref null1? ht1)\(tref ht2)      = (tref null1? ht1)`

* `tref.is_null` is equivalent to `tref.test null ht`, where `ht` is the
  suitable bottom type (`none`, `tnofunc`, or `tnoextern`)

* `tbr_on_null` is equivalent to `tbr_on_cast null ht`, where `ht` is the
  suitable bottom type, except that it does not forward the null value

* `tbr_on_non_null` is equivalent to `(tbr_on_cast_fail null ht) (drop)`,
  where `ht` is the suitable bottom type

* finally, `tref.as_non_null` is equivalent to `tref.cast ht`, where `ht` is the heap type of the operand

#### Globals

To modules are added `tglobal` variable definitions, analogous to `global`
variables.  Note that a `const` `tglobal` is nearly equivalent to a `const`
`global` since it cannot be changed after initialisation, transactionally or
otherwise.  However, its initialisation may involve transactional operations.

* `tglobal.get <gidx>` gets the value of a transactional global variable
  - `tglobal.get <gidx> : [] -> [$t]` where `$t` is the type of the variable
  - unless the global is `const`, adds it to the transaction's read set

* `tglobal.set <gidx>` sets the value of a transactional global variable
  - `tglobal.set <gidx> : [$t] -> []` where `$t` is the type of the variable
  - legal only of the variable is mutable
  - adds the variable to the transaction's write set

#### Locals

Since locals are entirely private to a thread, they require no transactional
concurrency control.  Hence, there is no need for something like
"transactional local variables".  If a transactional *block* encounters a
failure, its locals' values are restored to what they were when the block was
entered.  This allows implementation via hardware transactional memory.

On transaction success, any locals of `tref` type with permissions other than
`none` have their value set to null.  This prevents "leaking" any `tref` with
non-`none` permissions from inside the transaction.

#### Tables

To modules are added `ttable` and `telem` definitions, analogous to `table`
and `elem` definitions.  A `ttable` will contain `tref` values.  The
instructions behave analogously to their non-transactional versions.  The read
and write set effects are listed with each instruction.  They are described in
terms of the `ttable` index values.  The terminology "at least" is intended to
allow an implementation to use a granularity larger than a single element for
purposes of determining transaction conflicts.

* `ttable.get <tidx>`
  - At least the fetched `ttable` index is added to the transaction's read set.

* `ttable.set <tidx>`
  - At least the modified `ttable` index is added to the transaction's write set.

* `ttable.size <tidx>`
  - The size of the `ttable` is added to the transaction's read set.

* `ttable.grow <tidx>`
  - At least the newly added `ttable` indices are added to the transaction's write set.
  - The size of the `ttable` is added to the transaction's write set.

* `ttable.fill <tidx>`
  - At least the modified `ttable` indices are added to the transaction's write set.

* `ttable.copy <tidx1> <tidx2>`
  - At least the fetched `ttable` indices are added to the transaction's read set.
  - At least the modified `ttable` indices are added to the transaction's write set.
  - Copies from a `ttable` to another `ttable`.

* `ttable.init <tidx> <telemidx>`
  - At least the modified `ttable` indices are added to the transaction's write set.
  - At least the indicated `telem` index is added to the transaction's read
    set.
  - The indicated `telem`'s size is added to the transaction's read set.

* `telem.drop`
  - The dropped `telem`'s size is added to the transaction's write set.

#### Memories

To modules are added `tmemory` and `tdata` definitions, analogous to `memory`
and `data` definitions.  The instructions behave analogously to their
non-transactional versions.  The read and write set effects are described
below, in terms of addresses (indices) in each `tmemory`.

* Memory `tload` instructions
  - Adds at least the accessed `tmemory` address range to the transaction's read set.

* Memory `tstore` instructions
  - Adds at least the updated `tmemory` address range to the transaction's write set.

* `tmemory.size`
  - The size of the `tmemory` is added to the transaction's read set.

* `tmemory.grow`
  - At least the newly added `tmemory` addresses are added to the transaction's write set.
  - The size of the `tmemory` is added to the transaction's write set.

* `tmemory.fill`
  - At least the modified `tmemory` addresses are added to the transaction's write set.

* `tmemory.copy <tidx1> <tidx2>`
  - At least the `tmemory` addresses read are added to the transaction's read set.
  - At least the `tmemory` written addresses are added to the transaction's write set.

* `tmemory.init <tdataidx>`
  - At least the initialised `tmemory` addresses are added to the transaction's write set.
  - At least the accessed `tdata` indices are added to the transaction's read set.
  - Adds the size of the `tdata` to the transaction's read set.

* `tdata.drop <tdataidx>`
  - Adds the size of the `tdata`to the transaction's write set.

#### Control Instructions

A new transactional block instruction is added, as well as an instruction to
cause a transaction to fail explicitly.

* *instr* ::= ... | `tcall <tfuncidx>`
  - Analogous to `call`, this calls a `tfunc`, in a new transaction if the
    thread is not already running a transaction.  An ordinary `call` may call
    only an ordinary function.

* *instr* ::= ... | `tcall_indirect <typeidx> <tableidx>`
  - Transactional version of `call_indirect`, extending it as `tcall` extends `call`.

* *instr* ::= | `return_tcall <funcidx>`, the tail-call version of `tcall`;
  the tail call is part of the same transaction.

* *instr* ::= | `return_tcall_indirect <tableidx> <typeidx>`, the tail-call
  version of `tcall_indirect`; the tail call is part of the same transaction.

* *instr* ::= ... | `tcall_ref <typeidx>` calls a `tfunction` through a reference
  - `tcall_ref $t : [t1* (tref null $t)] -> [t2*]`
     - iff `$t = [t1*] -> [t2*]`
  - traps on `null`

* *instr* ::= ... | `return_tcall_ref` tail-calls a `tfunction` through a
  reference; the tail call is part of the same transaction.
  - `return_tcall_ref $t : [t1* (tref null $t)] -> [t2*]`
     - iff `$t = [t1*] -> [t2*]`
     - and `t2* <: C.result`
  - traps on `null`

* *instr* ::= ... | `tfail`
  - Causes the current transaction to fail.  The `i32` on the top of the stack
    is conveyed to the `else` handler, if there is one.  At least the six low
    order bits of the value will be available to the handler.

* *instr* ::= ... | `throw <idx>` | `throw_ref`
  - These existing instructions are extended to allow an index (or exception
    reference) to an exception of `tfunction` type.  This indicates an
    exception that should cause the current transaction to fail instead of
    succeed.  [Currently unimplemented in the interpreter since this was built
    from the gc proposal, which does not include exceptions.]

* *instr* ::= ... | `tblock <blocktype> instrs [else instrs] end`
  - A `tblock` starts a new transaction if the running thread is not already in
    one.  If it does start a new transaction, and there is then a transaction abort:
    * Control transfers to the `else` clause with an `i32` failure code on the
      stack (see `tfail`).  The arguments to the `tblock` will have been popped
      from the stack before `i32` is pushed.
    * The values of local variables are restored to what they were when
      entering the `tblock`.
  - The `else` block must finish with values of the expected return types on
    the stack.
  - If the `tblock` is exited early via a branch or return, and the `tblock`
    started a new transaction, an attempt is made to commit the transaction.
    If that fails, control transfers to the `else` handler.
  - If there is no explicit `else` handler, the textual form will supply a
    handler consisting of `drop`.  That will validate only if the `tblock`
    does not return anything.
  - TODO: rework this to use `catch` handlers

* *instr* ::= ... | `ttry <blocktype> instrs [else instrs] end`
  - A `ttry` is similar to a `tblock` but it does *not* start a new
    transaction.  However, Its `else` clause will catch aborts arising from
    transactional calls within the `ttry`.
  - The `else` block must finish with values of the expected return types on
    the stack.
  - If there is no explicit `else` handler, the textual form will supply a
    handler consisting of `drop`.  That will validate only if the `ttry` does
    not return anything.
  - TODO: rework this to use `catch` handlers

#### Constant Expressions

In order to allow RTTs to be initialised as globals, the following extensions
are made to the definition of *constant expressions*:

* `tref.i31` is a constant instruction
* `tstruct.new` and `tstruct.new_default` are constant instructions
* `tarray.new`, `tarray.new_default`, and `tarray.new_fixed` are constant instructions
  - Note: `tarray.new_data` and `tarray.new_elem` are not for the time being, see above
* `global.get` is a constant instruction and can access preceding (immutable) global definitions, not just imports as in the MVP


## Binary Format

### Types

This extends the [encodings](https://github.com/WebAssembly/function-references/blob/master/proposals/function-references/Overview.md#types-1) from the typed function references proposal.

We use a *prefix* on transactional types of `-0x17`, written below as `TPFX`.

#### Storage Types

| Opcode | Type            |
| ------ | --------------- |
| -0x08  | `i8`            |
| -0x09  | `i16`           |

#### Transactional Reference Types

These are prefixed by `TPFX`:

| Opcode | Type                   | Parameters       | Note      |
| ------ | ---------------------- | ---------------- | --------- |
| -0x0d  | `tnullfuncref`         |                  | shorthand |
| -0x0e  | `tnullexterntref`      |                  | shorthand |
| -0x0f  | `tnullref`             |                  | shorthand |
| -0x10  | `tfuncref`             |                  | shorthand |
| -0x11  | `texterntref`          |                  | shorthand |
| -0x12  | `tanyref`              |                  | shorthand |
| -0x13  | `teqref`               |                  | shorthand |
| -0x14  | `ti31ref`              |                  | shorthand |
| -0x15  | `tstructref`           |                  | shorthand |
| -0x16  | `tarrayref`            |                  | shorthand |
| -0x1c  | `(tref nonull p ht)`   | `ht: heaptype, p: perm` | (1) |
| -0x1d  | `(tref null   p ht)`   | `ht: heaptype, p: perm` | (1) |

(1) The (transactional) heap type comes first, then the permission.

#### Transactional Reference Type Permissions

The permissions are encoded as follows:

| Value | Permission   |
| ----- | ------------ |
| 0x00  | `TPermNone`  |
| 0x01  | `TPermRead`  |
| 0x02  | `TPermWrite` |

#### Transactional Heap Types

The opcode for heap types is encoded as an `s33`, preceded by the `TPFX` prefix:

| Opcode | Type            | Parameters | Note |
| ------ | --------------- | ---------- | ---- |
| -0x0d  | `tnofunc`       |            | |
| -0x0e  | `tnoextern`     |            | |
| -0x0f  | `tnone`         |            | |
| -0x10  | `tfunc`         |            | |
| -0x11  | `textern`       |            | |
| -0x12  | `tany`          |            | |
| -0x13  | `teq`           |            | |
| -0x14  | `ti31`          |            | |
| -0x15  | `tstruct`       |            | |
| -0x16  | `tarray`        |            | |

#### Transactional Composite Types

These are preceded by a `TPFX` prefix:

| Opcode | Type             | Parameters | Note |
| ------ | ---------------- | ---------- | ---- |
| -0x20  | `tfunc t1* t2*`  | `t1* : vec(valtype)`, `t2* : vec(valtype)` | from Wasm 1.0 |
| -0x21  | `tstruct ft*`    | `ft* : vec(fieldtype)` | |
| -0x22  | `tarray ft`      | `ft : fieldtype`       | |

### Instructions

We add a one byte prefix to the transactional instructions, trying to keep the
encoding otherwise like the non-transactional counterpart.  The prefix we have
used provisionally is `0xfa`, but we write it below as `PP` to make it easier
to change in the future, if desired.

#### Instructions with the additional `0xfb` prefix

| Opcode     | Instruction | Parameters | Note |
| ---------- | ----------- | ---------- | ---- |
| 0xPP.fb.00 | `tstruct.new $t`         | `$t : typeidx` | |
| 0xPP.fb.01 | `tstruct.new_default $t` | `$t : typeidx` | |
| 0xPP.fb.02 | `tstruct.get $t i`       | `$t : typeidx`, `i : fieldidx` | |
| 0xPP.fb.03 | `tstruct.get_s $t i`     | `$t : typeidx`, `i : fieldidx` | |
| 0xPP.fb.04 | `tstruct.get_u $t i`     | `$t : typeidx`, `i : fieldidx` | |
| 0xPP.fb.05 | `tstruct.set $t i`       | `$t : typeidx`, `i : fieldidx` | |
| 0xPP.fb.06 | `tarray.new $t`          | `$t : typeidx` | |
| 0xPP.fb.07 | `tarray.new_default $t`  | `$t : typeidx` | |
| 0xPP.fb.08 | `tarray.new_fixed $t N`  | `$t : typeidx`, `N : u32` | |
| 0xPP.fb.09 | `tarray.new_data $t $d`  | `$t : typeidx`, `$d : dataidx` | |
| 0xPP.fb.0a | `tarray.new_elem $t $e`  | `$t : typeidx`, `$e : elemidx` | |
| 0xPP.fb.0b | `tarray.get $t`          | `$t : typeidx` | |
| 0xPP.fb.0c | `tarray.get_s $t`        | `$t : typeidx` | |
| 0xPP.fb.0d | `tarray.get_u $t`        | `$t : typeidx` | |
| 0xPP.fb.0e | `tarray.set $t`          | `$t : typeidx` | |
| 0xPP.fb.0f | `tarray.len`             |                | |
| 0xPP.fb.10 | `tarray.fill $t`         | `$t : typeidx` | |
| 0xPP.fb.11 | `tarray.copy $t1 $t2`    | `$t1 : typeidx`, `$t2 : typeidx` | |
| 0xPP.fb.12 | `tarray.init_data $t $d` | `$t : typeidx`, `$d : dataidx` | |
| 0xPP.fb.13 | `tarray.init_elem $t $e` | `$t : typeidx`, `$e : elemidx` | |
| 0xPP.fb.14 | `tref.test (tref ht)`      | `ht : theaptype` | |
| 0xPP.fb.15 | `tref.test (tref null ht)` | `ht : theaptype` | |
| 0xPP.fb.16 | `tref.cast (tref ht)`      | `ht : theaptype` | |
| 0xPP.fb.17 | `tref.cast (tref null ht)` | `ht : theaptype` | |
| 0xPP.fb.18 | `tbr_on_cast $l (tref null1? ht1) (tref null2? ht2)`      | `flags : u8`, `$l : labelidx`, `ht1 : theaptype`, `ht2 : theaptype` |
| 0xPP.fb.19 | `tbr_on_cast_fail $l (tref null1? ht1) (tref null2? ht2)` | `flags : u8`, `$l : labelidx`, `ht1 : theaptype`, `ht2 : theaptype` |
| 0xPP.fb.1a | `tany_convert_textern` | | |
| 0xPP.fb.1b | `textern_convert_tany` | | |
| 0xPP.fb.1c | `tref.i31`   | | |
| 0xPP.fb.1d | `ti31.get_s` | | |
| 0xPP.fb.1e | `ti31.get_u` | | |
| 0xPP.fb.1f | `tref.cast_read (tref none null ht)` | `ht : theaptype` |
| 0xPP.fb.20 | `tref.cast_write (tref none null ht)` | `ht : theaptype` |

#### Instructions with the additional `0xfc` prefix

| Opcode     | Instruction | Parameters | Note |
| ---------- | ----------- | ---------- | ---- |
| 0xPP.fc.08 | `tmemory.init $m`         | `$m : tmemory idx` | |
| 0xPP.fc.09 | `tdata.drop $i`           | `$i : tdata idx`   | |
| 0xPP.fc.0a | `tmemory.copy $m1 $m2`    | `$m1, $m2 : tmemory idx` | |
| 0xPP.fc.0b | `tmemory.fill $m`         | `$m : tmemory idx` | |
| 0xPP.fc.0c | `ttable.init $t $e`       | `$t : ttable idx, $e: telem idx` | |
| 0xPP.fc.0d | `telem.drop $e`           | `$e: telem idx` | |
| 0xPP.fc.0e | `ttable.copy $t1 $t2`     | `$t1, $t2: ttable idx` | |
| 0xPP.fc.0f | `ttable.grow $t`          | `$t: ttable idx` | |
| 0xPP.fc.10 | `ttable.size $t`          | `$t: ttable idx` | |
| 0xPP.fc.11 | `ttable.fill $t`          | `$t: ttable idx` | |

#### Instructions with the additional `0xfd` prefix

| Opcode     | Instruction | Parameters | Note |
| ---------- | ----------- | ---------- | ---- |
| 0xPP.fd.00 | `v128.tload $a $o`              | `$a : u32 alignment, $o : u32 offset` | |
| 0xPP.fd.01 | `v128.tload8x8_s $a $o`         | `$a : u32 alignment, $o : u32 offset` | |
| 0xPP.fd.02 | `v128.tload8x8_u $a $o`         | `$a : u32 alignment, $o : u32 offset` | |
| 0xPP.fd.03 | `v128.tload16x4_s $a $o`        | `$a : u32 alignment, $o : u32 offset` | |
| 0xPP.fd.04 | `v128.tload16x4_u $a $o`        | `$a : u32 alignment, $o : u32 offset` | |
| 0xPP.fd.05 | `v128.tload32x2_s $a $o`        | `$a : u32 alignment, $o : u32 offset` | |
| 0xPP.fd.06 | `v128.tload32x2_u $a $o`        | `$a : u32 alignment, $o : u32 offset` | |
| 0xPP.fd.07 | `v128.tload8_splat $a $o`       | `$a : u32 alignment, $o : u32 offset` | |
| 0xPP.fd.08 | `v128.tload16_splat $a $o`      | `$a : u32 alignment, $o : u32 offset` | |
| 0xPP.fd.09 | `v128.tload32_splat $a $o`      | `$a : u32 alignment, $o : u32 offset` | |
| 0xPP.fd.0a | `v128.tload64_splat $a $o`      | `$a : u32 alignment, $o : u32 offset` | |
| 0xPP.fd.0b | `v128.tstore $a $o`             | `$a : u32 alignment, $o : u32 offset` | |
| 0xPP.fd.54 | `v128.tload8_lane $a $o $l`     | `$a : u32 alignment, $o : u32 offset, $l : u8 lane` | |
| 0xPP.fd.55 | `v128.tload16_lane $a $o $l`    | `$a : u32 alignment, $o : u32 offset, $l : u8 lane` | |
| 0xPP.fd.56 | `v128.tload32_lane $a $o $l`    | `$a : u32 alignment, $o : u32 offset, $l : u8 lane` | |
| 0xPP.fd.57 | `v128.tload64_lane $a $o $l`    | `$a : u32 alignment, $o : u32 offset, $l : u8 lane` | |
| 0xPP.fd.58 | `v128.tstore8_lane $a $o $l`    | `$a : u32 alignment, $o : u32 offset, $l : u8 lane` | |
| 0xPP.fd.59 | `v128.tstore16_lane $a $o $l`   | `$a : u32 alignment, $o : u32 offset, $l : u8 lane` | |
| 0xPP.fd.5a | `v128.tstore32_lane $a $o $l`   | `$a : u32 alignment, $o : u32 offset, $l : u8 lane` | |
| 0xPP.fd.5b | `v128.tstore64_lane $a $o $l`   | `$a : u32 alignment, $o : u32 offset, $l : u8 lane` | |
| 0xPP.fd.5c | `v128.tload32_zero $a $o`       | `$a : u32 alignment, $o : u32 offset` | |
| 0xPP.fd.5d | `v128.tload64_zero $a $o`       | `$a : u32 alignment, $o : u32 offset` | |

#### Instructions with only the `PP` prefix

| Opcode  | Instruction     | Parameters | Note |
| ------- | --------------- | ---------- | ---- |
| 0xPP.02 | `tblock $bt`    | `$bt : blocktype` | |
| 0xPP.04 | `ttry $bt`      | `$bt : blocktype` | |
| 0xPP.0f | `tfail`         | | |
| 0xPP.10 | `tcall $f`                      | `$f : tfunc idx`  | |
| 0xPP.11 | `tcall_indirect $i $t`          | `$i : ttable idx, $t: type idx`  | |
| 0xPP.12 | `return_tcall $f`               | `$f : tfunc idx`  | |
| 0xPP.13 | `return_tcall_indirect $i $f`   | `$f : ttable idx, $t: type idx`  | |
| 0xPP.14 | `tcall_ref $t`                  | `$t : type idx`  | |
| 0xPP.15 | `return_tcall_ref $t`           | `$t : type idx`  | |
| 0xPP.23 | `tglobal.get $g`                | `$g : tglobal idx` | |
| 0xPP.24 | `tglobal.set $g`                | `$g : tglobal idx` | |
| 0xPP.25 | `ttable.get $i`                 | `$i : ttable idx` | |
| 0xPP.26 | `ttable.set $i`                 | `$i : ttable idx` | |
| 0xPP.28 | `i32.tload $a $o`               | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.29 | `i64.tload $a $o`               | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.2a | `f32.tload $a $o`               | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.2b | `f64.tload $a $o`               | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.2c | `i32.tload8_s $a $o`            | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.2d | `i32.tload8_u $a $o`            | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.2e | `i32.tload16_s $a $o`           | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.2f | `i32.tload16_u $a $o`           | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.30 | `i64.tload8_s $a $o`            | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.31 | `i64.tload8_u $a $o`            | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.32 | `i64.tload16_s $a $o`           | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.33 | `i64.tload16_u $a $o`           | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.34 | `i64.tload32_s $a $o`           | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.35 | `i64.tload32_u $a $o`           | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.36 | `i32.tstore $a $o`              | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.37 | `i64.tstore $a $o`              | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.38 | `f32.tstore $a $o`              | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.39 | `f64.tstore $a $o`              | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.3a | `i32.tstore8 $a $o`             | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.3b | `i32.tstore16 $a $o`            | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.3c | `i64.tstore8 $a $o`             | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.3d | `i64.tstore16 $a $o`            | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.3e | `i64.tstore32 $a $o`            | `$a : u32 alignment, $o: u32 offset` | |
| 0xPP.3f | `tmemory.size $m`               | `$m : tmemory idx` | |
| 0xPP.40 | `tmemory.grow $m`               | `$m : tmemory idx` | |
| 0xPP.do | `tref.null ht`   | `ht : heap_type` | from Wasm 2.0 |
| 0xPP.d1 | `tref.is_null`   |            | from Wasm 2.0 |
| 0xPP.d2 | `tref.func $f`   | `$f : funcidx` | from Wasm 2.0 |
| 0xPP.d3 | `tref.eq`        |            |
| 0xPP.d4 | `tref.as_non_null` |          | from funcref proposal |
| 0xPP.d5 | `br_on_tnull $l` | `$l : u32` | from funcref proposal |
| 0xPP.d6 | `br_on_tnon_null $l` | `$l : u32` | from funcref proposal |

Flag byte encoding for `br_on_tcast(_fail)?`:

| Bit | Function      |
| --- | ------------- |
| 0   | null1 present |
| 1   | null2 present |

### Encoding transaction entities in module sections

* *Types:* No special indication is needed since transactional types already
  have a distinct encoding.

* *Imports:* Import descriptions are extended as indicated in this table:

| Byte | Meaning                     |
| ---- | --------------------------- |
| 0x00 | FuncImport <idx>            |
| 0x01 | TableImport <table-type>    |
| 0x02 | MemoryImport <memory-type>  |
| 0x03 | GlobalImport <global-type>  |
| 0x42 | TMemoryImport <memory-type> |
| 0x43 | TGlobalImport <global-type> |

  - `table` vs `ttable` is distinguished according to whether the type of the
    entries in the table is a `ref` type (for a `table`) or `tref` type for a
    `ttable`)
  - `memory` vs `tmemory` could be distinguished from the _memory-type_, but
    marking the different kinds in the import was convenient
  - `global` vs `tglobal` likewise could be distinguished from the
    _global-type_

* *Functions:* No special indication is needed since transactional functions
  are distinguished by having `tfunc` types.

* *Tables:* As in imports, `table` vs `ttable` is distinguished according to
    whether the type of the entries in the table is a `ref` type (for a
    `table`) or `tref` type for a `ttable`)

* *Memories:* Memory types are extended as indicated in this table:

| Byte | Meaning                         |
| ---- | ------------------------------- |
| 0x00 | `memory` with lower bound only  |
| 0x01 | `memory` with both bounds       |
| 0x40 | `tmemory` with lower bound only |
| 0x41 | `tmemory` with both bounds      |

* *Globals:* The mutability byte is extended as follows:

| Byte | Meaning            |
| ---- | ------------------ |
| 0x00 | constant `global`  |
| 0x01 | mutable `global    |
| 0x40 | constant `tglobal` |
| 0x41 | mutable `tglobal`  |

* *Exports:*

* *Exports:* export descriptions are extended as indicated in this table:

| Byte | Meaning             |
| ---- | ------------------- |
| 0x00 | FuncExport <idx>    |
| 0x01 | TableExport <idx>   |
| 0x02 | MemoryExport <idx>  |
| 0x03 | GlobalExport <idx>  |
| 0x41 | TTableExport <idx>  |
| 0x42 | TMemoryExport <idx> |
| 0x43 | TGlobalExport <idx> |

* *Start function:*  This may be a `tfunction`, in which case it is run as a
  transaction.

* *Elems:* Element kinds are extended as indicated in this table:

| Byte | `elem`? | Kind                      | Type      | Indices/Values  |
| ---- | ------- | ------------------------- | --------- | --------------- |
| 0x00 | `elem`  | active(table 0, offset)   | `nofunc`  | index vector    |
| 0x01 | `elem`  | passive                   | `nofunc`  | index vector    |
| 0x02 | `elem`  | active(table idx, offset) | `nofunc`  | index vector    |
| 0x03 | `elem`  | declarative               | `nofunc`  | index vector    |
| 0x04 | `elem`  | active(table 0, offset)   | `nofunc`  | constant vector |
| 0x05 | `elem`  | passive                   | type      | constant vector |
| 0x06 | `elem`  | active(table idx, offset) | type      | constant vector |
| 0x07 | `elem`  | declarative               | type      | constant vector |
| 0x40 | `telem` | active(table 0, offset)   | `tnofunc` | index vector    |
| 0x41 | `telem` | passive                   | `tnofunc` | index vector    |
| 0x42 | `telem` | active(table idx, offset) | `tnofunc` | index vector    |
| 0x43 | `telem` | declarative               | `tnofunc` | index vector    |
| 0x44 | `telem` | active(table 0, offset)   | `tnofunc` | constant vector |
| 0x45 | `telem` | passive                   | type      | constant vector |
| 0x46 | `telem` | active(table idx, offset) | type      | constant vector |
| 0x47 | `telem` | declarative               | type      | constant vector |

* *Data count:* No special indication is needed.

* *Code:* No special indication is needed since transactional functions are
  distinguished by having `tfunc` types.

* *Data:* Data modes are extended as indicated in this table:

| Byte | `data`? | Kind                       | Data  |
| ---- | ------- | -------------------------- | ----- |
| 0x00 | `data`  | active(memory 0, offset)   | bytes |
| 0x01 | `data`  | passive                    | bytes |
| 0x02 | `data`  | active(memory idx, offset) | bytes |
| 0x40 | `tdata` | active(memory 0, offset)   | bytes |
| 0x41 | `tdata` | passive                    | bytes |
| 0x42 | `tdata` | active(memory idx, offset) | bytes |

## Appendix: Formal Rules for Types

### Validity

#### Value Types (`C |- <valtype> ok`)

```
C |- x ok
-------------
C |- tref x ok
```

...and so on.


#### Composite Types (`C |- <comptype> ok`)
```
(C |- t1 ok)*
(C |- t2 ok)*
--------------------
C |- tfunc t1* t2* ok

(C |- ft ok)*
------------------
C |- tstruct ft* ok

C |- ft ok
----------------
C |- tarray ft ok
```

#### Instructions (`C |- <instr> : [t1*] -> [t2*]`)

```
expand(C(x)) = tfunc t1* t2*
---------------------------------------
C |- func.call : [t1* (ref x)] -> [t2*]

expand(C(x)) = tstruct t1^i t t2*
------------------------------------
C |- tstruct.get i : [(ref x)] -> [t]
```

...and so on


#### Value Types (`C |- <valtype> == <valtype'>`)

```
C |- x == x'
null? = null'?
perm = perm'
---------------------------------
C |- tref perm null? x == tref perm' null'? x'
```

...and so on.

#### Composite Types (`C |- <comptype> == <comptype'>`)

```
(C |- t1 == t1')*
(C |- t2 == t2')*
------------------------------------
C |- tfunc t1* t2* == tfunc t1'* t2'*

(C |- ft == ft')*
----------------------------
C |- tstruct ft* == tstruct ft'*

C |- ft == ft'
--------------------------
C |- tarray ft == tarray ft'
```

### Subtyping

#### Value Types (`C |- <valtype> <: <valtype'>`)

```
C |- x <: x'
null? = epsilon \/ null'? = null
perm <: perm'
---------------------------------
C |- tref perm null? x <: tref perm' null'? x'
```

... and so on.

#### Permissions (`|- <perm> <: <perm'>`)

```
|- write <: read

|- write <: none

|- read <: none
```

#### Composite Types (`C |- <comptype> <: <comptype'>`)

```
(C |- t1' <: t1)*
(C |- t2 <: t2')*
-----------------------------------
C |- tfunc t1* t2* <: tfunc t1'* t2'*

(C |- ft1 <: ft1')*
-------------------------------------
C |- tstruct ft1* ft2* <: tstruct ft1'*

C |- ft <: ft'
--------------------------
C |- tarray ft <: tarray ft'
```
