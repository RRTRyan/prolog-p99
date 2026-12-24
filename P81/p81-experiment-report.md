# Formal Verification of P81 with LPTP: Experiment Report

## 1. Problem Statement

P81 (99 Prolog Problems): *path from one node to another*.
`path(G, A, B, P)` holds when `P` is an acyclic path from node `A` to
node `B` in graph `G`; on backtracking the predicate returns every such
path.

The graph uses the graph-term form `graph(Nodes, Edges)` of the P-99
introduction (the default representation), where an undirected edge is
`e(X, Y)`: `e(X, Y)` and `e(Y, X)` mean the same connection.  Example:
`graph([a,b,c,d], [e(a,b),e(b,c),e(c,d)])`.

## 2. Prolog Code

```prolog
node(graph(Ns, _Es), X) :- member(X, Ns).

adjacent(graph(_Ns, Es), X, Y) :- member(e(X, Y), Es).
adjacent(graph(_Ns, Es), X, Y) :- member(e(Y, X), Es).

path(G, A, B, P) :-
    node(G, A), node(G, B),
    walk(G, A, B, P, [], [A]).

walk(_G, B, B, [B|T], T, _Vis).
walk(G, A, B, [A|T], R, Vis) :-
    adjacent(G, A, C),
    node(G, C),
    \+ member(C, Vis),
    walk(G, C, B, T, R, [C|Vis]).

member(X, [X|_]).
member(X, [_|L]) :- member(X, L).     % LPTP library predicate
```

- `P` is built **forward** as a difference list: `[A|T]` with open tail
  `R`; at the target the tail unifies with `[]`, so no `reverse/2` is
  needed at the end.
- `Vis` is the set of visited nodes (`Vis = [A|...]`, and the nodes of `P`
  are exactly the nodes of `Vis`); `\+ member(C, Vis)` makes every path
  acyclic.
- No cut is used.  When the current node equals the target, the base
  clause and the recursive clause overlap; the recursive clause cannot
  come back to the target (it is already visited), so it yields no extra
  answer and all paths are found by backtracking.

## 3. Properties Proved

| Name | Statement | Technique |
|------|-----------|-----------|
| `node:member` | `node(G,X) & G = graph(Ns,Es) => member(X,Ns)` | completion + existential elimination (`exist`) |
| `adjacent:sound` | `adjacent(G,X,Y) & G = graph(Ns,Es) => member(e(X,Y),Es) \/ member(e(Y,X),Es)` | completion + 2-way `cases` |
| `member:singleton` | `member(X,[X])` | completion (`X = X \/ member(X,[])`) |
| `walk:first` | `walk(G,A,B,P,R,V) => ex T: P = [A|T]` | structural (success) induction on `walk/6` |
| `walk:nodes` | if the visited list is made of nodes of `graph(Ns,Es)` then every node of the path is in `Ns` | quantified success induction on `walk/6` (strengthened with the invariant as a schema precondition) |
| `path:completion` | `path(G,A,B,P) => node(G,A) & node(G,B) & walk(G,A,B,P,[],[A])` | completion |
| `path:first` | `path(G,A,B,P) => ex T: P = [A|T]` | completion + `walk:first` |
| `path:nodes` | `path(G,A,B,P) & G = graph(Ns,Es) & member(X,P) => member(X,Ns)` | completion + `node:member` + invariant instance + `walk:nodes` |

Eight lemmas (all verified, none left to `by gap`).  `walk:nodes` is the
core result: path soundness -- every node of a path is a node of the
graph -- follows from it at the `path/4` level as `path:nodes`.

## 4. Statistics

| File | Lines |
|------|-------|
| `p81.pl` | 31 |
| `p81.gr` | 32 |
| `p81.pr` | 229 |
| `p81_test.pl` | 81 |

Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 3.6.

Verification:

```
cd /home/TRyan/Documents/HEI/ALT/LPTP
printf "io__exec_file('tmp/p81.pr').\nhalt.\n" | swipl --traditional bin/lptp.qlf
-> ! LPTP-Message: p81 o.k.   (no LPTP-Error, no LPTP-Warning, no gap)
```

## 5. Difficulties and Lessons Learned

- **Discover the completion's exact shape first.**  The completion of
  `node(G,X)` is `ex [ns0,es0]: G = graph(ns0,es0) & member(X,ns0)`, not a
  plain conjunction with the call's own `Ns`.  Candidate formulas in a
  scratch file identified it in one run.
- **Equality is not substituted into predicate arguments.**  From
  `G = graph(Ns,Es)` and `G = graph(Ns0,Es0)` one must state
  `graph(Ns,Es) = graph(Ns0,Es0)`, then `Ns = Ns0`, then the atom with the
  new argument (`member(X,Ns)`); LPTP's CET supplies constructor
  injectivity but no automatic rewriting.
- **The invariant must be a precondition, not a conclusion.**  The base
  clause `walk(_,B,B,[B|T],T,_Vis)` accepts an arbitrary visited list, so
  "members of `Vis` are graph nodes" cannot be proved as a postcondition;
  it is stated as a schema precondition, and the recursive step proves it
  for `[C|Vis]` (from `node(G,C)` and the IH).
- **Quantified induction works**: the schema
  `walk(G,A,B,P,R,V) => (all ns,es,x: ... => member(X,Ns))` was accepted
  with the inner universals, following the P27 pattern.  Step variables
  must follow the `.gr` variable list order, and step hypotheses are
  `[IH, body goals in clause order]`.
- **Explicit witness before `ex`.**  `ex t0: [B|T] = [B|T0]` is only
  accepted after stating the witness instance `[B|T] = [B|T]`.
- **Induction formula shape matters.**  `walk(...) & R = [] => last(P,B)`
  is rejected with `cannot be used for induction`; the inducer must stay
  at the top of the formula (`walk(...) => (R = [] => last(P,B))`).  Even
  then, a `last/2` output lemma fought the step conclusion (LPTP keeps the
  schema's induction variable in the step conclusion), so it was dropped
  in favour of the `walk:first`/`path:first` pair.
- **The overlapping base/recursive clauses of `walk/6` are harmless for
  soundness proofs**: the base clause is handled by the completion
  disjunction of `member/2` (`X = B \/ member(X,[])`), and the impossible
  branch closes with `def succeeds member(?x,[]) by completion` followed
  by `ff`.
- No cut and no non-ISO built-in is used in the program; negation
  (`\+ member`) is the only extra control construct.
