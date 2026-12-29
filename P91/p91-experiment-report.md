# Formal Verification of P91 with LPTP: Experiment Report

## 1. Problem Statement

P91 (99 Prolog Problems): *Knight's tour*.
A knight's tour on an N x N chessboard is a sequence of N*N squares that
visits every square exactly once using legal knight jumps.

Squares are represented by pairs `X/Y` of Peano coordinates between 1 and
N, and a tour is a proper list of such squares:

- `jump(N, X/Y, U/V)` -- a legal knight jump on the N x N board;
- `knights_tour(N, Tour)` -- `Tour` is a complete knight's tour.

The program also defines the coordinate-step relations, board generation
predicates, and specification predicates (`distinct/1`, `adjacent/3`,
`jump_chain/2`) used in the verification.

## 2. Prolog Code

```prolog
one_apart(A, s(A)).
one_apart(s(A), A).

two_apart(A, s(s(A))).
two_apart(s(s(A)), A).

on_board(N, X/Y) :-
    nat(N),
    s(0) @=< X, X @=< N,
    s(0) @=< Y, Y @=< N.

knight_step(X, Y, U, V) :-
    one_apart(X, U), two_apart(Y, V).
knight_step(X, Y, U, V) :-
    two_apart(X, U), one_apart(Y, V).

jump(N, X/Y, U/V) :-
    on_board(N, X/Y),
    on_board(N, U/V),
    knight_step(X, Y, U, V).

range(0, []).
range(s(K), [s(K)|L]) :- range(K, L).

row(X, [], []).
row(X, [Y|Ys], [X/Y|R]) :- row(X, Ys, R).

pairs([], Ys, []).
pairs([X|Xs], Ys, B) :-
    row(X, Ys, R),
    pairs(Xs, Ys, S),
    append(R, S, B).

board(N, B) :- range(N, Ns), pairs(Ns, Ns, B).

tour_from(N, [], Prev, []).
tour_from(N, Rem, Prev, [S|T]) :-
    delete(S, Rem, Rem1),
    jump(N, Prev, S),
    tour_from(N, Rem1, S, T).

knights_tour(N, [S|T]) :-
    board(N, B),
    delete(S, B, B1),
    tour_from(N, B1, S, T).
```

- `one_apart/2` and `two_apart/2` describe coordinate differences of one
  and two on Peano naturals.
- `on_board/2` uses the LPTP natural order `@=<`; on ground Peano
  naturals it agrees with SWI's standard order.
- `board/2` enumerates all N*N squares by ranges, rows and list append.
- `knights_tour/2` and `tour_from/4` perform a direct backtracking search
  by deleting squares from the remaining list and checking `jump/3`.
- Library predicates are repeated at the end of the program for standalone
  SWI testing and omitted from `.gr`.

## 3. Properties Proved

| Name | Statement | Technique |
|------|-----------|-----------|
| `leq_weakening` | `X @=< Y => X @=< s(Y)` | induction on Peano naturals |
| `leq_successor_failure` | `nat(K) => fails s(K) @=< K` | induction/contrapositive completion |
| `one_apart:termination` | `terminates one_apart(A,B)` | completion of the two facts |
| `two_apart:termination` | `terminates two_apart(A,B)` | completion of the two facts |
| `one_apart:width` | `one_apart(A,B) => B=s(A) \/ A=s(B)` | completion |
| `two_apart:width` | `two_apart(A,B) => B=s(s(A)) \/ A=s(s(B))` | completion |
| `on_board:types` | `on_board(N,X/Y) => nat(N) & nat(X) & nat(Y)` | completion and `leq:types` |
| `on_board:termination` | `nat(N) & nat(X) & nat(Y) => terminates on_board(N,X/Y)` | completion with order termination lemmas |
| `knight_step:termination` | `terminates knight_step(X,Y,U,V)` | both clauses, both step relations |
| `knight_step:step` | `knight_step(X,Y,U,V)` equals the disjunction of the two coordinate orientations | completion |
| `jump:types` | `jump(N,X/Y,U/V)` yields natural coordinates | completion and `on_board:types` |
| `jump:ground` | `jump(N,X/Y,U/V)` has ground coordinates | `jump:types` and `nat:ground` |
| `jump:termination` | natural coordinates imply `jump/3` terminates | completion and `on_board:termination` |
| `jump:step` | `jump(N,X/Y,U/V)` implies the two-orientation `knight_step` disjunction | completion and `knight_step:step` |
| `jump:width` | `jump/3` has one of the eight signed coordinate-difference shapes | case analysis over `jump:step`, `one_apart:width`, `two_apart:width` |
| `jump:on_board` | `jump(N,X/Y,U/V) => on_board(N,U/V)` | completion |

The central verified properties are the type/groundness/termination
characterization of `jump/3` and its exact coordinate-width enumeration.
All sixteen lemmas are verified; none is left to `by gap`.

## 4. Statistics

| File | Lines |
|------|-------|
| `p91.pl` | 109 |
| `p91.gr` | 114 |
| `p91.pr` | 274 |
| `p91_test.pl` | 143 |

- Lemmas: 16.
- Tests: 51, all passing (`OK=51`, no errors).
- Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 1.2.

Verification:

```
cd /home/TRyan/Documents/HEI/ALT/LPTP
printf "io__exec_file('tmp/p91.pr').\nhalt.\n" | swipl --traditional bin/lptp.qlf
-> ! LPTP-Message: p91 o.k.   (no LPTP-Error, no LPTP-Warning, no gap)
```

## 5. Difficulties and Lessons Learned

- **Slash syntax in LPTP formulas.**  Writing `?x/?y` was parsed as an
  operator syntax error in `.pr`; spacing the square constructor as
  `?x / ?y` fixed all occurrences.
- **The signed width characterization needs eight cases.**  A knight jump
  can increase or decrease each coordinate independently, so the four
  positive-looking disjuncts were insufficient; the verified statement
  includes all eight combinations of the two `one_apart` and two
  `two_apart` directions.
- **Nested `cases` proofs must match their branch conditions exactly.**
  The initial nested cases attempted to derive a disjunction that did not
  contain the branch's conjunction.  After adding all eight signed cases,
  each leaf condition is literally one of the disjuncts and the empty
  branch proofs check directly.
- **Case analysis over composite steps is compositional.**  The proof of
  `jump:width` first splits `jump:step`, then splits each coordinate width
  disjunction; each leaf needs no arithmetic beyond the equalities
  introduced by the branches.
- **Library predicates are repeated only for SWI tests.**  `p91.gr` omits
  `nat`, `list`, `member`, `append`, `delete`, etc., so the LPTP proof
  imports `$(lib)/nat/nat` and `$(lib)/list/list` and avoids duplicate
  predicate definitions.
