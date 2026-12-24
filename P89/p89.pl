% P89: Bipartite graphs.
%
% Graph-term form (default representation of the 99 Prolog Problems):
%   graph(Nodes, Edges)   undirected graph, Edges are e(X, Y)
%
% bipartite(G)       : the graph G is bipartite.
% bipartite(G, A, B) : the nodes of G are split into the two parts A and
%   B with no edge inside a part; A and B are produced on success.
%
% member/2 is the LPTP list library predicate, repeated here so that
% p89.pl runs standalone; p89.gr omits it and the proofs import
% $(lib)/list/list instead.

% bipartite(G): the graph G is bipartite.
bipartite(G) :- bipartite(G, _A, _B).

% bipartite(G, A, B): the nodes of G are partitioned into A and B and
% every edge of G joins a node of A to a node of B.
bipartite(graph(Ns, Es), A, B) :-
    parts(Ns, A, B),
    crossing(Es, A, B).

% parts(Ns, A, B): A and B partition Ns, i.e. every node of Ns goes to
% exactly one part.  Every partition is enumerated on backtracking.
parts([], [], []).
parts([X|Xs], [X|A], B) :- parts(Xs, A, B).
parts([X|Xs], A, [X|B]) :- parts(Xs, A, B).

% crossing(Es, A, B): every edge of Es has one endpoint in A and the
% other endpoint in B.
crossing([], _A, _B).
crossing([e(X, Y)|Es], A, B) :-
    cross(X, Y, A, B),
    crossing(Es, A, B).

% cross(X, Y, A, B): the edge e(X, Y) crosses the partition A/B.
cross(X, Y, A, B) :- member(X, A), member(Y, B).
cross(X, Y, A, B) :- member(X, B), member(Y, A).

member(X, [X|_]).
member(X, [_|L]) :- member(X, L).
