# Simple Transactions Extension

## Introduction

This proposal builds on the [GC}(https://github.com/WebAssembly/gc) proposal
adding a separate garbage collected heap that works transactionally.  It also
offers separate tables and memories that operate transactionally.

### Motivation

* Nice semantics when executing with multiple threads

* Encourage innovation and implementation of transactions in languages that
  target WebAssembly

* Transactional operations are visible and should have clear cost in a given
  implementation ("no hidden fees")

* Range of transaction concurrency control strategies possible

* Implementable using hardware transactional memory (with software fall back)

* Good basis for clean durable transactions over persistent data

* Non-goals of the simple transactions proposal:
  - Support for closed nested transactions (beyond "flat" nesting)
  - Support for open nested transactions or other advanced transaction semantics
  - Fine-grained concurrency control on objects in the transacitonal heap
    (whole objects only)

### Requirements

* Separates transactional data and types from non-transactional data and types
  - Prevents attempts to mix transactional and non-transactional use of the
    same data, which would lead to a semantic mess
* Transactional data and types analogous to non-transactional ones
  - No needless variation
* Simple parsing, etc., by adding new type names and opcodes (does some
  overloading of existing opcodes; could do more if that is judged more
  desirable)
* Interoperability with threads proposal
* Interoperability with exceptions proposal

### Challenges

* Support range of implementation strategies
* Clean semantics
* Language-independent

### Approach

* "Clones" existing storage, types, and opcodes
* "Flat" nesting
* Transactions formed either by calling a *transactional function* or
  executing a *transactional block*
* Explicit notion of status of an object within a transaction (readable, writable)
* Transaction conflicts expressed in terms of read and write sets, allowing
  implementation choice of granularity (on transactional tables and memories)
* Adds transactional tables, memories, and globals so that all kinds of
  storage may be accessed transactionally
* Allows non-transactional data to be accessed within transactions (may wish
  to reconsider this decision, but it does provide a possibly useful "escape
  hatch"); no concurrency control or rollback apply to those data


### Types

Transactional types "clone" the existing reference types.

### Potential Extensions

* Closed nested transactions
* Open nested transactions and semantic hooks for further extended semantics
* Transactions over persistent data
* Explicit log of application-chosen data describing what each successful
  transaction "did"

### Efficiency Considerations

Maintain Wasm's efficiency properties as much as possible, namely:

* all operations are reliably cheap, ideally constant time
* field accesses are single-indirection loads and stores
* allocation remains fast
* no implicit allocation on the heap (e.g., boxing)
* primitive values should not need to be boxed to be stored in transactional
  data structures
* unboxed scalars are interchangeable with references
* allows ahead-of-time compilation and code caching

### Approach to Obtaining (Reasonable) Efficiency and Predictable Cost

References to objects in the transactional heap include a type-checked
*permission*.  A reference with no access permission (permission `none`) may
be passed around, compared, and even cast to subtypes.  However, accessing
mutable fields of the referent requires greater permission, namely `read` to
read a field and `write` to update it.  There are explicit permission casting
instruction that attempt to obtain these permissions.  This is where
transactional concurrency control information is gathered and the state of
mutated objects is saved to support rollback in case of transaction failure.
These casts are amenable to data flow optimizations to reduce the number of
checks.

Once code has obtained a reference with suitable permission, accessing a field
of an object on the transactional heap proceeds exactly like accessing fields
in the ordinary GC heap.  The concurrency control work can be done in expected
O(1) time using hash tables.  Saving a backup copy of an object can be bounded
by bounding the size of mutable objects.  In the case of arrays this can be
done by using an immutable "spine" of smaller mutable arrays (arraylets).  In
the case of structs, one can build a shallow tree of statically known shape.
These strategies increase the storage required by a small constant factor, and
increase access cost by a constant amount.  The cost to rollback is no worse
than proportional to the effort invested in a transaction so far, and the cost
on transaction success is smaller.  The costs for transactional use of tables
and memories likewise adds constant or constant factor overheads.

Using granularities large than a single table entry or memory byte can reduce
overheads, with the effects of possibly increasing false transaction
concurrency control conflicts and in some cases increasing the volume of
rollback data.

### Hardware Transactional Memory and More on Transactional Abort

Existing HTM support (considering Intel RTM and Power transactional memory)
detects conflicts and accomplishes rollback.  It tends to be limited both in
the size of transactions (essentially the size of read and write sets and how
they fit into caches) and in what operations are allowed (e.g., no system
calls).  It further limits the information that can be passed out of a
transaction.  In particular, existing hardware allows a few bits of explicit
cause information for explicit aborts and a few bits of hardware generated
cause for hardware generated implicit aborts.  Intel allows suspension of
adding loads to read sets and Power allows suspension of the effects of all
instructions.  We observe, however, that an implementation of the simple
trsansactions proposed here need not use such suspension and may just include
non-transactional loads and stores as part of a hardware transaction.  If the
transaction fails, if can be viewed as having failed before any
non-transactional operation occurred, and if it succeeds there will not be any
difference.

Since existing HTM allows a few bits to be provided with explicit aborts, we
could consider adding an integer argument to the `tfail` instruction.  We can
also supply a handful of host functions to help interpret the code provide to
a `tblock`'s `else` handler.

One can argue for the possible use of HTM only in certain limited cases, not
least because an implementation must provide a software-only fallback.  Thus
HTM is just an accelerator, not a standalone implementation of simple
transactions.

So, we could add a notion of failing throws with these semantics:

* The state of objects existing before the transaction began is rolled back,
  along with modifications to transactional tables, memories, and variables.
* The state of newly allocated objects (tranactional or not) is not rolled back.
* The state of non-transactional objects, tables, memories, and variables is
  not rolled back.

These semantics allow a failing transaction to return details of the failure
by allocating suitable new objects and throwing a reference to them.  They
also allow non-transactional data to have pointers to transactional data.

An alternative that is possibly a bit cleaner is to roll back the state of all
transactional objects, including newly allocated ones.  In this case we would
need to disallow references from non-transaction to transactional objects
since otherwise we could store in a non-tranactional location a reference to a
new transactional object that then disappears.  Another solution to the
problem of references to possibly disappearing objects is to turn such
references into nulls.  Doing so would require some tracking (a write barrier
of some kind).  However, if new allocations happen in a transaction-local
buffer that is evacuated on commit, then that write barrier is already
required.  Therefore, it would seem that we can choose which of these two
semantics we prefer in the aborting throw case since the performance is about
the same.  We observe that the write barrier is required for semantics
purposes (as opposed to storage management purposes) only when storing a
`tref` into a non-transactional location.

Note, though, that if non-transactional stores of `tref` values are allowed we
have the same issue of possible escape of reference to disappearing objects
upon transaction failure.  Making this work correctly when using HTM seems to
require including non-transactional stores occurring during a hardware
transaction as part of the transaction, in order to avoid such escape.

### Evaluation

Existing languages do not generally support transactions directly, so this
remains an area for development.
