% P80: Conversions between graph representations.
%
% Default representation (graph-term form):
%   graph(Nodes, Edges)    undirected graph, Edges are e(X,Y)
%   digraph(Nodes, Arcs)    directed graph,   Arcs  are a(X,Y)
%
% Other representations:
%   adjacency-list form:   [n(Node, Neighbours)]
%   human-friendly form:   [X-Y, isolated, ...]  (X>Y for digraphs)
%   edge-clause form:      edge(X,Y) / arc(X,Y) facts, handled as a list
%                          of such facts.
%
% Node lists and edge/arc lists are sorted sets.  Undirected edges are
% canonical: e(X,Y) with X @< Y (or X = Y for a self loop).

% ---------------------------------------------------------------------
% Sorted insertion (set insertion); @< is the standard node order.
% ---------------------------------------------------------------------

insert_sorted(X, [], [X]).
insert_sorted(X, [Y|Ys], [X,Y|Ys]) :- X @< Y.
insert_sorted(X, [Y|Ys], [Y|Ys]) :- X = Y.
insert_sorted(X, [Y|Ys], [Y|Zs]) :-
    \+ X @< Y,
    \+ X = Y,
    insert_sorted(X, Ys, Zs).

% ---------------------------------------------------------------------
% Edge lists, node lists and canonical edge sets.
% ---------------------------------------------------------------------

% edge_canonical(E,C): C is the canonical form of the undirected edge E.
edge_canonical(e(X,Y), e(X,Y)) :- X @< Y.
edge_canonical(e(X,Y), e(Y,X)) :- Y @< X.
edge_canonical(e(X,Y), e(X,Y)) :- \+ X @< Y, \+ Y @< X, X = Y.

% edge_nodes(Es,Ns): Ns is the sorted set of endpoints of Es.
edge_nodes([], []).
edge_nodes([e(X,Y)|Es], Ns) :-
    edge_nodes(Es, Ns0),
    insert_sorted(X, Ns0, Ns1),
    insert_sorted(Y, Ns1, Ns).

% arc_nodes(As,Ns): Ns is the sorted set of endpoints of As.
arc_nodes([], []).
arc_nodes([a(X,Y)|As], Ns) :-
    arc_nodes(As, Ns0),
    insert_sorted(X, Ns0, Ns1),
    insert_sorted(Y, Ns1, Ns).

% normalize_edges(Es,NEs): canonical sorted set of the undirected edges Es.
normalize_edges([], []).
normalize_edges([E|Es], NEs) :-
    normalize_edges(Es, NEs0),
    edge_canonical(E, C),
    insert_sorted(C, NEs0, NEs).

% normalize_arcs(As,NAs): sorted set of the arcs As.
normalize_arcs([], []).
normalize_arcs([A|As], NAs) :-
    normalize_arcs(As, NAs0),
    insert_sorted(A, NAs0, NAs).

% edges_to_graph(Es,G): graph-term form of the undirected edge list Es.
edges_to_graph(Es, graph(Ns, NEs)) :-
    edge_nodes(Es, Ns),
    normalize_edges(Es, NEs).

% arcs_to_digraph(As,D): graph-term form of the arc list As.
arcs_to_digraph(As, digraph(Ns, NAs)) :-
    arc_nodes(As, Ns),
    normalize_arcs(As, NAs).

% ---------------------------------------------------------------------
% Graph-term form <-> adjacency-list form (undirected).
% ---------------------------------------------------------------------

graph_to_adj_list(graph(Ns, Es), AL) :-
    nodes_adj_list(Ns, Es, AL).

nodes_adj_list([], _Es, []).
nodes_adj_list([N|Ns], Es, [n(N, Nbrs)|AL]) :-
    neighbours(N, Es, Nbrs),
    nodes_adj_list(Ns, Es, AL).

neighbours(_N, [], []).
neighbours(N, [e(X,Y)|Es], Nbrs) :-
    neighbours(N, Es, Nbrs0),
    neighbour(X, Y, N, Nbrs0, Nbrs).

