# Formal Verification of P92 with LPTP: Experiment Report

## 1. Problem Statement

P92 (99 Prolog Problems): *Von Koch's conjecture*.
Given a tree with N nodes, find a permutation of the node numbers 1..N such
that the absolute differences of the assigned numbers on the tree edges are
distinct and lie in 1..N-1 (hence, for a tree with N-1 edges, are exactly
1..N-1).

Because the conjecture is not proved in general, the program performs a
finite generate-and-test search.  It does not assert universal existence or
uniqueness; the LPTP development proves type, groundness, search
decomposition, and termination properties under explicit input conditions.

The tree is represented as `tree(N, Edges)`, where `N` is a Peano natural
and `Edges` is a list of undirected edges `e(U, V)` over the 1-based node
numbers.  A numbering is represented by a list `Perm`: the k-th element of
`Perm` is the number assigned to node k.  The main relation is
`von_koch(Tree, Perm)`.

## 2. Prolog Code

The program `p92.pl` defines:

- `upto/2` -- generates `[N, ..., 1]` as a Peano-natural list;
- `positive/1` -- positive Peano naturals `s(K)`;
- `abs_diff/3` -- positive difference of two Peano naturals, in either
  direction;
- `element_at/3` -- 1-based list access with a Peano index;
- `edge_list/1` -- recognition of lists of `e(U,V)` edge terms;
- `edge_diffs/3` -- computes the edge-label differences from a numbering;
- `distinct/1` -- pairwise distinctness using `\+ member/2`;
- `all_less/2` -- every list element is strictly less than a bound;
- `von_koch/2` -- enumerates a numbering permutation of `1..N` whose edge
  differences are distinct and less than `N`.

```prolog
upto(0, []).
upto(s(K), [s(K)|L]) :- upto(K, L).

positive(s(K)).

abs_diff(A, B, D) :- plus(A, D, B), positive(D).
abs_diff(A, B, D) :- plus(B, D, A), positive(D).

element_at(X, [X|T], s(0)).
element_at(X, [Y|L], s(K)) :- element_at(X, L, K).

edge_list([]).
edge_list([e(U,V)|Es]) :- edge_list(Es).

edge_diffs([], Perm, []).
edge_diffs([e(U,V)|Es], Perm, [D|Ds]) :-
    element_at(NU, Perm, U),
    element_at(NV, Perm, V),
    abs_diff(NU, NV, D),
    edge_diffs(Es, Perm, Ds).

distinct([]).
distinct([X|Xs]) :- \+ member(X, Xs), distinct(Xs).

all_less(N, []).
all_less(N, [D|Ds]) :- D @< N, all_less(N, Ds).

von_koch(tree(N, Edges), Perm) :-
    nat(N),
    list(Edges),
    edge_list(Edges),
    upto(N, Nodes),
    permutation(Nodes, Perm),
    edge_diffs(Edges, Perm, Ds),
    distinct(Ds),
    all_less(N, Ds).
```

Library predicates from `lib/nat/nat`, `lib/list/list`, and
`lib/list/permutation` are repeated at the end of `p92.pl` for standalone
SWI testing only.  They are omitted from `p92.gr`, and the proof imports
them with `needs_gr` / `needs_thm`.

The structural assumption that `Edges` really describes a tree with `N`
nodes and `N-1` edges (no cycles, connected) is not checked separately by
`von_koch/2`; `p92.pl` checks that `N` is natural, `Edges` is a proper list
of well-formed edge terms, and that all node indices used by edges are
addressable in the permutation.  This assumption is stated in the report
and local documentation.

## 3. Properties Proved

