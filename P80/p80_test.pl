:- set_prolog_flag(occurs_check,true).
:- [p80].

% ---------------------------------------------------------------------
% Test helpers
% ---------------------------------------------------------------------

check(Name, Goal) :-
    ( call(Goal) -> format("~w  OK~n", [Name])
                 ; format("~w  FAIL~n", [Name]) ).

member_chk(X, [X|_]).
member_chk(X, [_|L]) :- member_chk(X, L).

% Every endpoint of every edge of Es is a node of Ns.
endpoints_in_nodes([], _Ns).
endpoints_in_nodes([e(X,Y)|Es], Ns) :-
    member_chk(X, Ns), member_chk(Y, Ns),
    endpoints_in_nodes(Es, Ns).

% Real edge-clause form: edge/2 facts, collected into a list.
edge(h, g).
edge(k, f).
edge(f, b).
edge(f, c).

% ---------------------------------------------------------------------
% insert_sorted/3
% ---------------------------------------------------------------------

:- check('insert_sorted: empty',      ( insert_sorted(a, [], S), S = [a] )).
:- check('insert_sorted: first',      ( insert_sorted(a, [b,c], S), S = [a,b,c] )).
:- check('insert_sorted: middle',     ( insert_sorted(b, [a,c], S), S = [a,b,c] )).
:- check('insert_sorted: last',       ( insert_sorted(d, [a,c], S), S = [a,c,d] )).
:- check('insert_sorted: duplicate',  ( insert_sorted(a, [a,c], S), S = [a,c] )).
:- check('insert_sorted: second dup', ( insert_sorted(b, [a,b,c], S), S = [a,b,c] )).
:- check('insert_sorted: compound',   ( insert_sorted(d(2), [a,d(1),e], S), S = [a,d(1),e,d(2)] )).
:- check('insert_sorted: fails',      \+ insert_sorted(a, foo, _)).

% ---------------------------------------------------------------------
% edge_canonical/2, edge_nodes/2, arc_nodes/2, normalize_edges/2
% ---------------------------------------------------------------------

:- check('edge_canonical: ordered',   ( edge_canonical(e(a,b), C), C = e(a,b) )).
:- check('edge_canonical: reversed',  ( edge_canonical(e(b,a), C), C = e(a,b) )).
:- check('edge_canonical: self',      ( edge_canonical(e(a,a), C), C = e(a,a) )).

:- check('edge_nodes: empty',         ( edge_nodes([], Ns), Ns = [] )).
:- check('edge_nodes: example',       ( edge_nodes([e(b,c),e(b,f),e(c,f)], Ns), Ns = [b,c,f] )).
:- check('edge_nodes: duplicates',    ( edge_nodes([e(b,a),e(a,b),e(c,c)], Ns), Ns = [a,b,c] )).
:- check('arc_nodes: example',        ( arc_nodes([a(b,a),a(a,c)], Ns), Ns = [a,b,c] )).

:- check('normalize_edges: example',
    ( normalize_edges([e(b,a),e(a,b),e(c,c)], NEs), NEs = [e(a,b),e(c,c)] )).
:- check('normalize_edges: unsorted',
    ( normalize_edges([e(f,k),e(b,c),e(c,f),e(b,f)], NEs),
      NEs = [e(b,c),e(b,f),e(c,f),e(f,k)] )).
:- check('normalize_arcs: example',
    ( normalize_arcs([a(b,a),a(a,b),a(a,b)], NAs), NAs = [a(a,b),a(b,a)] )).

% Proved properties (runtime checks).
:- check('edge_nodes:member (proved)',
    ( edge_nodes([e(b,c),e(a,c),e(d,d)], Ns), endpoints_in_nodes([e(b,c),e(a,c),e(d,d)], Ns) )).
:- check('edges_to_graph:nodes (proved)',
    ( edges_to_graph([e(b,c),e(a,c),e(d,d)], graph(Ns,_NEs)),
      endpoints_in_nodes([e(b,c),e(a,c),e(d,d)], Ns) )).

