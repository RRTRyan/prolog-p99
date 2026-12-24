:- set_prolog_flag(occurs_check,true).
:- [p84].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

% ---------------------------------------------------------------------
% Helpers
% ---------------------------------------------------------------------

from_peano(0, 0).
from_peano(s(N), M) :- from_peano(N, M0), M is M0 + 1.

% weight of an edge list as an integer
edge_sum([], 0).
edge_sum([e(_,_,W)|Es], S) :- edge_sum(Es, S0), from_peano(W, M), S is S0 + M.

% subsets of a list (include / exclude)
subseq([], []).
subseq([X|Xs], [X|Ys]) :- subseq(Xs, Ys).
subseq([X|Xs], Ys) :- subseq(Xs, Ys).

% endpoints of an edge list, as a set
endpoints([], []).
endpoints([e(X,Y,_)|Es], Ns) :-
    endpoints(Es, Ns0),
    ( member(X, Ns0) -> Ns1 = Ns0 ; Ns1 = [X|Ns0] ),
    ( member(Y, Ns1) -> Ns = Ns1 ; Ns = [Y|Ns1] ).

% neighbours of a node in an edge list
neighbours_of(N, Es, Nbrs) :-
    findall(M, (member(e(A,B,_), Es), ( A = N, M = B ; B = N, M = A )), L),
    msort(L, Nbrs).

% closure of reachability from a node
closure(Node, Es, Acc, Reached) :-
    neighbours_of(Node, Es, Nbrs),
    subtract(Nbrs, [Node|Acc], New),
    fold_closure(New, Es, [Node|Acc], Reached).

fold_closure([], _, Acc, Acc).
fold_closure([N|Ns], Es, Acc, Reached) :-
    (   member(N, Acc)
    ->  fold_closure(Ns, Es, Acc, Reached)
    ;   closure(N, Es, Acc, Acc1),
        fold_closure(Ns, Es, Acc1, Reached)
    ).

% connected(Es): the graph made of the edges Es is connected
connected(Es) :-
    endpoints(Es, [N|Ns]),
    closure(N, Es, [], Seen),
    msort(Seen, All),
    msort([N|Ns], All).

% spanning_tree(G, Tree): Tree is a spanning tree of G
spanning_tree(graph(Ns, Es), Tree) :-
    length(Ns, L),
    length(Tree, K),
    K is L - 1,
    (   Ns = []
    ->  Tree = []
    ;   connected(Tree),
        endpoints(Tree, EN),
        msort(EN, S1), msort(Ns, S2), S1 = S2
    ),
    tree_edges_in_graph(Tree, Es).

tree_edges_in_graph([], _).
tree_edges_in_graph([e(X,Y,_)|T], Es) :-
    ( member(e(X,Y,_), Es) ; member(e(Y,X,_), Es) ),
    tree_edges_in_graph(T, Es).

% brute-force minimal spanning tree weight (integer)
brute_mst(graph(Ns, Es), MinSum) :-
    findall(S,
            ( subseq(Es, Sub),
              length(Sub, K),
              length(Ns, L), K is L - 1,
              connected(Sub),
              edge_sum(Sub, S) ),
            Sums),
    Sums = [_|_],
    sort(Sums, [MinSum|_]).

% ---------------------------------------------------------------------
% Graphs used by the tests
% ---------------------------------------------------------------------

g1(graph([a,b,c,d,e],
         [e(a,b,s(0)), e(a,c,s(s(s(0)))), e(b,c,s(s(0))),
          e(b,d,s(s(s(s(0))))), e(c,d,s(0)), e(c,e,s(s(s(0)))),
          e(d,e,s(0))])).

g2(graph([a,b,c,d], [e(a,b,s(0)), e(c,d,s(0))])).   % disconnected

g3(graph([a,b,c], [e(a,b,s(0)), e(b,c,s(0))])).

