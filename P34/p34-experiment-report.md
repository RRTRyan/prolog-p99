# Formal Verification of P34 with LPTP: Experiment Report

## 1. Problem Statement

P34: Calculate Euler's totient function phi(m), the number of positive integers r (1 <= r <= m) that are coprime to
m. `totient_phi(10,Phi)` gives `Phi = 4`.

## 2. Prolog Code

```prolog
totient_phi(M, Phi) :- count_coprime(M, M, Phi).
count_coprime(0, _M, 0).
count_coprime(s(K), M, C) :-
    count_coprime(K, M, C0),
    ( coprime(s(K), M) -> C = s(C0) ; C = C0 ).
```

## 3. Properties Proved

Sixteen results (15 lemmas, 1 theorem).

| Name | Statement | Technique |
|------|-----------|-----------|
| `count_coprime:types`, `:leq` | `nat(k) & nat(c)`; `c @=< k` | success induction; the step hypotheses include the if-then-else disjunction |
| `count_coprime:termination` | `nat k & nat m ⇒ terminates` | induction on `k`; the negated guard needs `gr` |
| `count_coprime:existence` | `∃c` | induction; case on `succeeds ∨ fails coprime`, then `by sld` |
| `count_coprime:uniqueness` | | curried success induction; mixed branches give `ff` (`succeeds` vs `fails` coprime) |
| `totient_phi:types/ground/leq/termination/existence/uniqueness` | | from the `count_coprime` lemmas |
| `(div):leq` | `e∣r & r ≠ 0 ⇒ e @=< r` | `r = e·s(z0) = e + e·z0` |
| `coprime:prime` | `is_prime(p) & 1 @=< r @< p ⇒ coprime(r,p)` | `coprime:characterisation` (P33), `is_prime:sound` (P31), case `e = 0 / 1 / ≥2` |
| `coprime:self` | `p ≥ 2 ⇒ fails coprime(p,p)` | termination gives `succeeds ∨ fails`; `succeeds` forces `p = 1` |
| `count_coprime:prime` | `is_prime(p) & k < p ⇒ count_coprime(k,p,k)` | induction on `k` |
| **`totient_phi:prime`** (thm) | `is_prime(s(p0)) ⇒ totient_phi(s(p0),p0)` | the last step uses `fails coprime(p,p)` and `by sld` |

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p34.pl` | 12 (3 clauses) |
| Lines in `p34.gr` | 16 |
| Lines in `p34.pr` | 402 |
| Lines in `p34_test.pl` | 40 (7 checks, all OK; comparison with the integer definition on 0..30) |
| Lemmas/theorems | 16 |
| LPTP runs | 4, plus 1 probe |

## 5. Difficulties and Lessons Learned

- **If-then-else in an induction step.** In the success-induction step, LPTP lists the clause body, including the
  disjunction `(succeeds A & c = s(c0)) \/ (fails A & c = c0)` that encodes the if-then-else, among the
  hypotheses. Use that disjunction directly; a `def … by completion` on the head is rejected there. A probe
  confirmed the completion shape: `~ A` becomes `fails A`.
- **Termination of the if-then-else.** `terminates (B1 \/ B2)` is not accepted as a stated step. Give
  `terminates B1 & terminates B2` instead. `terminates (~ A & …)` additionally needs `gr` of the arguments of
  `A` (from `nat:ground`).
- **Success of an if-then-else clause** is shown `by sld` once the guard is known to succeed or fail (see P32).
- **Test pitfall:** `phi(M, M - 1)` compares against the unevaluated term `M - 1`. Use `=:=` instead.