% ---------------------------------------------------------------------
% Undirected: graph-term <-> adjacency-list
% ---------------------------------------------------------------------

:- check('graph_to_adj_list: example',
    ( graph_to_adj_list(graph([b,c,d,f,g,h,k],[e(b,c),e(b,f),e(c,f),e(f,k),e(g,h)]), AL),
      AL = [n(b,[c,f]),n(c,[b,f]),n(d,[]),n(f,[b,c,k]),n(g,[h]),n(h,[g]),n(k,[f])] )).
:- check('graph_to_adj_list: empty',
    ( graph_to_adj_list(graph([],[]), AL), AL = [] )).
:- check('graph_to_adj_list: self loop',
    ( graph_to_adj_list(graph([a],[e(a,a)]), AL), AL = [n(a,[a])] )).
:- check('adj_list_to_graph: example',
    ( adj_list_to_graph([n(b,[c,f]),n(c,[b,f]),n(d,[]),n(f,[b,c,k]),n(g,[h]),n(h,[g]),n(k,[f])], G),
      G = graph([b,c,d,f,g,h,k],[e(b,c),e(b,f),e(c,f),e(f,k),e(g,h)]) )).
:- check('adj_list_to_graph: unsorted neighbours',
    ( adj_list_to_graph([n(b,[f,c]),n(c,[b,f]),n(f,[c,b])], G),
      G = graph([b,c,f],[e(b,c),e(b,f),e(c,f)]) )).
:- check('adj_list_to_graph: empty',
    ( adj_list_to_graph([], G), G = graph([],[]) )).
:- check('graph<->adj: roundtrip',
    ( graph_to_adj_list(graph([b,c,d,f,g,h,k],[e(b,c),e(b,f),e(c,f),e(f,k),e(g,h)]), AL),
      adj_list_to_graph(AL, G2), G2 = graph([b,c,d,f,g,h,k],[e(b,c),e(b,f),e(c,f),e(f,k),e(g,h)]) )).
:- check('graph_to_adj_list: fails',  \+ graph_to_adj_list(foo, _)).

% ---------------------------------------------------------------------
% Directed: digraph-term <-> adjacency-list
% ---------------------------------------------------------------------

:- check('digraph_to_adj_list: example',
    ( digraph_to_adj_list(digraph([r,s,t,u,v],[a(s,r),a(s,u),a(u,r),a(u,s),a(v,u)]), AL),
      AL = [n(r,[]),n(s,[r,u]),n(t,[]),n(u,[r,s]),n(v,[u])] )).
:- check('adj_list_to_digraph: example',
    ( adj_list_to_digraph([n(r,[]),n(s,[r,u]),n(t,[]),n(u,[r,s]),n(v,[u])], D),
      D = digraph([r,s,t,u,v],[a(s,r),a(s,u),a(u,r),a(u,s),a(v,u)]) )).
:- check('digraph<->adj: roundtrip',
    ( digraph_to_adj_list(digraph([r,s,t,u,v],[a(s,r),a(s,u),a(u,r),a(u,s),a(v,u)]), AL),
      adj_list_to_digraph(AL, D2),
      D2 = digraph([r,s,t,u,v],[a(s,r),a(s,u),a(u,r),a(u,s),a(v,u)]) )).

% ---------------------------------------------------------------------
% Undirected: graph-term <-> human-friendly
% ---------------------------------------------------------------------

:- check('graph_to_human: example',
    ( graph_to_human(graph([b,c,d,f,g,h,k],[e(b,c),e(b,f),e(c,f),e(f,k),e(g,h)]), H),
      H = [d,g-h,f-k,c-f,b-f,b-c] )).
:- check('graph_to_human: no isolated',
    ( graph_to_human(graph([a,b],[e(a,b)]), H), H = [a-b] )).
:- check('human_to_graph: example',
    ( human_to_graph([b-c,f-c,g-h,d,f-b,k-f,h-g], G),
      G = graph([b,c,d,f,g,h,k],[e(b,c),e(b,f),e(c,f),e(f,k),e(g,h)]) )).
