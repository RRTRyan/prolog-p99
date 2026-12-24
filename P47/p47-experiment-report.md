# Formal Verification of P47 with LPTP: Experiment Report

## 1. Problem Statement

P47: Truth tables for logical expressions (2). Continue P46 by defining
the connectives as operators with Java-like precedence, allowing
`A and (A or not B)`.

## 2. Prolog Code

`p47.pl` declares the operators and defines `not/1`:

```prolog
:- op(200, fy, not).
:- op(300, xfy, and).
:- op(400, xfy, or).
:- op(500, xfy, impl).
:- op(600, xfy, equ).

not(A) :- expr(A, TA), not_t(TA, true).
```

Everything else (`expr/2`, `and/2`, ..., `table/4`) is reused from P46.
`p47.gr` encodes only `not/1`.

## 3. Properties Proved

`p47.pr`; LPTP reports `p47 o.k.` with no errors or warnings.

| Name | Statement | Technique |
|------|-----------|-----------|
| `not_t:true` | `not_t(A,true) => A = fail` | completion |
| `not:specification` | `not(A) <=> expr(A,fail)` | completion; forward direction needs `not_t:true`, backward direction needs the existential witness `ta := fail` |
| `not_t:exhaustive` | `not_t(A,T) => (A = true & T = fail) \/ (A = fail & T = true)` | completion + case analysis |

Total: 3 lemmas.

## 4. Statistics

| File | Lines |
|------|-------|
| `p47.pl` | 14 |
| `p47.gr` | 5 |
| `p47.pr` | 64 |
| `p47_test.pl` | 40 |

- Tests: 17 checks, all `OK`.
- Precedence checks: `true and fail or true` parses as
  `or(and(true,fail),true)`; `not true` parses as `not(true)`.

## 5. Difficulties and Lessons Learned

- **`expr/2` needed a `not` constructor.** The operator `not` produces
  the term `not(B)`, so P46's evaluator was extended with
  `expr(not(A), T) :- expr(A, TA), not_t(TA, T).` An operator alone
  does not extend the expression grammar.
- **Backward direction of the specification needs a witness.**
  From `expr(A,fail)` the completion of `not/1` requires
  `ex ta: expr(A,ta) & not_t(ta,true)`; state `not_t(fail,true)` and the
  existential before `by completion`.
