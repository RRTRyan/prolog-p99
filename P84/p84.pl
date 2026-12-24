% P84: Construct the minimal spanning tree of a labelled undirected graph.
%
% Graph-term form (default representation of the 99 Prolog Problems):
%   graph(Nodes, Edges)   undirected graph, edges e(X,Y,W)
% where W is the edge weight.  Weights are Peano naturals (0, s(0), ...):
% the total weight is computed with plus/3 and edges are compared with the
% LPTP nat order @<.  On ground Peano numerals @< agrees with the standard
% order of terms, so the program also runs in SWI-Prolog.
%
% Prim's algorithm: grow a tree from a start node, always adding a
% lightest edge that leaves the set of visited nodes.

% edge_of(G, E): E is an edge of G (an undirected edge matches in both
% orientations).
edge_of(graph(Ns, Es), e(X, Y, W)) :- member(e(X, Y, W), Es).
edge_of(graph(Ns, Es), e(X, Y, W)) :- member(e(Y, X, W), Es).

% cross_edge(G, Vis, X, Y, W): e(X,Y,W) leaves the visited set Vis:
% X is visited and Y is not.
cross_edge(G, Vis, X, Y, W) :-
    edge_of(G, e(X, Y, W)),
    member(X, Vis),
    \+ member(Y, Vis).

% min_cross(G, Vis, X, Y, W): e(X,Y,W) is a lightest edge leaving Vis.
min_cross(G, Vis, X, Y, W) :-
    cross_edge(G, Vis, X, Y, W),
    \+ (cross_edge(G, Vis, X2, Y2, W2), W2 @< W).

% grow(G, Vis, Tree): Tree is the edge list of a spanning tree of G grown
% from the visited node set Vis (Prim).
grow(graph(Ns, Es), Vis, []) :-
    subset(Ns, Vis).
grow(graph(Ns, Es), Vis, [e(X, Y, W)|T]) :-
    \+ subset(Ns, Vis),
    min_cross(graph(Ns, Es), Vis, X, Y, W),
    grow(graph(Ns, Es), [Y|Vis], T).

% subset(Xs, L): every element of Xs is an element of L.
subset([], L).
subset([X|Xs], L) :- member(X, L), subset(Xs, L).

% sum_edges(Es, S): S is the sum of the weights of the edges Es.
sum_edges([], 0).
sum_edges([e(X, Y, W)|Es], S) :-
    sum_edges(Es, S0),
    plus(W, S0, S).

% ms_tree(G, Tree, Sum): Tree is a minimal spanning tree of G and Sum is
% its total weight.  On backtracking it can return several trees when
% lightest edges tie; their sums are then all equal.
ms_tree(graph([], Es), [], 0).
ms_tree(graph([N|Ns], Es), Tree, Sum) :-
    grow(graph([N|Ns], Es), [N], Tree),
    sum_edges(Tree, Sum).

% ---------------------------------------------------------------------
% Library predicates (lib/list/list, lib/nat/nat), repeated here so that
% p84.pl runs standalone; they are not in p84.gr.
% ---------------------------------------------------------------------

member(X, [X|_L]).
member(X, [_Y|L]) :- member(X, L).

nat(0).
nat(s(X)) :- nat(X).

plus(0, Y, Y).
plus(s(X), Y, s(Z)) :- plus(X, Y, Z).
