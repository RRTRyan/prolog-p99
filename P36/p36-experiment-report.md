# Formal Verification of P36 with LPTP: Experiment Report

## 1. Problem Statement

P36: Determine the prime factors of a given positive integer, as a list of pairs `[P,M]` (prime, multiplicity).
`prime_factors_mult(315, L)` gives `L = [[3,2],[5,1],[7,1]]`.

## 2. Prolog Code

```prolog
prime_factors_mult(N, L) :- prime_factors(N, F), encode(F, E), swap(E, L).
swap([], []).
swap([[M,X]|E], [[X,M]|L]) :- swap(E, L).
% specification
expand([], []).
expand([[X,M]|L], F) :- replicate(M, X, P), expand(L, F1), append(P, F1, F).
```

## 3. Properties Proved

Nineteen results (14 lemmas, 5 theorems).

| Name | Statement | Technique |
|------|-----------|-----------|
| `append:member:second` | `append(p,l1,l) & x ∈ l1 ⇒ x ∈ l` | success induction |
| `transform:positive`, `encode:positive` | every count in the P10 code is `s(_)` | `my_length([x|xs],n)` completion |
| `transform:swap`, `encode:swap` | the code can always be swapped | success induction |
| `decode:member` | `decode(e,f) & [s(m0),x] ∈ e ⇒ x ∈ f` | replicate/append completion |
| `swap:types/ground/termination/uniqueness/member/expand` | | structural or success induction |
| **`prime_factors_mult:expand`** (thm) | `∃f: prime_factors(n,f) & expand(l,f)` | `encode:decode` (P10) + `swap:expand` |
| **`prime_factors_mult:member`** (thm) | `[x,m] ∈ l ⇒ is_prime(x) & m = s(_)` | `decode:member` + `prime_factors:correctness` (P35) |
| `prime_factors_mult:types/ground` | | from components |
| **`prime_factors_mult:termination/existence/uniqueness`** (thm) | for `nat n` / `n ≥ 1` | composition of P35, P10 and `swap` |

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p36.pl` | 12 (3 program clauses, 2 specification clauses) |
| Lines in `p36.gr` | 24 |
| Lines in `p36.pr` | 406 |
| Lines in `p36_test.pl` | 42 (7 checks, all OK) |
| Lemmas/theorems | 19 |
| LPTP runs | 3, plus 1 probe of 7 shapes |

## 5. Difficulties and Lessons Learned

- **Composition pays off.** Reusing P35 (prime factors) and P10 (run-length encoding) made the main theorems
  short. The new work is only the `swap` layer and two "bridge" lemmas: counts are positive, and members of the
  code appear in the decoded list.
- **Completion splits list equations.** `member([?m,?y],[[?n,?x]|?zs])` completes to
  `?m = ?n & ?y = ?x \/ …`, not `[?m,?y] = [?n,?x] \/ …`. The equation is also oriented with the variable on
  the left: `?n = s(?m0)`, not `s(?m0) = ?n`.
- **Library lemma already present.** `nat_list:list` exists in `list.thm`. Defining it again gives the warning
  "already exists", so the local copy was removed.
