# Formal Verification of P33 with LPTP: Experiment Report

## 1. Problem Statement

P33: Determine whether two positive integer numbers are coprime, i.e. whether their greatest common divisor equals
1. `coprime(35,64)` gives `Yes`.

## 2. Prolog Code

```prolog
coprime(X, Y) :- gcd(X, Y, s(0)).
```

## 3. Properties Proved

Six results (5 lemmas, 1 theorem).

| Name | Statement | Technique |
|------|-----------|-----------|
| `(div):one` | `div(1,x)` | `times:one`, `times:commutative`, introduction |
| `(div):one:inverse` | `div(e,1) ⇒ e = 1` | elimination, `times:one:inverse` (P32) |
| **`coprime:characterisation`** (thm) | `coprime(x,y) ⇔ ∀e (e∣x & e∣y ⇒ e = 1)` | `gcd:characterisation` (P32) with `d = 1` |
| `coprime:symmetric` | `coprime(x,y) ⇒ coprime(y,x)` | `gcd:commutative` (P32) |
| `coprime:termination` | `nat x & nat y ⇒ terminates` | library `gcd:termination` |
| `coprime:one` | `coprime(1,x)` | characterisation |

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p33.pl` | 3 (1 clause) |
| Lines in `p33.gr` | 5 |
| Lines in `p33.pr` | 114 |
| Lines in `p33_test.pl` | 30 (7 checks, all OK) |
| Lemmas/theorems | 6 |
| LPTP runs | 1 |

## 5. Difficulties and Lessons Learned

- The proof went through on the first run because P32 already supplied the full characterisation of `gcd`.
  Proving a strong specification theorem once (`gcd:characterisation`) makes the client problems almost free.
- Using an `<=>` theorem in the ⇐ direction again needed the implication written out explicitly (see P32).
