% P94: Generate K-regular simple graphs with N nodes.
%
% Nodes are Peano naturals 1..N.  An undirected edge is e(U,V) with
% U > V, so the candidate list contains every unordered pair exactly
% once and has no self-loops.  A graph is graph(N, Edges).
%
% The generator enumerates every subset of the candidate edges and keeps
% those for which every node has degree K.  This is labeled-graph
% generation; isomorphic copies are counted separately.

k_regular(N, K, graph(N, Edges)) :-
    nat(N),
    nat(K),
    upto(N, Ns),
    pairs(Ns, Cand),
    subset(Cand, Edges),
    regular(N, K, Edges).

upto(0, []).
upto(s(M), [s(M)|Ns]) :-
    upto(M, Ns).

pairs([], []).
pairs([U|Us], Es) :-
    pair_with(U, Us, EUs),
    pairs(Us, Rest),
    append(EUs, Rest, Es).

pair_with(_U, [], []).
pair_with(U, [V|Vs], [e(U,V)|Es]) :-
    pair_with(U, Vs, Es).

subset([], []).
subset([X|Xs], [X|Ys]) :-
    subset(Xs, Ys).
subset([_X|Xs], Ys) :-
    subset(Xs, Ys).

regular(N, K, Edges) :-
    upto(N, Ns),
    all_degrees(Ns, K, Edges).

all_degrees([], _K, _Edges).
all_degrees([N|Ns], K, Edges) :-
    degree(N, Edges, K),
    all_degrees(Ns, K, Edges).

degree(_N, [], 0).
degree(N, [e(U,V)|Edges], s(D)) :-
    incident(N, U, V),
    degree(N, Edges, D).
degree(N, [e(U,V)|Edges], D) :-
    \+ incident(N, U, V),
    degree(N, Edges, D).

incident(N, N, _V).
incident(N, _U, N).

edge_list([]).
edge_list([e(_U,_V)|Es]) :-
    edge_list(Es).

% ---------------------------------------------------------------------
% LPTP library predicates, repeated for standalone SWI testing only.
% ---------------------------------------------------------------------

nat(0).
nat(s(X)) :- nat(X).

append([], L, L).
append([X|Xs], L, [X|Zs]) :- append(Xs, L, Zs).
