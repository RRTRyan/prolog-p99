# Formal Verification of P46 with LPTP: Experiment Report

## 1. Problem Statement

P46: Truth tables for logical expressions. Define `and/2`, `or/2`,
`nand/2`, `nor/2`, `xor/2`, `impl/2`, `equ/2` that succeed or fail
according to the operation, and a predicate that tabulates a logical
expression in two variables.

## 2. Prolog Code

`p46.pl` defines:

- `truth/1`: the truth values `true`, `fail`.
- `not_t/2`, `and_t/3`, `or_t/3`, `nand_t/3`, `nor_t/3`, `xor_t/3`,
  `impl_t/3`, `equ_t/3`: truth tables of the operations.
- `expr/2`: a first-order evaluator, one clause per constructor
  (`true`, `fail`, `var(V)`, and the seven binary connectives).
- `and/2` ... `equ/2`: succeed iff the operation evaluates to `true`.
- `table(A, B, Expr, T)`: `truth(A), truth(B), expr(Expr, T)`; the four
  rows are obtained by backtracking.

No `call/1`: operands are expressions, not arbitrary Prolog goals.
Printing is replaced by the result argument `T`.

## 3. Properties Proved

All proofs are in `p46.pr`. LPTP reports `p46 o.k.` with no errors or
warnings.

| Name | Statement | Technique |
|------|-----------|-----------|
| `truth:exhaustive` | `truth(T)` implies `T = true \/ T = fail` | completion |
| `and:specification` | `and(A,B) <=> expr(A,true) & expr(B,true)` | completion, both directions |
| `or:specification` | `or(A,B) <=> ex [TA,TB]: expr(A,TA) & expr(B,TB) & or_t(TA,TB,true)` | completion, both directions |

Total: 3 lemmas.

Not proved in this version: `expr:types`, `expr:uniqueness` for ground
expressions, `table:existence`.

## 4. Statistics

| File | Lines |
|------|-------|
| `p46.pl` | 122 |
| `p46.gr` | 148 |
| `p46.pr` | 75 |
| `p46_test.pl` | 61 |

- Tests: 35 checks, all `OK`.
- The nested expression `and(or(true,fail),nand(true,fail))` evaluates
  to `true`; `table/4` yields exactly the four rows of
  `and(A,or(A,B))` as `[[true,true,true],[true,fail,true],
  [fail,true,fail],[fail,fail,fail]]`.

## 5. Difficulties and Lessons Learned

- **Overlapping truth-table clauses duplicate rows.** `and_t(_,fail,fail)`
  together with `and_t(fail,_,fail)` makes `and_t(fail,fail,fail)` have
  two derivations, so `findall` over `table/4` returned duplicate rows.
  Ordering the clauses by the first argument (`and_t(true,true,true)`,
  `and_t(true,fail,fail)`, `and_t(fail,_,fail)`) makes each query
  deterministic.
- **`call/1` is not available in LPTP proofs** (variable goals are
  rejected), so the problem's "operands may be Prolog goals" is modelled
  by a first-order evaluator over an expression datatype.
- **Printing specs become result arguments.** `table/3` prints in the
  classic solution; here `table/4` returns the truth value so rows are
  enumerable and provable without I/O.
