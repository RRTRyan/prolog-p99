% P83: Construct all spanning trees of an undirected graph.
%
% Graph-term form (default representation of the 99 Prolog Problems):
%   graph(Nodes, Edges)   undirected graph, Edges are e(X, Y)
%
% s_tree(Graph, Tree) : Tree is a spanning tree of Graph.  All spanning
%   trees are enumerated on backtracking.
% is_tree(Graph)      : Graph is a tree (connected and acyclic).
% is_connected(Graph) : Graph is connected.
%
% member/2 is the LPTP list library predicate, repeated here so that
% p83.pl runs standalone; p83.gr omits it and the proofs import
% $(lib)/list/list instead.

member(X, [X|_L]).
member(X, [_|L]) :- member(X, L).

% neighbours(X, Es, Ns): Ns is the list of nodes adjacent to X in Es.
% The if-then-else keeps the relation deterministic (one answer).
neighbours(_X, [], []).
neighbours(X, [e(A, B)|Es], Ns) :-
    neighbours(X, Es, Ns0),
    (   A = X -> Ns = [B|Ns0]
    ;   B = X -> Ns = [A|Ns0]
    ;   Ns = Ns0
    ).

% explore(Queue, Es, Vis0, Vis): Vis is the set of nodes reachable from
% the nodes in Queue, starting from the visited set Vis0.  The worklist
% traversal is deterministic, so every connected component has one proof.
explore([], _Es, Vis, Vis).
explore([Y|Ys], Es, Vis0, Vis) :-
    (   member(Y, Vis0) ->
        explore(Ys, Es, Vis0, Vis)
    ;   explore(Ys, Es, [Y|Vis0], Vis1),
        neighbours(Y, Es, Ns),
        explore(Ns, Es, Vis1, Vis)
    ).

% reachable(X, Es, Vis): Vis is the set of nodes reachable from X in Es.
reachable(X, Es, Vis) :- explore([X], Es, [], Vis).

% all_member(Ns, L): every node of Ns is an element of L.
all_member([], _L).
all_member([X|Xs], L) :- member(X, L), all_member(Xs, L).

% connected(Ns, Es): the graph with nodes Ns and edges Es is connected.
connected([], []).
connected([R|Ns], Es) :-
    reachable(R, Es, Vis),
    all_member([R|Ns], Vis).

% edge_cycle(E, Es): the edge E closes a cycle in the edge set Es.
edge_cycle(e(X, Y), Es) :- walk(X, Y, Es, []).

% walk(X, Y, Es, Vis): there is a walk from X to Y in Es that does not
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

% acyclic(Es): the undirected edge set Es contains no cycle.
% An edge set is a forest iff every edge joins two nodes that are not
% already connected by the remaining edges.
acyclic([]).
acyclic([E|Es]) :- \+ edge_cycle(E, Es), acyclic(Es).

% subset(L, S): S is a subset of L, enumerated as a subsequence.
subset([], []).
subset([X|Xs], [X|Ys]) :- subset(Xs, Ys).
subset([_X|Xs], Ys) :- subset(Xs, Ys).

% s_tree(Graph, Tree): Tree is a spanning tree of Graph.
% Tree keeps the node list of Graph, uses a subset of its edges, and is
% connected and acyclic.
s_tree(graph(Ns, Es), graph(Ns, Ts)) :-
    subset(Es, Ts),
    connected(Ns, Ts),
    acyclic(Ts).

% is_tree(Graph): Graph is connected and acyclic.
is_tree(graph(Ns, Es)) :-
    connected(Ns, Es),
    acyclic(Es).

% is_connected(Graph): Graph is connected.
is_connected(graph(Ns, Es)) :-
    connected(Ns, Es).
