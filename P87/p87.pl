% P87: Depth-first order graph traversal.
%
% Graph-term form (the default representation of the 99 Prolog Problems):
%   graph(Nodes, Edges)   undirected graph, edges e(X,Y)
%
% dfs(Graph, Start, Seq): Seq is the list of the nodes reachable from
% Start, in depth-first order (the order in which the traversal
% discovers them).

% edge(Es, X, Y): the edge list Es contains an edge between X and Y.
% The graph is undirected: e(X,Y) and e(Y,X) mean the same connection.
edge(Es, X, Y) :- member(e(X, Y), Es).
edge(Es, X, Y) :- member(e(Y, X), Es).

% succ_list(Ns, Es, X, Ys): Ys is the sublist of Ns made of the nodes
% adjacent to X.  Ys is a list of nodes of Ns, in the same order.
succ_list([], _Es, _X, []).
succ_list([Y|Ns], Es, X, Ys) :-
    \+ edge(Es, X, Y),
    succ_list(Ns, Es, X, Ys).
succ_list([Y|Ns], Es, X, [Y|Ys]) :-
    edge(Es, X, Y),
    succ_list(Ns, Es, X, Ys).

% dfs(Graph, Start, Seq): Seq is a depth-first order traversal of the
% nodes reachable from Start.
dfs(graph(Ns, Es), Start, Seq) :-
    member(Start, Ns),
    walk(Ns, Es, [Start], [], Seq).

% walk(Ns, Es, Stack, Visited, Seq): Seq is the rest of the traversal
% sequence, continuing from the frontier Stack; Visited collects the
% nodes already visited.  A popped node is skipped when it was visited
% already, otherwise it is emitted and its successors are pushed on the
% frontier (depth first).
walk(_Ns, _Es, [], _Visited, []).
walk(Ns, Es, [X|Xs], Visited, Seq) :-
    member(X, Visited),
    walk(Ns, Es, Xs, Visited, Seq).
walk(Ns, Es, [X|Xs], Visited, [X|Seq]) :-
    \+ member(X, Visited),
    succ_list(Ns, Es, X, Ys),
    append(Ys, Xs, Stack),
    walk(Ns, Es, Stack, [X|Visited], Seq).

% ---------------------------------------------------------------------
% Library predicates (lib/list/list), repeated here so that p87.pl runs
% standalone; they are not in p87.gr.
% ---------------------------------------------------------------------

member(X, [X|_L]).
member(X, [_Y|L]) :- member(X, L).

append([], L, L).
append([X|Xs], Ys, [X|Zs]) :- append(Xs, Ys, Zs).
