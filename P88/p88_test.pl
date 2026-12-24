:- set_prolog_flag(occurs_check,true).
:- [p88].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

% sort/2 and msort/2 are used only to compare node sets, not by p88 itself.
same_set(A, B) :- sort(A, S), sort(B, S).

graph1(graph([a,b,c,d], [e(a,b),e(b,c),e(c,d)])).      % path a-b-c-d
graph2(graph([a,b,c,d], [e(a,b),e(c,d)])).              % two components
graph3(graph([a,b,c], [e(a,b),e(b,c),e(c,a)])).         % triangle
graph4(graph([a,b,c], [])).                             % isolated nodes
graph5(graph([], [])).                                  % empty graph
graph6(graph([a], [])).                                 % single node

:- check('occurs check is on', \+ (X = f(X))).

% member/2 (LPTP list library predicate)
:- check('member head', member(a, [a,b])).
:- check('member tail', member(c, [a,b,c])).
:- check('not member', \+ member(z, [a,b])).

% connected/3
:- check('connected reflexive, no edges', connected(a, a, [])).
:- check('connected one edge', connected(a, b, [e(a,b)])).
:- check('connected undirected (reverse edge)', connected(b, a, [e(a,b)])).
:- check('connected path', connected(a, c, [e(a,b),e(b,c)])).
:- check('connected path, edge order reversed', connected(a, c, [e(b,c),e(a,b)])).
:- check('not connected, distinct components', \+ connected(a, d, [e(a,b),e(c,d)])).
:- check('not connected, single edge', \+ connected(a, c, [e(a,b)])).

% walk/4
:- check('walk empty', walk(a, a, [], [])).
:- check('walk one edge', walk(a, b, [e(a,b)], [])).
:- check('walk not reachable', \+ walk(a, c, [e(a,b)], [])).
:- check('walk path', walk(a, c, [e(a,b),e(b,c)], [])).
:- check('walk respects visited list', \+ walk(a, c, [e(a,b),e(b,c)], [c])).

% component/5
:- check('component empty lists', component([], n, [], [], [])).
:- check('component partitions nodes',
        ( graph1(G), G = graph(Ns,Es),
          component(Ns, a, Es, C, R), same_set(C, [a,b,c,d]), R = [] )).
:- check('component of b in path graph',
        ( graph1(G), G = graph(Ns,Es),
          component(Ns, b, Es, C, R), same_set(C, [a,b,c,d]), R = [] )).
:- check('component keeps isolated nodes apart',
        ( graph2(G), G = graph(Ns,Es),
          component(Ns, a, Es, C, R), same_set(C, [a,b]), same_set(R, [c,d]) )).
:- check('component first node is in component',
        ( graph2(G), G = graph(Ns,Es),
          component(Ns, c, Es, C, _R), member(c, C) )).
:- check('component rest nodes are not connected',
        ( graph2(G), G = graph(Ns,Es),
          component(Ns, a, Es, _C, R), \+ (member(X, R), connected(a, X, Es)) )).

% comps/3
:- check('comps empty', comps([], [], [])).
:- check('comps one node', comps([a], [], [[a]])).
:- check('comps two components',
        ( comps([a,b,c,d], [e(a,b),e(c,d)], Cs), Cs = [[a,b],[c,d]] )).
:- check('comps single component',
        ( comps([a,b,c], [e(a,b),e(b,c)], Cs), Cs = [[a,b,c]] )).

% components/2
:- check('components empty graph', components(graph([], []), [])).
:- check('components single node', components(graph([a], []), [[a]])).
:- check('components isolated nodes', components(graph([a,b,c], []), [[a],[b],[c]])).
:- check('components path graph',
        ( graph1(G), components(G, Cs), Cs = [[a,b,c,d]] )).
:- check('components two components',
        ( graph2(G), components(G, Cs), Cs = [[a,b],[c,d]] )).
:- check('components triangle',
        ( graph3(G), components(G, Cs), Cs = [[a,b,c]] )).
:- check('components singleton graph', ( graph6(G), components(G, Cs), Cs = [[a]] )).

% Properties proved in p88.pr, checked at runtime:

% components:cover -- every node appears in some component.
:- check('components cover the node list',
        ( graph2(G), G = graph(Ns,_),
          components(G, Cs),
          \+ (member(X, Ns), \+ (member(C, Cs), member(X, C))) )).

% components:nodes -- every node of a component is a node of the graph.
:- check('component nodes are graph nodes',
        ( graph2(G), G = graph(Ns,_),
          components(G, Cs),
          \+ (member(C, Cs), member(X, C), \+ member(X, Ns)) )).

% comps:types -- every component is a list.
:- check('components are lists',
        ( graph2(G), components(G, Cs),
          \+ (member(C, Cs), \+ is_list(C)) )).

% comps:members / comps:cover on a graph with more structure.
:- check('cover and soundness on diamond',
        ( components(graph([a,b,c,d],[e(a,b),e(b,c),e(b,d)]), Cs),
          Cs = [C],
          same_set(C, [a,b,c,d]) )).

:- halt.
