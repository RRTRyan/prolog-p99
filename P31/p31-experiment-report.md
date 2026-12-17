# Formal Verification of P31 with LPTP: Experiment Report

## 1. Problem Statement

P31: Determine whether a given integer number is prime. `is_prime(7)` gives `Yes`. Numbers are Peano naturals.

## 2. Prolog Code

```prolog
is_prime(P) :- s(s(0)) @=< P, no_factor(P, s(s(0))).
no_factor(N, N).
no_factor(N, D) :- D @< N, nmod(N, D, s(_K)), no_factor(N, s(D)).
```

## 3. Properties Proved

Thirteen results (11 lemmas, 2 theorems).

| Name | Statement | Technique |
|------|-----------|-----------|
| `plus:leq:left`, `less:succ:leq`, `plus:move` | `plus(x,y,z) ⇒ x @=< z`; `x @< y ⇒ s(x) @=< y`; `plus(d,s(k),n) ⇒ plus(s(d),k,n)` | success induction; `@+` function axioms |
| `(div):self` | `nat(d) ⇒ div(d,d)` | `times:one`, `introduction(div,2)` |
| `nmod:div` | `nmod(n,d,0) ⇒ div(d,n)` | `nmod:spec` (P19), `times:commutative` |
| `nmod:div:zero` | `nmod(n,d,k) & div(d,n) ⇒ k = 0` | success induction on `nmod`; base case: `d·s(z) ≥ d > n` contradiction; step: `(div):minus` (library) |
| `no_factor:nat` | `nat(d) ⇒ nat(n)` | curried success induction |
| `no_factor:sound` | `no_factor(n,d) & d @=< e & e @< n ⇒ ~div(e,n)` | success induction, `leq:less` case split |
| `no_factor:complete` | `plus(d,k,n) & 1 @=< d & (∀e ∈ [d,n): ~div(e,n)) ⇒ no_factor(n,d)` | nat induction on the distance `k`; `nmod:existence`, case on remainder |
| `no_factor:termination` | `plus(d,k,n) & nat(n) & 1 @=< d ⇒ terminates` | nat induction on `k`, the `d = n` case closes by `less:failure` |
| **`is_prime:sound`** (thm) | `is_prime(P) ⇒ nat(P) & 2 @=< P & ∀d ∈ [2,P): ~div(d,P)` | from the above |
| **`is_prime:complete`** (thm) | the converse | `leq:plus` gives the distance |
| `is_prime:termination` | `nat(P) ⇒ terminates` | nested conditional termination |

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p31.pl` | 7 (3 clauses) |
| Lines in `p31.gr` | 14 |
| Lines in `p31.pr` | 407 |
| Lines in `p31_test.pl` | 56 (9 checks, all OK; agreement with a reference test on 0..40) |
| Lemmas/theorems | 13 (11 lemmas, 2 theorems) |
| Proof-to-code ratio | ≈ 135:1 |
| LPTP runs | 2 |

## 5. Difficulties and Lessons Learned

- **Reusing the library's `div`.** `$(lib)/nat/gcd.pr` defines `div/2` with `definition_pred` and proves
  `(div):plus` / `(div):minus`, but no `.thm` file is shipped. Generating `tmp/gcd.thm` from a copy with
  `thm_file` made the definition and lemmas importable. Use `introduction(div,2)` and `elimination(div,2)` to
  move between `div` and its defining formula.
- **Positive recursion instead of `\+`.** `no_factor` asks for a non-zero remainder `nmod(N,D,s(_))` instead of
  `\+ divides(D,N)`. That avoids negation-as-failure, so no `fails` reasoning and no groundness conditions
  are needed.
- **Completion orientation.** A guessed completion disjunction (`?n = ?d \/ …`) was rejected, because LPTP
  orients the equation differently. Proving `no_factor:nat` by induction instead of completion sidesteps the
  question.
- **Trivial premises.** Applying P19's `plus:less` (`plus(x,y,z) & y = s(z0) ⇒ x @< z`) needs the trivial
  equation `s(?k) = s(?k)` stated as its own line.
