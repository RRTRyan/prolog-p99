% P92: Von Koch's conjecture.
%
% A tree with N nodes is represented as tree(N, Edges), where N is a Peano
% natural and Edges is a list of undirected edges e(U, V) over the node
% numbers 1..N (Peano naturals s(0), s(s(0)), ...).
%
% von_koch(Tree, Perm): Perm is a numbering scheme for Tree.  Perm is a
% permutation of 1..N whose k-th element is the number assigned to node k.
% Every edge e(U,V) then has label |Perm[U] - Perm[V]|; the labels must be
% distinct and lie in 1..N-1, so for a tree they are exactly 1..N-1.
%
% Library predicates (lib/nat/nat, lib/list/list and lib/list/permutation)
% are repeated at the end of this file for standalone SWI testing only;
% p92.gr omits them and the proofs import the libraries with needs_gr /
% needs_thm.

% ------------------------------------------------------------
% Natural-number range: upto(N, [N, ..., 1])
% ------------------------------------------------------------

upto(0, []).
upto(s(K), [s(K)|L]) :- upto(K, L).

% ------------------------------------------------------------
% Positive difference on Peano naturals
% ------------------------------------------------------------

positive(s(K)).

% abs_diff(A, B, D): D is a positive Peano difference between A and B.
abs_diff(A, B, D) :-
    plus(A, D, B),
    positive(D).
abs_diff(A, B, D) :-
    plus(B, D, A),
    positive(D).

% ------------------------------------------------------------
% Node numbering as a permutation of 1..N
% ------------------------------------------------------------

element_at(X, [X|T], s(0)).
element_at(X, [Y|L], s(K)) :- element_at(X, L, K).

% ------------------------------------------------------------
% Well-formed edge lists
% ------------------------------------------------------------

edge_list([]).
edge_list([e(U,V)|Es]) :- edge_list(Es).

% ------------------------------------------------------------
% Edge labels: difference of the assigned node numbers
% ------------------------------------------------------------

edge_diffs([], Perm, []).
edge_diffs([e(U,V)|Es], Perm, [D|Ds]) :-
    element_at(NU, Perm, U),
    element_at(NV, Perm, V),
    abs_diff(NU, NV, D),
    edge_diffs(Es, Perm, Ds).

% distinct(L): all elements of L are pairwise different.
distinct([]).
distinct([X|Xs]) :- \+ member(X, Xs), distinct(Xs).

% all_less(N, L): every element of L is strictly less than N.
all_less(N, []).
all_less(N, [D|Ds]) :- D @< N, all_less(N, Ds).

% ------------------------------------------------------------
% Main predicate
% ------------------------------------------------------------

von_koch(tree(N, Edges), Perm) :-
    nat(N),
    list(Edges),
    edge_list(Edges),
    upto(N, Nodes),
    permutation(Nodes, Perm),
    edge_diffs(Edges, Perm, Ds),
    distinct(Ds),
    all_less(N, Ds).

% ------------------------------------------------------------
% Library predicates (repeated for standalone testing only)
% ------------------------------------------------------------

nat(0).
nat(s(X)) :- nat(X).

plus(0, Y, Y).
plus(s(X), Y, s(Z)) :- plus(X, Y, Z).

times(0, Y, 0).
times(s(X), Y, Z) :- times(X, Y, A), plus(Y, A, Z).

nat_list([]).
nat_list([X|L]) :- nat(X), nat_list(L).

list([]).
list([X|L]) :- list(L).

member(X, [X|L]).
member(X, [Y|L]) :- member(X, L).

append([], L, L).
append([X|L1], L2, [X|L3]) :- append(L1, L2, L3).

delete(X, [X|L], L).
delete(X, [Y|L1], [Y|L2]) :- delete(X, L1, L2).

permutation([], []).
permutation(L1, [X|L3]) :-
    delete(X, L1, L2),
    permutation(L2, L3).
