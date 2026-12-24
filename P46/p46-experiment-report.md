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
| `not_t:types` | `not_t(A,T) => truth(T)` | completion + case analysis |
| `and_t:types` | `and_t(A,B,T) => truth(T)` | completion + case analysis |
| `or_t:types` | `or_t(A,B,T) => truth(T)` | completion + case analysis |
| `xor_t:types` | `xor_t(A,B,T) => truth(T)` | completion + case analysis |
| `impl_t:types` | `impl_t(A,B,T) => truth(T)` | completion + case analysis |
| `equ_t:types` | `equ_t(A,B,T) => truth(T)` | completion + case analysis |
| `nand_t:types` | `nand_t(A,B,T) => truth(T)` | completion + `and_t:types` + `not_t:types` |
| `nor_t:types` | `nor_t(A,B,T) => truth(T)` | completion + `or_t:types` + `not_t:types` |
| `expr:types` | `expr(E,T) => truth(T)` | structural induction, one step per constructor |
| `truth_table:specification` | `table(A,B,E,T) <=> truth(A) & truth(B) & expr(E,T)` | completion, both directions |
| `not_t/and_t/or_t/xor_t/impl_t/equ_t:functional` | `f(A,B,T1) & f(A,B,T2) => T1 = T2` | case analysis over the clause instances |
| `nand_t/nor_t:functional` | same, for the composed connectives | `exist` + `and_t`/`or_t:functional` + `not_t:functional` |
| `expr:uniqueness` | `expr(E,T1) & expr(E,T2) & gr(E) => T1 = T2` | structural induction, 11 clause steps, one functionality lemma per constructor |

Total: 22 lemmas. The evaluator is now typed, functional on ground
expressions, and the truth-table relation is specified.

## 4. Statistics

| File | Lines |
|------|-------|
| `p46.pl` | 113 |
| `p46.gr` | 154 |
| `p46.pr` | 792 |
| `p46_test.pl` | 60 |

- Tests: 37 checks, all `OK`.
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
- **`table` and single-letter `t` are reserved.** A lemma named
  `table:specification` gives `Syntax error: Operator expected`; it was
  renamed `truth_table:specification`. A bound variable `t` clashes with
  the truth value `t` used in the `.gr`, so the result variable is `t0`.
- **Truth-table clauses are case-analysed, not unfolded blindly.** For
  `and_t` the completion gives three cases (`true/true`, `true/fail`,
  `fail/_`); the last one does not constrain the second argument, which is
  why `and_t:types` states only `truth(T)`.
- **`nand_t`/`nor_t` go through the helper predicates.** Their completion
  exposes `ex C: and_t(A,B,C) & not_t(C,T)`; the `exist` block then applies
  `and_t:types` and `not_t:types`.
- **Functionality needs the clause instances, not just the head.**
  After `def succeeds and_t(?a,?b,?t1) by completion`, the disjunction of
  the clause instances is in context; `cases([case((?a = true &
  ?b = true & ?t1 = true), [...]), ...], ?t1 = ?t2)` splits it. In each
  branch `def succeeds and_t(true,true,?t2) by completion` matches only
  the compatible clause, so `?t2` is determined immediately.
- **Conjunctions inside `case/2` need parentheses.** Without them
  `?a = true & ?b = true` clashes with the priorities of `=` (700) and
  `&` (930).
- **The induction hypothesis is the property after the call.**
  With `expr(?e,?t1) => gr(?e) => (all t2: ...)`, the premise available in
  a step is `gr(?a) => (all t2: ...)`, not the call itself; including the
  call in the premise list gives a `mismatch in induction step` warning.
- **Rewriting inside an atom is explicit.** From `?ta = ?ta2` and
  `not_t(?ta2,?t2)` the step `not_t(?ta,?t2)` must be stated before
  applying `not_t:functional`; LPTP does not substitute predicate
  arguments automatically.