neighbour(X, Y, N, Nbrs0, Nbrs) :- X = N, insert_sorted(Y, Nbrs0, Nbrs).
neighbour(X, Y, N, Nbrs0, Nbrs) :- Y = N, \+ X = N, insert_sorted(X, Nbrs0, Nbrs).
neighbour(X, Y, N, Nbrs, Nbrs) :- \+ X = N, \+ Y = N.

adj_list_to_graph(AL, graph(Ns, Es)) :-
    adj_nodes(AL, Ns),
    adj_edges(AL, Es).

adj_nodes([], []).
adj_nodes([n(N,_)|AL], Ns) :-
    adj_nodes(AL, Ns0),
    insert_sorted(N, Ns0, Ns).

adj_edges([], []).
adj_edges([n(N,Nbrs)|AL], Es) :-
    adj_edges(AL, Es0),
    nbr_edges(N, Nbrs, Es0, Es).

nbr_edges(_N, [], Es, Es).
nbr_edges(N, [M|Ms], Es0, Es) :-
    edge_canonical(e(N,M), C),
    insert_sorted(C, Es0, Es1),
    nbr_edges(N, Ms, Es1, Es).

% ---------------------------------------------------------------------
% Graph-term form <-> adjacency-list form (directed).
% ---------------------------------------------------------------------

digraph_to_adj_list(digraph(Ns, As), AL) :-
    nodes_adj_arcs(Ns, As, AL).

nodes_adj_arcs([], _As, []).
nodes_adj_arcs([N|Ns], As, [n(N, Nbrs)|AL]) :-
    successors(N, As, Nbrs),
    nodes_adj_arcs(Ns, As, AL).

successors(_N, [], []).
successors(N, [a(X,Y)|As], Nbrs) :-
    successors(N, As, Nbrs0),
    successor(X, Y, N, Nbrs0, Nbrs).

successor(X, Y, N, Nbrs0, Nbrs) :- X = N, insert_sorted(Y, Nbrs0, Nbrs).
successor(X, _Y, N, Nbrs, Nbrs) :- \+ X = N.

adj_list_to_digraph(AL, digraph(Ns, As)) :-
    adj_nodes(AL, Ns),
    adj_arcs(AL, As).

adj_arcs([], []).
adj_arcs([n(N,Nbrs)|AL], As) :-
    adj_arcs(AL, As0),
    nbr_arcs(N, Nbrs, As0, As).

nbr_arcs(_N, [], As, As).
nbr_arcs(N, [M|Ms], As0, As) :-
    insert_sorted(a(N,M), As0, As1),
    nbr_arcs(N, Ms, As1, As).

% ---------------------------------------------------------------------
% Graph-term form <-> human-friendly form (undirected).
% ---------------------------------------------------------------------

graph_to_human(graph(Ns, Es), H) :-
    edges_human(Es, [], H0),
    isolated_nodes(Ns, Es, H0, H).

edges_human([], H, H).
edges_human([e(X,Y)|Es], H0, H) :- edges_human(Es, [X-Y|H0], H).

node_in_edges(N, [e(X,Y)|Es]) :- X = N.
node_in_edges(N, [e(X,Y)|Es]) :- Y = N, \+ X = N.
node_in_edges(N, [e(X,Y)|Es]) :- \+ X = N, \+ Y = N, node_in_edges(N, Es).

isolated_nodes([], _Es, H, H).
isolated_nodes([N|Ns], Es, H0, H) :-
    node_in_edges(N, Es),
    isolated_nodes(Ns, Es, H0, H).
isolated_nodes([N|Ns], Es, H0, H) :-
    \+ node_in_edges(N, Es),
    isolated_nodes(Ns, Es, [N|H0], H).

human_to_graph(H, graph(Ns, Es)) :-
    human_nodes(H, [], Ns),
    human_edges(H, [], Es).

