% P81: Path from one node to another in an undirected graph.
% Graph-term form: graph(Nodes, Edges), an edge e(X,Y) joins X and Y.
% The path is acyclic and P lists the nodes from A to B.

% node(G, X): X is a node of G.
node(graph(Ns, _Es), X) :- member(X, Ns).

% adjacent(G, X, Y): Y is adjacent to X in G (edges are undirected).
adjacent(graph(_Ns, Es), X, Y) :- member(e(X, Y), Es).
adjacent(graph(_Ns, Es), X, Y) :- member(e(Y, X), Es).

% path(G, A, B, P): P is an acyclic path from A to B in G.
path(G, A, B, P) :-
    node(G, A),
    node(G, B),
    walk(G, A, B, P, [], [A]).

% walk(G, A, B, P, R, Vis):
%   P is the path from A to B with open tail R, and Vis collects the
%   nodes already visited (Vis = [A|_] and the nodes of P are the nodes
%   of Vis).  Backtracking yields every acyclic path.
walk(_G, B, B, [B|T], T, _Vis).
walk(G, A, B, [A|T], R, Vis) :-
    adjacent(G, A, C),
    node(G, C),
    \+ member(C, Vis),
    walk(G, C, B, T, R, [C|Vis]).

% member/2 from the LPTP list library, included for standalone testing.
member(X, [X|_]).
member(X, [_|L]) :- member(X, L).