g4(graph([a,b,c], [e(a,b,s(0)), e(a,c,s(0)), e(b,c,s(0))])). % all weights tie

:- check('occurs check is on', \+ (X = f(X))).

% edge_of/2
:- check('edge_of direct', (g1(G), edge_of(G, e(a,b,s(0))))).
:- check('edge_of reversed', (g1(G), edge_of(G, e(b,a,s(0))))).
:- check('edge_of not implied', (g1(G), \+ edge_of(G, e(a,d,s(0))))).

% cross_edge/5
:- check('cross_edge leaves visited',
         (g1(G), cross_edge(G, [a], X, Y, _W), X = a, \+ member(Y, [a]))).
:- check('cross_edge needs an edge',
         (g2(G), cross_edge(G, [a], X, Y, _W), X = a, Y = b)).
:- check('cross_edge none from isolated',
         (g2(G), \+ cross_edge(G, [a,b], _, _, _))).

% min_cross/5
:- check('min_cross picks lightest',
         (g1(G), min_cross(G, [a], X, Y, W), X = a, Y = b, W = s(0))).

% grow/3
:- check('grow spans g1',
         (g1(G), grow(G, [a], T), length(T, 4), spanning_tree(G, T))).
:- check('grow from every start',
         (g1(G), G = graph(Ns,_), \+ (member(N, Ns), \+ grow(G, [N], _T)))).
:- check('grow fails when disconnected', (g2(G), \+ grow(G, [a], _T))).
:- check('grow of empty graph', grow(graph([], []), [], [])).

% sum_edges/2
:- check('sum_edges empty', sum_edges([], 0)).
:- check('sum_edges one', sum_edges([e(a,b,s(0))], s(0))).
:- check('sum_edges three',
         (g3(G), G = graph(_, Es), sum_edges(Es, s(s(0))))).

% ms_tree/3
:- check('ms_tree empty graph', ms_tree(graph([], []), [], 0)).
:- check('ms_tree single node', ms_tree(graph([a], []), [], 0)).
:- check('ms_tree g3', (g3(G), ms_tree(G, T, S), length(T, 2), S = s(s(0)))).
:- check('ms_tree g1 is spanning',
         (g1(G), ms_tree(G, T, _S), spanning_tree(G, T))).
:- check('ms_tree g1 minimal sum',
         (g1(G), ms_tree(G, _T, S), from_peano(S, M), brute_mst(G, B), M = B)).
:- check('ms_tree g1 sum is 5',
         (g1(G), ms_tree(G, _T, S), from_peano(S, 5))).
:- check('ms_tree ties all equal',
         (g4(G), findall(S, ms_tree(G, _, S), Ss), Ss = [_|_], sort(Ss, [_]))).
:- check('ms_tree fails when disconnected', (g2(G), \+ ms_tree(G, _, _))).

% Properties proved in p84.pr, checked at runtime:
% grow:edges -- every edge of the tree is an edge of the graph.
:- check('grow edges are graph edges',
         (g1(G), grow(G, [a], T), \+ (member(E, T), \+ edge_of(G, E)))).
% min_cross:cross -- the chosen edge is a cross edge.
:- check('min_cross is a cross edge',
         (g1(G), min_cross(G, [a,b], X, Y, W), cross_edge(G, [a,b], X, Y, W))).
% cross_edge:edge -- a cross edge is a graph edge.
:- check('cross_edge is a graph edge',
         (g1(G), cross_edge(G, [a], X, Y, W), edge_of(G, e(X,Y,W)))).
% sum_edges:types -- a sum of nat weights is a nat.
:- check('sum_edges gives a nat',
         (g1(G), grow(G, [a], T), sum_edges(T, S), nat(S))).
% ms_tree:sum_nat -- the total weight of the minimal spanning tree is a nat.
:- check('ms_tree sum is a nat',
         (g1(G), ms_tree(G, _, S), nat(S))).

:- halt.