| Name | Statement | Technique |
|------|-----------|-----------|
| `upto:nat_list` | `nat(N) & upto(N,Ns) => nat_list(Ns)` | structural induction |
| `upto:list` | `nat(N) & upto(N,Ns) => list(Ns)` | `upto:nat_list`, `nat_list:list` |
| `upto:ground` | `nat(N) & upto(N,Ns) => gr(Ns)` | structural induction |
| `upto:termination` | `nat(N) => terminates upto(N,Ns)` | structural induction |
| `positive:termination` | `terminates positive(D)` | completion |
| `abs_diff:types` | natural arguments and `abs_diff` yield natural difference | completion, `plus:types:3` |
| `abs_diff:ground` | natural arguments and `abs_diff` yield ground difference | `abs_diff:types`, `nat:ground` |
| `abs_diff:termination` | natural arguments imply `abs_diff` terminates | completion, `plus:termination:1`, `positive:termination` |
| `abs_diff:positive` | `abs_diff(A,B,D) => positive(D)` | completion over both clauses |
| `element_at:termination:1` | proper list first argument => termination for all index | structural induction |
| `element_at:types` | `element_at` success returns a Peano natural index | structural induction |
| `element_at:ground` | ground list and successful access => ground element | structural induction |
| `element_at:member` | accessed element is a member of the list | structural induction |
| `element_at:uniqueness` | an index determines at most one element | structural induction and cases |
| `nat_list:member` | every member of a natural-number list is natural | nested-curried structural induction |
| `element_at:nat` | natural-number list and successful access => natural element | `element_at:member`, `nat_list:member` |
| `edge_diffs:nat_list` | natural-number permutation and successful labels => natural-number label list | structural induction |
| `edge_list:list` | `edge_list(Es) => list(Es)` | structural induction |
| `edge_list:termination` | `edge_list(Es) => terminates edge_list(Es)` | structural induction |
| `edge_diffs:termination` | well-formed edges and natural-number permutation => termination | structural induction, completion of nested bindings |
| `distinct:termination` | proper and ground list => termination of `\+ member` | structural induction with groundness precondition |
| `all_less:termination` | proper list and natural bound => termination | structural induction, `less:termination:2` |
| `von_koch:types` | successful `von_koch` returns a natural-number list | completion, `upto:nat_list`, `permutation:nat_list` |
| `von_koch:ground` | successful `von_koch` returns a ground numbering | completion, `upto:ground`, `permutation:ground` |
| `von_koch:search` | successful `von_koch` satisfies the explicit range/permutation/edge-difference/distinct/bound body | completion witness extraction |
| `von_koch:termination` | natural `N`, proper edge list, and `edge_list(Edges)` => termination | compositional completion with all subpredicate termination lemmas |

All 26 lemmas are verified without gaps.  In particular, no existence or
uniqueness theorem for `von_koch/2` is claimed, since Von Koch's conjecture
is open in general.

## 4. Statistics

| File | Lines |
|------|-------|
| `p92.pl` | 116 |
| `p92.gr` | 74 |
| `p92.pr` | 540 |
| `p92_test.pl` | 181 |

- Lemmas: 26.
- Tests: 60, all passing (`OK=60`, no errors).
- Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 2.8.

Verification:

```
cd /home/TRyan/Documents/HEI/ALT/LPTP
printf "io__exec_file('tmp/p92.pr').\nhalt.\n" | swipl --traditional bin/lptp.qlf
-> ! LPTP-Message: p92 o.k.   (no LPTP-Error, no LPTP-Warning, no gap)
```

## 5. Difficulties and Lessons Learned

- **Representing the open conjecture faithfully.**  The program is a
  finite permutation search, so the verified specification is a
  decomposition/type/termination theorem rather than a claim that every
  tree has a numbering.
- **Element access and difference orientation.**  `element_at/3` is
  1-based with Peano indices, and `abs_diff/3` uses `plus/3` plus
  `positive/1` in both orientations.  This avoids subtraction and makes
  termination and positivity proofs direct.
- **Nested curried induction for list membership.**  Proving that every
  member of a `nat_list` is natural needed the nested schema
  `all l: nat_list(l) => (all w: member(w,l) => nat(w))`.  In each
  induction step the conclusion must be the remainder after the induction
  antecedent instantiated at the clause head, not the full implication.
- **Bracketed `step` proof lists.**  LPTP requires the proof argument of a
  `step(...)` to be a list of derivation steps; unbracketed single proof
  steps caused induction-step syntax warnings.
- **Groundness for negation termination.**  `distinct/1` uses
  `\+ member/2`; its termination proof needs `gr(L)` in addition to
  `list(L)`, using the same ground-list precondition pattern as P12.
- **Decomposing `edge_diffs/3` termination.**  Completion of the recursive
  clause exposes bindings for the edge endpoint indices and the output list
  spine.  The termination proof explicitly assumes the output list shape
  and derives termination of the nested conjunction before applying
  completion.
- **Permutation imports.**  `p92.gr` omits the repeated library predicates,
  so the proof declares both `needs_gr` and `needs_thm` for
  `$(lib)/list/permutation` in addition to the nat and list libraries.
