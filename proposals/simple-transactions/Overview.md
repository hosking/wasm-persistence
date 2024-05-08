# Simple Transactions Extension

## Introduction

This proposal builds on the [GC}(https://github.com/WebAssembly/gc) proposal
adding a separate garbage collected heap that works transactionally.  It also
offers separate tables and memories that operate transactionally.

### Motivation

* Nice semantics when executing with multiple threads: ACID without the D,
  namely atomic transactions (effects are all-or-nothing), consistent (take
  the transactional data from one consistent state to another), isolated
  (intermediate states not visible outside a transaction: it is as if
  transactions are executed sequentially, one at a time), but not durable (a
  persistence extension would add that)

* Another way of saying "nice semantics" is safe concurrent use of data
  without explicit locks

* Encourage innovation and implementation of transactions in languages that
  target WebAssembly

### Requirements

* Separate transactional data and types from non-transactional data and types
  - Prevent attempts to mix transactional and non-transactional use of the
    same mutable data, which would lead to a semantic mess
  - Disallow use of mutable transactional and non-transactional data in the
    same execution context - which would result in anomalies such as rolled
    back transactional changes with some ill-defined set of non-transactional
    changes not rolled back
  - Make operation semantics obvious statically to reduce run-time checks and
    avoid impact on non-transactional performance
* Web assembly engine that support transactional operation can execute
  non-transactional modules without changes to the engine or the modules
* Transactional data and types analogous to non-transactional ones
  - No needless variation
* Optimizations possible to avoid checks on every access (for heap objects)
* Range of transaction concurrency control and recovery strategies possible
* Simple parsing, etc., by adding new type names and prefixes opcodes, so that
  transactional types, operations, etc., are statically recognizable
* Transactional operations are clearly visible and should have clear cost in a
  given implementation ("no hidden fees")
* Implementable using hardware transactional memory (with software fall back)
* Good basis for clean durable transactions over persistent data
* Support transactions over a garbage collected heap and over a linear
  transactional memory so that applications have a choice: using transactions
  is orthogonal to using the garbage collected heap
* Interoperability with threads proposal
* Interoperability with exceptions proposal

### Rationale

Here is discussion of the rationale behind some of the requirements:

* *Why have both heaps, both memories, etc.?*
  - One could have only tranactional data and reinterpret existing types,
    opcodes, etc., but the engine to load and execute modules would likely
    not be backward compatible.
  - The same engine can executed already existing (non-transactional) modules
    backward compatibly.
  - A language implementation targeting transactional Web assembly might have
    use for the non-transactional heap in its run-time.
  - We expect typical modules to be all (or mostly) transactional or all
    non-transactional, just as typical modules will use only (or primrily)
    the linear memory or the garbage collected heap, not both, but supporting
    both in the same engine means that modules do not have to purely
    transactional or non-transactional.
* *Separate heaps, types, etc.* for transactional and non-transactional data:
  As mentioned above, if these are not cleanly separated the semantics of
  non-transactional data mutations by transactions become messy.
  Non-transactional access to transaction data can break transaction
  semantics.
* *Using new type and opcode prefixes* allows easier determination of whether
  transactional semantics are involved.  Our encoding allows previously
  existing modules to work unmodified.
* *Flat nesting only:* The main arguments for this are simplicity and
  efficiency of implementation, and a sense that most transactions will be
  small and short, making fancier semantics less useful.  This choice could be
  revisited if there are strong use cases for closed or open nesting.

### Non-goals of this proposal

* Support for closed nested transactions (beyond "flat" nesting)

* Support for open nested transactions or other advanced transaction semantics

* Fine-grained concurrency control on objects in the transactional heap (whole
  objects only)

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
  storage may be accessed transactionally (while preserving non-transactional
  versions of the same)
* Forbids mutable non-transactional data to be accessed within transactions,
  and forbids non-transactional access to mutable transactional data
* Can detect and respond to failure of a transaction

### Types

* Transactional types "clone" the existing reference and object types
* No new value types, except for transactional references

### Potential Extensions

* Closed nested transactions
* Open nested transactions and semantic hooks for further extended semantics
* Transactions over persistent data
* Explicit log of application-chosen data describing what each successful
  transaction "did"

### Efficiency Considerations

Maintain Wasm's efficiency properties as much as possible, namely:

* All operations are reliably cheap, ideally constant time
* Field accesses are single-indirection loads and stores
* Allocation remains fast
* No implicit allocation on the heap (e.g., boxing)
* Primitive values should not need to be boxed to be stored in transactional
  data structures
* Unboxed scalars are interchangeable with references
* Allows ahead-of-time compilation and code caching

### Approach to Obtaining (Reasonable) Efficiency and Predictable Cost

References to objects in the transactional heap include a type-checked
*permission*.  A reference with no access permission (permission `none`) may
be passed around, compared, and even cast to subtypes.  However, accessing
mutable fields of the referent requires greater permission, namely `read` to
read a field and `write` to update it.  There are explicit permission casting
instructions that attempt to obtain these permissions.  This is where
transactional concurrency control information is gathered and the state of
mutated objects is saved to support rollback in case of transaction failure.
These casts are amenable to data flow optimizations to reduce the number of
checks.  Note that permissions are part of the *type* of a reference, not part
of its value at run time, which remains just the address of the referent.

Permission casts imply a fixed amount of work, and may induce failure of the
current or conflicting transactions, but use of a transactional reference that
already has permission has the same cost as use of a non-transactional
reference.  The concurrency control work can be done in expected O(1) time
using hash tables.  Saving a backup copy of an object can be bounded by
bounding the size of mutable objects.  In the case of arrays this can be done
by using an immutable "spine" of smaller mutable arrays (arraylets).  In the
case of structs, one can build a shallow tree of statically known shape.
These strategies increase the storage required by a small constant factor, and
increase access cost by a constant amount.  The cost to roll back is no worse
than proportional to the effort invested in a transaction so far, and the cost
on transaction success is smaller.  The costs for transactional use of tables
and memories likewise adds constant or constant factor overheads.

Using granularities larger than a single table entry or memory byte can reduce
overheads, with the effect of possibly increasing false transaction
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
instructions.

Since existing HTM allows a few bits to be provided with explicit aborts, we
allow an integer argument to the `tfail` instruction.  We can also supply a
handful of host functions to help interpret the code provided to a `tcall`'s
`else` handler.

One can argue for the possible use of HTM only in certain limited cases, not
least because an implementation must provide a software-only fallback.  Thus
HTM is just an accelerator, not a standalone implementation of simple
transactions.

We could add a notion of failing throws (as opposed to non-failing ones) with
these semantics:

* The state of objects existing before the transaction began is rolled back,
  along with modifications to transactional tables, memories, and variables.
* The state of newly allocated objects is not rolled back.

These semantics allow a failing transaction to return details of the failure
by allocating suitable new objects and throwing a reference to them.  An
alternative that is possibly a bit cleaner is to roll back the state of all
transactional objects, including newly allocated ones.  The implementation
costs are about the same, except that one cannot use HTM unless it provides
ways to perform states that survive the transaction..

### Evaluation

Existing languages do not generally support transactions directly, so this
remains an area for development.