:- check('human_to_graph: reversed edge',
    ( human_to_graph([b-a], G), G = graph([a,b],[e(a,b)]) )).
:- check('human_to_graph: isolated',
    ( human_to_graph([d], G), G = graph([d],[]) )).
:- check('human_to_graph: empty',
    ( human_to_graph([], G), G = graph([],[]) )).
:- check('graph<->human: roundtrip',
    ( graph_to_human(graph([b,c,d,f,g,h,k],[e(b,c),e(b,f),e(c,f),e(f,k),e(g,h)]), H),
      human_to_graph(H, G2),
      G2 = graph([b,c,d,f,g,h,k],[e(b,c),e(b,f),e(c,f),e(f,k),e(g,h)]) )).
:- check('human_to_graph: wrong edge', \+ human_to_graph([a-b], graph([a],[]))).

% ---------------------------------------------------------------------
% Directed: digraph-term <-> human-friendly
% ---------------------------------------------------------------------

:- check('digraph_to_human: example',
    ( digraph_to_human(digraph([r,s,t,u,v],[a(s,r),a(s,u),a(u,r),a(u,s),a(v,u)]), H),
      H = [t,v>u,u>s,u>r,s>u,s>r] )).
:- check('human_to_digraph: example',
    ( human_to_digraph([s>r,t,u>r,s>u,u>s,v>u], D),
      D = digraph([r,s,t,u,v],[a(s,r),a(s,u),a(u,r),a(u,s),a(v,u)]) )).
:- check('human_to_digraph: isolated',
    ( human_to_digraph([t], D), D = digraph([t],[]) )).
:- check('digraph<->human: roundtrip',
    ( digraph_to_human(digraph([r,s,t,u,v],[a(s,r),a(s,u),a(u,r),a(u,s),a(v,u)]), H),
      human_to_digraph(H, D2),
      D2 = digraph([r,s,t,u,v],[a(s,r),a(s,u),a(u,r),a(u,s),a(v,u)]) )).

% ---------------------------------------------------------------------
% Edge-clause form
% ---------------------------------------------------------------------

:- check('graph_to_edge_clauses: example',
    ( graph_to_edge_clauses(graph([b,c,d,f,g,h,k],[e(b,c),e(b,f),e(c,f),e(f,k),e(g,h)]), F),
      F = [edge(b,c),edge(b,f),edge(c,f),edge(f,k),edge(g,h)] )).
:- check('edge_clauses_to_graph: example',
    ( edge_clauses_to_graph([edge(h,g),edge(k,f),edge(f,b),edge(g,h)], G),
      G = graph([b,f,g,h,k],[e(b,f),e(f,k),e(g,h)]) )).
:- check('edge_clauses_to_graph: facts',
    ( findall(edge(X,Y), edge(X,Y), Fs),
      edge_clauses_to_graph(Fs, G),
      G = graph([b,c,f,g,h,k],[e(b,f),e(c,f),e(f,k),e(g,h)]) )).
:- check('graph<->edge clauses: roundtrip (no isolated nodes)',
    ( graph_to_edge_clauses(graph([b,c,f,g,h,k],[e(b,c),e(b,f),e(c,f),e(f,k),e(g,h)]), F),
      edge_clauses_to_graph(F, G2),
      G2 = graph([b,c,f,g,h,k],[e(b,c),e(b,f),e(c,f),e(f,k),e(g,h)]) )).
:- check('digraph_to_edge_clauses: example',
    ( digraph_to_edge_clauses(digraph([r,s,u],[a(s,r),a(u,s)]), F),
      F = [arc(s,r),arc(u,s)] )).
:- check('edge_clauses_to_digraph: example',
    ( edge_clauses_to_digraph([arc(u,s),arc(s,r),arc(s,r)], D),
      D = digraph([r,s,u],[a(s,r),a(u,s)]) )).

:- halt.
