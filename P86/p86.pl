% P86: Node degree and graph colouring.
%
% Graph-term form (the default representation of the 99 Prolog Problems):
%   graph(Nodes, Edges)  --  undirected graph, an edge e(X,Y) joins X and Y.
% The node list and the edge list are sets (no duplicates) and the graphs
% are simple: no self loops, an edge appears once, as e(X,Y) or as e(Y,X).

% member/2 is the LPTP list library predicate.  It is repeated here so that
% p86.pl runs standalone; p86.gr omits it and the proofs import
% $(lib)/list/list instead.

member(X, [X|_L]).
member(X, [_Y|L]) :- member(X, L).

% ---------------------------------------------------------------------
% Graph access
% ---------------------------------------------------------------------

% node(G, X): X is a node of G.
node(graph(Ns, _Es), X) :- member(X, Ns).

% adjacent(G, X, Y): X and Y are joined by an edge (edges are undirected).
adjacent(graph(_Ns, Es), X, Y) :- member(e(X, Y), Es).
adjacent(graph(_Ns, Es), X, Y) :- member(e(Y, X), Es).

% ---------------------------------------------------------------------
% (a) Node degree
% ---------------------------------------------------------------------

% incident(Es, X, R): R is the list of the edges of Es incident to X.
incident([], _X, []).
incident([E|Es], X, [E|R]) :- endpoint(E, X), incident(Es, X, R).
incident([E|Es], X, R) :- \+ endpoint(E, X), incident(Es, X, R).

% endpoint(E, X): X is an endpoint of the edge E.
endpoint(e(A, _B), A).
endpoint(e(_A, B), B).

% count(L, A, D): D is A plus the number of elements of L, as a Peano nat.
count([], A, A).
count([_|L], A, D) :- count(L, s(A), D).

% degree(G, X, D): D is the degree of node X of G, as a Peano nat.
degree(graph(Ns, Es), X, D) :-
    node(graph(Ns, Es), X),
    incident(Es, X, R),
    count(R, 0, D).

% ---------------------------------------------------------------------
% (b) Nodes sorted by decreasing degree
% ---------------------------------------------------------------------

% degree_list(Ns, Es, L): L pairs every node of Ns with its degree in
% graph(Ns, Es): L = [d(X, D), ...].
degree_list([], _Es, []).
degree_list([X|Xs], Es, [d(X, D)|L]) :-
    degree(graph([X|Xs], Es), X, D),
    degree_list(Xs, Es, L).

% insert_pair(P, L, L1): insert the pair P into L, which is sorted by
% decreasing degree.
insert_pair(P, [], [P]).
insert_pair(d(X, D), [d(Y, E)|L], [d(X, D), d(Y, E)|L]) :- E @=< D.
insert_pair(d(X, D), [d(Y, E)|L], [d(Y, E)|L1]) :-
    D @< E,
    insert_pair(d(X, D), L, L1).

% sort_desc(L, S): S is L sorted by decreasing degree.
sort_desc([], []).
sort_desc([P|L], S) :- sort_desc(L, S1), insert_pair(P, S1, S).

% strip(L, S): S is the node list of the pair list L.
strip([], []).
strip([d(X, _D)|L], [X|S]) :- strip(L, S).

% nodes_by_degree(G, S): S is the node list of G sorted by decreasing degree.
nodes_by_degree(graph(Ns, Es), S) :-
    degree_list(Ns, Es, L),
    sort_desc(L, P),
    strip(P, S).

% ---------------------------------------------------------------------
% (c) Welch-Powell colouring
% ---------------------------------------------------------------------

% adjacent_in(G, X, Ys): some node of Ys is adjacent to X.
adjacent_in(G, X, [Y|_Ys]) :- adjacent(G, X, Y).
adjacent_in(G, X, [Y|Ys]) :- \+ adjacent(G, X, Y), adjacent_in(G, X, Ys).

% independent(G, Cl): no two nodes of the class Cl are adjacent.
independent(_G, []).
independent(G, [X|Xs]) :- \+ adjacent_in(G, X, Xs), independent(G, Xs).

% proper(G, Cs): Cs is a proper colouring of G: every class is independent.
proper(_G, []).
proper(G, [Cl|Cs]) :- independent(G, Cl), proper(G, Cs).

% place(G, X, Cs, Cs1): put X into the first class of Cs that has no
% neighbour of X; if there is none, open a new class.
place(_G, X, [], [[X]]).
place(G, X, [Cl|Cs], [[X|Cl]|Cs]) :- \+ adjacent_in(G, X, Cl).
place(G, X, [Cl|Cs], [Cl|Cs1]) :- adjacent_in(G, X, Cl), place(G, X, Cs, Cs1).

% colour_nodes(G, Xs, Cs, C): colour the nodes Xs one by one, starting
% from the classes Cs.
colour_nodes(_G, [], Cs, Cs).
colour_nodes(G, [X|Xs], Cs0, C) :-
    place(G, X, Cs0, Cs1),
    colour_nodes(G, Xs, Cs1, C).

% colouring(G, C): Welch-Powell colouring of G.  The nodes of G are taken
% by decreasing degree and each node is put into the first colour class
% without a neighbour; each class of C is one colour.
colouring(G, C) :-
    nodes_by_degree(G, S),
    colour_nodes(G, S, [], C).
