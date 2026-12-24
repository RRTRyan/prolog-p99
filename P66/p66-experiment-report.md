# Formal Verification of P66 with LPTP: Experiment Report

## 1. Problem Statement

P66: Layout a binary tree (3). Same node convention as P64, with a compact
layout: one empty column between neighbouring nodes, row = depth. Nodes are
numbered in inorder and placed on odd columns `X = 2*rank - 1`.

## 2. Prolog Code

```prolog
layout_binary_tree(T, PT) :- layout(T, s(0), s(0), PT, _End).

layout(nil, C, _Y, nil, C).
layout(t(W, L, R), C0, Y, t(W, X, Y, PL, PR), C2) :-
    layout(L, C0, s(Y), PL, C1),
    plus(C1, C1, CC),
    pred(CC, X),
    layout(R, s(C1), s(Y), PR, C2).
```

`C` is the inorder rank of the next node, `X = 2*C - 1`. Arithmetic is Peano
(`plus/3`, `pred/2`).

Specification predicates added to `p66.pl` / `p66.gr`:

```prolog
tree_size(nil, 0).
tree_size(t(W, L, R), s(N)) :- tree_size(L, NL), tree_size(R, NR), plus(NL, NR, N).

inorder_x(nil, []).
inorder_x(t(W, X, Y, L, R), Xs) :-
    inorder_x(L, XL), append(XL, [X|XR], Xs), inorder_x(R, XR).

columns(C, 0, []).
columns(C, s(N), [X|Xs]) :- plus(C, C, CC), pred(CC, X), columns(s(C), N, Xs).
```

`tree_size` counts the nodes, `inorder_x` collects the emitted columns in
inorder, and `columns(C, N, Xs)` is the arithmetic sequence
`[2*C-1, 2*(C+1)-1, ..., 2*(C+N-1)-1]` indexed by inorder rank.
`append/3` is the LPTP list library predicate: it stays in `p66.pl` for
standalone tests and is omitted from `p66.gr` (declared through
`needs_gr`/`needs_thm` of `$(lib)/list/list`).

## 3. Properties Proved

`p66.pr`; LPTP reports `p66 o.k.` with no errors or warnings (verified from
scratch, with no pre-existing `p66.thm`).

| Name | Statement | Technique |
|------|-----------|-----------|
| `layout:types` | `layout(T,C,Y,PT,C2) => ptree(PT)` | structural induction, completion |
| `pred:types` | `pred(X,Y) & nat(X) => nat(Y)` | completion |
| `pred:termination` | `terminates pred(X,Y)` | completion (fact clause) |
| `layout:nat:counter` | `layout(T,C0,Y,PT,C2) => nat(C0) => nat(C2)` | success induction |
| `tree_size:types` | `tree_size(T,N) => nat(N)` | success induction |
| `tree_size:existence` | `btree(T) => ex N: tree_size(T,N)` | structural induction on `btree` |
| `tree_size:uniqueness` | `tree_size(T,N1) & tree_size(T,N2) => N1 = N2` | success induction, `plus:uniqueness` |
| `layout:rank` | `layout(T,C0,Y,PT,C2) & tree_size(T,N) & nat(C0) => C2 = C0 @+ N` | success induction, `plus:successor`, `plus:associative`, `plus:uniqueness` |

`layout:rank` is the exact rank invariant for the counter: the counter
returned by a subtree is the successor of the last inorder rank of the
subtree, i.e. `C2 = C0 + |T|`. Together with the program clause
(`X` is `pred(C1 + C1)`, where `C1` is the counter after the left subtree)
it gives `X = 2*rank - 1` for the node, and `layout:rank` identifies `C1`
with `C0 + |left|`.

Total: 8 lemmas (1 pre-existing, 7 added).

**Not proved (open):**