human_nodes([], Ns, Ns).
human_nodes([E|H], Ns0, Ns) :-
    entry_nodes(E, Ns0, Ns1),
    human_nodes(H, Ns1, Ns).

entry_nodes(-(X,Y), Ns0, Ns) :-
    insert_sorted(X, Ns0, Ns1),
    insert_sorted(Y, Ns1, Ns).
entry_nodes(>(X,Y), Ns0, Ns) :-
    insert_sorted(X, Ns0, Ns1),
    insert_sorted(Y, Ns1, Ns).
entry_nodes(N, Ns0, Ns) :-
    \+ N = -(X,Y),
    \+ N = >(X,Y),
    insert_sorted(N, Ns0, Ns).

human_edges([], Es, Es).
human_edges([-(X,Y)|H], Es0, Es) :-
    edge_canonical(e(X,Y), C),
    insert_sorted(C, Es0, Es1),
    human_edges(H, Es1, Es).
human_edges([E|H], Es0, Es) :-
    \+ E = -(X,Y),
    human_edges(H, Es0, Es).

% ---------------------------------------------------------------------
% Graph-term form <-> human-friendly form (directed).
% ---------------------------------------------------------------------

digraph_to_human(digraph(Ns, As), H) :-
    arcs_human(As, [], H0),
    isolated_nodes_arcs(Ns, As, H0, H).

arcs_human([], H, H).
arcs_human([a(X,Y)|As], H0, H) :- arcs_human(As, [X>Y|H0], H).

node_in_arcs(N, [a(X,Y)|As]) :- X = N.
node_in_arcs(N, [a(X,Y)|As]) :- Y = N, \+ X = N.
node_in_arcs(N, [a(X,Y)|As]) :- \+ X = N, \+ Y = N, node_in_arcs(N, As).

isolated_nodes_arcs([], _As, H, H).
isolated_nodes_arcs([N|Ns], As, H0, H) :-
    node_in_arcs(N, As),
    isolated_nodes_arcs(Ns, As, H0, H).
isolated_nodes_arcs([N|Ns], As, H0, H) :-
    \+ node_in_arcs(N, As),
    isolated_nodes_arcs(Ns, As, [N|H0], H).

human_to_digraph(H, digraph(Ns, As)) :-
    human_nodes(H, [], Ns),
    human_arcs(H, [], As).

human_arcs([], As, As).
human_arcs([>(X,Y)|H], As0, As) :-
    insert_sorted(a(X,Y), As0, As1),
    human_arcs(H, As1, As).
human_arcs([E|H], As0, As) :-
    \+ E = >(X,Y),
    human_arcs(H, As0, As).

% ---------------------------------------------------------------------
% Graph-term form <-> edge-clause form.
% The edge-clause form is a set of Prolog facts edge/2 (or arc/2); it is
% handled here as the list of those facts.
% ---------------------------------------------------------------------

graph_to_edge_clauses(graph(_Ns, Es), Facts) :- edges_facts(Es, Facts).

edges_facts([], []).
edges_facts([e(X,Y)|Es], [edge(X,Y)|Fs]) :- edges_facts(Es, Fs).

edge_clauses_to_graph(Facts, G) :-
    facts_edges(Facts, Es),
    edges_to_graph(Es, G).

facts_edges([], []).
facts_edges([edge(X,Y)|Fs], [e(X,Y)|Es]) :- facts_edges(Fs, Es).

digraph_to_edge_clauses(digraph(_Ns, As), Facts) :- arcs_facts(As, Facts).

arcs_facts([], []).
arcs_facts([a(X,Y)|As], [arc(X,Y)|Fs]) :- arcs_facts(As, Fs).

edge_clauses_to_digraph(Facts, D) :-
    facts_arcs(Facts, As),
    arcs_to_digraph(As, D).

facts_arcs([], []).
facts_arcs([arc(X,Y)|Fs], [a(X,Y)|As]) :- facts_arcs(Fs, As).
