:- set_prolog_flag(occurs_check,true).
:- [p85].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

nodes_of(graph(Ns, _), Ns).
edges_of(graph(_, Es), Es).

% Two graphs with the same node count and edge count but not isomorphic:
% path a-b-c-d versus triangle w-x-y plus isolated z.
path4(graph([a,b,c,d], [e(a,b),e(b,c),e(c,d)])).
tri_iso(graph([w,x,y,z], [e(w,x),e(x,y),e(y,w)])).

:- check('occurs check is on', \+ (X = f(X))).

% same_length/2
:- check('same_length equal lists', same_length([a,b,c], [1,2,3])).
:- check('same_length empty', same_length([], [])).
:- check('same_length different lengths', \+ same_length([a], [1,2])).

% map/4
:- check('map first element', (map(a, [a,b,c], [1,2,3], Y), Y = 1)).
:- check('map middle element', (map(b, [a,b,c], [1,2,3], Y), Y = 2)).
:- check('map last element', (map(c, [a,b,c], [1,2,3], Y), Y = 3)).
:- check('map unknown element fails', \+ map(z, [a,b,c], [1,2,3], _)).
:- check('map empty domain fails', \+ map(a, [], [], _)).

% edge/3
:- check('edge forward', edge(a, b, [e(a,b)])).
:- check('edge backward (undirected)', edge(b, a, [e(a,b)])).
:- check('edge absent', \+ edge(a, c, [e(a,b)])).
:- check('edge second entry', edge(c, b, [e(a,b),e(b,c)])).

% edge_list/1
:- check('edge_list empty', edge_list([])).
:- check('edge_list edges', edge_list([e(a,b),e(b,c)])).
:- check('edge_list rejects non-edge', \+ edge_list([e(a,b),x])).

% edges_map/4
:- check('edges_map path relabelled',
        edges_map([e(a,b),e(b,c)], [e(1,2),e(2,3)], [a,b,c], [1,2,3])).
:- check('edges_map orientation-insensitive',
        edges_map([e(a,b)], [e(2,1)], [a,b], [1,2])).
:- check('edges_map wrong edge fails',
        \+ edges_map([e(a,b)], [e(1,3)], [a,b], [1,2])).
:- check('edges_map empty', edges_map([], [], [], [])).

% isomorphic/2
:- check('isomorphic reflexive',
        isomorphic(graph([a,b,c],[e(a,b),e(b,c)]),
                   graph([a,b,c],[e(a,b),e(b,c)]))).
:- check('isomorphic relabelled path',
        isomorphic(graph([a,b,c],[e(a,b),e(b,c)]),
                   graph([1,2,3],[e(2,1),e(2,3)]))).
:- check('isomorphic reordered node list',
        isomorphic(graph([a,b,c],[e(a,b),e(b,c)]),
                   graph([c,a,b],[e(c,a),e(a,b)]))).
:- check('isomorphic orientation-flipped edge',
        isomorphic(graph([a,b],[e(a,b)]), graph([x,y],[e(y,x)]))).
:- check('isomorphic empty graphs',
        isomorphic(graph([],[]), graph([],[]))).
:- check('isomorphic isolated nodes',
        isomorphic(graph([a,b],[e(a,b)]), graph([x,y],[e(x,y)]))).
:- check('isomorphic self loop',
        isomorphic(graph([a],[e(a,a)]), graph([x],[e(x,x)]))).
:- check('not isomorphic: different node count',
        \+ isomorphic(graph([a,b],[e(a,b)]), graph([x],[e(x,x)]))).
:- check('not isomorphic: different edge count',
        \+ isomorphic(graph([a,b,c],[e(a,b)]),
                      graph([a,b,c],[e(a,b),e(b,c)]))).
:- check('not isomorphic: path vs triangle',
        \+ isomorphic(graph([a,b,c],[e(a,b),e(b,c)]),
                      graph([a,b,c],[e(a,b),e(b,c),e(c,a)]))).
:- check('not isomorphic: path4 vs triangle+isolated',
        (path4(G1), tri_iso(G2), \+ isomorphic(G1, G2))).
:- check('not isomorphic: triangle vs path4',
        (path4(G1), tri_iso(G2), \+ isomorphic(G2, G1))).
:- check('isomorphic is symmetric on a positive case',
        (isomorphic(graph([a,b],[e(a,b)]), graph([x,y],[e(x,y)])),
         isomorphic(graph([x,y],[e(x,y)]), graph([a,b],[e(a,b)])))).

% Properties proved in p85.pr, checked at runtime:
% isomorphic:node_count -- isomorphic graphs have equally many nodes.
:- check('isomorphic graphs have equal node counts',
        (isomorphic(graph([a,b,c],[e(a,b),e(b,c)]),
                    graph([1,2,3],[e(2,1),e(2,3)])),
         G1 = graph([a,b,c],[e(a,b),e(b,c)]),
         G2 = graph([1,2,3],[e(2,1),e(2,3)]),
         nodes_of(G1, N1), nodes_of(G2, N2),
         length(N1, L), length(N2, L))).
% isomorphic:reflexive -- a well-formed graph is isomorphic to itself.
:- check('well-formed graph is isomorphic to itself',
        (G = graph([a,b,c],[e(a,b),e(b,c)]),
         isomorphic(G, G))).
% map:domain -- the argument of map is a member of its domain list.
:- check('map argument is in its domain',
        (map(b, [a,b,c], [1,2,3], _), member(b, [a,b,c]))).
% edge:member / edge:symmetric -- edge is the undirected adjacency relation.
:- check('edge is symmetric',
        (edge(b, a, [e(a,b)]), edge(a, b, [e(a,b)]))).
% isomorphic:symmetric -- isomorphism is symmetric.
:- check('isomorphism is symmetric',
        (isomorphic(graph([a,b,c],[e(a,b),e(b,c)]),
                    graph([1,2,3],[e(2,1),e(2,3)])),
         isomorphic(graph([1,2,3],[e(2,1),e(2,3)]),
                    graph([a,b,c],[e(a,b),e(b,c)])))).

:- halt.