- `layout:termination` — termination of `layout/5` on binary trees.
  `pred:termination`, `layout:nat:counter` and the library lemma
  `plus:termination:1` cover the arithmetic calls, but LPTP's completion
  rule for `terminates layout(T,C,Y,PT,C2)` requires terminating
  `plus(C1,C1,CC)` for an `all`-introduced variable `C1`, and LPTP never
  instantiates an `all`-introduced variable with an existing one
  (confirmed with minimal probes: even `all q: succeeds nat(?q)` is not
  derivable from `succeeds nat(?a)`). The derivation of `nat(C1)` from the
  assumed success of the left call needs one more search level than the
  fixed depth limit of 6 allows, even with the body conjunction nested.

  Retried with several workarounds, all unsuccessful:
  - explicit `terminates plus(?c1,?c1,?cc)` and `succeeds nat(s(?c1))`
    steps in the surrounding `assume` blocks (they do enter Gamma, but
    the completion formula's bound `C1` is a different variable);
  - a strengthened two-formula induction adding
    `terminates plus(End,End,C) & nat(s(End))` under
    `layout(T,Cnt,Dep,PT,End)`;
  - case analysis `succeeds layout(L,..) \/ fails layout(L,..)` to get
    `succeeds nat(s(?c1))` into the branch context;
  - helper lemmas packaging the body termination, with the right-call IH
    passed as a universal premise.

  In every variant the final `all`-formula of the completion still needs a
  fact about its own bound variable that pr__match_assumption cannot
  obtain (it matches only against top-level Gamma formulas, never against
  the conclusion of an implication or of an IH).
- `layout:columns` — `inorder_x(PT,Xs) & columns(C0,N,Xs)`, i.e. the exact
  inorder column sequence `2*rank-1`. This needs a shift lemma for
  `columns` under `@+` and a list-algebra proof over `append`; it was left
  open once the counter invariant was proved.

## 4. Statistics

| File | Lines |
|------|-------|
| `p66.pl` | 55 |
| `p66.gr` | 75 |
| `p66.pr` | 260 |
| `p66_test.pl` | 73 |

- Lemmas in `p66.pr`: 8 (all verified).
- Tests: 21 checks, all `OK` (`swipl p66_test.pl`).

## 5. Difficulties and Lessons Learned

- **No arithmetic built-ins.** The odd column is built as
  `pred(C1 + C1)`; since `C1 >= 1`, `pred/2` always has an argument of the
  form `s(_)`.
- **The rank counter is threaded like the position counter of P64.** The
  left subtree returns the next rank, the node uses it, and the right
  subtree starts at its successor.
- **Variable capture in induction instantiation.** The depth variable was
  renamed `y` -> `dep` (and the column `x` -> `col`) in `p66.gr`: a bound
  variable of a library lemma with the same name as a step variable makes
  the matcher try a cyclic substitution `?y := s(?y)`.
- **LPTP's depth of thinking is 6 per derivation step.** A four-goal body
  with data-dependent termination (`layout`, `plus`, `pred`, `layout`)
  does not fit: each sequencing level of the termination rule consumes one
  level. Nesting the body conjunction helped but did not close the proof.
- **A bound variable of an `all` can only be instantiated through the
  theorem being matched, never with an existing variable.** This holds for
  identity and for modus-ponens matching alike, so an IH whose conclusion
  is an implication cannot be used to supply a fact about the completion
  formula's bound counter.
- **`lemma ... by lemma(...)` is available only inside an explicit `by`
  step, not to the automatic search of `by completion`.** That is why
  `layout:termination` cannot borrow `plus:termination:1` inside its
  completion formula.
- **Reusing the nat library for the local `plus/3`.** The local clauses are
  identical to the library ones, so `plus:types:*`, `plus:uniqueness`,
  `plus:associative`, `plus:successor` and `plus:termination:*` apply
  directly.
- **Self-reference inside a proof only works if the lemma is already in
  the `.thm`.** `tree_size:uniqueness` was rewritten to use its induction
  hypotheses instead of referencing itself, so the proof does not depend
  on a stale `.thm` file.
