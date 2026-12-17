# Formal Verification of P15 with LPTP: Experiment Report

## 1. Problem Statement

P15: Duplicate the elements of a list a given number of times.
`dupli([a,b,c],3,X)` gives `X = [a,a,a,b,b,b,c,c,c]`, with `3` written as a Peano natural.
The problem also asks what `dupli(X,3,Y)` returns. It gives infinitely many
answers, one for each list length: `X = [], Y = []`; `X = [A], Y = [A,A,A]`;
`X = [A,B], Y = [A,A,A,B,B,B]`; and so on. The test file checks the first three.

## 2. Prolog Code

```prolog
dupli([], _N, []).
dupli([X|Xs], N, Ys) :- copies(N, X, Zs, Ys), dupli(Xs, N, Zs).

copies(0, _X, Zs, Zs).
copies(s(N), X, Zs, [X|Ys]) :- copies(N, X, Zs, Ys).
```

## 3. Properties Proved

Twenty-two results (19 lemmas, 3 theorems).

| Group | Results | Technique |
|-------|---------|-----------|
| `copies` | `nat`, `list`, `suffix` (`∃W: append(W,Zs,Ys)`), `termination:1` (`nat(N)`), `termination:2` (`list(Ys)`), `ground`, `uniqueness`, `existence`, `lh` (`lh(Ys) = N @+ lh(Zs)`), `member` | success / nat / list induction |
| `dupli3` | `types`, `ground`, `termination:1` (`list(L) & nat(N)`), `uniqueness`, `existence` | success / list induction |
| reverse mode | `dupli3:termination:2:bound`, **`dupli3:termination:2`** (thm): `list(R) ⇒ terminates dupli(L,s(N),R)` | strengthened induction on `lh(R) @=< K` (as in P09) |
| correctness | **`dupli3:lh`** (thm): `nat(N) ⇒ lh(R) = lh(L) @* N`; `dupli3:member` | equality chain with `times:successor`, `times:zero`, `copies:lh` |
| link with P14 | `dupli3:dupli2:1`, `dupli3:dupli2:2`, **`dupli3:dupli2`** (thm): `dupli(L,2,R) ⇔ dupli(L,R)` | success induction on each side + `copies:uniqueness` |

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p15.pl` | 9 |
| Lines in `p15.gr` | 17 |
| Lines in `p15.pr` | 533 |
| Lines in `p15_test.pl` | 92 (13 checks, all OK) |
| Lemmas/theorems | 22 (19 lemmas, 3 theorems) |
| Proof-to-code ratio | ≈ 133:1 (533 / 4 clauses) |
| LPTP runs | 2 (hypothesis order) |

## 5. Difficulties and Lessons Learned

### Order of the induction-step hypotheses

For a clause `H :- B1, B2` where `B2` is the recursive call, the step's
hypothesis list is **[IH for B2, B1, B2]**. All the induction hypotheses
come first, then every body atom in order. The first run put `B1` first
and got six "mismatch in induction step" warnings. Swapping the lines fixed them.

### Choosing the body order for termination

Calling `copies` before the recursive `dupli` means that in mode
`(-,s(N),+)` the first call peels `s(N) ≥ 1` elements off the known list
`R`. That makes termination provable with the P09 length-bound pattern. In
the other order (`dupli(Xs,N,Zs), copies(N,X,Zs,Ys)`), the recursive call
would run with `Zs` unbound and would loop.

### Refuted base case in the bound induction

When `lh(R) @=< 0`, `R = []`, and `copies(s(N),X,Zs,[])` cannot succeed.
To satisfy `terminates (copies & dupli)`, show `terminates copies` and derive
`terminates dupli(…)` from `succeeds copies(s(N),X,Zs,[])` by contradiction.
