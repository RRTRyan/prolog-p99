% P82: Cycle from a given node.
%
% Graph-term form (default representation of the 99 Prolog Problems):
%   graph(Nodes, Edges)   undirected graph, edges e(X,Y)
%   digraph(Nodes, Arcs)  directed graph,   arcs  a(X,Y)
%
% cycle(G, A, P): P is a closed path (cycle) starting at node A of G.
% All cycles are returned on backtracking.

% member/2 and delete/3 are the LPTP list library predicates.  They are
% repeated here so that p82.pl runs standalone; p82.gr omits them and the
% proofs import $(lib)/list/list instead.

member(X, [X|_L]).
member(X, [_|L]) :- member(X, L).

delete(X, [X|L], L).
delete(X, [Y|L], [Y|R]) :- delete(X, L, R).

% nodes(G, Ns): Ns is the node list of G.
nodes(graph(Ns, _Es), Ns).
nodes(digraph(Ns, _As), Ns).

% adjacent(G, X, Y): Y is adjacent to X in G.
adjacent(graph(_Ns, Es), X, Y) :- member(e(X, Y), Es).
adjacent(graph(_Ns, Es), X, Y) :- member(e(Y, X), Es).
adjacent(digraph(_Ns, As), X, Y) :- member(a(X, Y), As).

% path(G, X, Y, Rest, P): P is a simple path from X to Y, starting at X and
% ending at Y, that only uses nodes still in Rest.  Every node of the path
% is deleted from Rest before it is used again, so no node repeats.
path(_G, Y, Y, _Rem, [Y]).
path(G, X, Y, Rest, [X|P]) :-
    adjacent(G, X, Z),
    delete(Z, Rest, Rest1),
    path(G, Z, Y, Rest1, P).

% cycle(G, A, P): closed simple path through A.
cycle(G, A, [A|Q]) :-
    nodes(G, Ns),
    adjacent(G, A, B),
    delete(B, Ns, R0),
    path(G, B, A, R0, Q).

% ---------------------------------------------------------------
% Specification predicates
% ---------------------------------------------------------------

% walk(G, X, Y, P): P is a walk from X to Y in G (the same shape as
% path/5, but without the no-repeat bookkeeping).
walk(_G, Y, Y, [Y]).
walk(G, X, Y, [X|P]) :-
    adjacent(G, X, Z),
    walk(G, Z, Y, P).

% last(L, X): X is the last element of the non-empty list L.
last([X], X).
last([_Y|L], X) :- last(L, X).

% closed(P): the list P starts and ends with the same node.
closed([X|Xs]) :- last(Xs, X).
