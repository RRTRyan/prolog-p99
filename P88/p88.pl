% P88: Connected components of an undirected graph.
%
% Graph-term form (the default representation of the 99 Prolog Problems):
%   graph(Nodes, Edges)   undirected graph, an edge is e(X, Y)
%
% components(Graph, Components):
%   Components is the list of connected components of Graph.  Each
%   component is a list of nodes (the nodes of one connected component),
%   in no particular order; the components themselves are also in no
%   particular order.  A graph with no nodes has no components; an
%   isolated node is a singleton component.
%
% member/2 is the LPTP list library predicate, repeated here so that
% p88.pl runs standalone; p88.gr omits it and the proofs import
% $(lib)/list/list instead.

member(X, [X|_L]).
member(X, [_|L]) :- member(X, L).

% components(Graph, Components): Components is the list of connected
% components of Graph, each component a list of nodes.
components(graph(Ns, Es), Cs) :- comps(Ns, Es, Cs).

% comps(Ns, Es, Cs): Cs is the list of connected components of the graph
% whose nodes are Ns and whose edges are Es.
comps([], _Es, []).
comps([N|Ns], Es, [C|Cs]) :-
    component([N|Ns], N, Es, C, Rest),
    comps(Rest, Es, Cs).

% component(L, N, Es, C, R): C is the list of nodes of L connected to N,
% R is the list of the remaining nodes of L (not connected to N).
% Hence C and R partition L.
component([], _N, _Es, [], []).
component([X|Xs], N, Es, [X|C], R) :-
    connected(N, X, Es),
    component(Xs, N, Es, C, R).
component([X|Xs], N, Es, C, [X|R]) :-
    \+ connected(N, X, Es),
    component(Xs, N, Es, C, R).

% connected(X, Y, Es): X and Y are connected by a path in the undirected
% edge set Es.
connected(X, Y, Es) :- walk(X, Y, Es, []).

% walk(X, Y, Es, Vis): there is a path from X to Y in Es that does not
% enter a node of Vis.  Vis grows with every step, so the search is finite.
walk(X, X, _Es, _Vis).
walk(X, Y, Es, Vis) :-
    member(e(X, Z), Es),
    \+ member(Z, Vis),
    walk(Z, Y, Es, [Z|Vis]).
walk(X, Y, Es, Vis) :-
    member(e(Z, X), Es),
    \+ member(Z, Vis),
    walk(Z, Y, Es, [Z|Vis]).
