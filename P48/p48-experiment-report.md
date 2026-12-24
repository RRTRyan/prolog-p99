# Formal Verification of P48 with LPTP: Experiment Report

## 1. Problem Statement

P48: Truth tables for logical expressions (3). Generalize P47 to any
number of variables: `table(List, Expr)` prints the truth table of
`Expr` with the variables enumerated in `List`.

## 2. Prolog Code

```prolog
assign([]).
assign([V|Vs]) :-
    truth(V),
    assign(Vs).

table(Vars, Expr, T) :-
    assign(Vars),
    expr(Expr, T).
```

`table/3` returns the row's truth value `T` instead of printing.
`p48.gr` encodes `assign/1` and `table/3`; `expr/2`, `truth/1` and the
operators come from P46/P47.

## 3. Properties Proved

`p48.pr`; LPTP reports `p48 o.k.` with no errors or warnings.

| Name | Statement | Technique |
|------|-----------|-----------|
| `tbl:specification` | `table(Vs,E,T) <=> assign(Vs) & expr(E,T)` | completion, both directions |
| `assign:types` | `assign(Vs) => list(Vs)` | structural induction |
| `assign:termination` | `list(Vs) => terminates assign(Vs)` | structural induction on the list |
| `assign:truth` | `assign(Vs) => (all V: member(V,Vs) => (V = true \/ V = fail))` | structural induction + `truth:exhaustive` |
| `assign:complete` | `list(Vs) & (all V: member(V,Vs) => truth(V)) => assign(Vs)` | structural induction on `list/1`, inner `all` intro |

Total: 5 lemmas.

## 4. Statistics

| File | Lines |
|------|-------|
| `p48.pl` | 16 |
| `p48.gr` | 12 |
| `p48.pr` | 156 |
| `p48_test.pl` | 32 |

- Tests: 8 checks, all `OK`.
- `table([A,B,C], A and (B or C) equ A and B or A and C, T)` has 8 rows,
  all with `T = true`.

## 5. Difficulties and Lessons Learned

- **`table` is reserved.** A lemma named
  `table:specification` is rejected with
  `Syntax error: Operator expected`; renaming it to `tbl:specification`
  fixes the parse.
- **Single-letter variables can be operators.** `all [vs,e,t]:` also
  failed to parse; using `vs0,e0,t0` avoided the clash. Prefer names that
  are not operator-like.
- **Assignments enumerate the variables of the expression.** Because
  `assign(Vs)` binds each variable to `true`/`fail` before `expr/2` runs,
  no `var/1` or `call/1` is needed.
- **The list library must be imported for `member/2` and `list/1`.**
  Adding `assign:types` failed with `there are no clauses for list/1`
  until `:- needs_gr($(lib)/list/list).` and
  `:- needs_thm($(lib)/list/list).` were added to `p48.pr`.
- **Induction-step premises must match the generated schema exactly.**
  In `assign:types` the step over `[V|Vs]` also needs `truth(V)` in its
  premise list; without it LPTP reports `mismatch in induction step`.
- **The induction hypothesis does not carry the whole property.**
  With the induction formula `list(Vs) => (inner all) => assign(Vs)`,
  the IH available in a step is only `(inner all) => assign(Vs)` (the
  part after the predicate call), not the `list(Vs)` antecedent. Writing
  `list(Vs) => ...` as a premise gives a `mismatch in induction step`
  warning.
- **Inner `all` is proved by `assume` + forall intro.** To obtain
  `all W: member(W,Vs) => truth(W)` from the outer hypothesis on
  `[V|Vs]`, first `assume(member(?w,?vs))`, derive `truth(?w)` (via
  `member(?w,[?v|?vs])`), and then state the `all` formula: the forall
  intro rule matches the assumed implication.
