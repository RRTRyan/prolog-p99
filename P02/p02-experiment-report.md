# Formal Verification of P02 with LPTP: Experiment Report

## 1. Problem Statement

P02: Find the last but one (second-to-last) element of a list. The predicate
`last_but_one(X, L)` is true when `X` is the penultimate element of `L`. It
fails for the empty list and for singleton lists.

## 2. Prolog Code

```prolog
last_but_one(X, [X, Y]).
last_but_one(X, [Y | T]) :- last_but_one(X, T).
```

The first clause matches a two-element list and returns its first element.
The second discards the head of a list of length at least two and recurses on
the tail. All head-only variables are named (`Y`) so the ground
representation has no existential variables.

## 3. Obligation-first process

All nine declarations below were first written with gap proofs
(`[<formula> by gap]`), validated with LPTP (exactly nine gap warnings, no
errors), and frozen with `tools/obligation_freeze.py snapshot P02`. The
formulas were not modified during proof construction; no amendments were
needed. The final file passes `lptp_check.sh P02 --strict` (no errors and no
gap warnings) and `obligation_freeze.py check P02 --no-gaps`.

## 4. Properties Proved

Nine lemmas/theorems were formally verified.

### 4.1 Termination (`last_but_one:termination`)

```
all [x,l]: succeeds list(?l) => terminates last_but_one(?x,?l)
```

List induction, curried over `x`. The empty-list case is a finite failure
closed by completion; the cons step unfolds the recursive clause and applies
the IH to the tail.

### 4.2 Types (`last_but_one:types`)

```
all [x,l]: succeeds last_but_one(?x,?l) => succeeds list(?l)
```

Success induction. The base clause builds `list([X,Y])` from `list([])` via
two cons steps; the recursive step builds `list([Y|T])` from the IH's
`list(T)`.

### 4.3 Groundness (`last_but_one:ground`)

```
all [x,l]: succeeds last_but_one(?x,?l) & gr(?l) => gr(?x)
```

Success induction with the curried implication `gr(?l) => gr(?x)`. LPTP's
`gr_intro_variable` extracts `gr(?x)` from `gr([?x,?y])` in the base and
`gr(?t)` from `gr([?y|?t])` in the step.

### 4.4 Membership (`last_but_one:member`)

```
all [x,l]: succeeds last_but_one(?x,?l) => succeeds member(?x,?l)
```

Success induction. Base: `member(X,[X,Y])` by the first member clause. Step:
IH gives `member(X,T)`, then the second member clause gives
`member(X,[Y|T])`.

### 4.5 Uniqueness (`last_but_one:uniqueness`)

```
all [x,l]: succeeds last_but_one(?x,?l) =>
  (all y: succeeds last_but_one(?y,?l) => ?x = ?y)
```

Success induction, curried. Each step completes a second call and splits by
cases:

- **Base step** (`L = [X,Y]`): completion gives `?w = ?x` or
  `succeeds last_but_one(?w,[?y])`. The second branch is impossible:
  completing the singleton call yields `succeeds last_but_one(?w,[])`, and
  completing the empty call yields `ff`.
- **Recursive step** (`L = [Y|T]`): completion gives the base-clause branch
  `ex e: ?w = ?y & ?t = [?e]` or the recursive branch
  `succeeds last_but_one(?w,?t)`. The existential branch is eliminated with
  `exist/4`; the step hypothesis `succeeds last_but_one(?x,?t)` becomes a
  singleton call under `?t = [?e]`, which is contradicted by two completion
  unfoldings to `ff`. The recursive branch is closed by the IH.

### 4.6 Existence (`last_but_one:existence`)

```
all [z,y,l]: succeeds list(?l) =>
  (ex x: succeeds last_but_one(?x,[?z,?y|?l]))
```

List induction on `l`, curried over the two prepended elements `z,y`. Base
(`l = []`): witness `z` via the base clause on `[z,y]`. Step
(`l = [h|l']`): instantiate the IH with `z := y`, `y := h` to obtain a
witness for `[y,h|l']`, then apply the recursive clause to prepend `z`.

### 4.7 Append characterization, forward (`last_but_one:append`)

```
all [x,l]: succeeds last_but_one(?x,?l) =>
  (ex [p,y]: succeeds append(?p,[?x,?y],?l))
```

Success induction. Base (`[X,Y]`): witnesses `p = []`, `y = Y`;
`append([],[X,Y],[X,Y])` is a fact. Step: the IH gives `P` and `Y` with
`append(P,[X,Y],T)`; the append recursive clause gives
`append([H|P],[X,Y],[H|T])`. The two-variable existential is eliminated with
`exist([p,y], ...)`.

### 4.8 Append characterization, converse auxiliary

```
all [x,p,y,l]: succeeds list(?p) & succeeds append(?p,[?x,?y],?l) =>
  succeeds last_but_one(?x,?l)
```

Induction on `list(P)`. Base: completion of `append([],[X,Y],L)` gives
`L = [X,Y]`, then the base clause applies. Step: completion gives
`L = [Z|L3]` and `append(P1,[X,Y],L3)`; the IH gives
`last_but_one(X,L3)`, and the recursive clause gives
`last_but_one(X,[Z|L3])`.

### 4.9 Append characterization, converse main

```
all [x,p,y,l]: succeeds append(?p,[?x,?y],?l) =>
  succeeds last_but_one(?x,?l)
```

The list precondition is derived from `append:types:1`; the auxiliary lemma
then applies. Together with 4.7 this is the equivalence
`last_but_one(X,L) <=> append(P,[X,Y],L)` for some `P,Y`.

## 5. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p02.pl` | 3 |
| Lines in `p02.gr` | 8 |
| Lines in `p02.pr` | 272 |
| Lines in `p02_test.pl` | 105 |
| Lemmas/theorems | 9 |
| Runtime test cases | 28 (all OK) |
| Proof-to-code ratio | 90.7 : 1 (`.pr` vs `.pl`) |
| Freeze amendments | 0 |
| Final LPTP gaps / errors | 0 / 0 |

## 6. Difficulties and lessons learned

- **Shifted contradiction in uniqueness.** P01's impossible branch was a
  call on `[]`; here the base clause matches a two-element list, so the
  impossible branch is a call on a singleton. One extra completion unfolding
  is needed: singleton completion reduces to the empty call, whose completion
  is `ff`.
- **Existential base branch in the recursive uniqueness step.** The base
  clause's second element becomes an existential `e` in the completion of a
  call on `[Y|T]` (`?t = [?e]`). The branch must be written
  `ex e: ...` and eliminated with `exist(e, ...)`; inside the block the
  concrete term `[?e]` is used explicitly rather than relying on substitution
  of `?t`.
- **Two-variable existentials work with `exist([p,y], ...)`.** The limitation
  on nested `ex` in the witness body does not apply when the body is a plain
  conjunction/atom; a variable list eliminates several existentials at once.
- **Obligation-first worked cleanly.** Writing all nine formulas before any
  proof exposed the exact statement shapes (notably the two-element existence
  form and the two-variable append existential) while they were still cheap
  to change. The frozen formulas then survived the whole proof phase
  unchanged.
