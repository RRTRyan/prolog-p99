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

Total: 1 lemma. Further obligations (not proved): `assign:complete`
(every truth assignment of a list is enumerated) and existence of a row
for every well-formed expression.

## 4. Statistics

| File | Lines |
|------|-------|
| `p48.pl` | 16 |
| `p48.gr` | 12 |
| `p48.pr` | 30 |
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
