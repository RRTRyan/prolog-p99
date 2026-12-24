% P85: Graph isomorphism.
% Graph-term form: graph(Nodes, Edges), undirected edges e(X,Y).
% Two graphs are isomorphic when a bijection f between their node sets
% preserves adjacency: X-Y is an edge iff f(X)-f(Y) is.
%
% The function f is represented by two parallel lists D (domain) and
% R (range): the i-th node of D maps to the i-th node of R.

% same_length(L1, L2): L1 and L2 have the same number of elements.
same_length([], []).
same_length([_X|Xs], [_Y|Ys]) :- same_length(Xs, Ys).

% map(X, D, R, Y): Y is the image of X under the association list D-R.
map(X, [X|_], [Y|_], Y).
map(X, [_|Xs], [_|Ys], Y) :- map(X, Xs, Ys, Y).

% edge(X, Y, Es): X and Y are adjacent in the edge list Es (undirected).
edge(X, Y, Es) :- member(e(X, Y), Es).
edge(X, Y, Es) :- member(e(Y, X), Es).

% edge_list(Es): Es is a list of edges e(X,Y).
edge_list([]).
edge_list([e(_X,_Y)|Es]) :- edge_list(Es).

% edges_map(Es, Es2, D, R): every edge of Es maps to an edge of Es2.
edges_map([], _Es2, _D, _R).
edges_map([e(X,Y)|Es], Es2, D, R) :-
    map(X, D, R, FX),
    map(Y, D, R, FY),
    edge(FX, FY, Es2),
    edges_map(Es, Es2, D, R).

% isomorphic(G1, G2): G1 and G2 are isomorphic.
% same_length makes the node sets equally large; permutation(N2,Q)
% enumerates the range Q of the bijection (a reordering of N2), so f maps
% the i-th node of N1 to the i-th node of Q.  The two edges_map calls give
% both directions (e in E1 => f(e) in E2 and e in E2 => f^-1(e) in E1),
% hence the "iff".  Edge endpoints must be nodes of the graph.
isomorphic(graph(N1,E1), graph(N2,E2)) :-
    same_length(N1, N2),
    permutation(N2, Q),
    edges_map(E1, E2, N1, Q),
    edges_map(E2, E1, Q, N1).

% ---------------------------------------------------------------------
% Library predicates, repeated here so that p85.pl runs standalone.
% p85.gr omits them; the proofs import $(lib)/list/list and
% $(lib)/list/permutation instead.
% ---------------------------------------------------------------------

member(X, [X|_L]).
member(X, [_|L]) :- member(X, L).

permutation([], []).
permutation(L1, [X|L3]) :-
    delete(X, L1, L2),
    permutation(L2, L3).

delete(X, [X|L], L).
delete(X, [Y|L], [Y|R]) :- delete(X, L, R).
