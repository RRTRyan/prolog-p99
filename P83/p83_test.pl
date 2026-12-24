:- set_prolog_flag(occurs_check,true).
:- [p83].

% ---------------------------------------------------------------
% Test driver
% ---------------------------------------------------------------

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

% OK when Generator has at least one solution and Property holds for
% every solution (variables are shared between the two goals).
check_property(Name, Generator, Property) :-
    (   \+ \+ call(Generator),
        \+ ( call(Generator), \+ call(Property) )
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

% ---------------------------------------------------------------
% Example graphs
% ---------------------------------------------------------------

path3(graph([a,b,c], [e(a,b), e(b,c)])).
triangle(graph([a,b,c], [e(a,b), e(b,c), e(c,a)])).
square(graph([a,b,c,d], [e(a,b), e(b,c), e(c,d), e(d,a)])).
diamond(graph([a,b,c,d], [e(a,b), e(b,c), e(b,d), e(c,d)])).
split(graph([a,b,c,d], [e(a,b), e(c,d)])).
isolated(graph([a,b,c], [e(a,b)])).
single(graph([a], [])).
empty(graph([], [])).

% ---------------------------------------------------------------
% Checks
% ---------------------------------------------------------------

% member/2 (LPTP list library, repeated in p83.pl)
:- check('member: present', member(b, [a,b,c])).
:- check('member: absent', \+ member(d, [a,b,c])).

% neighbours/3
:- check('neighbours: a in path3',
    ( findall(N, neighbours(a, [e(a,b),e(b,c)], N), L), L == [[b]] )).
:- check('neighbours: c in path3',
    ( findall(N, neighbours(c, [e(a,b),e(b,c)], N), L), L == [[b]] )).
:- check('neighbours: b in path3',
    ( findall(N, neighbours(b, [e(a,b),e(b,c)], N), L), L == [[a,c]] )).
:- check('neighbours: isolated node',
    ( findall(N, neighbours(z, [e(a,b)], N), L), L == [[]] )).

% explore/4 and reachable/3
:- check('reachable: path3 from a',
    ( reachable(a, [e(a,b),e(b,c)], V), msort(V, [a,b,c]) )).
:- check('reachable: two components',
    ( reachable(a, [e(a,b),e(c,d)], V), msort(V, [a,b]) )).
:- check('reachable: isolated node', ( reachable(a, [], V), V == [a] )).

% all_member/2
:- check('all_member: yes', all_member([a,b], [b,c,a])).
:- check('all_member: no', \+ all_member([a,d], [b,c,a])).
:- check('all_member: empty', all_member([], [])).

% connected/2
:- check('connected: path3', connected([a,b,c], [e(a,b),e(b,c)])).
:- check('connected: not connected', \+ connected([a,b,c], [e(a,b)])).
:- check('connected: empty graph', connected([], [])).
:- check('connected: edges without nodes', \+ connected([], [e(a,b)])).
:- check('connected: single node', connected([a], [])).

% edge_cycle/2
:- check('edge_cycle: closes triangle', edge_cycle(e(a,b), [e(b,c),e(c,a)])).
:- check('edge_cycle: no path', \+ edge_cycle(e(a,b), [e(b,c)])).
:- check('edge_cycle: self loop', edge_cycle(e(a,a), [])).

% acyclic/1
:- check('acyclic: empty', acyclic([])).
:- check('acyclic: path', acyclic([e(a,b),e(b,c)])).
:- check('acyclic: triangle', \+ acyclic([e(a,b),e(b,c),e(c,a)])).
:- check('acyclic: self loop', \+ acyclic([e(a,a)])).
:- check('acyclic: pair of opposite edges', \+ acyclic([e(a,b),e(b,a)])).

% subset/2
:- check('subset: yes', subset([a,b,c], [a,c])).
:- check('subset: order matters', \+ subset([a,b,c], [c,a])).
:- check('subset: reflexive', subset([a,b], [a,b])).
:- check('subset: all',
    ( findall(S, subset([a,b], S), L), msort(L, [[],[a],[a,b],[b]]) )).

% s_tree/2
:- check('s_tree: path3 has one',
    ( path3(G), findall(T, s_tree(G, T), Ts),
      Ts == [graph([a,b,c], [e(a,b),e(b,c)])] )).
:- check('s_tree: triangle has three',
    ( triangle(G), findall(T, s_tree(G, T), Ts), length(Ts, 3) )).
:- check('s_tree: square has four',
    ( square(G), findall(T, s_tree(G, T), Ts), length(Ts, 4) )).
:- check('s_tree: diamond has three',
    ( diamond(G), findall(T, s_tree(G, T), Ts), length(Ts, 3) )).
:- check('s_tree: disconnected has none',
    ( split(G), findall(T, s_tree(G, T), Ts), Ts == [] )).
:- check('s_tree: isolated node has none',
    ( isolated(G), findall(T, s_tree(G, T), Ts), Ts == [] )).
:- check('s_tree: single node',
    ( single(G), findall(T, s_tree(G, T), Ts), Ts == [graph([a], [])] )).
:- check('s_tree: empty graph',
    ( empty(G), findall(T, s_tree(G, T), Ts), Ts == [graph([], [])] )).
:- check('s_tree: no duplicate trees',
    ( square(G), findall(T, s_tree(G, T), Ts),
      sort(Ts, Ss), length(Ts, N), length(Ss, N) )).

% s_tree:tree -- every spanning tree is a tree
:- check_property('s_tree:tree', s_tree(graph([a,b,c,d],
    [e(a,b),e(b,c),e(b,d),e(c,d)]), T), is_tree(T)).
% s_tree:spanning -- every spanning tree keeps the node list
:- check_property('s_tree:spanning', s_tree(graph([a,b,c,d],
    [e(a,b),e(b,c),e(b,d),e(c,d)]), T),
    ( T = graph(Ns, _), Ns == [a,b,c,d] )).
% s_tree:subgraph -- every tree edge is an edge of the graph
:- check_property('s_tree:subgraph', s_tree(graph([a,b,c,d],
    [e(a,b),e(b,c),e(b,d),e(c,d)]), T),
    ( T = graph(_, Ts), Es = [e(a,b),e(b,c),e(b,d),e(c,d)],
      \+ ( member(E, Ts), \+ member(E, Es) ) )).

% is_tree/1
:- check('is_tree: path', is_tree(graph([a,b,c], [e(a,b),e(b,c)]))).
:- check('is_tree: triangle', \+ is_tree(graph([a,b,c], [e(a,b),e(b,c),e(c,a)]))).
:- check('is_tree: square', \+ is_tree(graph([a,b,c,d], [e(a,b),e(b,c),e(c,d),e(d,a)]))).
:- check('is_tree: diamond has cycle',
    \+ is_tree(graph([a,b,c,d], [e(a,b),e(b,c),e(b,d),e(c,d)]))).
:- check('is_tree: disconnected', \+ is_tree(graph([a,b,c,d], [e(a,b),e(c,d)]))).
:- check('is_tree: single node', is_tree(graph([a], []))).
:- check('is_tree: empty graph', is_tree(graph([], []))).

% is_connected/1
:- check('is_connected: path', is_connected(graph([a,b,c], [e(a,b),e(b,c)]))).
:- check('is_connected: triangle', is_connected(graph([a,b,c], [e(a,b),e(b,c),e(c,a)]))).
:- check('is_connected: square', is_connected(graph([a,b,c,d], [e(a,b),e(b,c),e(c,d),e(d,a)]))).
:- check('is_connected: disconnected', \+ is_connected(graph([a,b,c,d], [e(a,b),e(c,d)]))).
:- check('is_connected: isolated node', \+ is_connected(graph([a,b,c], [e(a,b)]))).
:- check('is_connected: single node', is_connected(graph([a], []))).
:- check('is_connected: empty graph', is_connected(graph([], []))).

% is_tree:connected -- every tree is connected
:- check_property('is_tree:connected', is_tree(graph([a,b,c], [e(a,b),e(b,c)])),
    is_connected(graph([a,b,c], [e(a,b),e(b,c)]))).

% subset:member -- members of a subset are members of the superset
:- check('subset:member',
    ( subset([a,b,c], S), member(X, S), member(X, [a,b,c]) )).

:- halt.
